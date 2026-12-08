# How the engine works

The game's code, subsystem by subsystem, gathered from the naming lanes' notes (`names/notes-c1.md` … `notes-c7.md`,
2026-12-07). The data formats are in `docs/FORMATS.md`, cited here by section (FORMATS 3 = section 3). Routines are named
as in `labels.csv` and `src/`. Addresses are `bank:$addr`; RAM is `$xxxx`, with the `src/constants.inc` name where there is one.

How sure each part is: most of this was **read** in the code. **Probed** means a routine was forced in the emulator
(`tools/probe.py`) and its effect checked. **Seen** means it was watched in play or in a screenshot. Link-cable code
never runs in single play and is all **unverified**.

## 1. Banks

| Bank | What it holds |
|---|---|
| 0 | the frame loop, interrupts, video queues, map drawing, objects and their moves, triggers, items, missiles, damage, warps, link cable |
| 1 | actors (51 behaviours and their AI helpers), spawning, area-entry set-up, events and kind-2 actions, sprites, area animation |
| 2 | boot and title, champion select, save RAM, high scores, inventory, talk panel, scenes, rooms bitmap, emitters, debug monitor, link set-up |
| 3 | area loading (map decoder and lists), splash, initials and difficulty, story progress, special talk texts, route scripts |
| 4 | the sound driver |
| 5 | the talk interpreter |
| 6 | cutscenes, pause, credits |
| 7+ | data: maps, graphics (11 outdoor metatiles, 12 faces and items, 13 sprites, 15 indoor metatiles) |

Banks 1–6 are entered through **entry stubs**: a table of `jp` at the start of each bank (`<Target>Entry`, NAMING.md).
Bank 0 reaches them with `farcall` (`rst $10`, through the stub `jp nnnn` that bank 2 installs at `$c220`). Bank 0 has its
own entry table at 0:`$0100`+ (e.g. 0:`$015f` = `StartObjectMove`, 0:`$0162` = `FireWeaponIfStill`, 0:`$0165` = `DamageObject`),
which bank 1's actors use.

## 2. Boot and the title

`Start` (0:`$0f02`) calls `BootGameEntry` (2:`$4000`). `BootGame` waits for LY `$91`, turns the LCD off and falls into
`BootInitAndTitle`, which:
- clears `$c000`–`$dfff`, except `hLinked` and `$c213`, which survive a soft reset;
- installs the far-call stub at `$c220`, the serial stub at `$c210` and the 12-byte OAM DMA routine at `$ff80`;
- enables the VBlank and serial interrupts and tries the link handshake (`LinkBootHandshake`, `CheckLinkPartner`);
- seeds the random generator with `$93 $b7 $0d $d4`;
- shows the splash (`ShowSplashScreen`, seen), then the title screen (`TitleScreen`, seen).

On the title screen, a pen cursor picks one of four entries. Bit 0 of the cursor is the column and bit 1 the row:

| Cursor | Entry | What runs |
|---|---|---|
| 0 | Continue | `LoadSaveRam`, then `ContinueSavedGame` if the save is valid |
| 1 | Scores | `ShowHighScores` |
| 2 | New Game | see below |
| 3 | Credits | `ScrollCredits` |

New Game runs `SelectChampion` (it may first ask to erase the save), then the four champion cards. Next comes
`PickInitialsAndDifficulty`: `EnterInitials` writes three initials to `$d61d`, and the difficulty is stored in `$d63d`
as Easy 3, Medium 1, Hard 0. Last come the intro cutscene `$ff`, `InitNewGameState` and `wCurArea = $fd`. All of these
screens were seen.

## 3. The frame

**Main loop** (`Start`, `.mainLoop`) runs once per frame:
1. `HandleInput`.
2. `HandlePlayerInput` and `HandlePlayer2Input`, in the order `$c213` gives (`$81` = player 2 first).
3. `UpdateGameFrame`.
4. `EndFrameUnlessLinkBlocked`: the bank 3 hook, then `NextRandom` into `hFrameRandom`, then `IdleLoop`. `IdleLoop`
   `halt`s until `VBlankFinish` bumps the frame counter.
5. `LinkExchangeInput`, then `LinkCheckSync`.

**`UpdateGameFrame`**, in order:
1. `MoveAllObjects`, then a redraw if `$c9b1` is set and nobody is moving.
2. `UpdateMissiles`, then `TickItemCooldowns`, then `CheckMissileHits`.
3. `TickTriggerTimers`, then bank 1's `UpdateEventTimers`, then bank 2's `TickEffectTimers`.
4. `UpdateActors`, then `TickHitFlashes`.
5. `HandleWhirlpool`, then the screen shake.
6. `CheckStoryEvents`, then `ReenterAreaOnFlag`, then bank 2's `UpdateEmitters`.
7. `ReturnToCastle` (only when `$c262` is set).
8. The object and missile sprites.

**VBlank** (`VBlankHandler`, 0:`$0e58`) does one job per frame. It takes the first of these that is pending:

