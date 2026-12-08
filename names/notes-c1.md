# Notes, lane C1 (bank 0 core)

113 routine names + 1 local label in `names/proposed-c1.csv`. Reading was done from `src/bank_00.asm`; probes
(`tools/probe.py --force`) confirmed `DirectionToVector`, `VectorToDirection`, `GlobalToSectionHalfCells`,
`MapAddrToHalfCells`, `HalfCellsToMapAddr`, `AddCellOffset`. Everything else is from reading (call it "read").

## How the subsystems work (for ENGINE.md)

**Frame loop.** `Start` (0:`$0f02`) sets up, then loops at `.mainLoop` (0:`$0f64`): `HandleInput` (11c1) ->
`HandlePlayerInput`/`HandlePlayer2Input` (1208/2672) -> `UpdateGameFrame` (10e5) -> `EndFrame` (1025: bank 3 hook,
`NextRandom` into `hFFA9`, then `IdleLoop`, which `halt`s until `VBlankFinish` bumped `hFFA7`). In link play
(`hFF93` != 0) the pad bytes come from the serial exchange (`$c216`/`$c217`, `L_00_0231` decodes them; `ReadJoypad`
also packs `$c218` for sending).

**VBlank** (`VBlankHandler`, 0:`$0e58`) does one job per frame, in this priority: scroll/OAM (`$c20e`:
`VBlankScrollAndOam`), pending metatile loads (`$c200` > 0: `LoadMetatiles`), pending BG cell writes
(`hFFB0` != `hFFB1`: `FlushBgQueue`), pending sprite tile loads (`$c227`: `LoadSpriteTiles`), else OAM DMA when
`hFF92` is set (`call $ff80`; bank 2 copies the 12-byte DMA routine there) and then `ApplyVBlankUpdates` when
`hFF9A` != 0. Every path ends in `VBlankFinish`: frame counters, sound update (`4:$4006`; `$ce02` counts updates
owed). Code that must not race with this calls `WaitVideoIdle` (nothing queued) or `WaitForVBlank`.

**Map graphics pipeline.** Two caches keep metatile graphics in VRAM:
- BG: `GetMetatileSlot` (A = cell value) searches 40 slots (`$c128` keys, `$c228` variants, `$c150` marks); a miss
  allocates one and `QueueMetatileLoad` puts it on the list at `$c100`+n (count `$c200`); `LoadMetatiles` (VBlank)
  copies 64 bytes (bank 15, or bank 11 outdoors, FORMATS 4) with `Copy64Bytes`. `QueueBgCellDraw` (HL = wMap
  address, A = slot) appends 3 bytes to the BG queue at `$dd00` (`hFFB1` write, `hFFB0` read); `FlushBgQueue`
  writes them.
- OBJ: `GetSpriteTileSlot` (A = sprite number, FORMATS 8) searches 47 slots (`$c180`), ages by `$c480`, queues the
  load on `$c27f`+n (count `$c227`); `LoadSpriteTiles` copies from bank 13.
- Drawing: `RedrawScreen` draws every row (`DrawRowAt`); a scroll step (`hFF8F` dy, `hFF90` dx) goes through
  `DrawScrollEdges` -> `DrawColumnRight/Left`, `DrawRowTop/Bottom`; outside the map the border cell `$c206` is
  drawn (FORMATS 2 byte 1: **record byte 1 is the cell drawn outside the map**, read at 0:`$1760` and `$17e7`;
  `$c207` is the last wMap page). `ReplaceMapCell` does the same for one cell.

**Map addressing.** `hAreaFlags` bit 4 = overworld. `hFFAE` = map width in half-cells (`$20` or `$40`; bit 6 =
32 wide). `HalfCellsToMapAddr` (E = x, D = y) -> HL; `MapAddrToHalfCells` the inverse; `AddCellOffset` adds a cell
offset with bounds check (A = 0 ok, `$ff` outside; height in `$c205`). Overworld positions are global
(0-137): `GlobalToSectionHalfCells` subtracts 46 until it fits and adds 9; `SwitchOverworldSection` finds the
section and calls `EnterArea` when it changes; `WrapOverworldCoord` closes the torus (`$ff` -> `$89`, `$8a` -> 0).
`hScrollY/hScrollX` (`$ff9b/$ff9c`) feed SCY/SCX in VBlank; `GetBgCellIndex` turns a pixel offset from them into
the BG metatile index (row high nibble, column low nibble, 16x16 BG cells).

**Directions.** A movement vector is one byte: high nibble dy, low nibble dx, `7` = +1, `f` = -1, 0 = none
(`$f0` up, `$07` right, `$70` down, `$0f` left). `VectorToDirection`/`DirectionToVector` convert to 0-7 clockwise
from up (probe-checked). Stored in `$c3xx` per object while it moves.

