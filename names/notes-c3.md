# Notes, lane C3 (bank 1: actors, events, items, area set-up)

168 routine names + 13 stub names + 1 data label (`ActorPlacementOffsets`, `D_01_419b`) in `names/proposed-c3.csv`
(182 rows). 14 of the 195 unnamed bank-1 routines are left unnamed (list at the end). Method: read all of
`src/bank_01.asm` (everything from `$481b` to `$7f91`), `xref.py` for callers, then probes with my own scripts
under `build/c3/` (`trace.py` follows an actor type across frames in an area, `gremlin.py`, `spider.py`,
`force.py` calls a routine from the main loop and diffs WRAM). `probe.py` itself loses track when a routine far-calls
into bank 4, which is why `force.py` exists. Things marked "read" were only read; "probe" were seen in the emulator.

## 1. Actors: how they run

**Slots and arrays** (FORMATS 8, C1 notes): slot `$e0` player 1, `$e1` player 2, `$e2`-`$ff` everything else. One
byte per slot in each of 16 pages: `$c1` x, `$c2` y (half-cells), `$c3` move vector (non-zero while a step is in
progress), `$c4` sprite, `$c5` flags (bit 1 in use, bit 7 counted monster = "monster side", bit 2 animation frame),
`$c6` OAM offset + 2, `$c8` timer/state byte used by some behaviours, `$c9`/`$ca` pending pair (read as "both zero
required to attack"; meaning not worked out), `$cb` (high nibble of record byte 6; bit 6 of the player slots = dead /
ghost), `$cc` hit points, `$cd` actor type + 1 (0 = none), `$ce` status bits (bits 1-4: the dispatcher skips the actor
while any is set; bit 0 variant; bit 5 horizontal flip), `$cf` **the actor's AI state byte** (a heading as direction + 1,
or a counter) **and, for the parts of a large monster, the link to the next part**.

**Per-frame driver.** `UpdateGameFrame` calls `UpdateActors` (1:`$481b`). A phase counter `$c264` cycles 0, 1, 2; the
loop visits slots `$e2 + phase`, +3, +3 ... until the slot number wraps, so every actor acts **once every three
frames**. For each slot with bit 1 of `$c5xx` set, `RunActorBehavior` (`$483d`) is entered with L = slot.
It skips the slot when `$ce & $1e` is set or `$cd` is 0. Otherwise it takes the actor type record
(`ActorTypes + 12 * type`, pointer kept in `$ffa8/$ffac`, which other routines read back), reads **record byte 0 =
behaviour number**, loads the handler address from the table at 1:`$63fc` (2 bytes per behaviour, numbers 1-51;
entry 0 is unused) into the FarCall stub at `$c221/$c222` and jumps to `$c220`. It first mixes `hFrameRandom` into
`$cf40` and steps `NextRandom`, so **A on entry to every handler is a fresh random byte**. The handler returns to
`ActorBehaviorReturn` (`$483a`, pushed beforehand), which pops the saved slot and continues the loop.

**Behaviour handlers.** 51 behaviours (table below). Names `ActorBehaviorNN...` carry the number from FORMATS 8; a
descriptive suffix is added only where the code made it clear (`Flutter`, `StationaryShooter`, `WebSpinner`,
`GremlinThief`, `Teleport`, `WallFollowLeft/Right`, ...). The others stay `ActorBehaviorNN` with the types and what
the code does in the comment. Species are the by-eye names of `actors.csv`.