| Order | Condition | Job |
|---|---|---|
| 1 | `$c20e` set | scroll and OAM (`VBlankScrollAndOam`) |
| 2 | `wMetatileCount` > 0 | metatile loads (`LoadMetatiles`) |
| 3 | `hFFB0` ≠ `hFFB1` | BG cell writes (`FlushBgQueue`) |
| 4 | `$c227` set | sprite tile loads (`LoadSpriteTiles`) |
| 5 | `hOamDmaPending` set | OAM DMA (`call $ff80`), then `ApplyVBlankUpdates` (HUD, §15) when `hFF9A` is set |

Every path ends in `VBlankFinish`, which updates the frame counters and runs the sound update (§17). Code that must not
race with VBlank calls `WaitVideoIdle` (waits until nothing is queued) or `WaitForVBlank`.

**Random.** `NextRandom` is a 32-bit shift register at `$ff9f`–`$ffa2`. It shifts right, and when a 1 bit falls out it
XORs `$0db48bb4` into the top. It is the same as rov1's.

## 4. Map graphics and drawing

The map is drawn with two VRAM caches.

**BG metatile cache.** `GetMetatileSlot` (A = cell value) searches 40 slots: keys at `$c128`, variants at `$c228`, marks
in `wMetatileKeep` (`$c150`).
- On a miss it allocates a slot, and `QueueMetatileLoad` adds it to the list at `$c100`.
- `LoadMetatiles` (in VBlank) copies the 64 bytes with `Copy64Bytes`, from bank 15 or from bank 11 outdoors (FORMATS 4).
- When the cache is full, `ProtectVisibleMetatiles` marks what is on screen as fresh, then the oldest 8 are evicted.
- `ClearEvictedSlotRefs` wipes an evicted slot's references in `$de00`–`$deff` (unverified).

**OBJ sprite cache.** `GetSpriteTileSlot` (A = sprite number, FORMATS 8) searches 47 slots at `$c180`, aged by `$c480`.
It queues loads at `$c27f`, and `LoadSpriteTiles` copies them from bank 13. When it is full, `ProtectVisibleSpriteTiles`
marks what is on screen as fresh first.

**Drawing.**
- `QueueBgCellDraw` (HL = `wMap` address, A = slot) appends 3 bytes to the BG queue at `$dd00`. `FlushBgQueue` writes them.
- `RedrawScreen` draws every row (`DrawRowAt`).
- A scroll step (`hScrollStepY` and `hScrollStepX`) goes through `DrawScrollEdges`, then `DrawColumnRight`/`Left` and
  `DrawRowTop`/`Bottom`.
- Outside the map, the border cell `wOutsideCell` is drawn: record byte 1 (FORMATS 2).
- `ReplaceMapCell` changes and redraws one cell.
- Event cells are shown through their disguise (`ResolveEventCell`, list 4).
- Bank 1's `ResolveCellForDraw` hides the rooms the player is not in (§12).

**Map addressing.**
- `hAreaFlags` bit 4 is set on the overworld. The map is 32 or 64 half-cells wide (`hMapWidthHalf`).
- `HalfCellsToMapAddr` (E = x, D = y) gives HL, and `MapAddrToHalfCells` is the inverse.
- `AddCellOffset` adds a cell offset with a bounds check against `wMapHeight`.
- The overworld uses global positions 0–137:
  - `GlobalToSectionHalfCells` subtracts 46 until the position fits, then adds 9.
  - `SwitchOverworldSection` calls `EnterArea` when the section changes.
  - `WrapOverworldCoord` closes the torus.
- `hScrollY` and `hScrollX` feed SCY and SCX in VBlank. `SetScrollFromObject` keeps the BG aligned to the 8 pixels of the sprites.

**Area animation.** `UpdateAreaAnimation` (1:`$6948`, called from `EndFrame`) first runs the ambient sounds. It then
changes the keys of cached metatile slots, so water, lava and torches cycle by `hFrameCount`. The key changes go through
`SetMetatileSlotKey`, `ToggleMetatileSlot`, `CycleMetatileSlot3` and `ToggleMetatileSlotAmbient`. A looping effect plays
while such a cell is near player 1 (`StartCellAmbientSound`, `PlaySoundIfCellNear`).

## 5. Objects

**Slots.** Slot `$e0` is player 1, `$e1` player 2 or the partner, and `$e2`–`$ff` everything else. Missiles also have
slots, at `$80` + 2n (`MissileSlotFromRecord`). Each slot has one byte in each of 16 pages:

| Page | Meaning |
|---|---|
| `$c0` | flag bits; bit 7 = in another room, not shown (§12) |
| `$c1` | x (half-cells) |
| `$c2` | y (half-cells) |
| `$c3` | move vector; non-zero while a step is in progress |
| `$c4` | sprite |
| `$c5` | flags: bit 1 in use, bit 2 animation frame, bit 7 monster side (counted monster) |
| `$c6` | OAM offset + 2 (0 = none) |
| `$c7` | sub-step counter |
| `$c8` | timer or state byte of some behaviours |
| `$c9`, `$ca` | the actor's own fire state (cooldown and aim; exact meaning open) |
| `$cb` | high nibble of record byte 6; on the players, bit 6 = ghost and bit 5 = an item effect |
| `$cc` | hit points |
| `$cd` | actor type + 1 (0 = none, which includes the parts of large monsters) |
| `$ce` | status: bits 1–4 make the actor dispatcher skip the actor, bit 0 a variant, bit 5 horizontal flip |
| `$cf` | the actor's AI state (a heading as direction + 1, or a counter); for large monsters, the link to the next part |

