# Lane C4 - screens and areas (banks 2, 3, 6)

Method: read all of `src/bank_02.asm`, `bank_03.asm`, `bank_06.asm` and the bank-0 callers (`farcall` sites), decoded the
text tables from the ROM, and ran the screens in the emulator. `tools/probe.py` cannot be used for screens: it forces a
call by setting `gb.bank` only, so the first VBlank interrupt restores the wrong bank from `hCurBank` and the routine
dies at once (this is why a probe of 2:`$4014` "exits" at 2:`$58af`). My scratch driver `build/c4/scene.py` sets
`hCurBank` too, restores the bank when the routine returns, and takes screenshots every N frames; `build/c4/area.py`
teleports first. Screenshots are `build/c4/*.png` and montages `m*.png`.

Result: `names/proposed-c4.csv`, 219 rows, `merge_names.py --lanes c4` reports 0 problems. Of the 245 unnamed routines of
banks 2/3/6, **219 are named, 26 are left unnamed** (list in section 9). `rov1-matches` for my banks: 12 candidates,
9 confirmed (names kept), 3 renamed (section 8).

Cross-lane: bank 0 and bank 1 callers now have meanings, listed in section 10 (integrator: give those bank-0 routines
names in a later wave).

## 1. Boot and the main loop's neighbours (bank 2)

`Start` (0:`$0f02`) calls `BootGameEntry` (2:`$4000` = `jr BootGame`). `BootGame` turns the LCD off at LY `$91` and falls into
`BootInitAndTitle` (2:`$4049`), which in order: clears `$c000`-`$dfff` pages except `hLinked` and `$c213` (kept across a
soft reset), clears VRAM map and the HRAM game area, installs the far-call stub `jp nnnn` at `$c220` and the serial
handler stub at `$c210` (`jp $0bfd`), copies the 12-byte OAM DMA routine (2:`$4149`: `di; ld a,$c0; ldh [rDMA],a; ld a,$28; dec a;
jr nz; ei; ret`) to `$ff80`, enables VBlank+serial interrupts, tries the link handshake (`LinkBootHandshake` then
`CheckLinkPartner`), seeds the LFSR (`$93 $b7 $0d $d4`), clears the sprite area, plays sound `$95`, draws the HUD column
(`DrawHudWindow`), blanks both BG maps, shows the **splash** (3:`$4012` = `ShowSplashScreen`: "FCI, Origin and PONYCANYON Inc
Present A Lord British Game / Ultima: Runes of Virtue 2 / (c)1993 Origin / LICENSED BY NINTENDO"; screenshot checked),
draws the frame, runs the **title screen** (`TitleScreen`), and for a linked game continues to `ShowLinkWaitScreen`.

`TitleScreen` (2:`$6214`): four entries around a pen cursor; the cursor index `b`: bit 0 = column, bit 1 = row
(up/down xor 2, left/right xor 1): 0 Continue (bottom left), 1 Scores, 2 New Game (top left), 3 Credits. Checked with
screenshots. Continue = `LoadSaveRam`, Z (valid) -> `ContinueSavedGame`; Scores -> `ShowHighScores`; Credits ->
`ScrollCredits` (6:`$6255`); New Game -> `SelectChampion`, `PickInitialsAndDifficulty` (3:`$4003`), cutscene `$ff`
(the intro), `InitNewGameState`, `wCurArea = $fd`.

`SelectChampion` (2:`$5c88`): if a save exists, "Erase Existing Saved Game? Yes/No" (3:`$660d`, answer in `$c256`: 0 Yes, 1 No;
No returns NZ and the title restarts); Yes inserts the old score in the high-score table, clears `$d600`, then the four
champion cards (screenshot: Shamino, Mariah, Iolo, Dupre with their hearts/stars); `hScrollStepY` is the highlighted card
(0 TL, 1 TR, 2 BL, 3 BR). `PickInitialsAndDifficulty` (3:`$617b`): `EnterInitials` (3:`$629a`: 9 x 3 grid A-Z + blank,
3 initials to `$d61d`-`$d61f`, Start ends) and then "Select Difficulty" Easy / Medium / Hard: `$d63d` = 3 / 1 / 0
(screenshots checked).

## 2. Save RAM and high scores (bank 2)

The cart has MBC2 RAM (512 x 4 bits at `$a000`): `$0000 = $0a` enables it, `$0000 = 0` disables it. A byte is stored
as two nibble cells, **low nibble first** (`StoreNibblePair`, `ReadSaveNibblePair`). `SaveGameToRam` (2:`$60d7`) writes the 254
bytes `$d600`-`$d6fd`, then two checksum nibble pairs; `LoadSaveRam` (2:`$609c`) reads them back into `$d600`+ and returns Z when
both checksums match: `d` = (`d` xor byte) rotated left, `e` = `e` + byte (the stored pair is `d + 1`, then `e`). Both are
as in rov1.

`SaveGame` (2:`$43e1`, stub 4023, called through 0:`$0a33`): calls `MarkAreaVisited`, copies the player's position
(`$d63e/$d63f`) and area (`$d612`), saves the live `$d600` block to `wTalkBuffer`, **reloads the old save** (so high
scores and visited bits written by an earlier session survive), puts the first `$60` live bytes back over it, merges the
flag bytes `$d638-$d63c` for linked games, copies the actor table `$c950` (96 bytes) to `$d660`, writes SRAM and restores
the live block. It returns at once for areas with `hAreaFlags` bit 3.

Layout of `$d6xx` as far as read (proposals in section 7): `$d600`-`$d610` 17 item ids with BCD counts at +`$20`;
`$d612` saved area; `$d613`-`$d615` three BCD values drawn on the inventory panel; `$d616` an equipped item;
`$d617`/`$d618` the B / A item; `$d619` champion (0-3; `$0b` = a full-inventory test kit, never set by the menu);
`$d61a`-`$d61c` score (BCD, `AddBcdToCounter` counter 0 at `$d61c`+0; player 2 +`$80`); `$d61d`-`$d61f` initials;
`$d632` coins (BCD); `$d633`/`$d634` health (`$d634` = maximum), `$d635`/`$d636` magic, `$d637`; `$d638`-`$d63c` flag bytes;
`$d63d` difficulty; `$d63e/$d63f` position; `$d640`-`$d65f` **visited-area bits** (player 2 at `$d6c0`); `$d660`-`$d6bf`
the overworld actor table; `$d6c0`-`$d6fb` the 10 high-score entries (3 BCD bytes + 3 initials each).

High scores: `ShowHighScores` (2:`$63ca`; screenshot: ten rows "1000 AAA", "0 AAA"...) copies `$d6c0` to the work buffer
`$d4c0`, puts this game's score/initials (`$d61a`, 6 bytes) in the first entry, `SortHighScores` (2:`$64a5`, descending by
the 3 BCD bytes), draws ten rows (`PutBcdScore`, `PutInitialChar`) and waits for a button.