| NN | handler | actor types (actors.csv) | what it does |
|---|---|---|---|
| 01 | 4fbe | bat 0, 58; jester 89 | random flight, bite |
| 02 | 5002 | 18, 36, reaper 59 | never moves, fires at an aligned target |
| 03 | 5015 | snake 2, slime 11, 53 | wander, chase (range 9), bite, sound `$37` |
| 04 | 507f | pirate 26, 56, 80 | dodges missiles, shoots/closes in |
| 05 | 5128 | seahorse 1 | wander; chase unless hit points `$7f` |
| 06 | 5183 | rat 3, tiger 12, 64 | bite then lunge, chase |
| 07 / 08 | 51f0 / 51ec | skeletons 4, 60, 61 / 31 | patrol, turn quarter / reverse, shoot |
| 09 | 522e | ant 5, ghost 32 | wander, chase, bite |
| 10 | 527d | spider 29, 6 | chase and **puts web cells (record byte 5) on floor** |
| 11 | 530d | orc 7, troll 33, 69 | chase, close-range shot |
| 12 | 535d | 34 | shoot aligned (range 4) or chase |
| 13 | 538c | gremlin 8 | **steals inventory item `$20` or coins** (probe) |
| 14 | 5404 | squid 9 | as 03 |
| 15 | 5459 | 10 | unseen type |
| 16 | 549c | mage 13 | dodge + shoot |
| 17 | 5531 | sea snake 14 | shoot in line / chase |
| 18 | 5569 | 15 (hidden) | turns into type `$24` when a player is adjacent |
| 19 / 20 | 558a / 55e6 | boulders 16 48 63, blade trap 45 / blob 35, saw 46, boulder 81 | **wall followers**, left / right preference |
| 21 | 5642 | pirate 37, zombie 70, 17, 68 | shoot aligned (range 2), chase |
| 22 | 5683 | wisp 19 | **teleports to a random square** (probe) |
| 23 | 56e8 | 21, zombie 79 | backs off when hurt |
| 24 | 5757 | moving wall 28 | steps toward an opponent |
| 25 | 5775 | rabbit 38 | flee/hide state machine |
| 26-32 | ... | 41; lich 25, 42; head 20, 43; 24; gazer 22, 62; frog 30; 23 | see CSV comments |
| 33 | 4f82 | peasants, shopkeepers, knights, Lord British, boat 47 ... | only flips its animation frame |
| 34-36 | 5e7f 5eb0 5ef4 | 44; 27; 40 | |
| 37 | 5f70 | most townsfolk and sea creatures (30 types) | **route script** (below) |
| 38-41 | 6093 60b7 6147 617c | 49; 39; 50-52; 57 | |
| 42 44 45 50 | 61cd | 92, 101, 106, 95, 110, 115, 98 ... | `$e2` fights beside the player, others use 37 |
| 43 | 6250 | 105 | same, gentler |
| 46-51 | 6289 62a0 62f3 6345 63c5 | 86; 54; 55; 77 78; 75 | |

**AI helper library** (names are in the CSV; the pattern the handlers share):
- `ActorIsMoving` (`$4c99`): every handler starts with it and returns while a step is in progress.
- target search: `ActorFindNearestEnemy` (opposite bit 7 of `$c5xx`, so monsters find players and NPCs, NPCs find
  monsters), `ActorFindNearestAlly`, `ActorFindNearestPlayer` (slots `$e0/$e1`). Range is passed in **`$c26c`**
  (half-cells) before the call; result A = distance (Chebyshev, Z = none), B = slot. They use `hScrollStepY/X`
  (`$ff8f/$ff90`) as scratch. `ActorFindAlignedTarget` finds one in the actor's row or column band; `4ead` an adjacent one.
- movement: `ActorTryMove` (A = vector, NZ when the move started; the vector is kept in `$ffad`), `ActorStepToward`,
  `ActorStepTowardMinorAxis/MajorAxis`, `ActorStepAway(Sideways)`, `ActorStepRandom`, `ActorStepAroundHeading`
  (heading in `$cf`), sliding fallbacks `ActorSlideFallback`. Vector helpers `ActorVectorToward*` give the
  8-way sign vector (one nibble per axis, C1 notes).
- attack: `ActorCannotAttack` (cooldown list `$c930`, 16 x (slot, timer); `ActorStartCooldown` adds `$20`; bank 2
  `$6d9f` counts the timers down), `ActorFireAtTarget`/`ActorFireMissileToward` (missile type = **record byte 4 or
  5**, by aim direction; goes through `SpawnMissileByTypeEntry` = 0:`$0162` -> `$2c59`), `ActorMeleeAttack(With)` (record byte 4
  high nibble 8 = contact attack, damage 4 * (low nibble + 1) = FORMATS 8; via 0:`$0165` -> `$39c2`).
  `FindMissileToDodge` is what behaviours 4, 16 use to sidestep (read).
- `ActorToggleFrame`: flips the animation frame (`$c5xx` bit 2, sprite or sprite + 1) and rewrites both OAM tiles.