**Directions.** A move vector is one byte: the high nibble is dy and the low nibble dx, with `7` = +1, `f` = −1 and
0 = none. So `$f0` is up, `$07` right, `$70` down and `$0f` left. `VectorToDirection` and `DirectionToVector` convert to
0–7, clockwise from up (probed).

**Moves.**
- `StartObjectMove` begins a step. It calls `IsBlocked`, which calls `BumpCell` for cells off the overworld and finds
  blocks to push (§9). Fliers pass some blocked cells (`CanPassBlockedCell`, its bit table at 1:`$4080`).
- `StartObjectMoveSliding` is the players' variant.
- `MoveAllObjects` runs `StepObject` on each object. At the end of a step, `RunCellEffectsUnderObject` runs
  `ApplyCellEffects` (§9) and `FireCellTrigger` (§8). For players it also runs `CheckWarpUnderPlayer` (§11).
- At a map edge, `ChangeAreaAtEdge` takes the player to the next area.
- `rst $28` (`SwapPlayerSlot`) swaps `$e0` and `$e1`, so loops can visit the two players in either order (probed).

## 6. Actors (bank 1)

**Dispatcher.** `UpdateActors` (1:`$481b`) cycles a phase counter `$c264` through 0, 1, 2. Each frame it visits every
third slot from `$e2` + phase, so **every actor acts once every three frames**. For each slot in use it calls
`RunActorBehavior`, which:
- skips the actor while `$ce & $1e` is set or `$cd` is 0;
- loads the type record (`ActorTypes` + 12 × type, FORMATS 8) and keeps its pointer in `$ffa8`;
- jumps through the behaviour table at 1:`$63fc`, indexed by **record byte 0** (behaviours 1–51).

**A on entry to every handler is a fresh random byte**: the dispatcher mixes `hFrameRandom` into `$cf40` and steps the
generator first. Handlers return to `ActorBehaviorReturn`.

**Behaviours.** They are named `ActorBehaviorNN…`, with the number from FORMATS 8. The table in `names/notes-c3.md` §1
lists every behaviour with its actor types. Some notable ones:

| NN | Behaviour |
|---|---|
| 10 | lays web cells |
| 13 | the gremlin steals item `$20` or coins (probed) |
| 18 | a hidden actor that turns into type `$24` beside a player |
| 19 / 20 | wall followers (boulders, blade traps) |
| 22 | the wisp teleports to a random square (probed) |
| 33 | flips its animation frame and does nothing else (most townsfolk) |
| 37 | route script |
| 42–45, 50 | companions who fight beside the player |

**AI helpers** (every handler starts with `ActorIsMoving` and returns while a step is in progress):
- **Targets:** `ActorFindNearestEnemy` uses the opposite side bit (`$c5` bit 7). There are also
  `ActorFindNearestAlly`, `ActorFindNearestPlayer` and `ActorFindAlignedTarget`. The range is passed in `$c26c`; the
  result is A = distance (Chebyshev) and B = slot.
- **Movement:** `ActorTryMove` (A = vector; NZ when the step started), `ActorStepToward`, `ActorStepAway`,
  `ActorStepRandom`, `ActorStepAroundHeading` and the slide fallbacks.
- **Lure:** `ActorTargetPositionOrLure` aims at the lure position `$cf09` when it is within 7 half-cells.
  Bank 0 sets that position when a player stands on a bait cell. Never reached in play.
- **Attack:**
  - `ActorCannotAttack` keeps a cooldown list at `$c930` (16 × (slot, timer)); `ActorStartCooldown` adds `$20`.
    It also reads the assist level `wActorAggression`.
  - `ActorFireAtTarget` and `ActorFireMissileToward` fire missile type = record byte 4 or 5, by the aim direction.
  - `ActorMeleeAttack`: when the high nibble of record byte 4 is 8, damage is 4 × (low nibble + 1) (FORMATS 8).
  - `FindMissileToDodge` is used by behaviours 4 and 16.

**Large monsters.** Types whose record byte 11 marks them large get part actors (`SpawnActorParts`). The parts have type
0 and `$cd` = 0, and are linked head → part → … → head through `$cf`. Shapes, by C = type + 1:

| C | Type | Shape |
|---|---|---|
| `$15` | 20 | 3×2 |
| `$18` | 23 | 2×2 (probed in four areas, §20) |
| `$19` | 24 | 2×2 |
| `$1f` | 30 (the frog) | 2×1 |
| `$2c` | 43 | 3×2 |

The chain routines move a whole monster:
- `ActorTryMoveChain` moves the head, then `ActorMovePartsChain` moves each part.
- `ActorCancelChainMove` undoes all of it if one part is blocked.
- `ActorMoveChainRetryRotated` retries with the vector turned by −1, +1, −2, +2 directions.
- `ActorSwapFireStateWithPart` lets a part fire with its own cooldown.