`MarkAreaVisited` (2:`$6102`): sets bit (area & 7) of `$d640 + area/8` and on the first visit adds `$0100` (BCD, i.e.
100) to the score (player 2 likewise with counter `$80`). Linked games skip it in areas with `hAreaFlags & $18`.
`CheckStoryProgress` (3:`$63d1`, first thing `LoadArea` does) counts the visited bits (ignoring the overworld, `$19`,
`$1a`); the table `D_03_68ec` (`09 12 1b 24 2d 38`) are the thresholds 9, 18, 27, 36, 45, 56 for the cutscenes 0-5, kept
as bits 6..1 of `$d63c` (starts `$7f`; the earliest pending bit is tested, cleared when played). Checked: poking 16
visited bits and `$d63c = $7f` then calling it played cutscene 0 ("Meanwhile, at the bottom of The Great Stygian
Abyss...").

## 3. Area loading (bank 3)

`LoadArea` (3:`$5ee0`, A = area; `EnterArea` 0:`$2564` far-calls it) as read, in order:

1. `CheckStoryProgress`, `DecayAssistLevel`.
2. B = area; areas >= 9 clear `$c3e0-$c3e2`. If the *old* area's `hAreaFlags` bit 4 (the overworld) is set,
   `SaveOverworldActors` (3:`$5dfb`) writes the live positions of the overworld actors (slots `$e3`+) back into the
   26-entry table at `$c950`; **checked**: after leaving section 3 the table entry changed from (33, 55) to the actor's
   live (36, 52). The table is 3 bytes per actor (x, y, type; 3:`$5c2d` is the type list), and 2:`InitNewGameState` seeds it
   from 3:`$5c2b`.
3. `$c209 = 0`, `hFFB2 = 1`, `SwapOrSaveAreaState` (3:`$5ce3`): going back to `wPrevArea` swaps the whole current
   state with the saved one (`wMap` <-> `wPrevMap` `$d900`, the object arrays from `$c1e3`/`$c1c3`, the lists `$c740`,
   `$d700`, `$c4b0`...) and sets `$c209 = 1` (do not rebuild); a new area copies the state aside. The overworld
   (flag bit 4) saves nothing for sections < 9 (`$cf04` suppresses it once).
4. `wCurArea = A`; the 8 cavern areas of `CavernTitleAreas` start the title scene (`ShowSceneEntry`, HL = `$0004`) when `$cf35` is
   set and the player comes from the overworld or area `$6a`.
5. Clear object arrays `$c228`..., the metatile cache variants, lists `$c540`, `$c400`, `wTriggerFired` `$c700`, `$c720`,
   `$c750`; `ClearObjectHiddenFlags`; `$c26f = $cf4c = 7`; `$d639` bit 4 cleared.
6. `FindAreaRecord`; `SetAreaSize` (flags byte to `hAreaFlags` and `$ffb4`, width in half-cells `hMapWidthHalf`, `wMapHeight`,
   `wMapLastPage`, `wOutsideCell`).
7. The palette (size byte `P`, P cell values) is copied to `$c300` (it is overwritten by the entries later), then the map
   is decoded inline with the prefix code of FORMATS 2 (`ReadBitsB` for the long codes) into `wMap`; the end pointer goes to
   `$c749/$c74a`. Flags bit 3 clears `$c209`; bit 4 makes the lists come from `OverworldEntries`.
8. The lists: `N` (bits 0-6) entries (3 bytes) to `$c300`, `wEntryCount`; list 4 to `$c540` (+8 bytes to `$cf38`);
   list 5a to `$c400`, 5b to `$c42e`; list 6 (2 x count) to `$c750`; list 7 to `$cf38` (FORMATS 3 is right).
9. `PatchOverworldCells` (3:`$5e93`): when `$d639` bit 6 is set, four tables of (value, wMap address) are written into
   overworld sections 0, 1, 3, 4 (the three rows/columns of cells `$52`, `$2e`, `$2d`: 9, 6, 8, 6 cells). The event that sets bit 6 is
   in bank 0 (0:`$3727`) and bank 1 (1:`$6ba4`); I did not check what changes on the map.
10. When the tileset class changed (`hAreaFlags` bits 3/4 differ from the old area) `ResetTileCaches`.
11. Not the overworld-to-overworld case: clear `$d7c0-$d7ff` and pages, `L_01_410c`, reset sprites, ...; linked games
    reset the LCD and set `$c5e0/$c5e1` bit 1; `$c209 == 0` -> `BuildRoomBitmapEntry` (2:`$400b`).

`ReadBitsB` (B bits MSB first), `SwapBytesCE`/`CopyBytesFromDE` (the state swap helpers; E wraps in its page), `PreloadSpriteTiles`.

**Specials**: `CopySpecialTalkText` (3:`$5c7c`, called by 1:`$5f70`): a table at 3:`$6a15` of 4-byte records (key =
speaker - 1 with +`$80` when `$ce` bit 0, area, 16-bit text pointer) gives a replacement text for that speaker in that
area; texts follow the table in bank 3 (3:`$6c21`...). `DecayAssistLevel` (3:`$5ebf`): `$cf42` doubles+1 on each death (0:`$36ab`) while
the player has fewer than `$32` visited areas, and halves every third area load down to `$d63d`; `ActorCannotAttack` (1:`$4ac5`)
and 0:`$3aab` read it, higher = fewer monster attacks, and the difficulty menu gives Easy 3, Medium 1, Hard 0.
`PushObjectsOnArrowCells` (3:`$670c`): cells `$c9`-`$d4` are twelve "arrow" cells; an object standing on one is moved with
0:`$0bd6` (vectors `$70 $f0 $0f $07`...). The cell semantics (ice / conveyor) are not verified: read in code only.
`LinkStartTwoPlayerGame` (3:`$6432`) is run through UpdateGameFrame when `$c263` is set by the serial handlers: it
installs the partner's block (received in `wTalkBuffer`) at `$d680` and loads its area; read, not run.

## 4. Rooms: the bitmap at `$d700` (bank 2, 3)

`BuildRoomBitmap` (2:`$4507`, called at the end of `LoadArea`) builds 128 bytes, one bit per `wMap` cell (index = cell
address - `$d000`, MSB first): **0** for cells `$42`-`$45`, `$80`-`$85`, `$94`, `$95` (event cells resolved first), **1** for
every other cell; all zero when `hAreaFlags` bit 5 is set. In a town such as area `$26` the set bits form the 3 x 3
blocks of the houses (checked: `###.###.` rows). `FloodClearRoom` (2:`$449d`; entries `ClearRoomIfInside` 4:`$4496`
and `ClearRoomAround` 2:`$448e`) is a 4-neighbour flood fill that **clears the connected set bits** from the player's cell
(work stack at `$d400`/`$d500`), `$c26e` = 1 when it changed anything; callers (0:`$2546` TakeWarp, 0:`$1f9a`,
0:`$3b94`, 1:`$6f91`...) then redraw. `HideObjectsInOtherRooms` (3:`$65a5`, run each frame while `$cf4c` is set) sets bit 7 of
`$c0xx` for each live object whose cell bit is still set. **Checked** in area `$26`: all 10 NPCs have bit 7 set; after
`ClearRoomAround` at the cell of one house and the pass, only that house's NPC (slot `$e3`) lost the bit. So bit 7 of `$c0xx`
= "inside another room: not shown" (the effect on drawing is not checked; c3 should confirm in the object code).

## 5. Panels and scenes (bank 2)

`$c252` flag bits (verified by reading every writer in bank 2): bit 0 / 1 inventory open (player 1 / 2), bit 5 / 4 a **scene** is
on (`ShowScene` sets `$20`/`$10`), bit 7 / 6 the **talk panel** is waiting for a button (`BeginModalScreen` is called with
B = `$40`, C = `$80`). The player's cursor bytes are `$c250` (p1) and `$c255` (p2); `L` = `$50`/`$55` in the inventory
calls and `0`/`1` in the talk and scene calls. HandleInput dispatches on those bits to
`InventoryHandleInputEntry` (4011), `TalkHandleInputEntry` (401a), `SceneHandleInputEntry` (401d).

**Inventory** (`OpenInventory` 2:`$493b`, Start opens, Start again closes): draws 18 slots in a 6 x 3 grid from
`$d600` with their BCD counts, equipment, champion tile and three stat values; `InventoryHandleInput`: D-pad moves the
cursor (+6/-6 mod 18, +1/-1), Select drops the item on the map (needs a free item slot at `$c4b0`, a floor-like cell
`$1f`/`$60`/`$88`-`$8d`, and `$c261` < `$23` metatiles on screen: `CountVisibleMetatiles`), B / A equip it as the B item
`$d617` / A item `$d618` (the button-to-slot mapping is read in the code). `UseConsumable`: `$20` sets current health `$cce0`
to the maximum `$d634`, `$21` sets magic `$d635` = `$d636`.

**Talk glue** (the talk itself is bank 5; see notes-c2): `TalkOpenPanel` (2:`$58b3`, stub 4017) draws the panel (BG area at
SCX `$70`, frame `DrawModalFrame`, speaker portrait from `wTalkSpeaker` as 4 metatiles `QueueMetatileQuad`, speaker name)
and far-calls `TalkRunSpeakerEntry` (screenshot with speaker 10: portrait + "A Book"). `TalkHandleInput`
(2:`$5944`): pad 0 clears the "button" bit 7 of the speaker byte; a press resumes the script from `wTalkResume`
(`TalkClearAndResume` clears the text rows first, `TalkResumeScript` re-enters bank 5) or, with a zero resume pointer, closes
the panel (`LeaveModalScreen` 2:`$4ada`, entry 4020, called by `TalkEnd`).

**Scenes**: `ShowScene` (2:`$4e9e`, entry 4014; **H = player, L = scene id**; a bad id jumps to the debug monitor):

| L | Name | Caller / trigger | What it shows (screenshots) |
|---|---|---|---|
| 0 | (inline `.sceneCelebration`) | 0:`$3e34`, when a flag bit of `$d638` is set and the player is in its area (`$0b` bit 7, `$13` bit 5, `$0d` bit 6, `$16` bit 4, `$14` bit 0 ...), and when `$d63a` = `$ff` | a long scrolling picture of a cheering crowd on a street, sprites, a song chosen by the top bit of `$d638`; afterwards +1000 to the score and a talk with a speaker picked from the flags |
| 1 | `SceneGameOver` | 0:`$36ab` (player dies), `$0101` for player 2 | skull and crossbones, twinkling stars (`AddDeathSparkle`, `SetDeathSparkleFrame`), song `$8f`; then `StartTalkAfterScene` (speaker `$58`) |
| 2 | `SceneAreaMap` | `UpdateEmitters` when `$cf05` holds `$e0`/`$e1` (set by 0:`BumpCell`) | map of the current area, one 2-bit pixel per half-cell (`PlotMapCell`) with blinking player markers; in area `$5f` a drawing of Britannia with a marker per shrine flag still clear in `$d638/$d63a/$d63c` (`ShowBritanniaMap`) |
| 3 | `SceneWhirlpool` | 0:`$3d4f`, object type `$1c` | rotating whirlpool made with `GenerateRotatedTile`, ships and a crate sucked in, song `$8d`; then the player is placed at half-cells ($45, $33) |
| 4 | `SceneCavernTitle` | `LoadArea` (cavern areas) | cave mouth, a silhouette running, bats, the cavern name (`DrawCavernTitle`), song `$8b` |
| 5 | `SceneTeleportFlash` | 0:`$2382`, a player stepping on cell `$2b` (sfx `$26`), not linked | concentric squares flashing through BGP, then back to the game |

`EndScene` (4e8b) reloads the HUD tiles and `InvalidateGraphicsCaches`. `SceneHandleInput` (2:`$56b7`): without a button it
animates (map markers blink, death-screen sparkles via `DeathScreenSparkles`) and remembers the button was released
(`$ce05` bits); on a press it clears the scene bit, and for scene 1 (`$ce05` bit 7 clear) runs `StartTalkAfterScene`.
Scene 0's helpers (`CelebrationScrollStep`, `CelebrationLoadPicture`, `CelebrationBlinkSpot`, `PlayCelebrationMusic`, the sprite
shifters) are named from reading and one screenshot sequence; the name "celebration" is mine (the crowd is clearly cheering,
the story reason is not checked). Scene 4 helpers `Cavern*` and scene 3 helpers `Whirlpool*` likewise.