**Large monsters.** Types whose record byte 11 marks them large get extra "part" actors: `SpawnActorParts` (C = type + 1:
`$15` 3x2, `$19`/`$18` 2x2, `$1f` 2x1, `$2c` 3x2) creates them with `SpawnActorPart` (type 0, sprite offset +2, +4 ...),
linking head -> part 1 -> ... -> last -> head through `$cfxx` (a closed ring). Parts have `$cd` = 0, so helper loops
walk the ring until a slot with a type (`ActorCopyFlagsToParts`, `ActorToggleFramesAllParts`). Note: type 23
(`$18`) gets the 2x2 set in this code, not the 1x2 that FORMATS 8 says by eye.
The chain-moving routines (`$48d5`, `$48e3`, `$48e7`, `$48f7`, `$4940`) are left unnamed: they start a move of the head and
every part, undo it for all when one part is blocked, and `$4940` retries rotated by +-1, +-2 directions.

**Route scripts (behaviour 37, `$5f70`).** `farcall 3:$5c7c` looks (actor type, area) up in the table at 3:`$6a15`
(bit 7 of the type byte = `$ce` bit 0) and copies a zero-ended script to `$d400` (the same buffer as the talk text).
`$cfxx` is the byte index into it. Each step is a pair; the top two bits of the second byte select: walk to the square
(bytes = y,x) / random pause / wait for the count / sub-commands in the low bits (roll against mask, run event records
`RunEventRecordsEntry` with that trigger, jump, change sprite (and the `$ac` sprite sets flip), fire a missile type
`$2f + nibble`, else a far call to bank 2). With no script for the type in this area the actor turns into type `$57`
(behaviour 33, stationary): this is how a town's NPC set is built from one record type (read, not probed).
It stops while the actor is the current talk speaker (`ActorIsSpeaker`).

## 2. Spawning

`SpawnActors` (`$7442`, stub `$410f`): B = the entry's 4-bit arrival field (bit 0 = use the random square from `$c25a`),
C = type, DE = (x, y). Makes 1 + (B >> 1) actors in the order of `ActorPlacementOffsets` (`$419b`, 9 nibble pairs), each
checked with `IsTerrainBlocked` (quarter-cell mask), `IsMoverBlockedByObject` and the map; `InitActor` fills the slot, then
`SpawnActorParts`. `SpawnActorAt` (`$751c`) is the unchecked single version (used for the 26 monsters of an overworld
section); `SpawnActorAtSlotE2` (`$7535`) never ran. `PickRandomFreeSquare` (`$754c`): an entry at (31, 31) (half-cells
`$3e,$3e`) is moved to a random floor square (cells `$1f $60 $88-$8d`, nothing standing there); read in the code,
I did not look for such entries in the data.

**Area-entry set-up** `SetUpAreaEntries` (stub `$410c`, called by bank 3 after the area is loaded): stops sounds,
`ClearTempInventory`/`ClearTempEquipPair` (items `$3d $41 $26-$28` are removed on every area entry, apparently the keys
and two others: read), clears slots with `ClearNonPlayerObjects`, resets `$cf07-$cf0a` to `$80`, clears `$c500`
(entry positions), `$c1b0` (price tags) and `$cf10`. On the overworld it copies 1:`$7f91`, the entrance table
(`EntrancePositions`) and then spawns 26 actors from `$c950` (it verifies each one got the expected type and calls the
bank-2 error trap `0:$0538` with B = `$77` if not). Elsewhere it makes **kind 0 items** (loop at `.L_01_6cad`: saves the map cell in
`$c5xx`, writes dynamic cell `$ef + n`, `$c4xx` = byte 2 + `$20`, `$c6xx` = field, `$c7xx` = 20), then **kind 1 actors**
(`.L_01_6d06`, skipping byte 2 >= `$80` = event-made), then **kind 2** (price tags into `$c1b0`, flags and switches through
`RunEntryAction`). `TestEntryCondition` (`$6b2e`) runs first for every entry (FORMATS 9 conditions) and returns Z to skip
a condition entry and the next one. Finally it scans `wMap` for cell `$72` and records each one's half-cells at `$cf10`.

## 3. Events and actions (FORMATS 3, 9)

`RunEventRecord` (`$726c`, stub `$4112`, HL = a record after its trigger byte): operation *b*,*c*: `$fe` -> `MakeEntry`;
`$ef` -> list 6; b = c -> remember the first map cell *b* in `$c25a/$c25b` (hi, lo); else every cell *b* becomes *c*
(`ReplaceMapCell`). `MakeEntry` (`$7279`, C = entry index, also stored in `$c92b` for the chance actions) decodes the
entry: kind 0 `MakeItem`, kind 1 `SpawnActors`, kind 2 `RunEntryAction` (`$6f91`).

