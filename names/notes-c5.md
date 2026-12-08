# Notes, lane C5 (bank 0, the rest)

107 routine names + 1 data label in `names/proposed-c5.csv` (scope: 183 routines still `L_00_xxxx`; 76 left, mostly branch
tails the disassembler made global and the link-cable code). Method: read `src/bank_00.asm` in full for the scope, cross-read
callers (`xref.py`), and probe-checked with `tools/probe.py`-style forced calls (`build/c5/force.py`, copy of c3's):
`RestorePlayerHealthAndMagic` ($cce0 <- $d634, $d635 <- $d636), `SpendMagic` ($d635 $20 -> $18, $cf58 cleared),
`ConsumeInventoryItem` (count $05 -> $04), `DamageObject` (hit points $20 -> $1d for damage 3, hit flash $c900 got (slot, 9)).
Everything else is "read". Names `UseItemNN...` carry the item id on purpose: what each item is called in the game is not known
(items are bank-12 metatiles, FORMATS 9).

## 1. Frame structure (adds to c1's notes)

`UpdateGameFrame` (10e5) order: `MoveAllObjects`; redraw when `$c9b1` and nobody is moving; **`UpdateMissiles`** (3359);
**`TickItemCooldowns`** (34e2); `CheckMissileHits`; `TickTriggerTimers`; bank 1 event timers; 2:`TickEffectTimers`;
`UpdateActors`; **`TickHitFlashes`** (3844); **`HandleWhirlpool`** (3d4f); screen shake; **`CheckStoryEvents`** (3e34);
**`ReenterAreaOnFlag`** (3eed); 2:`UpdateEmitters`; **`ReturnToCastle`** when `$c262` is set; object and missile sprites.
The main loop (`Start` .mainLoop) calls `HandleInput` / `HandlePlayer2Input` in the order given by `$c213` (`$81`: player 2 first),
then `EndFrameUnlessLinkBlocked`, `LinkExchangeInput`, `LinkCheckSync`.

## 2. Player input and items

`HandlePlayerInput` (1208, c1) and `HandlePlayer2Input` (2672) turn the pad byte (down 7, up 6, left 5, right 4, start 3, select 2,
B 1, A 0) into a move vector (`$70 $f0 $0f $07`, kept in `$c266` / `$c267`, the facing) and call `StartObjectMoveSliding`
(or just turn when B/A-direction buttons are mixed). Buttons: one of the middle bits (Select per c4) -> `CallPauseGame`; the two item buttons call
**`UseEquippedItem`** (2b89) with DE = `$d617` (B item) / `$d618` (A item) (player 2: `$d697` / `$d698`) and HL = `$c9e0` / `$cae0`
(+1 for player 2): that byte is the pointer of the missile record the slot has in flight (`FreeMissile` clears it); nothing happens
while it is set, while the slot's cooldown (`$c927`..`$c92a`, set to 20 frames by `EndItemUse`, counted down by `TickItemCooldowns`)
runs, or while `$ce` bits 1-4 of the player are set.

`UseEquippedItem` compares the item id (the bank-12 metatile id of the item) against the special items and falls into
**`FireWeapon`** (2c5d) for everything else. Special items (all read, none seen in play):

| item | routine | effect |
|---|---|---|
| `$3b` | `UseItem3bHeal` | 8 magic: +8 hit points up to `$d634`, sound `$3e` |
| `$3d` | `UseItem3dOnCell4d` | square ahead is cell `$4d`: becomes floor, sound `$40`, explosion, uses up one `$3d` (a temporary item removed on area entry, c3) |
| `$40` | `UseItem40SummonActor31` | 8 magic: spawns actor type `$31` ahead (sound `$41`) |
| `$41` | `UseItem41` | 8 magic and one `$41`: `$cb` bit 5, sound `$42` |
| `$3a $43 $44` | `UseItemSummonActor` | 16 / 8 / 24 magic and one item: spawns actor `$36` / `$35` / `$37` at the player |
| `$39` | `UseItem39FreezeObjects` | 24 magic: every other object gets `$ce |= $1e` (skipped by the actor dispatcher) |
| `$3c` | `UseItem3c` | 32 magic and one item: clears bit 7 of `$c5xx` of all objects, game event 8 |
| `$3f` | `UseItem3fDropItem3e` | puts item `$3e` on the floor square under the player (`$cf09` bit 7 must be set) |
| `$46` | `UseItem46` | 24 magic, stores `$c8` of the object in `$cf0b+n` |
| `$48` | `UseItem48ToggleActor4b` | 32 magic: toggles actor `$4b` on the square ahead |
| `$36 $37` | (FireWeapon) | cost 1 magic at `EndItemUse` and need magic > 0 |

Costs are checked with `HasMagicForCost` (Z when magic + 7 >= cost: bars are 8 units per segment; magic at `$d635`, max `$d636`, player 2 +`$80`)
and paid with `SpendMagic` (also zeroes the regeneration counter `$cf58`, 2:`TickMagicRegen`). Item stacks: the inventory is 17 ids
at `$d600` with BCD counts at +`$20`: `ConsumeInventoryItem` (A = id; when the id is not found the equipped slot is cleared and the icon
redrawn), `IncItemCount`, `DecrementItemCount`. After a use `ShowAttackPose` draws the attack sprite for 32 frames (`$c269` / `$c26a`,
`TickAttackPose` restores the standing sprite).

**Missiles** (c1 gave the records at `wMissiles`, 10 bytes, kind byte first). `FireWeapon` maps a weapon kind (`$2d-$38 $3e $42 $5d
$60-$66`; `$5c` = revive) to (missile kind B, speed L, sound, start offset via `SetMissileStartByDirection4/8`) and calls `SpawnMissile`;
actors use the same path through `FireWeaponIfStill` (stub 0162). `UpdateMissiles` moves and animates them (`TestMissileStep` asks
whether the next square is free: breakable cells `$94 $95` change, `$5e/$5f` are replaced by floor with a blast, cell `$42` becomes `$41`).
Kinds `$fa-$fc` are explosion states (3181, left unnamed). `CanPassBlockedCell` is also used by `StartObjectMove` for fliers
(`$ffaa` bit 7); its bit table is at 1:`$4080`.

## 3. Damage

`DamageObject` (39c2; `$ffa3` = damage, L = target): the target's actor record (`GetActorRecordAddr`, byte 8; the players use
`$c920` / `$c923`) holds a resistance mask per missile class (`GetMissileResistMask`); immune when the bit is set; players first try
`TryBlockWithShields` (shield missile kinds `$28 / $29` in flight in the A or B slot, within one direction step, may cost magic and
reflect the attack), then `ReduceDamageByArmor` (armor id at `$d616 + 32 * player`, damage - damage / 8 * (id - `$27`)); hit points
`$ccxx` drop; at 0 `MaybeDropLoot` + `DestroyObject`, otherwise the object flashes (`StartHitFlash`: list `$c900`, 16 x (slot,
timer 10); `TickHitFlashes` toggles OBP bit `$10` every second frame) and sound `$0c` (player) / `$01`. Parts of big monsters
link through `$cf`; `FindLiveSegment`, `StartHitFlashChain` and `DestroyObject` follow the ring.
`DestroyObject` for a player calls `HandlePlayerDeath` (c4: scene 1 game over; `$cf42` assist level doubles + 1 when fewer than 50 areas
were visited, see `CountVisitedAreas`); in link play it records the dead player in `$c21d` and uses `$c926` (1: re-enter the other's
area `$c21c`, 2: take the warp again) (unverified). `CheckGhostContact` is the other way to "die": a living player walking into an
actor of type `$2f` becomes a ghost (`$cb` bit 6, sprite `$1c`, items `$5c/$5d` shown); `RevivePlayer` (c3) undoes it.
Monster kills also `SpawnExplosion` (kind 6 missile, sound 2).