Behaviour 32 (type 23) stomps: once in about 64 frames it calls `QuakeStunActors`. That plays sound `$36`, shakes the
screen and stuns every non-monster slot (probed for the shake).

**Route scripts** (behaviour 37). `CopySpecialTalkText` (3:`$5c7c`) looks (actor type, area) up in the table at 3:`$6a15`
and copies a zero-ended script to `$d400`. `$cf` is the read index into it. Each step is a pair of bytes, and the top two
bits of the second byte pick what it does:
- walk to the square (y, x);
- pause for a random time;
- wait for a count;
- a sub-command: a chance roll, run event records with a trigger, jump, change sprite, fire missile `$2f` + n, or a far
  call into bank 2.

With no script for the type in this area, the actor becomes type `$57` (behaviour 33, standing still). That is how one
record type makes a whole town's people. The script pauses while the actor is the talk speaker (`ActorIsSpeaker`).

## 7. Spawning and area-entry set-up

**Spawning.**
- `SpawnActors` (1:`$7442`; B = the entry's 4-bit arrival field, C = type, DE = position) makes 1 + (B >> 1) actors.
  They are placed in the order of `ActorPlacementOffsets`, each checked against terrain, objects and the map.
  `InitActor` fills each slot, then `SpawnActorParts` adds any parts.
- `SpawnActorAt` is the unchecked single version, used for the 26 overworld monsters.
- An entry at (31, 31) is moved to a random free floor square (`PickRandomFreeSquare`).

**Area-entry set-up.** `SetUpAreaEntries` runs after bank 3 loads an area:
1. It stops sounds and removes the temporary items `$26`–`$28`, `$3d` and `$41` (the keys and two others).
2. It clears the non-player slots, resets the lure position, and clears the entry positions `$c500` and the price
   tags `$c1b0`.
3. **On the overworld**, it spawns the 26 actors of the table at `$c950`. If one did not get its type, it traps
   into the debug monitor with code `$77`.
4. **Elsewhere**, it goes through the entries, after `TestEntryCondition` (FORMATS 9 conditions):
   - **kind 0** items as dynamic cells `$ef`+n;
   - **kind 1** actors, skipping byte 2 ≥ `$80`: those are made by events;
   - **kind 2** through `RunEntryAction`.
5. Finally it records each cell `$72` at `$cf10`: the emitters (§13).

## 8. Triggers and events

FORMATS 3 has the full format and the trigger table.
- **`FireCellTrigger`** fires on the cell under an object that ends a step (not on the overworld). It calls `FireTrigger`,
  which records the cell in `$c25a`.
- **`RunGameEvent`** fires game event n as trigger `$f0` + n, and also writes it to `$d400`.
- **`RunEventRecords`** (B = trigger) walks list 5a (`$c400`, 3 bytes per record), then list 5b (`$c42e`, 5 bytes per
  record, two operations). For each matching record it calls `RunEventRecord`, then opens chest-like cells
  (`$46 $47 $4f $67 $a9`).
- **Re-arming.** `CheckTriggerFiredRecently` lets a trigger value fire once per 16 frames per player. The lists
  `$c700`/`$c720` hold the values and `$c710`/`$c730` their timers, ticked by `TickTriggerTimers`. Action `$29` clears
  them.
- **`RunEventRecord`** runs one operation pair (b, c):

  | Operation | Effect |
  |---|---|
  | b = `$fe` | `MakeEntry` c |
  | b = `$ef` | list 6 |
  | b = c | remember the first cell b in `$c25a` |
  | any other | every cell b becomes c (`ReplaceMapCell`) |

- **`MakeEntry`** decodes the entry by kind: kind 0 `MakeItem`, kind 1 `SpawnActors`, kind 2 `RunEntryAction`.
- **`RunEntryAction`** is the one decoder of kind-2 actions (FORMATS 9 table): flags, switches `$c748`, removing every
  counted monster (`$20`), the wall heads (`$22`/`$23`), the quake (`$24`), the next actor's bit, re-arm (`$29`), chance,
  speaker, sound, and missile traps (`$60`+).
- **`UpdateEventTimers`** (1:`$789c`, per frame) does two things:
  - It runs the `$c74b` countdown that `BumpCell` starts. That animates cells `$da`–`$dc`, then fires event `$fa`.
  - It runs eight timers at `$c740`–`$c747`, one per frame, which fire game events when they overflow. Bit n of the
    switches `$c748` turns timer n off.
- **Wall heads** (`FireWallHeads`, actions `$22`/`$23`), once per area:
  - The head cells `$c2`/`$c4` change look.
  - `PushBlocksBesideWallHeads` pushes the block in front of each head.
  - Each head fires missile `$1e` with sound `$27`.
  - Meanwhile `WallHeadArrowOverride` makes a square beside a head act as an arrow cell.

  Unverified in play; areas `$1d`, `$47` and `$55` have heads.

## 9. Cells with effects

`ApplyCellEffects` runs at the end of each step. Its tails:

| Routine | Cell | Effect |
|---|---|---|
| `PickUpItem` (1:`$65ef`) | items | details below |
| `PressCell42` | `$42` | becomes `$41`, sound `$19` |
| `UseArrowCells` | `$68`–`$6b` | moves the object past up to 4 arrows (not seen) |
| `UseTeleportCells` | `$66` | moves to the nearest other `$66` cell, sound `$21` |

`PickUpItem` refuses when the inventory is full. It handles the consumables by id:
- `$22` heart: +8 hit points;
- `$23` star: +8 to a second stat;
- `$24` coin and `$25` gem: +1 and +5 coins, in BCD.

Items `$29`–`$2c` are equipment. When the last of the 16 item slots empties, it fires game event `$f9`.

Teleports and arrow moves end in `RedrawAfterRelocate`. `DestroyObjectsAtObject` and `DestroyObjectsAtPlayers` remove
monsters from a square a player arrives on.

**Pushing blocks.** `TryPushBlock` and `PushBlockStep` handle cells `$35 $36 $46 $4d` that `IsBlocked` found ahead. The
square two ahead must be free floor. The cells are swapped with sound `$11`. A pushed event cell that lands on an event
cell fires game event `$fb`. This does not happen on the overworld, and it was not seen in play.

**Arrow cells.** `PushObjectsOnArrowCells` (3:`$670c`) moves an object standing on one of the twelve arrow cells
`$c9`–`$d4`. Ice or conveyor: not verified.

## 10. Items, magic and combat

**Using an item.**
- The two item buttons call `UseEquippedItem`. DE = the B item `$d617` or the A item `$d618`; for player 2,
  `$d697`/`$d698`. HL = `wLiveMissile`, the missile that slot has in flight.
- Nothing happens while that missile is alive, while the slot's cooldown runs (`wItemCooldowns`, 20 frames, set by
  `EndItemUse`), or while the player's `$ce` bits 1–4 are set.