`RunEntryAction` is the one decoder for kind-2 byte 2 (FORMATS 9): `$30-$3e` flags (test result in Z), `$10-$1f` switch bits
`$c748`, `$20` removes every counted monster, `$22/$23` `$6eec` (left unnamed, see below), `$24`/`$2e` farcalls to bank 2,
`$25/$26` set bit 0 of the next kind-1 actor's `$ce`, `$29` clears the trigger lists, `$2a` stores the position in
`$cf07/$cf08`, `$2b-$2d` chance to make the next entry, `$40-$4f` set the talk speaker `$c9ba/$c9bb` for the player that
fired it, `$50-$5f` play a sound, and `$60+` missile traps (path nibbles through `AdvanceMissilePathStep`; kind
`$26` etc. get extra parameters; `$d0`/`$ff` = `SpawnMissileRing`).

`MakeItem` (`$75d8`, FORMATS 9): needs a free item slot among `$c4b0-$c4bf` (value `$ff` = free), writes item = byte 2 & `$3f` + `$20`,
`$c7xx` = `$0c`, `$c6xx` = field. With bit 6 of C the position is the cell in `$c25a`. A chest-like cell (`$46 $47 $4f
$67 $a9`) is opened first: `FindFloorCellNear` picks the replacement floor cell and the sound is `$34` (`$35` for
`$67`). **It is also called from bank 0** (0:`$2b3a`, `$35dd`: monster drops).

`PickUpItem` (`$65ef`, stub `$4106`, from `ApplyCellEffects`): HL = the item cell. Searches the inventory for the item
id ($d600 list of 17, counts at +$20, player 2 at +$80), refuses when full, special-cases the consumables `$22` (heart: +8 to the hit points in `$cce0`/`$cce1`, capped), `$23` (star: +8 to a
second stat in `$cc`/`$cb` bytes) and `$24`/`$25` (coin +1, gem +5, BCD into the counter at `$d632+`) by the item ids of
`objects.csv` + `$20`, treats `$29-$2c` as equipment, adds a per-item value (table at 1:`$47f5` + item - `$20`, used when below 10) to a counter with `AddBcdByteToCounter`, plays `$0d/$0e`, replaces the cell with the one saved in `$c5xx` and runs game event `$f9`
when all 16 item slots are `$ff`. (Read; the finer item rules are not all worked out.)

`UpdateEventTimers` (`$789c`, per frame): `$c74b` countdown (started by 0:`$1fbd` BumpCell) animates cells `$da-$dc` at
`$60/$40/$20` and fires game event `$fa` at 0; and eight timers `$c740-$c747`, one per frame (`$c26f` = which), added a
step that shrinks by powers of two, overflow = `RunGameEvent` n, switched off by bit n of `$c748`.
`TryPushBlock`/`PushBlockStep` (`$7e26`/`$7e73`): called by `StartObjectMove` (stub `$413c`) for cells `$35 $36 $46 $4d`
in `$cf4d` (the cell `IsBlocked` found ahead). It looks two squares ahead, needs a free floor cell there, swaps the
cells (sound `$11`) and runs game event `$fb` when a pushed event cell lands on an event cell. Not on the overworld.
Read only; I could not push a block in the emulator within the time (a `$35` cell in area `$0c` did not move for a walking player).

## 4. Sprites, scrolling, the rest

- `UpdateObjectSprites`/`UpdateMissileSprites` (stubs `$4127/$412a`): per frame, for every object/missile on screen
  (window of 19 x 18 half-cells around player 1) allocate an OAM pair with `FindFreeOamPair` (`$c000-$c09f`,
  8 bytes per object, returns offset + 2 for `$c6xx`) and write it with `DrawObjectSprite` / `DrawMissileSprite`
  (y = 8 * (dy + 9) + `$50`, x = 8 * dx + `$48`, minus `$cf41`, plus the sub-step from `$c3xx`); objects that left the
  screen have their OAM cleared. On the overworld the windows wrap (`$77-$7f` and `$8a-$93` tests).