## 4. Warps and arrival (FORMATS 6)

`CheckWarpUnderPlayer` (23e7, end of every player step in `StepObject`) matches the player's whole-cell position against the
entries (overworld: list `$c500` and entry index; rooms: kind-3 entries `wEntries`), unless `IsWarpSuppressed` (grace counter `$c9b2`
= 5, set by `LoadArea`, decremented per step by `StartObjectMove`). It then `TakeWarpWithSound`: `PlayWarpCellSound` (cell `$5c`
sound `$14`, `$5d` `$13`, `$5a` `$15`, `$2b` sound `$26` + the teleport flash scene 5) -> `TakeWarp` (c1) -> `EnterArea` ->
`PlaceOnArrival` (c1; overworld uses `FindEntranceTo` with the area renames `$2d->$29 $42->$2f $56->$43 $66->$57 $a6->$88 $b3->$aa`
that FORMATS 6 mentions) -> `PlaceCompanionsNearObject` (partner and the follower in slot `$e2` go to the nearest free square,
`NudgeToFree`) -> `SnapScrollToCell` -> `ClearRoomIfInside`, `CallSaveGame`, `CheckStoryEvents`, redraw.
`ReturnToCastle` (276b): bank 2's inventory writes `$c262` after selecting cell `$5f`; 1 only sets `$d639` bit 5,
2 loads area `$5e` with both players at (30, 18) / (30, 20). `HandleWhirlpool` and `ReenterAreaOnFlag` do the whirlpool trip
(areas `$1a` / `$19`, saved positions `$cf51`, area `$cf50`) and the re-entry after a scene. `ApplyArrivalEffects` (0be2) is the
bank 2 helper: kill monsters on the square, cell effects, trigger.