- Special items (`UseItem3bHeal`, `UseItem39FreezeObjects`, `UseItemSummonActor` …, table in `names/notes-c5.md` §2) cost
  magic. They are named by id, because the item names are not decoded yet.
- Every other item goes to `FireWeapon`.
- **Magic:** `HasMagicForCost` checks the cost. Magic bars are 8 units a segment: `wMagic`, with maximum `wMaxMagic`;
  player 2 is at +`$80`. `SpendMagic` pays the cost and resets the regeneration counter.
- **Regeneration:** `TickMagicRegen` gives +1 magic every 200 ticks, **for champion class 2 only**.
- **Inventory:** 17 ids at `$d600`, BCD counts at +`$20` (`ConsumeInventoryItem`, `IncItemCount`, `DecrementItemCountDE`).
- **Attack pose:** `ShowAttackPose` shows the attack sprite for 32 frames (`wAttackPose`).

**Missiles.** Records are 10 bytes long, from `$d7c3` (`wMissiles`; kind byte first).
- `FireWeapon` maps a weapon kind to a missile kind, speed, sound and start offset, then calls `SpawnMissile`. The start
  offset comes from `SetMissileStartByDirection4` or `SetMissileStartByDirection8`. Actors use the same path through
  `FireWeaponIfStill`.
- `SpawnMissileRing` fires 8 missiles, one in each direction.
- `UpdateMissiles` moves and animates them. `TestMissileStep` checks the square ahead:
  - breakable cells `$94`/`$95` change;
  - `$5e`/`$5f` blow up into floor;
  - `$42` becomes `$41`.
- `SpawnMissileFollowUp` and `MissileSpecialStep` handle homing, rings and explosion stages.
- `MissileEndOfStepByKind` dispatches by kind: kinds `$fa`–`$fc` (explosions) go to `StepMissileKindsFaToFc`, and kinds
  `$1e`/`$1f` to `StepMissileKinds1E1F`. What each kind does is still open.
- `CheckMissileHits` tests every missile against every object each frame. `FreeMissile` removes one.

