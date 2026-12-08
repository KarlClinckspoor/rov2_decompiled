# Lane C6: leftovers outside bank 0 and an audit of lanes c1-c4

## 1. Leftovers (41 routines in banks 1, 2, 3, 4, 6)

`names/proposed-c6.csv` has 26 names. The other 15 are fragments or data (section 1.3).

### 1.1 Multi-part monsters (bank 1)

A large monster is a head slot plus part slots (type 0, `$cd` = 0) linked in a ring through `$cfxx`
(notes-c3 section 4). Behaviour 29 (type 24) and 32 (type 23) drive them with the chain routines:

- `ActorTryMoveChain` (`$48d5`): `ActorTryMove` on the head, then `ActorMovePartsChain` (`$48e3`) for each part.
  A failed part jumps to `ActorCancelChainMove` (`$48f7`), which clears `$c3xx` for the whole ring and restores
  `hCurObject` from `$ffaf`. `$48e7` is only the loop label of `$48e3`, reached from `$48d5` too.
- `ActorMoveChainRetryRotated` (`$4940`) is called after the head's step started (`ActorStepToward`/`ActorStepRandom`
  returned NZ). It moves the parts, and if that fails it retries the whole chain with the vector turned -1, +1, -2, +2
  directions, using `ActorRotateChainVector` (`$492c`, which also copies the head's flags to the parts).
- `ActorSwapFireStateWithPart` (`$48c0`): swaps `$c9xx/$caxx` between the head and its linked part. Behaviour 29 calls
  it, moves the head's x by +2, fires (`ActorFireAtTarget` writes `$c9xx/$caxx` of the current actor) and swaps back, so the
  part has its own cooldown/fire state. `ActorCannotAttack` and `ActorFireMissileToward` read the pair. So the pair is
  per-actor fire state; its exact meaning stays open.
- `ActorTargetPositionOrLure` (`$4d72`): `$cf09/$cf0a` is a "lure" position ($cf0a = $80 means none), written by
  0:`$2b3a` (cross-lane: bank 0, c5) when the player stands on a bait cell. Within 7 half-cells in both axes the monsters
  aim at it instead of at the target. Called by `ActorVectorToward` and `ActorVectorAxis`. Never reached in coverage.
- `$613c` (`ActorTryDirectionGetState`) is `ActorTryDirection` (`$5580`) that also loads `$cf` into A.
- Frog: `$5b46` plays sound `$2e` and sets the frame of head and part; `$5b56` does one slot
  (B bit 7 -> `$c5xx` bit 2, then `ActorToggleFrameFlip`).
- `$6818` (`ToggleMetatileSlotAmbient`): called three times per animation case in `UpdateAreaAnimation` with (D, E) pairs
  such as `$cdf1`, `$cef2`, `$cff3`; swaps D/E every 16 frames, sets the slot key and starts ambient sound class `$20`
  when the new key is outside `$c9-$d4`.

### 1.2 Wall heads (`$6eec`, `$6e7b`, 3:`$66df`)

Kind-2 actions `$22`/`$23` (FORMATS 9) share `FireWallHeads`: once per area (`$c9b4` bit 1/0) it changes cached metatile
keys `$c2 -> $fb` (or `$c4 -> $dd`) with `ChangeMetatileSlots`, runs `PushBlocksBesideWallHeads` (for each wMap cell `$c2`/`$c4`,
`TryPushBlock` on the cell in front, as pseudo-object `$ff`; `$c2` pushes right, `$c4` left), then for every such cell plays
sound `$27` and fires missile type `$1e`. When every shot found a free missile slot the flag and the cell keys are restored.
While the flag bits are set, 3:`$66df` (`WallHeadArrowOverride`, called from `PushObjectsOnArrowCells` when `$c9b4 & 3`) treats
an object standing next to a head as on arrow cell `$d3` (head `$c2` on its left) or `$cd` (head `$c4` on its right).
Read only; the c3 probe did not return cleanly through the far call. `unverified` in play (areas `$1d`, `$47`, `$55` have heads).

### 1.3 Bank 2

- `QuakeStunActors` (2:`$6c17`, stub 2:`$4029`): probed with `build/c3/force.py 56 2:6c17`: `$c9b9` (wShakeStep) 0 -> 1.
  Read: sound `$36`, then `$cb |= $0f` and `$ce |= 2` for every in-use slot `$e0-$ff` whose `$ce` bit 7 is clear. Callers:
  behaviour 32 (type 23, 1 time in 64 frames: `rand & $7e == $18`) and kind-2 action `$24`. So the large monster of type 23 stomps.
- `FreeUnownedItemIconSlots` (2:`$4902`, stub `$4035`, called from 0:`$1288` while the inventory is open): fills `$c150`
  (40 bytes, one per metatile slot; `RedrawScreen` zeroes it, `DrawScrollEdges` zeroes it, the slot allocator at 0:`$1345` takes the
  first zero entry) with `$7f`, then zeroes the entry of every slot in `$c12f-$c14f` whose key is `$20-$28` or `$2d-$48`
  (item cells) and not in the 17 inventory entries. Probed (forced in area `$26`): fills `$c150-$c177` with `$7f`; no item cells there.
- Celebration (scene 0), all read only and never reached by coverage: `CelebrationMoveSprites` (`$4c0a`), `CelebrationAnimateFigures`
  (`$4cbe`) with `SwapFigureFrame` (`$4c9c`), `CelebrationEmptyHook` (`$4b20`, a bare `ret` with one caller).
  Names are from what the code does to OAM, not from watching the scene: `unverified`.
- `DrawPanelEdgeTiles` (`$5875`): writes tiles `$05`/`$07` at `$9d2e`, `$9d3f`, `$9dce`, `$9ddf`; callers `ShowBritanniaMap`,
  `TalkOpenPanel`, `ShowLinkWaitScreen`. The exact role of the tiles is not known: the name says only what it draws.
- `MonitorRestoreRegsAndRestart` (`$7372`): never reached, reads `$df00-$df0b`, ends in `jp EntryTable`.
- Not named, fragments (the integrator may turn them into local labels): `$4040` (wait loop in BootGame), `$45e0` (8 bytes, no caller:
  `bit 7,c; ld [hl],a; inc l; ld [hl],a; ret`, dead code), `$59c0` (the `jr nz` target of TalkHandleInput: toggles bit 6 of `[de]`
  and returns), `$59d2`/`$59d7` (loop heads inside TalkClearAndResume), `$5c2b` (loop label inside the champion highlight code),
  `$6162`/`$6167`/`$616e` (loop labels inside TitleCursorLift).

### 1.4 Banks 3, 4, 6

- 3:`$794b`, `$79b6`, `$79ba`, `$79cd`: **data** (talk text after the bank's code). `dw L_03_794b`, `dw L_00_126d`... in the
  table before them confuse the tracer; the integrator should make them `D_03_...` labels (text). Not named.
- 4:`$46eb`: not a routine, the second half of `SoundStopSfxByMask` (the `jr nz` target for L != 0: `.cutByMask`). Fragment.
- 6:`$6036` `ClearObjectOamIfTileInRange` (falls into `ClearObjectOamPair`): named. 6:`$65a4` `CutsceneEmptyHook`: a bare `ret`, one caller.

### 1.5 FORMATS 8: type 23 is 2x2, not 1x2

Code: `SpawnActorParts` is called with C = type + 1 (= `$cd`); C = `$18` (type 23) takes `jr z, .L_01_740a`, the same path as C = `$19`
(type 24): head + 3 parts (offsets +2, +4, +6), two columns and two rows. Probe (`build/c6/t23.py`, teleport to areas `$56`, `$66`,
`$7b`, `$99`, which have a type 23 entry): the head `$e3` has ring `$e3 $e4 $e5 $e6` at (26,6), (28,6), (26,8), (28,8): 2x2. Type 20 (C = `$15`) also
gave 4 slots in the area tried (`$56`: `$e6-$e9` at (20,16) ... a 2x2 group of a different type that sits in that area, not a 3x2) so
I did not use it as a control; the 3x2 case is read only. Screenshot `build/c6/t23_56.png` shows a monster about 16 px wide.
**The code is right: type 23 is 2x2** (and behaviour 32's comment "top of a large monster 23" fits). FORMATS 8 should say 2x2.

## 2. Audit of 40 names (lanes c1-c4)

Sample: `random.seed(6)`, 10 per lane from labels.csv lines 54 on, names that are not `L_`/local labels. Method: read the code; probe where cheap
(`FindFreeObjectSlot`, `SoundWriteFreq`, `SwapPlayerSlot`).

Counts: **right 37, imprecise 3, wrong 0.**

| lane | routine | verdict | note |
|---|---|---|---|
| c1 | 0:00a5 SwapPlayerSlot | right | probe: with `$c213` bit 0 set it returns L unchanged (carry path); swap path read |
| c1 | 0:0153 GetMetatileSlotVariantEntry | right | entry stub jumps to GetMetatileSlotVariant |
| c1 | 0:015f StartObjectMoveEntry | right | stub |
| c1 | 0:0336 WaitVideoIdle | imprecise | also waits for BG queue empty, OAM DMA done and `$c20e` = 0 (rename in renames-c6.csv) |
| c1 | 0:057c FindFreeObjectSlot | right | probe in area `$26`: L = `$ed`, Z |
| c1 | 0:0e9a VBlankFinish | right | counts hFrameCount/hFrameTick, steps the sound driver 1-3 times (`$ce02`), restores the bank, `reti` |
| c1 | 0:1388 GetSpriteTileSlot | right | searches wSpriteKeys (47 entries) then a free slot; read |
| c1 | 0:1fbd BumpCell | right | doors `$61-$64`, `$18/$19`, `$37/$38`, `$4e` map request, `$5b` countdown read |
| c1 | 0:21ca MoveAllObjects | right | |
| c1 | 0:2617 LoadItemIconTiles | right | bank 12, 64 bytes per item |
| c2 | 4:4006 SoundUpdateEntry | right | |
| c2 | 4:4128 SoundCmdLoopStart | right | |
| c2 | 4:439c SoundWriteFreq | right | probe a:l = `$0a23` b = `$80`: NR14 = `$80`, NR13 = `$51` |
| c2 | 4:45d8 SoundStartSong | right | |
| c2 | 4:46c8 SoundStopSfxByMask | right | its second half is `$46eb` (fragment) |
| c2 | 4:73e6 SoundWavePointers | right | 42 bytes = 21 words, all in bank 4 |
| c2 | 5:407a TalkInterpret | right | |
| c2 | 5:41bb TalkAddItemCount | right | |
| c2 | 5:435d TalkCmdActionExt | right | 7 sub-commands then error trap |
| c2 | 5:4550 TalkEnd | right | |
| c3 | 1:482c UpdateActorsLoop | right | stride 3 per call (L += 3), as the comment says |
| c3 | 1:4caf ActorStepToward | right | |
| c3 | 1:4f40 ActorMeleeAttackWith | right | |
| c3 | 1:6948 UpdateAreaAnimation | imprecise | most of it animates metatile slots; comment only says ambient sounds (renames-c6.csv) |
| c3 | 1:6b2e TestEntryCondition | right | |
| c3 | 1:6b85 ClearTempInventory | right | |
| c3 | 1:6e5f ChangeMetatileSlots | right | |
| c3 | 1:77d8 ObjectContact | right | detail claims (`$b0`, `$dc`) not re-checked |
| c3 | 1:7b53 SetScrollBitFromParity | right | |
| c3 | 1:7d76 RevivePlayer | right | |
| c4 | 2:4216 DrawHudWindow | right | |
| c4 | 2:4231 AddInventoryItem1 | right | |
| c4 | 2:585c SetDeathSparkleFrame | right | |
| c4 | 2:59f5 QueueMetatileQuad | right | |
| c4 | 2:60d7 SaveGameToRam | right | nibble pairs of `$d600-$d6fd` plus the two checksum bytes |
| c4 | 2:7845 MonitorEditMemory | imprecise | name fine, comment wrong: Select ($04) leaves, Start ($08) complements `[$a000]`; Right/Left (`$10/$20`) change field, Up/Down (`$40/$80`) edit the byte (notes-c4 section 6 has Up/Down and Left/Right swapped); rename row given |
| c4 | 3:629a EnterInitials | right | |
| c4 | 6:65f0 CutsceneStepFrame | right | |
| c4 | 6:6608 ReadPadOrLink | right | |
| c4 | 6:69f6 CutsceneLoadHudTiles | right | duplicate of 2:LoadHudTiles for bank 6 |

Pad bit convention used above: ReadJoypad reads `rP1 = $20` (directions) into the high nibble, buttons into the low nibble, so hPressed
has Right `$10`, Left `$20`, Up `$40`, Down `$80`, A `$01`, B `$02`, Select `$04`, Start `$08` (tools/emu.py `BTN` is a different internal map).

## 3. RAM proposals

```
DEF wMetatileKeep   EQU $c150 ; 40 bytes, one per metatile slot: 0 = free to reuse, non-zero = in use ($7f); zeroed by RedrawScreen / DrawScrollEdges
DEF wLurePos        EQU $cf09 ; x, y (half-cells) of a monster lure; $cf0a = $80 means none; written by 0:$2b3a, read by ActorTargetPositionOrLure
```
(`wMetatileKeep`: three writers read, one allocator read, one force probe: moderate; `wLurePos`: one writer, one reader, never reached: `unverified`.)

## 4. Left unnamed

2:`$4040`, `$45e0`, `$59c0`, `$59d2`, `$59d7`, `$5c2b`, `$6162`, `$6167`, `$616e`; 1:`$48e7` (loop label); 3:`$794b`, `$79b6`, `$79ba`, `$79cd` (data);
4:`$46eb` (second half of SoundStopSfxByMask). All are fragments or data, see above.