## 5. Cells with effects (`ApplyCellEffects` tails)

`PressCell42` (cell `$42` -> `$41`, sound `$19`), `UseArrowCells` (cells `$68-$6b`, moves the object past a run of up to 4 arrows;
read, not seen), `UseTeleportCells` (cell `$66`: nearest other `$66` cell via a distance list at `$d400`, sound `$21`), each followed
by `RedrawAfterRelocate`. `DestroyObjectsAtObject` / `...AtPlayers` remove monsters on a square a player arrives on.
`ClearRoomForPlayer` / `ClearRoomAndRequestRedraw` / `ClearRoomAroundHalfCells` wrap 2:`ClearRoomAround` (rooms, c4).

## 6. HUD and sprites

`ApplyVBlankUpdates` (c1) bit by bit: coins at `$9ce0`; bars at `$9d00` (`BarLengthFromValue`: health max `$d634`,
magic max `$d636`, current health `$cce0`, magic `$d635`); price-tag write list `$c2b0`; item icons (B `$d617` at `$8fc0`, A `$d618`
at `$8f80`, tiles from bank 12). `ProtectVisibleSpriteTiles` and `ProtectVisibleMetatiles` are the cache-full steps of
`GetSpriteTileSlot` / `GetMetatileSlot`: they mark what is on screen as fresh (age `$7f`) before the oldest 8 are evicted.
`SetChampionSprite` (player sprite = 9 * champion + `$40`, `$d619`), `EnsurePlayerSprite`, `FlipObjectFrameAndDraw` and
`WriteObjectOamPair` are the sprite writers of `SetObjectSprite`.

## 7. Link cable (all unverified: never reached in single play)

Roles: `$c213` = `$81` (internal clock, player 2 handled first) or `$80`; bank 2 installs `LinkSerialHandlerLyc` (`$c213` != `$80`)
or `LinkSerialHandlerLcdSync` (`$80`) at `$c211/$c212`. Both run a 3-phase exchange counted in `$c219` (phase handlers
`L_00_0c16` / `0c52` / `0c5b` / `0c62`; `LinkResetHandshake` restarts); received bytes land in `$c216` / `$c217` (and a block of
`$d400-$d4bf` when `$c25f` counts), `LinkDecodeReceivedInput` decodes a byte into a move or button code, `LinkExchangeInput`
runs each frame, `LinkCheckSync` compares the partner's random-parity byte and soft-resets on a mismatch. `VBlankLinkLcdResync` /
`VBlankClearLinkFlag` are VBlank branches taken when `$ffa4` / `$ffa5` are set by the handlers.

## 8. RAM proposals (two uses or a probe; none applied; c4 may propose the same bytes under other names)

```
DEF wSoundExtraTicks EQU $ce02 ; bit 7: a foreground loop (WaitForVBlank, bank 2 boot) runs the sound updates itself, VBlankFinish skips its own; low 7 bits: extra sound ticks owed (CallSoundUpdate, VBlankFinish decrement; only 0 and $80 are ever stored: read)
DEF wPlayerFacing    EQU $c266 ; last move vector of player 1, player 2 at $c267 (HandlePlayerInput / HandlePlayer2Input write, GetFacingStart / TickAttackPose read)
DEF wAttackPose      EQU $c269 ; attack-pose timers (player 1, player 2 at $c26a): set to 32 by ShowAttackPose, TickAttackPose
DEF wItemCooldowns   EQU $c927 ; 4 bytes: use cooldown per item slot (p1 B, p1 A, p2 B, p2 A), set to 20 by EndItemUse, TickItemCooldowns
DEF wHitFlashList    EQU $c900 ; 16 x (object slot, timer): objects flashing after a hit (StartHitFlash, TickHitFlashes, ClearObjectFlash)
DEF wWarpGrace       EQU $c9b2 ; 2 bytes (per player): steps left where warps are ignored (LoadArea sets 5, StartObjectMove counts down, IsWarpSuppressed)
DEF hDamage          EQU $ffa3 ; damage handed to DamageObject (ApplyCellEffects, CheckMissileHits, bank 1 write it)
DEF wContactSlot     EQU $ce0f ; object a contact (bank 1 ObjectContact) wants handled: HandleWhirlpool destroys it or starts the whirlpool scene
DEF wMagic           EQU $d635 ; current magic of player 1 (max $d636; player 2 +$80): SpendMagic, HasMagicForCost, RestorePlayerHealthAndMagic
DEF wMaxHealth       EQU $d634 ; maximum hit points of player 1 (current in $cce0, player 2 $cce1 / $d6b4)
DEF wMaxMagic        EQU $d636 ; maximum magic
DEF wLiveMissile     EQU $c9e0 ; pointer of the missile record player 1's B item has in flight ($cae0 the A item; +1 player 2); FreeMissile clears it, UseEquippedItem tests it
```
(`$cf42`: c3 called it `wActorAggression`, c4 `wAssistLevel`: the integrator picks one; this lane only reads/writes it in
`HandlePlayerDeath`.)