**Damage.** `DamageObject` (0:`$39c2`; `hDamage` = damage, L = target; probed):
1. The target's resistance mask (record byte 8, `GetMissileResistMask`) makes it immune to some missile classes.
2. A player first tries `TryBlockWithShields`: a shield missile `$28`/`$29` in flight may block or reflect the hit.
3. Then `ReduceDamageByArmor`: the damage drops by 1/8 per armour level.
4. The hit points `$cc` drop.
   - **At 0:** `RollLootDrop` runs (the high nibble of the drop code is the chance, the low nibble what drops; the drop
     goes through bank 1's `MakeItem`), then `DestroyObject` and `SpawnExplosion`.
   - **Otherwise:** the object flashes (`StartHitFlash`, list `wHitFlashList`) with sound `$0c` for a player or `$01`
     for any other object.

Large monsters are followed around their ring (`FindLiveSegment`, `StartHitFlashChain`).

**Death and ghosts.**
- When `DestroyObject` destroys a player, it calls `HandlePlayerDeath`: scene 1, game over.
- Each death doubles the assist level `wActorAggression` and adds 1, while fewer than 50 areas have been visited. Every
  third area load halves it again, down to the difficulty value. A higher level means fewer monster attacks.
- A living player who walks into actor type `$2f` becomes a ghost (`CheckGhostContact`: `$cb` bit 6, sprite `$1c`).
  `RevivePlayer` undoes it (probed).

## 11. Warps and arrival

1. `CheckWarpUnderPlayer` runs at the end of every player step. It compares the player's cell with the warps: list
   `$c500` on the overworld, or the kind-3 entries elsewhere (FORMATS 6).
2. The match is skipped during the grace steps (`wWarpGrace`: `LoadArea` sets 5, and each step counts one down).
3. Otherwise `TakeWarpWithSound` runs: `PlayWarpCellSound` plays the cell's sound. Cell `$2b` also plays the teleport
   flash, scene 5.
4. Then `TakeWarp`, then `EnterArea`, then `PlaceOnArrival`. On the overworld, `PlaceOnArrival` uses `FindEntranceTo`
   with FORMATS 6's area renames.
5. Then `PlaceCompanionsNearObject` puts the partner and the follower in slot `$e2` on the nearest free square.
6. Then `SnapScrollToCell`, `ClearRoomIfInside`, `CallSaveGame`, `CheckStoryEvents`, and a redraw.

Other ways to move between areas:
- **`ReturnToCastle`**: chosen from the inventory with cell `$5f`. It loads area `$5e` with both players at (30, 18) and (30, 20).
- **The whirlpool**: an object of type `$1c` starts it, through `wContactSlot` and `HandleWhirlpool`. It plays scene 3 and
  goes to area `$1a` or `$19`.
- **`ReenterAreaOnFlag`**: re-enters the area after a scene.

## 12. Area loading and rooms (bank 3, 2)

`LoadArea` (3:`$5ee0`, A = area) is far-called by `EnterArea`. In order:
1. `CheckStoryProgress` (§16), then `DecayAssistLevel`.
2. If the old area was the overworld, `SaveOverworldActors` writes the live positions back into the 26-entry table at
   `$c950` (3 bytes each). Checked in play.
3. `SwapOrSaveAreaState`: going back to the previous area swaps the whole state (`wMap` with `$d900`, the objects, and
   the lists) instead of rebuilding it. A new area saves the current one aside.
4. Cavern areas start the cavern title scene (scene 4).
5. It clears the caches and lists, then `FindAreaRecord` and `SetAreaSize` read the area record (FORMATS 1–2).
6. It decodes the map with FORMATS 2's prefix code (`ReadBitsB`), then reads the lists: entries `$c300`, list 4 `$c540`,
   5a `$c400`, 5b `$c42e`, 6 `$c750`, 7 `$cf38`.
7. `PatchOverworldCells` (when `$d639` bit 6 is set) writes rows of cells `$52`/`$2e`/`$2d` into overworld sections
   0, 1, 3 and 4. It is not checked what that opens.
8. `ResetTileCaches` when the tileset class changes. Last, `BuildRoomBitmap`, then bank 1's `SetUpAreaEntries`.

**Rooms.** `BuildRoomBitmap` (2:`$4507`) builds `wHiddenRoomCells` (`$d700`), one bit per `wMap` cell. A cell's bit is
1 except for the cells `$42`–`$45`, `$80`–`$85`, `$94` and `$95`. In a town, the set bits form the houses.
- `FloodClearRoom` (entries `ClearRoomIfInside` and `ClearRoomAround`) clears the connected set bits from the player's
  cell, so entering a house reveals it.
- `HideObjectsInOtherRooms` sets `$c0` bit 7 on objects still inside a set area, which hides them.
- Checked in area `$26`: all 10 NPCs were hidden, and only the entered house's NPC was shown.

## 13. Panels, scenes and emitters (bank 2)

**`$c252` bits** decide where `HandleInput` sends the buttons:
- bits 0/1: the inventory is open (player 1 / 2);
- bits 5/4: a scene is on;
- bits 7/6: the talk panel is waiting for a button.

`HandleInput` dispatches to `InventoryHandleInput`, `TalkHandleInput` or `SceneHandleInput`.

**Inventory** (`OpenInventory`; Start opens and closes it). It shows 18 slots in a 6 × 3 grid with their counts. The
D-pad moves the cursor and B / A equip the item.
- **Select drops the item.** That needs a free item slot, a floor cell, and fewer than `$23` metatiles on screen
  (`CountVisibleMetatiles`).
- **`UseConsumable`**: `$20` refills health, `$21` refills magic.
- **`FreeUnownedItemIconSlots`** frees the metatile slots of items no longer carried (probed).

**Talk panel.**
- `TalkOpenPanel` draws the frame, the speaker's portrait and the name, then starts bank 5 (§18).
- `TalkHandleInput` resumes the script on a button press. With no resume pointer, it closes the panel with
  `LeaveModalScreen`.

**Scenes.** `ShowScene` (2:`$4e9e`; H = player, L = scene). A bad id traps into the debug monitor. All of these were seen:

| L | Scene | When |
|---|---|---|
| 0 | celebration: a scrolling street with a cheering crowd, then +1000 score and a talk | `CheckStoryEvents`, when a `$d638` flag is set in its area |
| 1 | `SceneGameOver`: skull and twinkling stars, song `$8f` | a player dies |
| 2 | `SceneAreaMap`: the area, one pixel per half-cell; in area `$5f`, Britannia with a marker per shrine flag still clear | `BumpCell` on a map cell |
| 3 | `SceneWhirlpool`: rotating whirlpool, ships sucked in | object type `$1c` |
| 4 | `SceneCavernTitle`: cave mouth, running silhouette, bats, the cavern's name | `LoadArea`, cavern areas |
| 5 | `SceneTeleportFlash`: squares flashing through BGP | cell `$2b` |

**Emitters.** `UpdateEmitters` runs every frame over the 5-byte records at `$cf10` (the cells `$72`). Each frame, by
random chance, an emitter fires a missile ring (`SpawnMissileRing`), and sometimes the quake follows.
`TickEffectTimers` runs the magic regeneration and counts down `$c7b0`, `$c930` and the players' `$cb` effects.

## 14. Save RAM and high scores (bank 2)

**Storage.** MBC2 RAM holds 512 four-bit cells at `$a000`. A byte is stored as two cells, low nibble first.
- `SaveGameToRam` writes `$d600`–`$d6fd` plus two checksums (a rotate-XOR and a sum). `LoadSaveRam` returns Z when both
  match. Both are as in rov1.
- **`SaveGame`** (stub `$4023`):
  1. It marks the area visited and stores the position and area.
  2. It **reloads the old save first**, so high scores and visited bits survive, and copies the live data over it.
  3. It merges the flags for linked games and copies the overworld actor table to `$d660`.
  - It skips areas with `hAreaFlags` bit 3.

**The `$d6xx` block** (player 2's copy is at +`$80`):

| Address | Contents |
|---|---|
| `$d600`–`$d610` | 17 item ids, with BCD counts at +`$20` |
| `$d612` | saved area |
| `$d613`–`$d615` | three stats |
| `$d616` | armour / equipped |
| `$d617`, `$d618` | the B and A items |
| `$d619` | champion |
| `$d61a`–`$d61c` | score |
| `$d61d`–`$d61f` | initials |
| `$d632` | coins |
| `$d633` | health |
| `$d634` | maximum health |
| `$d635` | magic |
| `$d636` | maximum magic |
| `$d638`–`$d63c` | flags |
| `$d63d` | difficulty |
| `$d63e`–`$d63f` | position |
| `$d640`–`$d65f` | visited-area bits |
| `$d660`–`$d6bf` | overworld actors |
| `$d6c0`–`$d6fb` | 10 high-score entries (this overlaps player 2's copy; open) |

**Scores.** `MarkAreaVisited` sets an area's bit, and on the first visit adds 100 to the score. `ShowHighScores` sorts
(`SortHighScores`) and draws ten rows (seen).

## 15. HUD

`ApplyVBlankUpdates` updates one part of the HUD per bit:
- the coins at `$9ce0`;
- the health and magic bars at `$9d00` (`BarLengthFromValue`);
- the price tags `$c2b0`;
- the B and A item icons (`$8fc0`, `$8f80`; tiles from bank 12).

`DrawHudWindow` draws the HUD column at boot. `SetChampionSprite` gives the player sprite 9 × champion + `$40`.

## 16. Story progress and cutscenes (banks 3, 6)

**Story progress.** `CheckStoryProgress` (3:`$63d1`) counts the visited areas (not the overworld, `$19` or `$1a`).
- At 9, 18, 27, 36, 45 and 56 it plays cutscenes 0–5. Bits 6..1 of `$d63c` mark the ones still pending.
- Checked: poking 16 visited bits played cutscene 0.

**Cutscenes.** `PlayCutscene` (6:`$6307`, L = 0–5 or `$ff`) saves the player and the random state, plays song `$93`,
opens the text window and runs `RunCutsceneScript`. FORMATS 11 has the script format and commands `$00`–`$13`.
- The scenes load the 18 areas no warp reaches.
- Select + Start skips a cutscene.
- Command `$13` puts the player's champion into the scene.

**Pause and credits.**
- `PauseGame` (6:`$60a1`, Select) shows "PAUSED" in sprites and waits for a button (seen).
- `ScrollCredits` scrolls the credits up the BG map with a VBlank hook in bank 6 (seen).

## 17. Sound driver (bank 4)

**Entry and sound ids.** `PlaySound` (0:`$0061`; L = sound id) calls `SoundPlayIfIdle`.
- L ≥ `$80` is a song (L − `$80`); below that it is an effect.
- An effect goes through `SoundSfxMap` (4:`$4807`) to one of 339 nine-byte records (`SoundSfxRecords`, 4:`$7410`).
- **Effects are dropped while a song plays**, unless the forced entry `SoundPlay` is used (probed).

**Channels.** There are four 256-byte pages: `$ca00` pulse 1, `$cb00` pulse 2, `$cc00` wave and `$cd00` noise. Each has
state at offsets `$90`–`$b5` (table in `names/notes-c2.md` §1).
- A song header is the tempo T, three short durations and four script pointers. `SoundStartSong` builds the duration
  table T, 2T, … 32T.
- **Script bytes**:
  - `$00`–`$3b` are notes, plus the transposition. Bits 7 and 6 of a note select its duration.
  - `$3c` is a rest.
  - `$3d`–`$3f` are commands: wave, parameter, arpeggio, fade, jump, call, return, envelope, slide, loop, transpose.

**Update.** `SoundUpdate` runs once a frame from `VBlankFinish`. For each channel it steps the arpeggio or slide, then
the script, then the envelope, then writes the frequency.
- Then come the queue, the NR50 fades and the effect timers.
- A finished effect may chain to the next record.
- **Priority:** a new effect loses against a higher-priority one on the channel, and a few ids are queued.
- `wSoundExtraTicks` lets a foreground loop run the sound itself.

## 18. Talk (bank 5)

**Starting.** Bank 2 starts a talk with `TalkRunSpeakerEntry`; the speaker is in `$c9ba`.
- `TalkRunSpeaker` finds the speaker's block in `TalkDictionary`, draws the name, and picks the record for the current
  area (or `$01`).
- Then `TalkInterpret` reads the text:
  - `$01`–`$45` are characters, written to `$d400`;
  - `$46`–`$ec` are dictionary phrases, which nest;
  - `$00` ends a branch;
  - `$ed`–`$ff` are commands.

**Commands:**
- **Flags:** set, clear and test. Flag n is bit (n−1) & 7 of `$d638` + (n−1)/8.
- **Branches:** then, else, random.
- **Tests:** has item, coins ≥, speaker at (x, y).
- **Changes:** pay, add coins, give item, take item.
- **Menus**, and **run a trigger** (`$ee`, FORMATS 3).
- **`$ed n` actions:**
  - restart (1);
  - raise strength, intelligence or speed (3–5);
  - page break (6);
  - the speaker's bit (7–9);
  - set the speaker's sprite (`$0a`);
  - silence (`$0b`);
  - refill magic (`$0c`);
  - the Black Knight test (`$0d`);
  - n ≥ `$10` plays sound n + `$70`.

**Players.** Player 2 reads the `+$80` copy of `$d6xx` and draws nothing (`TalkSelectPlayer`).

**Drawing.**
- `TalkDrawBuffer` wraps words at 17 columns. `TalkPutTile` writes only during VBlank.
- In area `$af`, six speakers use developer first names (5:`$45f1`).
- **Escort hook** (`TalkEscortHook`): when one of flags 1–8 is set, the speaker is copied into slot `$e2`. It looks like
  a rescued lord starting to follow the Avatar (unverified).

## 19. Debug monitor and link cable

**Debug monitor.** `DebugMonitor` (2:`$7306`) is the trap for impossible states: a bad scene or cutscene command, or a
failed overworld spawn.
- It saves the registers at `$df00` and shows "GAMEBOY MONITOR" with the registers and state fields (seen).
- Then it runs a hex memory editor, `MonitorEditMemory`:
  - Right / Left pick one of seven fields;
  - Up / Down change it, and a byte edit is written at once;
  - Start complements `[$a000]`;
  - Select leaves through `EntryTable`.

**Link cable** (all unverified).
- **Setting up:**
  - `LinkBootHandshake` clocks the serial port itself and waits for `$40`. If nothing answers, it listens.
  - `StartLinkSession` sets `hLinked` and patches the serial vector to `LinkSerialHandlerLcdSync` (`$c213` = `$80`) or
    `LinkSerialHandlerLyc`.
- **Each frame:**
  - The handlers run a three-phase exchange counted in `$c219`: `LinkPhase1HandlerLyc` or `LinkPhase1HandlerLcdSync`,
    then `LinkPhase2Handler`, then `LinkEndOfPhase`.
  - `LinkDecodePadByte` turns a received byte into the partner's pad.
  - `LinkCheckSync` compares the partner's random-parity byte and soft-resets on a mismatch.
- **Two-player play:** `LinkStartTwoPlayerGame` installs the partner's block at `$d680`. A player who dies re-enters
  through `LinkRespawnViaAreaChange` or `LinkRespawnViaWarp`, chosen by `$c926`.

## 20. Corrections the lanes made to earlier notes

- **Triggers** re-arm after 16 frames; they do not fire only once (C1; FORMATS 3 fixed).
- **Type 23** is 2×2, not 1×2 (C6: the code, plus probes in areas `$56`, `$66`, `$7b`, `$99`; FORMATS 8 and the
  Cartographer fixed).
- **Debug monitor buttons**: notes-c4 has them swapped; §19 above is right (C6 audit).
- **Record byte 1** of an area is the cell drawn outside the map (C1; FORMATS 2).

## 21. Open

- Missile kinds other than arrows: what `StepMissileKindsFaToFc` and `StepMissileKinds1E1F` do, and the non-contact
  attacks (record byte 4 < `$80`).
- List 6 and the `$ef` operation; triggers `$fa`–`$fc` in the data; kind-2 actions `$2a` and `$2e`.
- `$d6c0`: player 2's visited bits or the high scores (both are read there).
- The `$c9`/`$ca` fire-state pair; the item names (needed for the `UseItemNN` names); the arrow cells' kind (ice or
  conveyor); what `PatchOverworldCells` opens.
- Everything about the link cable.