**Objects.** Slots `$e0` (player 1), `$e1` (player 2/partner), `$e2`+ others; arrays `$c1xx` x, `$c2xx` y,
`$c3xx` move vector (non-zero = moving), `$c4xx` sprite, `$c5xx` flags (bit 1 in use, bit 7 counted monster,
bit 2 step frame), `$c6xx` OAM offset+2 (0 = none), `$c0xx` (slots `$e0`+) flag bits (4, 5, 6 used here),
`$c7xx` sub-step counters. `rst $28` (`SwapPlayerSlot`) turns `$e0` <-> `$e1` when `wFlagC213` bit 0 is clear, so
loops can visit the two players in either order. `MoveAllObjects` -> `StepObject` per object; at the end of a move
`RunCellEffectsUnderObject` -> `ApplyCellEffects` / `FireCellTrigger`. `StartObjectMove` begins a move (it is the
target of entry-table stub 0:`$015f`, so bank 1's actors use it) and `IsBlocked` (called by it) calls `BumpCell`
for non-overworld cells.

**Triggers and events (FORMATS 3).** Cell triggers: `FireCellTrigger` (cell under an object, not on the overworld)
-> `FireTrigger` (A = value, HL = cell; records HL in `$c25a/$c25b`) -> `RunEventRecords` (B = trigger; goes through
list 5a at `$c400` (3 bytes), then 5b at `$c42e` (5 bytes, two operations), calling `1:$4112` per match; chest-like
cells `$46 $47 $4f $67 $a9` are then opened). `CheckTriggerFiredRecently` limits players to one firing per
trigger value per 16 frames (lists `$c700`/`$c720` hold values, `$c710`/`$c730` timers, ticked by
`TickTriggerTimers`; FORMATS says "once per object": it is once per 16 frames, then re-armable; kind-2 action `$29`
clears `$c700-$c73f`). `RunGameEvent` (B = n) is trigger `$f0 + n`; it also writes the trigger to `$d400`.
`ResolveEventCell` maps event cells `$d5-$ee` to their disguise (list 4 at `$c540`; `ResolveEventCell8` reads the
8-byte copy at `$cf38`).

**Missiles.** 10-byte records from `$d7c3` (`FindFreeMissile` returns Z when none); `SpawnMissile` fills one;
`SpawnMissileRing` fires 8 (one per direction); `CheckMissileHits` tests all records against all objects each frame
(UpdateGameFrame); `FreeMissile` removes one. Each missile also has an object slot (`MissileSlotFromRecord`:
`$80` + 2n) used for its sprite. Moderately sure: written from reading, not probed.

**Random.** `NextRandom`: 32-bit shift register at `$ff9f-$ffa2` (seeded `$93 $b7 $0d $d4` by bank 2's init),
shifted right, xor `$0db48bb4` into the top when a 1 falls out. Matches rov1's `Random` (rov1-matches 0.96).

**Serial/link.** `SerialVector` -> `jp $c210` -> (bank 2 patches `jp $0bfd`) `LinkBootSerialHandler`. Not reached
in single play: `StatHandler`, `L_00_0c93`/`L_00_0d1e` (serial handlers for the two roles, `$c213` = `$80`/`$81`),
`L_00_0c16`/`0c52`/`0c5b`/`0c62`/`0c85` (handshake state), `L_00_0231`/`024d` (decode a received pad byte).

## RAM proposals

```
DEF hMapWidthHalf   EQU $ffae ; map width in half-cells: $20 (16 cells) or $40 (32); bit 6 set = 32 wide
DEF hScrollY        EQU $ff9b ; SCY, copied to rSCY by the VBlank handler
DEF hScrollX        EQU $ff9c ; SCX, copied to rSCX
DEF hScrollStepY    EQU $ff8f ; pending scroll step in half-cells (dy), consumed by DrawScrollEdges
DEF hScrollStepX    EQU $ff90 ; pending scroll step (dx)
DEF hCurObject      EQU $ffab ; slot of the object being stepped / triggering
DEF hOamDmaPending  EQU $ff92 ; non-zero: VBlank runs the OAM DMA routine at $ff80
DEF hVBlankWork     EQU $ff9a ; bits requested with RequestVBlankUpdate (0 digits, 1 bars, 2 write list, 3/4 item icons)
DEF hFrameCount     EQU $ffa6 ; incremented every VBlank
DEF hFrameTick      EQU $ffa7 ; incremented every VBlank, cleared by IdleLoop
DEF hLinked         EQU $ff93 ; non-zero: two-player link game (bank 2 init stores it)
DEF hRandom         EQU $ff9f ; 4 bytes, the NextRandom state ($ff9f-$ffa2)
DEF hFrameRandom    EQU $ffa9 ; a random byte drawn once per frame (EndFrame)
DEF hBgQueueRead    EQU $ffb0 ; BG cell queue read pointer (queue at $dd00, 3-byte records)
DEF hBgQueueWrite   EQU $ffb1 ; BG cell queue write pointer
DEF wMetatileCount  EQU $c200 ; metatile loads queued (list at $c100+n)
DEF wMetatileVariant EQU $c202 ; variant part of the metatile cache key
DEF wMapHeight      EQU $c205 ; map height in cells
DEF wOutsideCell    EQU $c206 ; cell value drawn outside the map (area record byte 1)
DEF wMapLastPage    EQU $c207 ; last page of wMap in use ($d0-$d3)
DEF wSpriteLoadCount EQU $c227 ; sprite tile loads queued (list at $c27f+n)
DEF wMetatileKeys   EQU $c128 ; 40 bytes: cell value per VRAM metatile slot, $ff free ($c228 variants)
DEF wSpriteKeys     EQU $c180 ; 47 bytes: sprite number per OBJ tile slot, $ff free ($c480 ages)
DEF wTriggerFired   EQU $c700 ; 2 x 16 trigger values already fired (per player), timers at +$10
DEF wMissiles       EQU $d7c3 ; 10-byte missile records (first used byte, see FindFreeMissile)
DEF wBlockedByLink  EQU $c260 ; unverified: non-zero when the link exchange failed; skips input
```
(The last line is unverified: only its effect in the main loop was read; do not apply.)

## Evidence for non-obvious names

- `WaitForVBlank` (028d): loops until `LY` is `$91-$93`, calling `SoundUpdateIfPending` while `LY` < `$87`.
- `ShiftObjectSprites` (1e6a): walks OAM entries from `$c008` (the player's pair is `$c000`) to the OAM index in
  `$c6e0`, adds -D/-E to y/x of both halves; called from `StepObject` with the scroll step.
- `StartObjectMove` (1c5b): sets `hFF8F/hFF90` from the vector (`$f0` nibble = -1 -> byte `$ff`, `7` -> 1, else 0 -> 2
  scaled) and tests `IsBlocked` for the target; I did not read all 244 instructions: the name rests on the prefix
  and on its callers (stub `$015f`, `StartObjectMoveSliding`, `L_00_0bd6`).
- `GlobalToSectionHalfCells`, `DirectionToVector`, `VectorToDirection`: probe-checked (e.g. `$7f` -> 5, 5 -> `$7f`,
  (90,100) -> (53,17)).
- `BumpCell` (1fbd): only called from `IsBlocked`'s non-overworld branch; leaves the area flags `$18` test first.
- `QueuePriceTagTiles` (16a8): list `$c1b0` is FORMATS 9's price tags; the two bytes go to the `$c2b0` write list
  that `ApplyVBlankUpdates` bit 2 flushes (read, not probed).

## Left unnamed (reason)

- `L_00_0231`, `024d`, `0c16`-`0d1e`, `1053`, `0fa4`, `0e49`, `0ed8`: link-cable code, never reached in single
  player; a link lane should read them with `hLinked`/`$c213` in mind.
- `L_00_0386`, `0b82`, `0b6a`, `0a58`, `0a6c`, `09a4`, `09dc`, `09e6`, `09f0`, `09f8`: leaves whose callers were
  not worked out (`09e6`/`09f0` read a byte from bank 5/1 and leave the wrong bank mapped: `ReadBank5Byte`-like).
- `L_00_06bc`/`06bd`/`283a` (direction -> offsets for missiles), `2c59`/`2c5d`/`2c9b` (spawn by missile type),
  `3359`, `32a6`, `3181`, `2eae`, `2fe9`, `39c2`, `3727`, `38ad`: combat/missiles, game logic for a later lane.
- `L_00_1e06`/`1e14`/`1e1f`: area change driven by link (`$c21c`); `L_00_1288`: marks visible cells in `$c150`
  when the metatile cache is full (not understood well enough).
- `L_00_2229`/`21ef`/`21ec`: sub-step arithmetic of `StepObject`.
- `L_00_3e34` (story checks by area and flags `$d638`), `3eed`, `3d15`, `3cfc`: game logic.
- `L_00_0a33` (far call 2:`$4023`), `1f90`/`1f9a` (far call 2:`$4008`, sets `$cf4c`, `$c9b1`): bank 2 purposes unknown.

## Open questions

- `$c260` and `$ff93`/`$c213` roles (link master/slave) are guessed from compares with `$80`/`$81`.
- What `$d700`-`$d7bf` bitmap in `ReplaceMapCell` means (a per-cell flag tested before the on-screen redraw; skipped
  when hAreaFlags bit 5 is set).
- Whether `CheckTriggerFiredRecently` timers (16 frames) really clear the entry for re-firing (code frees `$c700+n`
  with `$ff` when its `$c710+n` timer hits 0: read, not observed).