## 9. Left unnamed (reason)

- Branch tails the disassembler made global (a name would suggest a routine): `008e` (PlaySoundNear tail), `022d`, `0208` (ReadJoypad), `0612` (CopyTilesToVram), `0630` (`ld [hl], a` in
  `QueueMetatileLoad`), `06bc`, `0c52 0c5b 0c62` (link phase handlers), `0d0f 0d17 0d18`, `0f00`, `10cc 10d0`, `1200`, `126d 1271`
  (HandlePlayerInput tails), `16c3 16c8 1701` (QueuePriceTagTiles), `17c4 17dc 1802` (DrawRowAt loops), `1e04 1e06 1e14 1e1e 1e1f`
  (link area change, see below), `21ec 21ef 2229` (StepObject sub-step arithmetic), `2562`, `263c 264b 2654`, `2c95 2c9a 2c9b` and `2d2a` (FireWeapon second half), `2ca7`, `3266 326a 326d`, `3a85 3a89 3a95 3a9d 3aa4 3aa8
  3aab 3b2e 3b34` (CheckMissileHits body), `37c7 37c8 381b`, `314d 316a 316e`, `24a1 24a5 248d`.
- `0231`'s second half `024d` is a tail used alone by `HandlePlayer2Input`, left unnamed.
- Link: `0c16` (accept a packet at the end of phase 2), the `1e06 / 1e14 / 1e1f / 248d` family (area change when the partner warps;
  `$c21c` partner's area, `$c926` 1 / 2, `$cf4e`) - read, role unclear, not named.
- Missile engine internals: `2f94` (follow-up missile from kind `$20`), `2fe9` (262 bytes: per-step handler: homing to the
  owner, kind `$04`, explosions, ring spawns), `3181` / `323c` (kinds `$fa-$fc`, `$1e/$1f` effects), `314d` (kind dispatch). Their
  structure is clear, their purpose per kind is not.
- `3510 3527 352c 3549` (decide whether the player's missile in flight of kinds `$11 $12 $15 $16 $28 $29` blocks input: `3549`
  zeroes the pad byte `B`); I believe so but the record-pointer arithmetic of `3510` (list `$c3 $cd $d7 $de $eb $f5`) did not
  add up, so no name.
- `3b6b`, `3be3` (cell attribute table nibble at 1:`$4000 + cell / 2`, mask `$0c`): helpers of `UseArrowCells`.
- `09a4` (reload metatile slot 0 when `hAreaFlags` bit 7 is set; called by `LoadArea`), `1288`'s caller context is clear but not
  `09a4`'s purpose.
- `1e1f` wraps EnterArea + PlaceOnArrival with a stacked entry index (link).

## 10. Open questions

- What the special items really are (names): they are bank-12 metatiles `$20 + id`; the inventory screen's text lists could tell.
- `CheckGhostContact`: why a living player becomes a ghost by walking into a type `$2f` actor, and what `$31` is (it only lets
  the move go ahead); both share the sprite `$1c` and record bytes in ActorTypes.
- `ReturnToCastle`: what bank 2's cell `$5f` selection is in the menu; `$c262` value 1 (only sets `$d639` bit 5) is unexplained.
- `$d639` bits 4-7 (bit 5: re-enter; bit 7: whirlpool trip back; bit 6: map patch, c4).
- Whether `UseArrowCells` / `UseTeleportCells` fire in the shipped maps (cells `$66`, `$68-$6b`): not found while playing areas probed.