- `UpdateScreenShake` (`$6f64`, `$c9b9` step counter) reads (dx, dy) pairs from 1:`$41a4`, ends at a 0.
- `UpdateAreaAnimation` (`$6948`, from `EndFrame`): drives `$cf30-$cf33` and changes the keys of cached metatile slots
  (`SetMetatileSlotKey` = 0:`$0630`: store the key, queue the reload) so animated cells cycle (water `$e6 $e7`, `$e8..$f8`
  groups, fire/torch cells `$b0 $e3-$e5`, `$b5 $ee $ef $fd` ... per `hFrameCount`); `StartCellAmbientSound` and
  `PlaySoundIfCellNear` keep a looping effect while such a cell is near player 1. `UpdateAmbientSounds` is its first call.
- `ResolveCellForDraw` (`$6464`, stub `$4100`, called by the column/row drawing in bank 0): see CSV; bank 0's
  `ReplaceMapCell` uses the same `$d700` bitmap.
- `RevivePlayer` (`$7d76`, stub `$4133`, called from 0:`$276b`, `$2d2a`, `$36ab`, `$3d4f` when `$cbe0/$cbe1` bit 6 is set):
  bit 6 is set together with sound `$88` and sprite `$1c` in bank 0's death code (near `L_00_1b6f`). Probe (area `$0c`, bit 6 set, routine
  called): bit 6 cleared, equipment byte `$d618` reset to 0 and sprite redrawn. I did not see what actor type `$2f` is for.
- `SetScrollFromObject` (`$7b44`): bit 3 of the scroll registers = parity of the player's half-cell (keeps the 8-pixel
  alignment of the BG with the sprites).

## 5. RAM proposals (two uses or more; none applied)

```
DEF wActorPhase      EQU $c264 ; 0-2: which third of the object slots UpdateActors visits this frame (also reset by LoadArea)
DEF wTargetRange     EQU $c26c ; maximum distance in half-cells for ActorFindNearest*/FindTargetIn*, set by a behaviour before the call
DEF wActorRng        EQU $cf40 ; running sum of hFrameRandom, updated by RunActorBehavior; bits gate attacks (ActorCannotAttack)
DEF wActorAggression EQU $cf42 ; mask of the bits of wActorRng ActorCannotAttack checks (0 = always may attack); written by banks 2 and 3
DEF wCooldownList    EQU $c930 ; 16 x (slot, timer): actors that just attacked; timers counted down by bank 2 ($6d9f), ActorStartCooldown adds
DEF hActorMoveVector EQU $ffad ; the vector ActorTryMove last tried
DEF wBlockedCell     EQU $cf4d ; the cell value IsBlocked found in front of the mover (read by TryPushBlock)
DEF wTriggerCell     EQU $c25a ; word, hi at $c25a and lo at $c25b: wMap address of the cell that fired the current trigger / event find
DEF wFoundFloorCell  EQU $c256 ; cell value picked by FindFloorCellNear (chest replacement) and kept by MakeItem
DEF wEntryIndex      EQU $c92b ; index of the entry MakeEntry is making (RunEntryAction chance actions use it)
DEF wMarkedPos       EQU $cf07 ; x, y in half-cells set by kind-2 action $2a ($80,$80 = none); read by behaviour 40
DEF wSwitchBits      EQU $c748 ; switches 0-7 of the area (kind-2 actions $10-$1f); a set bit stops game-event timer n
DEF wEventTimers     EQU $c740 ; eight game-event timers stepped by UpdateEventTimers ($c746/$c747 are special: 16-bit)
DEF wCellCountdown   EQU $c74b ; countdown started by BumpCell; UpdateEventTimers animates cells and fires game event $fa at 0
DEF wTimerPhase      EQU $c26f ; which of the eight timers UpdateEventTimers steps this frame
DEF wShakeStep       EQU $c9b9 ; screen shake step (0 = none), index into the table at 1:$41a4
DEF wAmbientSounds   EQU $cf30 ; bits of the looping ambient effects playing ($cf31 seen this frame, $cf32 last frame, $cf33 frame count)
DEF wCellHidden      EQU $d700 ; 128 bytes: 1 bit per wMap cell (32 wide); a set bit = the cell is drawn as wOutsideCell (unless hAreaFlags bit 5)
DEF wItemCells       EQU $c4b0 ; 16 item slots: the item's cell value ($20 + byte 2), $ff = free; $c5b0 the map cell under it, $c6b0 field
DEF wPriceTags       EQU $c1b0 ; kind-2 price tags: (price index, wMap address lo, hi) triples
```
Not proposed (one use or overloaded): `$ffa8/$ffac` (record pointer in the dispatcher, but type and record byte 5 in
`SpawnActors`), `$cf09/$cf0a` (a second position, read by `$4d72`, written by 0:`$2b3a`), `$c92f`, `$cf4f`, `$cf57`, `$c9e0`-`$caff`
pairs, `$ffaf`.