**Emitters and timers**: `UpdateEmitters` (402f, every frame): scene-2 request (above), then the 5-byte records at `$cf10..$cf2f`
(`[hl] = x`, `[hl+1] = y`... nonzero first byte): each frame with a random chance `SpawnMissileRing` fires from there, and sometimes
the effect of 2:`$6c17` follows (not named: sets `$c9b9`, sfx `$36`, `$cb` |= `$0f`, `$ce` |= 2, `$c0` bit 3 on the live players);
0:`$36ab` waits for `$c9b9` to clear before the death scene. `TickEffectTimers` (4032): `TickMagicRegen` for both
players (every 200 ticks, **champion class 2 only**, magic `$d635` + 1 up to `$d636`), counts down `$c7b0-$c7bf`,
`$c930-$c93f` and the `$cbxx` effect counters of the players.

## 6. Debug monitor (bank 2)

`DebugMonitor` (2:`$7306`, stub 4002, entered from 0:`$0538`: the "impossible state" trap of `ShowScene` and the cutscene
interpreter). It saves PC/SP/AF/BC/DE/HL at `$df00-$df0b`, turns the display off, loads a font (2:`$75e5`), and draws "GAMEBOY
MONITOR" with PC SP A N BC DE HL, TWOPLAY, ZTEMP1-3, WHOAMI, KEYSPC2, TEST C1/C2, PC1/PC2 x y, CLOCK, LASTERR0, TEST C3/C4
(`DrawMonitorScreen`, strings at 2:`$752a`; seen in a screenshot when I forced scene 2 with a bad area). Then a hex memory
editor (`MonitorEditMemory`: seven fields (address high digits, address low digits, byte), Down/Up pick the field,
Left/Right change it, a byte edit writes to memory; Select leaves, Start complements the first SRAM byte `[$a000]` with the
RAM enabled). It ends with `jp EntryTable` (restart). 2:`$7372` restores the registers and jumps to `EntryTable` too; never reached, left unnamed.

## 7. Link (bank 2)

`LinkBootHandshake` (2:`$41db`): SB = `$ff`, SC = `$81` (internal clock), `$c213 = $81`, wait up to 500 polls for `$c216 = $40`
(the serial handler stores the received byte there); on success `$c213 = $80` and `StartLinkSession`; on timeout SB = `$40`,
SC = `$80` (external clock: listen) and Z. `CheckLinkPartner`: if `$c214` (set by the handler) and not linked, enter the session.
`StartLinkSession` (419f): `hLinked = $ff`, clears `$c214/$c215`, `$c216 = $c218 = $c21f = $c223 = $ff`, then patches the
serial vector target (`$c211/$c212`) to `$0d1e` (when `$c213 = $80`) or `$0c93` (and turns the STAT interrupt on,
LYC = `$20`). `ShowLinkWaitScreen`: "Please Wait / For Player 1". Pause in link games: `LinkWaitNoButtons` /
`LinkWaitSelect` (bank 6) exchange pad bytes through 0:`$0231`/`$024d`. Nothing of this was run (needs two consoles).

## 8. Bank 6: cutscenes, pause, credits; rov1 matches

`PlayCutscene` (6:`$6307`, L = 0-5 or `$ff`; scripts `D_06_6a2c` (`$ff`), `6ca1`, `6f07`, `70dd`, `72d0`, `748a`, `760a`):
0 Stygian Abyss (Black Knight's trolls kidnap mayors), 1 Yew, 2 a nearby cavern, 3 outside Lord British's castle,
4 Jhelom, 5 Skara Brae. It pushes the player's position, object `$e0` state and the LFSR, plays song `$93`, opens the text
panel at BG `$9c00` (window `WX = 7`, `WY = $60`), runs `RunCutsceneScript`, then restores and calls `DrawModalFrameEntry`.

**Script format** (6:`$6759`; for FORMATS 10 / a new section): a byte >= `$20` starts a text string, drawn up to its `$00`;
in text: `$26` ('&') + byte = move the cursor to BG `$9c00 + byte` (first row at `$9c21`, rows are `$20` apart), `$24` ('$') = next
line, `$20` = skip a cell, other bytes as ASCII mapped to tiles (letters, `!`, `'`, `,`, `.`); after the string a pause of
`$a0` frames (`$32` in picture mode, +`$19` on the lower rows, or the `$cf36` set by command `$11`), Select + Start skips the
whole cutscene. Commands (byte < `$20`):

| Cmd | Args | Does |
|---|---|---|
| `$00` | | end of script |
| `$01` | n | run n game frames (`RunOneFrame` 0:`$0a58`), abort on Select+Start |
| `$02` | c | draw the portrait of metatiles c..c+3 (bank-12 faces) at BG `$9c21` |
| `$03` | | clear the text area (4 rows x 14 from `$9c25`) and reset the cursor (`$cf37 = $26`) |
| `$04` | | clear the 4 x 4 portrait area |
| `$05` | s | start actor in slot s: `$ce`s bit 0, `$cf`s = 0, `$c8`s from the actor record byte 3 |
| `$06` | s | run frames until `$c8`s is `$ff` or `$fe` (that actor finished its moves) |
| `$07` | s | remove object s if `$cc`s is non-zero (`RemoveObject`) |
| `$08` | sx x y area | load an area: scroll X (`rSCX`, `hScrollX`, `$cf41`), player at half-cell (x, y), `CutsceneLoadArea` |
| `$09` | n | `RunGameEvent` n (trigger `$f0 + n`, FORMATS 3) |
| `$0a` | n | show picture n (`CutsceneShowPicture`) and set `wCurArea = $fd` |
| `$0b` | | blank the screen (BG map `$9800`) and OBP0 = 0 |
| `$0c` | | `wCurArea = wPrevArea = $fd` |
| `$0d` | s b | actor s: `$c8`s = b & `$fe`, bit 4 of `$cb`s = b bit 0 (speed / animation) |
| `$0e` | | free the metatile slots that have a variant (`$c22b`...) |
| `$0f` | | `ResetSceneGraphics`, reload slots 7/8, clear OAM |
| `$10` | | `SoundFadeOutIfPlayingEntry` |
| `$11` | n | next text pause = n frames (`$cf36`) |
| `$12` | | `LoadCutsceneFontTiles` |
| `$13` | s | actor s's sprite (`$c4`s) = `$40 + 9 * champion` (`$d619`), i.e. the player's champion appears in the scene |
| `$14`-`$1f` | | waits for a button, enters the debug monitor |

`$fc` / `$fd` in `wCurArea` are the "text mode / picture mode" markers the interpreter sets (`CutsceneStepFrame` reads them).
Area ids used: the intro and scenes load `$5a`, `$67`, `$6c`, `$8a`-`$8e`, `$ab`-`$ae` (the 18 areas no warp reaches),
`CutsceneLoadArea` sets the outdoor-graphics bit for `$6c $8b $8c $ab $ae` (FORMATS 4 already says this).

`PauseGame` (6:`$60a1`, 0:`$11bc` via the Select bit in HandlePlayerInput and 0:`$272b` for player 2): shows "PAUSED"
(screenshot) with sprites (`AddPausedWord`), after freeing OAM when fewer than four sprite pairs are free
(`CountFreeSpritePairs`, `ClearObjectOamPair`), waits for a button (linked: the partner handshake via `LinkWait*`). `ScrollCredits` (6:`$6255`):
credits text ("Design and Programming / Gary Scott Smith / Additional Design / Terry Manderfeld, Scott Hazle, John Onorato,
Richard Garriott / Art ..." screenshots) scrolls up the BG map; it patches `$ff80` to `jp $61e0` (a VBlank hook in
bank 6, data not traced) and drives it with `hOamDmaPending`.

rov1 matches: confirmed `LinkBootHandshake`, `ReadSaveNibblePair`, `LoadSaveRam`, `StoreNibblePair`, `SaveGameToRam`,
`SortHighScores` (10 entries here), `MultiplySigned8`, `GenerateRotatedTile` (whirlpool, screenshot), and the two
`CopySixBytes`: the 2:`$4452` one is generic (C = count, `$60` or `$fe` here), so `CopyBytesCE`; 2:`$64e9` is `CopyScoreEntry`.
rov1's `AddDeathSprite` / `SetSkullSprite` (2:`$582d`/`$585c`): the skull is background tiles and these sprites are the
twinkling stars, so `AddDeathSparkle` / `SetDeathSparkleFrame`.

## 9. Left unnamed (26) and why

- Fragments the tracer made routines of, no entry of their own: 2:`$4040` (wait loop inside BootGame), 2:`$5c2b` (middle of
  the champion highlight code), 2:`$6162`/`$6167`/`$616e` (loop labels of `TitleCursorLift`), 2:`$59d2`/`$59d7` (loop of
  `TalkClearAndResume`), 2:`$4b20` (a bare `ret`), 6:`$65a4` (a bare `ret`).
- Probably data disassembled as code, never executed: 3:`$794b`, `$79b6`, `$79ba`, `$79cd` (after the text of bank 3).
- Seen but purpose not understood: 2:`$45e0` (never called), 2:`$4902` (stub 4035: scans the metatile keys for item icons
  and zeroes a table at `$c150`; called while the inventory is open from 0:`$1288`), 2:`$4c0a`, `$4c9c`, `$4cbe` (scene 0 sprite
  and scroll logic), 2:`$5875` (writes four panel tiles `$05`/`$07`), 2:`$59c0` (toggles bit 6 of `[de]`), 2:`$6c17` (the effect
  above; also stub 4029), 2:`$7372`, 3:`$66df` (helper of `PushObjectsOnArrowCells` that treats cells `$c2`/`$c4` at the
  map edges), 6:`$6036` (frees a sprite when its tile is `$41`-`$5f`, used by `PauseGame`).
- 6:`$6223`/`$623b` are named, but only from reading (the credits waiting rows): unverified.

## 10. RAM proposals

```
DEF wPanelFlags      EQU $c252 ; bit 0/1 inventory open (p1/p2), 5/4 scene on, 7/6 talk panel waits for a button
DEF wInvCursor1      EQU $c250 ; player 1 inventory cursor (slot 0-17; bit 7 = a button was seen); player 2 at $c255
DEF wVisibleMetatiles EQU $c261 ; distinct metatile cache slots used by the 10 x 10 visible cells (CountVisibleMetatiles)
DEF wRoomChanged     EQU $c26e ; 1 when FloodClearRoom cleared a bit
DEF wEraseChoice     EQU $c256 ; ConfirmEraseSave: 0 Yes, 1 No
DEF wLinkBlockReady  EQU $c263 ; set by the serial handlers; UpdateGameFrame then runs LinkStartTwoPlayerGame (unverified)
DEF wScenesEnabled   EQU $cf35 ; 0 until play starts (Start, LinkStartTwoPlayerGame clear it while loading); scenes and cutscenes in LoadArea need it
DEF wAssistLevel     EQU $cf42 ; monsters attack less as it grows: doubles + 1 on a death, halves every 3rd area load down to wDifficulty
DEF wMapRequest      EQU $cf05 ; $e0 + player: UpdateEmitters shows the area map (scene 2) for that player
DEF wRoomBits        EQU $d700 ; 128 bytes, one bit per wMap cell: 1 = room cell not yet entered (BuildRoomBitmap, FloodClearRoom)
DEF wSaveArea        EQU $d612 ; the saved area (player 1; +$80 player 2)
DEF wBItem           EQU $d617 ; item equipped as the B item (inventory index id), $d618 the A item
DEF wChampion        EQU $d619 ; 0-3 champion card (Shamino, Mariah, Iolo, Dupre order of the cards: mapping not checked); $0b test kit
DEF wScore           EQU $d61a ; 3 BCD bytes, low byte at $d61c (AddBcdToCounter counter 0)
DEF wInitials        EQU $d61d ; 3 bytes, 0-25 = A-Z, 26 = blank
DEF wStoryPending    EQU $d63c ; bits 6..1: cutscenes 0-5 not yet played (starts $7f)
DEF wDifficulty      EQU $d63d ; 3 Easy, 1 Medium, 0 Hard
DEF wSavedPos        EQU $d63e ; x, y of the saved position (half-cells)
DEF wVisitedAreas    EQU $d640 ; 32 bytes, one bit per area (area >> 3, bit 7 - area & 7); player 2 at $d6c0
DEF wActorTable      EQU $c950 ; 26 x (x, y, type): the overworld actors' persistent state (copy saved at $d660)
DEF wHighScores      EQU $d6c0 ; 10 x (3 BCD score bytes, 3 initials), kept by SaveGame
```

`$d6xx` names rely on two uses each (writers/readers in `SaveGame`, `InitNewGameState`, `ContinueSavedGame`, `OpenInventory`,
`CheckStoryProgress`, `PickInitialsAndDifficulty`...); `wLinkBlockReady` has two writers and one reader and is the
least certain.

## 11. Cross-lane findings (cross-lane)

- 0:`$0538` = trampoline to `DebugMonitor` (maps bank 2, `jp 2:$4002`): name e.g. `EnterDebugMonitor`.
- 0:`$0a33` (c1: purpose unknown) = far call of `SaveGame`: `SaveGameCaller`; 0:`$1f90`/`$1f9a`/`$3b94` and 1:`$6f91` call
  `ClearRoomAround` after a cell changes (`$c26e` then triggers redraw / `$cf4c`).
- 0:`$0a58` = one game frame (`UpdateGameFrame` + `EndFrame` + link sync): `RunOneFrame`.
- 0:`$11bc` (via HandlePlayerInput's Select bit) = `PauseGame` far call; 0:`$3e34` = the quest-flag celebration trigger;
  0:`$36ab` = player death (calls the game-over scene); 0:`$3d4f` = whirlpool; 0:`$2382` = teleport-cell effect.
- 1:`$5f70` calls `CopySpecialTalkText` (3:`$5c7c`).
- `hAreaFlags` bit 5 = no rooms (`BuildRoomBitmap` clears the bitmap; the inventory/warp room calls return at once);
  FORMATS 2 lists it as open. Areas with it: `$0d`, `$5e` among those I printed.

## 12. Open questions

- What cells `$c9`-`$d4`, `$2b`, `$c2`/`$c4` are in the game (arrow floors? teleporter?); what the `$d639` bit 6 map patch shows.
- Which champion id each card gives (`$d619`) and which `$d638` bits are the shrine/quest flags (areas `$0b`, `$13`, `$0d`, `$16`, `$14`).
- What 2:`$6c17` does visibly (the hit effect after an emitter fires), and what the emitter records at `$cf10` are made by
  (1:`$6844`, `$6897`, `$6948` write `$cf30`-ish arrays: c3's area).
- Whether `PatchOverworldCells` runs on a map with bit 6 set in practice (never seen).