## 6. Evidence for non-obvious names

- `ActorBehavior13GremlinThief`: probe (`build/c3/gremlin.py`): in area `$20` with a gremlin forced next to the player
  inventory byte 0 (`$20`) and its count (`$d620`, 1) went to 0 on frame 3; the code takes coins when it finds none.
- `ActorBehavior22Teleport`: probe (`build/c3/trace.py 34 19`): positions of wisps (type 19) jump from (35,15) to (49,57)
  etc. without a path; code: `rand & $0f == 0` -> random (x, y) masked to the map, sound `$12`, `ActorStepRandom`.
- `ActorBehavior10WebSpinner`: probe (area `$46`, `spider.py`): the number of `$5e` cells changes by one at several frames
  next to the spiders. Records 29 and 6 have byte 5 = `$5f`/`$5e`. The routine writes record byte 5 on floor cells and
  restores the old one otherwise.
- `ActorBehavior19/20`: the move-order loop tries heading - 1, heading, heading + 1 ... (19) or + 1, ... (20) after a
  successful step: left-hand and right-hand wall followers (read).
- `ActorMeleeAttackWith`: damage formula equals FORMATS 8's measured contact damage; `ActorFireMissileToward`: missile type
  from record bytes 4/5 equals FORMATS 8's "below `$80` it equals byte 5 and probably names an attack".
- `ActorIsSpeaker`: compares `$cdxx` with `wTalkSpeaker` (`$c9ba`, `$c9bb`), whose meaning C2's notes give (speaker = actor type + 1).
- `RevivePlayer`: see section 4. `FindMissileToDodge` read only.
- `PickUpItem`/`FindFloorCellNear`/`MakeItem`: `PickUpItem` is the only routine behind stub `$4106` and its sole caller is
  `ApplyCellEffects`; its table of effects (food, hearts, coins, equipment) follows the item order of `objects.csv`. Not
  probed in the emulator.
- `UpdateEventTimers`: the call `RunGameEvent` with B = timer number matches FORMATS 3's triggers `$f0-$f6`, but FORMATS says
  those come from cutscene commands: so both can fire them; the `$fa` trigger from `$c74b` is as FORMATS says.

## 7. Left unnamed

- `L_01_48c0` swaps `$c9xx/$caxx` between the actor and the one linked at `$cfxx`; meaning of the pair unknown.
- `L_01_48d5/48e3/48e7/48f7/4940/492c`: multi-part movement (above): confident of the shape, not of a short name.
- `L_01_4d72`: reads a position from `$cf09/$cf0a` ($80 = none) and returns it instead of the actor's own when within 7: bait/lure; not seen.
- `L_01_5b46/5b56` (frog parts' frame and sound), `L_01_613c` (helper of behaviour 39), `L_01_6818` (animated-slot helper with a sound class).
- `L_01_6eec`/`L_01_6e7b`: kind-2 actions `$22`/`$23`, once per area (`$c9b4` bits 1/0): replaces cells `$c2 -> $fb` / `$c4 -> $dd` in the cache,
  then for every map cell of that kind plays sound `$27`, runs `L_01_7e26` and fires missiles with `SpawnMissile`: the "wall heads fire
  when something is done" of FORMATS 9. The probe in area `$55` did not return cleanly through the far call, so I stop here.

## 8. Open questions

- `$c9xx/$caxx` pair; `$c8xx` timer semantics; what `$ce & $1e` means (the dispatcher skips such actors; 0:`$2ad5` and `$3b43` set them: perhaps stunned/frozen).
- Behaviours 25, 26, 27, 29, 31, 32, 34-36, 38, 39, 41: only described; names without a species label are deliberate.
- Which area flags bit 5 and the `$d700` bitmap mean in the game (darkness, secret rooms?). Observed only: a set bit hides the cell.
- `PickRandomFreeSquare`: which entries really sit at (31, 31)?
- Slot `$e2` companion code in behaviours 42/43: who is slot `$e2` in play (first non-player object)?
