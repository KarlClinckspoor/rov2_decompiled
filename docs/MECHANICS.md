# Runes of Virtue II: the game's mechanics, read from its source

How *Ultima: Runes of Virtue II* (Game Boy, USA, 1993) works as a game: the champions and their numbers, movement,
combat and damage, the creatures, items and magic, money and shops, puzzles, talk and the quest, the world, death and
saving, difficulty and the random numbers. It is read from the byte-identical SM83 assembly in `src/` (the ground
truth) and the repo's own notes. Not from the manual, wikis or memory of the game: where those would disagree, this
is what the program does.

**Nothing here was checked by playing the game for this document.** The repo's naming lanes ran the ROM in the
headless emulator (`tools/emu.py`, `tools/probe.py`, scratch drivers under `build/`), and the docs mark those results
**probed** (a routine forced and its effect checked) or **seen** (watched in a run or a screenshot). Where this
document relies on such a result it says so. Everything else is **read** in the code.

The software side (banks, frame loop, caches, drivers) is in [ENGINE.md](ENGINE.md); the data formats in
[FORMATS.md](FORMATS.md); the state of the work in [HANDOFF.md](HANDOFF.md); the per-lane evidence in
`names/notes-c1.md` ... `notes-c7.md`. This file holds the rules and links those for the machinery.

**Conventions**

- **Citations** are `Routine` (bank:`$addr`), with the names of `labels.csv` and `src/bank_0N.asm`. FORMATS 9 means
  [FORMATS.md](FORMATS.md) section 9, ENGINE 10 means [ENGINE.md](ENGINE.md) section 10.
- **Numbers.** `$xx` is hexadecimal. RAM is `$xxxx`, with the `src/constants.inc` name where there is one. Player 2
  keeps its copy of the `$d6xx` block at +`$80`; this file names player 1's addresses.
- **Positions** are half-cells (8 pixels); a map cell is 16 x 16 pixels, two half-cells each way (FORMATS 1).
- **Items** are numbered by their bank-12 metatile, the value the inventory stores: item = (kind-0 entry byte 2) +
  `$20` (FORMATS 9). The names in brackets are the by-eye names of `objects.csv`, which were never checked against
  the game's own text; the code only knows the numbers.
- **Actor types** are the record numbers of FORMATS 8; names are from `actors.csv` (by eye from the sprites).
  `$cd` holds type + 1, so the code often compares with type + 1.
- **BCD.** Coins, item counts, the score and the three shown stats are packed BCD. Hit points, magic and the speed
  byte are binary. Each case is stated.
- **Marks.** **(inferred)** marks a conclusion drawn from several pieces of code (or code and data) rather than read
  in one routine. **(outside knowledge)** marks anything not from this repository. **probed** and **seen** are the
  repo's own emulator results, as above.
- **Frames.** The game advances one frame per pass of the main loop (`Start` `.mainLoop`, ENGINE 3). Times are in
  frames; no conversion to seconds is made here.

Contents: [At a glance](#at-a-glance) · [1 Game flow](#1-game-flow) · [2 Champions and stats](#2-champions-and-stats)
· [3 Progression and score](#3-progression-and-score) · [4 Movement](#4-movement) · [5 Combat](#5-combat) ·
[6 Creatures](#6-creatures) · [7 Items and magic](#7-items-and-magic) · [8 Money and shops](#8-money-and-shops) ·
[9 Cells, puzzles and traps](#9-cells-puzzles-and-traps) · [10 Talk, flags and the quest](#10-talk-flags-and-the-quest)
· [11 The world](#11-the-world) · [12 Death, the boat state, saving](#12-death-the-boat-state-saving) ·
[13 Difficulty](#13-difficulty-the-assist-level) · [14 Random numbers](#14-random-numbers) ·
[15 Two players](#15-two-players-link-cable) · [16 Bugs, quirks, hidden things](#16-bugs-quirks-and-hidden-things) ·
[17 Compared with Runes of Virtue](#17-compared-with-runes-of-virtue) · [18 Open questions](#18-open-questions)

---

## At a glance

Things the code does that a player might not expect:

- **The three stats on the inventory panel do nothing by themselves.** Strength, intelligence and speed (`$d613`-
  `$d615`, BCD) are only displayed. What changes play is the matching hidden value: maximum hit points, maximum magic
  and a speed byte, which the same talk command raises (2.3).
- **Only one champion regenerates magic**: champion number 2 (by the card order, Mariah **(inferred)**), 1 point
  every 200 frames (2.2).
- **A spell needs only the last partial bar.** The magic test is "magic + 7 >= cost", and spending more than you have
  leaves 0 (7.3).
- **Every player attack is a missile**, the sword included, and its damage is 8 x a 3-bit field of the missile
  record: 8, 16, 24, 32 or 56 for the player's weapons (5.2).
- **Leather armour already stops 2/8 of a hit**, and each better armour 1/8 more (5.4).
- **Dying is not the end**: after the game-over scene and a talk, the player is restored to full health and magic,
  and monsters attack less often for a while (12.1, 13).
- **Monsters' missiles hurt other monsters** too; only the shooter itself is exempt (5.6).
- **Shop goods are ordinary items with a price**: walking onto one pays for it if you have the coins, and refuses
  otherwise (8).
- **Only the area you just left is remembered.** Going back to it restores it exactly; every other area is rebuilt
  from the ROM when entered (11.4).
- **The "ghost" state of the code looks like boarding a boat** (12.2): touching actor type 47 changes the player's
  sprite and items, pressing the new item leaves an actor of type 47 behind, and the whirlpool catches only a player
  in that state.
- **A hidden test kit**: holding Start, B and A while picking the bottom-right champion card starts a game with
  every item and 99 coins (16).

---

## 1. Game flow

### 1.1 Title and new game

The title screen (`TitleScreen`, 2:`$6214`, seen) offers Continue, Scores, New Game and Credits (ENGINE 2).

**New Game** runs `SelectChampion` (2:`$5c88`). If a save exists it first asks to erase it; Yes puts the old score
into the high-score table and clears `$d600` (notes-c4 1). Then four champion cards. `PickInitialsAndDifficulty`
(3:`$617b`) takes three initials (`EnterInitials`, 3:`$629a`, to `$d61d`-`$d61f`) and the difficulty, stored in
`wDifficulty` (`$d63d`) as Easy 3, Medium 1, Hard 0 (seen). The intro cutscene `$ff` plays, then `InitNewGameState`
(2:`$42fe`) sets up the champion (2.1) and the game starts in area `$5e`, Lord British's castle, at half-cells
(30, 18).

`InitNewGameState` also copies the 26 roaming overworld monsters from 3:`$5c2b` into `wActorTable` (`$c950`), sets
`$d639` = `$04` and `wStoryPending` (`$d63c`) = `$7f`, and puts item `$5f` with count 1 in the eighteenth inventory
slot (`$d611`/`$d631`), the item that returns to the castle (11.5).

### 1.2 Continue

`ContinueSavedGame` (2:`$42ac`) reloads the saved block (12.3): the overworld monsters, the player's hit points
from `$d633`, the saved position, the champion's sprite, the speed byte and the difficulty as the starting assist
level. It does not restore the assist level reached before saving: it restarts at the chosen difficulty (13).

### 1.3 The frame, as far as the rules go

Each frame the game reads the pad, moves the players, then runs `UpdateGameFrame` (0:`$10e5`): objects step,
missiles fly and hit, trigger and event timers tick, actors act (each one every third frame), and the story checks
run (ENGINE 3 has the full order). There are no turns: everything happens in real time.

---

## 2. Champions and stats

### 2.1 The four champions

The card screen shows Shamino, Mariah, Iolo and Dupre (top left, top right, bottom left, bottom right; notes-c4 1,
from a screenshot). `SelectChampion` (2:`$5c88`, at `.L_02_6038`) does not store the card number as is: top left
gives champion 0, top right 2, bottom left 1, bottom right 3. Which name belongs to which number is therefore
**(inferred)** from the screenshot order; notes-c4 10 says the mapping was not checked.

`InitNewGameState` (2:`$42fe`) gives each champion (numbers are the code's; stats BCD, health and magic binary):

| Champion | Card (name, inferred) | Strength | Intelligence | Speed stat | Max health | Max magic | Speed byte `$d637` | A item | Armour `$d616` | Extra item |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | top left (Shamino) | 15 | 15 | 15 | 39 | 39 | `$30` | `$32` (axe) | none | `$20` (soup) |
| 1 | bottom left (Iolo) | 12 | 15 | 18 | 31 | 39 | `$60` | `$34` (bow) | none | `$20` (soup) |
| 2 | top right (Mariah) | 15 | 18 | 15 | 39 | 47 | `$30` | `$37` (staff) | none | `$21` (potion) |
| 3 | bottom right (Dupre) | 18 | 12 | 12 | 47 | 31 | `$00` | `$30` (sword) | `$29` (leather armour) | none |

Everyone starts with 30 coins (`$d632` = `$30` BCD) and full health and magic. The B item is empty. The player's
sprite is 9 x champion + `$40` (`SetChampionSprite`, 0:`$04f4`). FORMATS 8 measured 39 hit points at the start of the
coverage route, which picks the first card: champion 0's 39 agrees.

Champion `$0b` is the test kit (16).

### 2.2 Health and magic

- **Health** is the live byte `$cce0` (the object's hit-point page) with maximum `wMaxHealth` (`$d634`); `$d633` is
  the copy that is saved. **Magic** is `wMagic` (`$d635`) with maximum `wMaxMagic` (`$d636`). Both are drawn as bars
  (`BarLengthFromValue`, 0:`$256d`; ENGINE 15).
- **Regeneration.** Health never regenerates by itself. Magic does, for **champion 2 only**: `TickMagicRegen`
  (2:`$6d52`), run every frame by `TickEffectTimers` (2:`$6d7f`), counts `$cf58` to 200 and then adds 1 magic up to
  the maximum when `wChampion` = 2. Spending magic resets the counter (`SpendMagic`, 0:`$296e`).
- **Refills**: hearts and stars on the floor (+8 health, +8 magic, 7.2), the soup and potion from the inventory
  (full health, full magic, 7.2), item `$3b` (+8 health for 8 magic, 7.3), the talk command `$ed $0c` (full magic,
  10.1) and dying (12.1).

### 2.3 What the stats do

The three stats `$d613` (strength), `$d614` (intelligence), `$d615` (speed) are BCD and read only by the inventory
panel (`src/bank_02.asm`, after `.L_02_498f`; nothing else in `src/` reads them). The names come from the talk texts of the
runes, as lane C2 read them (notes-c2 2).

They change only through the talk command `$ed` 3, 4 or 5 (`TalkCmdAction`, 5:`$4276`), which also changes the value
that matters:

| Command | Shown stat | Hidden effect |
|---|---|---|
| `$ed 3` (`.cmdRaiseStrength`) | strength +3 | maximum health +8, and health set to the new maximum |
| `$ed 4` (`.cmdRaiseIntelligence`) | intelligence +3 | maximum magic +8, and magic set to the new maximum |
| `$ed 5` (`.cmdRaiseSpeed`) | speed +3 | speed byte `$d637` + `$33`, capped at `$ff`, copied to the player's `$c8e0` |

(`TalkStatAddress`, 5:`$453c`, adds the 3.) Neither maximum is capped: an eight-bit value would wrap past 255 after
enough raises, which the data may never allow (18).

### 2.4 Speed

Every moving object takes one sub-step per frame, plus one more whenever its accumulator `$c7xx` overflows from
adding its `$c8xx` byte (`StepObject`, 0:`$222c`). For the player `$c8e0` is the speed byte, so a higher speed byte
means more frequent extra sub-steps **(inferred**: the accumulator is read in the code, the effect on screen was not
measured**)**. Champion 1 starts fastest (`$60`) and champion 3 slowest (`$00`). For actors `$c8xx` is record byte 3
(FORMATS 8), so it is likely their speed too **(inferred)**; some behaviours also use `$c8` as a timer (notes-c3 1).

Cell `$b5` halves a player's pace: `ApplyCellEffects` (0:`$20b0`) sets `$c0` bit 6 on slots below `$e3`, and
`StepObject` then moves the object only every second frame until the step ends.

---

## 3. Progression and score

There is no experience and no level. A champion grows only by the talk commands of 2.3 and by better armour and
items.

**Score** (`$d61a`-`$d61c`, 3 BCD bytes, saturating at 999999 in `AddBcdToCounter`, 0:`$0a14`):

| Source | Points | Where |
|---|---|---|
| first visit to an area | 100 | `MarkAreaVisited` (2:`$6102`), from `SaveGame` |
| killing a monster with your own missile | record byte 6 low nibble + 1 (1 to 16) | `DestroyMonster` (0:`$37c7`) |
| picking up an item | the item's value from the table at 1:`$47f5`, when below 10 | `PickUpItem` (1:`$65ef`) |
| a celebration (a rescued lord brought home, or the end) | 1000 | scene 0, after the picture (2:`$5072`) |

The kill score goes to the player whose missile it was (`$cf0d`, the owner field of the missile, set in
`CheckMissileHits`, 0:`$3a82`); contact kills and kills by other monsters give nothing. The table values at
1:`$47f5` are in the ROM data, not in `src/`.

**High scores**: ten entries at `$d6c0`, sorted on display (`ShowHighScores`, 2:`$63ca`, seen). A new game's old
score is inserted when the save is erased (1.1).

**Story pacing**: the number of visited areas drives the cutscenes (10.4).

---

## 4. Movement

### 4.1 The pad

`HandlePlayerInput` (0:`$1208`) reads four directions only, in the priority down, up, left, right; there is no
diagonal walking. The direction is kept as the facing (`wPlayerFacing`, `$c266`). With B or A held, a direction only
turns the player (and toggles the frame) instead of moving. Start opens the inventory, Select pauses, B and A use the
B and A items (ENGINE 13 for the panels).

### 4.2 Steps and sliding

A step is started by `StartObjectMoveSliding` (0:`$1157`): when the square ahead is blocked, it tries the two
diagonal neighbours of that direction, the order chosen by one random bit; when all three are blocked it plays
sound `$04` once and only turns. So the player slides round corners.

What blocks (`IsBlocked`, 0:`$1861`):

- **Overworld**: a walkability bitmap of half-cells at 3:`$4015` (FORMATS 1). When `$d639` bit 6 is set (the map
  patch of 11.6), two pairs of blocked half-cells open: (35, 35)-(36, 35) and (39, 43)-(40, 43).
- **Elsewhere**: a 4-bit quarter-cell mask per cell value from the table at 1:`$4000` (outdoor cells of areas
  `$19`/`$1a` from 1:`$4190`), plus special cases:
  - webs `$5e`/`$5f` block unless the mover's movement flags (`$ffaa`) have bits 5 and 6 both set, which lets some
    actors through **(inferred**: which actors is not checked**)**;
  - the open door `$41` blocks objects whose sprite is `$26` or `$30`;
  - cells `$42` and `$81`/`$83`/`$85` block any object whose `$c5` bit 3 is clear. The players' `$c5` is `$0b`
    (bit 3 set, `InitNewGameState`), so they pass; most monsters do not **(inferred** from record byte 2 being
    copied to `$c5`, FORMATS 8**)**.
- **Bumping**: when a player (`$c5` bit 3 set) walks into a blocked cell, the cell's value is fired as a trigger
  (9.1) and `BumpCell` (0:`$1fbd`) runs (9.2).

Objects collide with each other in `StartObjectMove` (0:`$1c5b`); the special contacts are the boat (12.2) and the
whirlpool (11.5). Large monsters move as one (6.4).

### 4.3 Leaving an area

- **Warps** (kind-3 entries) fire when a player ends a step standing exactly on the warp's cell, except during the
  5 grace steps after arriving (`CheckWarpUnderPlayer`, 0:`$23e7`; FORMATS 6 has the landing rules, all 333 checked
  in the emulator).
- **Map edges**: walking off the edge takes the player to the destination of the area's **first** kind-3 entry,
  at the entrance that leads back (`StartObjectMove` edge code, then `ChangeAreaAtEdge`, 0:`$1e1f`).
- **The overworld** is one 69 x 69 torus streamed in sections (FORMATS 1); walking off one side comes back on the
  other (`WrapOverworldCoord`).

Every area change saves the game (12.3).

---

## 5. Combat

### 5.1 Using a weapon

The B and A buttons call `UseEquippedItem` (0:`$2b89`) with the B item `$d617` or the A item `$d618`. Nothing
happens when:

- that button's previous missile is still in flight (`wLiveMissile`, `$c9e0`/`$cae0`): **one shot per button at a
  time**;
- that button's cooldown runs: `EndItemUse` (0:`$2c2a`) sets it to 20 frames after every use (`wItemCooldowns`,
  `$c927`);
- the player is stunned or frozen (`$ce` bits 1-4).

Special items go to their own routines (7.3); everything else goes to `FireWeapon` (0:`$2c5d`), which spawns a
missile record. Items `$36` (pendant) and `$37` (staff) also need magic above 0 and cost 1 magic point per shot.
Item `$3e` (potion?) is used up by each shot. Weapons `$2d`, `$2e`, `$30`, `$31` and `$35` cannot be used while the
player's `$c0` bit 4 is set, which the arrow cells set (9.4).

### 5.2 Weapons and their damage

A missile's damage is not a property of its kind: `CheckMissileHits` (0:`$3a82`) takes record byte 4, whose low 5
bits are the shooter's slot and whose top 3 bits times 8 are the damage. `FireWeapon` sets those bits per weapon:

| Item | Name (by eye) | Missile kind | Damage | Notes (all from `FireWeapon`) |
|---|---|---|---|---|
| `$2d`, `$2e` | shield, ? | `$28` | 0 | a shield (5.5) |
| `$2f` | ? | `$02` | 24 | fired backwards (direction xor 4), sound `$3b` |
| `$30` | sword | `$11` | 16 | 4-way start, sound `$06` |
| `$31` | ? | `$11` | 32 | as `$30` with more damage |
| `$32` | axe | `$20` | 8 | |
| `$33` | crossbow | `$0b` | 16 | 8-way |
| `$34` | bow | `$08` | 8 | 8-way, sound `$05` |
| `$35` | ? | `$15` | 16 | 4-way, sound `$0a` |
| `$36` | pendant | `$0e` | 24 | costs 1 magic |
| `$37` | staff | `$1a` | 16 | costs 1 magic |
| `$38` | ? | `$17` | 16 | |
| `$3e` | potion? | `$05` | 56 | uses up one `$3e` per shot |
| `$42` | fly swatter? | `$04` | 0 | kind 4 stuns instead of hurting (5.6) |
| `$5c` | (boat item) | none | | leaves the boat state (12.2) |
| `$5d` | (boat item) | `$01` | 8 | random speed byte, sound `$23` |

Kinds `$60`-`$66` are in the same routine: they are monster attacks, reached through `FireWeaponIfStill`
(0:`$2c59`) with the missile type of record byte 4 or 5 (6.2). `$60` does 16, `$61` 8, `$64` 32, `$66` 8, and
`$62`, `$63`, `$65` 0. FORMATS 8 measured ranged monster hits of 8 (skeleton, troll, gazer) and 16 (mage), which
fit these values **(inferred)**.

FORMATS 8 says each hit "of the starting sword" took 8. The coverage route picks champion 0, whose starting weapon is
item `$32` (axe, damage 8), not the sword `$30` (damage 16); see 18.

The other bytes of the call (the `L` byte, the start offset, record byte 2) shape the flight, which ENGINE 10 leaves
open per kind. One rule is visible here: when record byte 2 has bit 5 set, each hit has a 1-in-2 chance (one bit of
`NextRandom`) of doing nothing (`CheckMissileHits`, `.L_00_3b1d`).

### 5.3 How a hit lands

`CheckMissileHits` tests every missile against every object each frame, within one half-cell either way. For a hit
on an object it then calls `DamageObject` (0:`$39c2`; probed: 32 hit points minus damage 3 left 29):

1. An object whose sprite is 1 takes no damage.
2. A player (or any object without a type) that is still flashing from the last hit takes no damage. The flash lasts
   10 ticks of `TickHitFlashes` (0:`$3844`), which ticks every second frame: about 20 frames of mercy after each hit
   **(inferred** from the two routines**)**. Monsters have a type and get no such mercy.
3. **Resistance**: `GetMissileResistMask` (0:`$3560`) gives the missile kind's bit, and the target is immune when its
   resistance byte has that bit. For actors the bytes are **record bytes 8 and 9** (FORMATS 8 calls bytes 8-10
   open): kinds `$01`-`$05`, `$08`-`$12` use byte 8, kinds `$13`-`$1b`, `$1e`, `$1f`, `$20`-`$22`, `$25`, `$26` and
   `$80`+ use byte 9. The players' bytes are at `$c920` and `$c923`.
4. **Shields** (players only): 5.5.
5. **Armour** (players only, when `$d616` is not 0): 5.4.
6. Hit points drop. At 0 or below the object dies (5.7); otherwise it flashes and sound `$0c` (player 1) or `$01`
   (anything else) plays.

A **monster's touch** (behaviours that bite) goes through `ActorMeleeAttackWith` (1:`$4f40`): when record byte 4 has
high nibble 8, the damage is 4 x (low nibble + 1), passed to `DamageObject` the same way, and the monster then waits
out its attack cooldown (6.2). FORMATS 8 measured this on 5 monsters (bat 4; snake, rat, slime 8; tiger 12; spider
20).

### 5.4 Armour

`ReduceDamageByArmor` (0:`$388f`): with armour item *a* in `$d616` and damage *d*,

> reduction = (*d* div 8) x (*a* - `$27`), at least 1; damage taken = *d* - reduction, at least 1.

| Armour | Item | Share stopped |
|---|---|---|
| leather armour | `$29` | 2/8 |
| chainmail | `$2a` | 3/8 |
| ? | `$2b` | 4/8 |
| ? | `$2c` | 5/8 |

So a hit of 8 through leather costs 6, through `$2c` 3; a hit below 8 loses exactly 1. ENGINE 10 says "1/8 per armour
level", which is the step between armours but not the first armour's value (18). Armour is not an inventory item:
picking up armour stores it in `$d616`, and only if it is better (a higher number) than what is worn
(`PickUpItem`, 1:`$65ef`). The talk's give-item command keeps the best of `$29`-`$2c` the same way (notes-c2 2).

### 5.5 Shields

Items `$2d` and `$2e` fire missile kind `$28` with a shield variant bit (record byte 2 = 0 or 1). While one is in
flight, `TryBlockWithShields` (0:`$39b2`) checks both of the player's live missiles before damage: a shield whose
direction is within one step (of eight) of the attack's direction can block it. Depending on bits of the attack, the
block may cost 1 magic point (and fail when magic is 0) and may send a missile back from the player's square, its
kind chosen from the attacking kind (`TryBlockWithShield`, 0:`$38ad`). Which attacks are blocked, which cost magic and
which are reflected depends on attack flags not decoded yet (18).

### 5.6 Who can hurt whom

Read in `CheckMissileHits`:

- A missile never hits its own shooter.
- A **monster's** missile hits any other object: players, townsfolk and other monsters **(inferred:** monster
  friendly fire was not seen**)**.
- A **player's** missile hits every non-player object (monsters, townsfolk, the companion in slot `$e2`). It hits the
  other player only when the assist level (13) is 0, so on Easy and Medium, or after a death, players cannot hurt each
  other.
- Missiles with damage 0: kind 4 **stuns** the target (`$ce` bit 1, `$cb` low nibble set to `$0f`, `$c0` bit 3), and
  explosion kinds `$fa`-`$fc` **freeze** it (`$ce` bits 1-4). The dispatcher skips an actor with those bits
  (`RunActorBehavior`, 1:`$483d`), and `TickEffectTimers` counts the `$cb` effect down (ENGINE 13). Other kinds with
  damage 0 just pass.

### 5.7 Kills and loot

When a monster's hit points reach 0 (`DamageObject`):

1. **Loot**: `RollLootDrop` (0:`$35dd`) with the drop code of **record byte 10**. A random nibble (0-15) is drawn;
   the drop happens when it is at most the code's high nibble, so a chance of (high + 1)/16. Nothing drops on the
   overworld or in areas `$19`/`$1a`. The low nibble picks the drop:

   | Low nibble | Drop |
   |---|---|
   | 1 | item `$24` (coin) |
   | 2 | `$25` (gem) |
   | 3 | `$22` (heart) |
   | 4 | `$23` (star) |
   | 5 | `$20` (soup) |
   | 6 | `$21` (potion) |
   | 7 | `$3f` (cheese) |
   | 8 | `$3e` (potion?) |
   | 0, or 9 to `$b` | `$42` (fly swatter?) |
   | `$c` | a ring of 8 missiles from the square |
   | `$d` | the cell below the monster becomes `$36` |
   | `$e` | coin, or gem when a random bit is set |
   | `$f` | heart, or star when a random bit is set |

   An item only appears when the square is floor (`$1f`, `$60`, `$88`-`$8d`), through bank 1's `MakeItem`
   (1:`$75d8`).
2. `DestroyObject` (0:`$3727`) removes it with an explosion (missile kind 6, sound 2). A large monster loses every
   part at once (6.4).
3. The score for a player's kill (3).

Killing actor type 25 (lich) in area `$1d` sets `$d639` bit 3 and clears bit 2 (`DestroyObject`, `.L_00_3799`):
those are talk flags 13 and 14 (10.2).

---

## 6. Creatures

### 6.1 How often they act

`UpdateActors` (1:`$481b`) visits a third of the object slots each frame, so **every actor acts once every three
frames**, and each behaviour starts with a fresh random byte (ENGINE 6). An actor with `$ce` bits 1-4 set (stunned,
frozen, 5.6 and 7.3) or in a room the player is not in does not act or attack.

### 6.2 Attacks

- **Range**: behaviours search with a range in half-cells (`wTargetRange`, `$c26c`) and Chebyshev distance
  (notes-c3 1). Monsters look for the other side (`$c5` bit 7): players, the companion and townsfolk.
- **Ranged attacks** fire the missile type of record byte 4 or 5 through the weapon table (5.2).
- **Touch attacks**: record byte 4 with high nibble 8 (5.3).
- **Cooldown**: after an attack, the actor goes on a list for `$20` ticks (`ActorStartCooldown`, 1:`$4e97`; list
  `$c930`, counted down by `TickEffectTimers`).
- **The assist level** (13) then vetoes attacks at random (`ActorCannotAttack`, 1:`$4ac5`).

### 6.3 Behaviours

There are 51 behaviours, chosen by record byte 0 (`RunActorBehavior`, table at 1:`$63fc`). The full list with actor
types is in `names/notes-c3.md` 1 and ENGINE 6; the ones with rules a player meets:

| Behaviour | Routine | Who | What it does |
|---|---|---|---|
| 1 | `ActorBehavior01Flutter` | bats, jester | random flight, bites |
| 2 | `ActorBehavior02StationaryShooter` | reaper, hidden types | never moves, shoots along a row or column within 9 half-cells |
| 3 | `ActorBehavior03WanderChase` | snake, slime | wanders, chases within 9, bites |
| 4, 16 | `ActorBehavior04DodgeAndShoot`, `...16DodgeAndShoot` | pirates, mage | sidestep incoming missiles, shoot or close in |
| 7, 8 | `ActorBehavior07PatrolTurn`, `...08PatrolReverse` | skeletons | patrol, turn a quarter or reverse when blocked, shoot |
| 10 | `ActorBehavior10WebSpinner` | spiders | chase, and turn floor cells into web cells (record byte 5) (probed) |
| 13 | `ActorBehavior13GremlinThief` | gremlin | 13.1 below (probed) |
| 18 | `ActorBehavior18Ambush` | a hidden type | turns into type `$24` when a player is next to it |
| 19, 20 | `ActorBehavior19WallFollowLeft`, `...20WallFollowRight` | boulders, blade and saw traps | follow walls, left or right hand |
| 22 | `ActorBehavior22Teleport` | wisp | one frame in 16 jumps to a random square (probed) |
| 23 | `ActorBehavior23` | zombie 79 | backs off after being hurt |
| 24 | `ActorBehavior24SlowStalker` | moving wall | creeps toward an opponent |
| 30 | `ActorBehavior30Gazer` | gazer | keeps 4 to 8 half-cells away and shoots |
| 32 | `ActorBehavior32LargeMonster` | type 23 | walks its body, attacks within 4; on about 1 of its turns in 64 (a random check) stomps (6.5) |
| 33 | `ActorIdleAnimate` | townsfolk, shopkeepers, Lord British | stands still and animates |
| 35 | `ActorBehavior35` | type 27 | within 3 half-cells of a player starts the trip of 11.5 |
| 37 | `ActorBehavior37RouteScript` | most townsfolk, sea creatures | walks a script for its area (6.6) |
| 40 | `ActorBehavior40MarkedCell` | types 50-52 | heads for the cell that action `$2a` marked (9.6) |
| 42-45, 50 | `ActorBehaviorCompanionOrRoute`, `...43CompanionOrRoute` | the lords | in slot `$e2`, fight beside the player (10.3) |
| 46 | `ActorBehavior46` | blob 86 | turns into type `$27` once `$d639` bit 1 (talk flag 15) is set |

**13.1 The gremlin** approaches within 20 half-cells; within 2 of a player it takes one item `$20` (soup), or 4 coins
when the player has none (stopping at 0), plays sound 3 and then runs away for a while (its `$cf` counter).

### 6.4 Large monsters

Types 20, 23, 24, 30 (frog) and 43 are built of several part actors in a ring (`SpawnActorParts`, 1:`$7391`; shapes
in ENGINE 6). The whole body moves together or not at all, retrying with the direction turned by 1 and 2 steps
either way. A missile that touches any part hits the head (`FindLiveSegment`), every part flashes, and when the head
dies every part is destroyed (`DestroyObject`).

### 6.5 Quakes and freezes

`QuakeStunActors` (2:`$6c17`) shakes the screen, plays sound `$36`, and stuns every object in use that is not part of a
large monster (`$ce` bit 7 clear), players included (`$cb` low nibble `$0f`, `$ce` bit 1). It is set off by behaviour 32's stomp, by kind-2 action `$24` (9.6) and
sometimes by an emitter (9.5). The game-over scene waits until a running shake ends (`HandlePlayerDeath`).

### 6.6 Townsfolk

Most people use route scripts (behaviour 37): `CopySpecialTalkText` (3:`$5c7c`) finds a script for (actor type, area)
in the table at 3:`$6a15`; without one the actor turns into type `$57` and just stands (ENGINE 6). A scripted person
stops while being talked to. Townsfolk are on the monsters' opposite side, so monsters attack them, and the players'
missiles can hit them (5.6). Whether they can die depends on their resistance bytes, which are ROM data.

### 6.7 Spawning and respawning

An area's actors are made when it is entered (`SetUpAreaEntries`, 1:`$6ba4`): kind-1 entries, 1 + (field >> 1)
actors each, placed around the entry; entries with byte 2 bit 7 wait for an event (FORMATS 8). Because only the
previous area is kept (11.4), monsters killed elsewhere are back on the next visit **(inferred)**. Conditions on
talk flags hide or show entries (FORMATS 9 "Conditions").

On the overworld, 26 monsters roam. Their positions are written back when the player leaves the overworld
(`SaveOverworldActors`, 3:`$5dfb`, checked in the emulator) and saved with the game (`$d660`).

---

## 7. Items and magic

### 7.1 The inventory

Seventeen item slots at `$d600` with BCD counts at `$d620`, plus an eighteenth slot (`$d611`) that holds item `$5f`
from the start (1.1). The panel shows 18 slots in a 6 x 3 grid (`OpenInventory`, 2:`$493b`). Armour is kept apart in
`$d616` (5.4). In the panel B and A equip the item under the cursor to that button, and Select drops it on the floor
when an item slot is free, the cell is floor and fewer than `$23` metatiles are on screen
(`InventoryHandleInput`, 2:`$46f1`; ENGINE 13).

A stack holds up to 99. When the item is already carried at 99, `PickUpItem` looks for an empty slot instead; when
none is left the item stays on the floor. The consumables `$22`-`$25` are always taken, even with a full inventory,
because they never take a slot.

**Items lost on entering any area** (`ClearTempInventory`, 1:`$6b85`, run by `SetUpAreaEntries`): `$26` (heart key),
`$27`, `$28` (keys), `$3d` (hammer) and `$41` (boots). Keys and these two tools only work in the area where they
were found.

An item made on the floor cannot be picked up until its own timer (`$c7xx`, 20 at area load, 12 when an event makes
it) has run out (`PickUpItem`). Item `$5e` can never be picked up.

### 7.2 Pickups and consumables

`PickUpItem` (1:`$65ef`), when a player ends a step on an item cell:

| Item | Name | Effect |
|---|---|---|
| `$22` | heart | health +8, capped at the maximum, sound `$10` |
| `$23` | star | magic +8, capped at the maximum, sound `$16` |
| `$24` | coin | coins +1 (BCD, capped at 99), sound `$0f` |
| `$25` | gem | coins +5 (capped at 99), sound `$0f` |
| `$29`-`$2c` | armour | worn if better than the current armour (5.4) |
| anything else | | added to the inventory (count +1) |

ENGINE 9 says the star gives "+8 to a second stat"; the code adds to `wMagic` and caps at `wMaxMagic` (18).

**From the inventory** (`UseConsumable`, 2:`$46a8`): `$20` (soup) sets health to the maximum (sound `$1a`), `$21`
(potion) sets magic to the maximum (sound `$1b`); one is used up. The keys `$26`-`$28` do nothing there.

When the last item cell of an area is picked up, game event `$f9` fires (FORMATS 3).

### 7.3 Magic items

Magic is spent in bars of 8 (`HasMagicForCost`, 0:`$2955`). The test is **magic + 7 >= cost**, so an 8-point spell
works with 1 point left, and `SpendMagic` (0:`$296e`) then leaves 0 instead of going negative. Most of these items have no
name in `objects.csv`, so they are named by number:

| Item | Routine | Cost | Effect |
|---|---|---|---|
| `$3b` (goblet) | `UseItem3bHeal` (0:`$2a2d`) | 8 magic | health +8, capped |
| `$40` | `UseItem40SummonActor31` (0:`$298b`) | 8 magic | puts actor type `$31` on the free square ahead |
| `$41` (boots) | `UseItem41` (0:`$2a0a`) | 8 magic and one `$41` | sets the player's `$cb` bit 5 (an effect counted down by `TickEffectTimers`) |
| `$3a` (ring), `$43`, `$44` | `UseItemSummonActor` (0:`$2a55`) | 16, 8, 24 magic and one item | puts actor type `$36`, `$35`, `$37` at the player |
| `$39` | `UseItem39FreezeObjects` (0:`$2aaf`) | 24 magic | freezes every other object (`$ce` bits 1-4) |
| `$3c` (bugle) | `UseItem3c` (0:`$2add`) | 32 magic and one item | clears `$c5` bit 7 on every object (no more monster side) and fires game event 8 |
| `$46` | `UseItem46` (0:`$2b0f`) | 24 magic (only when a bit of `$cf0b` is clear) | keeps the player's `$c8` byte + 1 and sets `$c8` to `$ff`, the fastest speed byte (2.4) **(inferred:** what restores it was not read**)** |
| `$48` | `UseItem48ToggleActor4b` (0:`$2889`) | 32 magic | puts or removes actor type `$4b` on the square ahead |
| `$3d` (hammer) | `UseItem3dOnCell4d` (0:`$28f0`) | one `$3d` | turns cell `$4d` ahead into floor, with an explosion |
| `$3f` (cheese) | `UseItem3fDropItem3e` (0:`$2b3a`) | one `$3f` | leaves item `$3e` on the floor under the player, when `$cf09` bit 7 is set and not on the overworld |
| `$36`, `$37` | `FireWeapon` | 1 magic per shot | weapons (5.2) |

What each summoned actor does depends on its behaviour (ROM data). Clearing the monster side with `$3c` makes
monsters stop counting as monsters, so they no longer look for the players (`ActorFindNearestEnemy` uses that bit)
**(inferred)**. The lure: bank 0 sets a position at `$cf09` that some behaviours head for when within 7 half-cells
(ENGINE 6); it was never reached in play, and how item `$3f`/`$3e` connects to it is open (18).

---

## 8. Money and shops

Coins are one BCD byte, `$d632`: 0 to 99. Coins and gems cap at 99, and so does the talk's add-coins command
(notes-c2 2).

**Buying**: a shop item is an ordinary kind-0 item whose 4-bit field is not 0. When a player steps on it,
`PickUpItem` looks up the price at 1:`$40a0` + (field - 1), refuses the item when the coins are fewer, and otherwise
takes the price (BCD) and gives the item. The signs beside the goods are separate kind-2 price tags; FORMATS 9 lists
what they show (5, 10, 15, 25, 35, 50, 60, 7 and 1 coins). That the table at 1:`$40a0` holds the same prices is
**(inferred)**: the table is ROM data. Talk can also take money (`$f5` pay) and test for it (`$f6`), FORMATS 10.

**Losing money**: the gremlin takes 4 coins at a time when you carry no soup (6.3).

---

## 9. Cells, puzzles and traps

The data side of all of this (event records, triggers, kind-2 actions) is FORMATS 3 and 9; ENGINE 8 and 9 have the
routines. The rules a player meets:

### 9.1 Triggers and events

- **Walking onto** a cell fires that cell's value as a trigger (`FireCellTrigger`), not on the overworld.
  **Walking into** a blocked cell fires it too (`IsBlocked`, 4.2). Event cells `$d5`-`$ee` are drawn disguised as
  ordinary cells (list 4).
- Every event record with that trigger runs: make an entry (an item, monsters or an action), or turn every cell of
  one value into another (FORMATS 3).
- **Chests**: when a trigger made an item on a chest-like cell (`$46`, `$47`, `$4f`, `$67`, `$a9`), the cell opens
  first. So a chest opens by walking into it (FORMATS 9, seen for several items).
- The same trigger fires at most once per 16 frames per player (`CheckTriggerFiredRecently`, 0:`$1ec6`), then again.
  Action `$29` re-arms everything at once.
- **Game events** `$f0`+n come from the game itself: `$f7` when something moves onto cell `$11` or `$76`-`$78`
  (`ApplyCellEffects`), `$f8` when the last counted monster is gone, `$f9` when the last item is picked up, `$fa` at
  the end of the cell countdown (9.2), `$fb` when a pushed block lands on an event cell (9.3), `$f0`-`$f6` from
  cutscenes and from the eight event timers, `$f8`+ list in FORMATS 3.

### 9.2 Bumping into cells

`BumpCell` (0:`$1fbd`), not on the overworld:

- **Swinging doors and switches**: `$61`/`$62`, `$63`/`$64`, `$18`/`$19` and `$37`/`$38` toggle into each other,
  with sound `$20` and the 16-frame trigger limit.
- **Locked doors** `$43`, `$44`, `$45` open with one of item `$26`, `$27`, `$28` (the door number minus `$1d`): the
  key is used up, the door becomes `$41`, the room behind is uncovered (11.3), sound `$18`. Only players open doors.
- **A wall map**: cell `$4e` bumped by a player shows the area map (scene 2: the area one pixel per half-cell; in
  area `$5f` a drawing of Britannia with a marker for each shrine flag still clear; ENGINE 13, seen).
- **Cell `$5b`** starts a countdown of `$80` (sound `$8e`): cells `$da`-`$dc` animate, and at 0 game event `$fa`
  fires (`UpdateEventTimers`, 1:`$789c`).

### 9.3 Cells that act when entered

`ApplyCellEffects` (0:`$20b0`), at the end of every step, for every cell the object covers:

| Cell | Effect |
|---|---|
| items `$ef`+ | picked up (7.2) |
| `$42` | pressed: becomes `$41`, sound `$19` (missiles press it too) |
| `$b0` | **burns**: 8 damage to anything that ends a step on it; a player carrying item `$45` (in the inventory or on a button) takes 1 |
| `$b5` | slows a player or the companion to half pace for the step (2.4) |
| `$c9`-`$d4` | the twelve **arrow cells**: the object is carried along (`$c0` bit 4, `PushObjectsOnArrowCells`, 3:`$670c`); ice or conveyor is not checked |
| `$68`-`$6b` | arrows: the object jumps past up to 4 of them to a free square (`UseArrowCells`, 0:`$3bfb`, not seen) |
| `$66` | teleport to the nearest other free `$66` cell, only when standing exactly on the cell (`UseTeleportCells`, 0:`$3c75`, not seen) |
| `$11`, `$76`-`$78` | game event `$f7` |

**Pushing blocks**: cells `$35`, `$36`, `$46`, `$4d` ahead of a mover are pushed on when the floor beyond is free and
nothing stands on it (sound `$11`); a pushed event cell landing on another event cell fires `$fb` (`TryPushBlock`, 1:`$7e26`).
Not on the overworld. Lane C3 could not push one in the emulator (notes-c3 3), so this is read only.

**Breakable cells** (missiles, `TestMissileStep`): `$94`/`$95` change, webs `$5e`/`$5f` blow up into floor, `$42`
becomes `$41`.

### 9.4 Traps

- **Missile traps** (kind-2 actions `$60`+): an event shoots a missile from a square, in one of eight directions,
  along a path of up to four turns (FORMATS 9; seen in area `$26`: eight arrows from eight directions).
- **Wall heads** (actions `$22`/`$23`, once per area): the stone heads change look, push the block in front, and
  each fires missile `$1e` (seen in areas `$1d` and `$47`; ENGINE 8).
- **Emitters**: every cell `$72` of an area may, by chance each frame, fire a ring of 8 missiles, sometimes with a
  quake (`UpdateEmitters`, 2:`$6d05`).
- **Webs** are laid by spiders (6.3) and block movement (4.2).

### 9.5 Switches, timers, chance

- **Switches**: 8 bits per area (`wSwitchBits`, `$c748`), set and cleared by actions `$10`-`$1f`. A set switch n
  also stops event timer n.
- **Event timers**: eight timers (`$c740`-`$c747`), one stepped per frame, fire game event n when they overflow
  (`UpdateEventTimers`). How fast each runs depends on the area's data.
- **Chance**: actions `$2b`-`$2d` make the next entry one time in four, one in two, or the next or the one after.
- **Conditions**: an entry can be shown only while a talk flag is clear (or set), FORMATS 9.

### 9.6 Other actions

`$20` removes every monster; `$24` the quake (6.5); `$25`/`$26` set a bit of the next actor; `$2a` marks a square for
behaviour 40; `$2e` uncovers the room at its square; `$40`-`$4f` make a sign or book speak; `$50`-`$5f` play a sound
(the piano is `$58`). FORMATS 9 has the table, and action `$2f` (43 entries, no handler) is open there.

---

## 10. Talk, flags and the quest

### 10.1 Talking

A conversation opens when a player and a speaker meet (the speaker id is the actor type + 1, FORMATS 10) or when a
sign or book action runs. The text can test and change the game state (FORMATS 10 and ENGINE 18 list the commands):

- **flags** (set, clear, test), **items** (has, give, take), **coins** (at least, pay, add), **the speaker's square**,
  menus, a random branch, and running a trigger (`$ee`, so talk can open doors or make things);
- `$ed` actions: restart the game (1, Lord British's "Quit for now", notes-c2 2), raise a stat (3-5, 2.3), page
  break, a bit of the speaker, set the speaker's sprite, silence, **refill magic** (`$0c`), and the Black Knight test
  (`$0d`, 10.4).

The texts themselves are not in `src/` (the ROM is not in the repo); `tools/rov2_text.py` prints them from a ROM.

### 10.2 Flags

Flag *n* is a bit of `$d638`-`$d63c` (FORMATS 9 and 10: bit `$80` >> ((*n* - 1) & 7) of `$d638` + (*n* - 1) div 8).
The map's conditions and the talk share them. Several flag bytes double as the engine's own state:

| Byte | Flags | What the code reads there |
|---|---|---|
| `$d638` | 1-8 | the eight lords: set while one is being escorted (10.3); cleared on entering an area without a companion in slot `$e2` (`SetUpAreaEntries`, unless `$ffb3` is set) |
| `$d639` | 9-16 | bit 7 (flag 9): the return from the trip of 11.5; bit 6 (10): the overworld patch (11.6); bit 5 (11): re-enter the area (11.5); bit 4 (12): cleared on every area load; bits 3 and 2 (13, 14): changed by killing type 25 in area `$1d` (5.7); bit 2 starts set; bit 1 (15): turns blob 86 into type `$27` (6.3) |
| `$d63a` | 17-24 | all eight set = the Black Knight is vanquished (`$ed $0d`, 10.4) |
| `$d63b` | 25-32 | bit 2 (flag 30): the final celebration has played |
| `$d63c` | 33-40 | bits 6-1 (flags 34-39): story cutscenes still to play (10.4) |

The area map in area `$5f` marks shrines by flags of `$d638`, `$d63a` and `$d63c` (notes-c4 5); which flag is which
shrine is open.

### 10.3 Rescuing the lords

Read in several places; the story is **(inferred)** from how they fit:

- Each town's lord has an actor type that the conditions hide until his flag is set (FORMATS 9: Lord Tholden, type
  92, appears in Britain only with flag 1).
- `TalkEscortHook` (5:`$44ca`): when a talk ends with one of flags 1-8 set and slot `$e2` free, the speaker is moved
  into slot `$e2`, the companion slot. Companions follow the player through warps (`PlaceCompanionsNearObject`) and
  fight beside them (behaviours 42-45, 50).
- `CheckStoryEvents` (0:`$3e34`): standing in a town whose lord's flag is set plays the **celebration** (scene 0).
  The pairs, from bit 7 down: flag 1 Britain (`$0b`), 2 Trinsic (`$0d`), 3 Yew (`$13`), 4 Minoc (`$16`), 5 Moonglow
  (`$17`), 6 Jhelom (`$12`), 7 Skara Brae (`$15`), 8 New Magincia (`$14`) (town names from FORMATS 10).
- After the picture (2:`$5072`): +1000 score, the companion in `$e2` is removed, and a talk opens with the lord of the
  highest set flag (`FollowerActorTypes`, 0:`$3fd9`: types 92, 95, 105, 115, 98, 106, 110, 101) in the fake area
  `$fe`.
- On the next area load without a companion, `$d638` is cleared, which ends the celebration's condition.

### 10.4 Story and the end

- **Cutscenes** play when the count of visited areas reaches 9, 18, 27, 36, 45 and 56 (`CheckStoryProgress`,
  3:`$63d1`; FORMATS 11; checked with 16 visited bits). They tell the story of the Black Knight's trolls and the
  kidnapped mayors (FORMATS 11 "Scenes"). The count is skipped when `$ffb3` is set or scenes are off.
- **The end** (**inferred** from `CheckStoryEvents` and the talk command `$ed $0d`): once all flags 17-24 are set,
  talking to speaker `$58` (Lord British, type 87) plays the celebration once more and sets flag 30; the talk that
  follows uses type 87 again. Lord British's own text tests the flags with `$ed $0d` ("vanquished the Black Knight",
  notes-c2 2).

---

## 11. The world

### 11.1 Britannia and the places

184 areas: the overworld is nine sections of one 69 x 69 torus with 24 entrances; the rest are towns, castles,
caverns and the rooms between them. FORMATS 1, 6 and 7 have the layout, the entrances, the cavern names and the
places; the town names are from the talk (FORMATS 10). The UltimaCartographer module draws them all.

### 11.2 Warps

Ladders, stairs and doors are kind-3 entries. FORMATS 6 has where each lands (all 333 checked in the emulator).
Some warps play a cutscene first (HANDOFF: `$6a` to `$6d` shows "The Cavern of Pride"). Warp cells play their own
sound (`PlayWarpCellSound`): cell `$2b` also flashes the screen (scene 5).

### 11.3 Rooms

Inside a town, the houses are hidden until entered: `BuildRoomBitmap` (2:`$4507`) marks every cell but doors and a
few others, and stepping into a marked region uncovers it (`FloodClearRoom`, 2:`$449d`). Objects in a covered room
are hidden (`$c0` bit 7) and cannot attack (6.1). Checked in area `$26` (ENGINE 12).

### 11.4 Memory of areas

`SwapOrSaveAreaState` (3:`$5ce3`): returning to the area you just left swaps the whole saved state back (map,
objects, lists), so it is exactly as left. Any other area is loaded fresh from the ROM: items, monsters and opened
doors are as in the data again **(inferred:** read in the code, not watched over several areas**)**. Flags and the
visited bits are the only lasting record.

### 11.5 Special journeys

- **Return to the castle**: equipping item `$5f` from the inventory (2:`$4801`) sets `$c262` to 1 or 2 by the button.
  2 loads area `$5e` with the players at (30, 18) and (30, 20) and saves; 1 sets `$d639` bit 5, and
  `ReenterAreaOnFlag` (0:`$3eed`) restarts the current area with the players back at the squares where they
  arrived (on the overworld and in areas `$19`/`$1a`: area 3 at half-cells (43, 65), near the castle gate of
  FORMATS 1) (`ReturnToCastle`, 0:`$276b`).
- **The whirlpool**: a player in the boat state (12.2) whose contact is handled (`wContactSlot`) plays scene 3
  (ships sucked in, seen) and is put on the overworld at half-cells (69, 51) (`HandleWhirlpool`, 0:`$3d4f`).
- **The trip from type 27** (behaviour 35): when a player comes within 3 half-cells, the game saves the area and
  the positions, ends any boat state, and enters area `$1a` (or `$19` when a player was in the boat state). When
  `$d639` bit 7 is set later, it returns to the saved area and squares and turns the type-27 actor into type 47
  (`$cd` = `$30`) (`HandleWhirlpool`, second half). What areas `$19`/`$1a` are in the story is open; they use outdoor
  graphics (FORMATS 4) and are reached by no warp (FORMATS 7).

### 11.6 The overworld patch

When `$d639` bit 6 (flag 10) is set, `PatchOverworldCells` (3:`$5e93`) writes rows of cells `$52`, `$2e`, `$2d` into
sections 0, 1, 3 and 4 on every load, and `IsBlocked` opens the matching half-cells (4.2). What it shows on the map
(a bridge or a path **(inferred)**) was not checked.

---

## 12. Death, the boat state, saving

### 12.1 Death

When a player's hit points reach 0, `DestroyObject` calls `HandlePlayerDeath` (0:`$36ab`):

1. Players in the boat state leave it first.
2. In single play with fewer than 50 visited areas (by `CountVisitedAreas`, 16), the assist level doubles plus one
   (13).
3. Open panels close; the game waits for a running quake to end.
4. Scene 1, the game-over picture (skull and stars, song `$8f`, seen).
5. On a button, `StartTalkAfterScene` (2:`$578b`) opens a talk with speaker `$58` (Lord British) in the fake area
   `$ff` (`wPrevArea` = `$fb`).
6. The player's health and magic are set to their maximums (`RestorePlayerHealthAndMagic`, 0:`$0a6c`).

Nothing in the code moves the player, takes items or coins, or reloads the save on death **(inferred** from the
routines above**)**. The talk's text can: it may offer to quit (`$ed 1` restarts the game), and its commands could
take items or coins. The text is not in `src/`, so what Lord British says or does after a death is open (18).

### 12.2 The "ghost" state, probably a boat

The code and its notes call it a ghost (`CheckGhostContact`, 0:`$1b6f`; `RevivePlayer`, 1:`$7d76`). What it does:

- A player moving straight into an actor of type 47 (`$cd` = `$30`) takes that state: the touched actor is removed,
  the player's B and A items are saved (`$c9b5`) and replaced by items `$5c` and `$5d`, the sprite becomes `$1c`,
  `$cb` bit 6 is set, sound `$88`; a companion in slot `$e2` is removed. Type 49 (`$cd` = `$32`) only lets the move
  go ahead.
- Item `$5d` shoots (8 damage, 5.2). Item `$5c`, when the player is not moving, calls `RevivePlayer`: the champion's
  sprite and the saved items come back, and **an actor of type 47 is put on the player's square**.
- Death, the castle return and the whirlpool trip end the state first; the whirlpool acts only on an object whose
  sprite is `$1c` (11.5).

`actors.csv` names type 47 "boat, uncertain" (and 72 "boat"), and scene 3 shows ships sucked into the whirlpool
(ENGINE 13). So the state is most likely **boarding and leaving a boat**, with `$5d` its gun **(inferred)**. Whether
the boat sails on water (the walkability rules of 4.2 do not read `$cb` bit 6) is open (18).

### 12.3 Saving

- **When**: after every warp, edge crossing and castle return (`CallSaveGame`, 0:`$0a33`), and when a new game
  starts. Not in areas with flag bit 3 (`$19`, `$1a`).
- **What** (`SaveGame`, 2:`$43e1`): marks the area visited, stores the position, the area and the hit points, then
  **reloads the old save first** so the high scores and visited bits survive, copies the live block over it, and
  copies the 26 overworld monsters. The block `$d600`-`$d6fd` (ENGINE 14 has the layout) goes to the cartridge's
  4-bit RAM with two checksums (`SaveGameToRam`, 2:`$60d7`).
- **Continue** fails when either checksum is wrong (`LoadSaveRam`, 2:`$609c`).
- There is one save slot; starting a new game asks to erase it (1.1).

Not saved: the assist level (13), the area state of 11.4, live monsters other than the 26 overworld ones.

---

## 13. Difficulty: the assist level

The difficulty becomes the starting value of the **assist level** `wActorAggression` (`$cf42`): Easy 3, Medium 1,
Hard 0. It changes during play:

- each death in single play, while fewer than 50 areas are counted as visited: doubled plus one, up to `$ff`
  (`HandlePlayerDeath`);
- every third area load: halved, but not below the chosen difficulty (`DecayAssistLevel`, 3:`$5ebf`);
- a new game or Continue: reset to the chosen difficulty.

So it is always 2^k - 1, with k bits set. **What it does**:

- **Monsters attack less.** `ActorCannotAttack` (1:`$4ac5`) checks one bit of the actor random byte `wActorRng`
  (`$cf40`, a running sum of the frame's random byte) per set bit of the level, and forbids the attack when any of
  those bits is 1. With k bits, an attack is allowed about 1 time in 2^k: always on Hard, 1 in 2 on Medium, 1 in 4 on
  Easy, and half as often again after each death **(inferred:** assumes the bits are evenly random**)**.
- **Players cannot hurt each other** while it is not 0 (5.6).

In link play the level is the higher of the two players' difficulties and does not change on death (16).

---

## 14. Random numbers

`NextRandom` (0:`$04fd`) is a 32-bit shift register at `$ff9f`-`$ffa2`, seeded with `$93 $b7 $0d $d4` at power-on
(`BootInitAndTitle`). Each call shifts it right by one bit and returns the lowest byte from before the shift. When a 1
bit falls out it **adds** constants: `$b4` to `$ff9f`, `$8b` (plus carry) to `$ffa0`, `$d4` to `$ffa2` and `$0d` (plus
the carry of that add) to `$ffa1`. The routine's comment and ENGINE 3 say it XORs `$0db48bb4` into the top; the
instructions are `add`/`adc` (18).

Where randomness comes from in play:

- `EndFrame` (0:`$1025`) draws one value per frame into `hFrameRandom`.
- `RunActorBehavior` adds `hFrameRandom` into `wActorRng` and steps the generator again for every actor, so each
  behaviour starts with a new random byte (ENGINE 6).
- Direct calls: sliding order (4.2), loot (5.7), the 1-in-2 miss (5.2), the gremlin, the wisp, emitters, chance
  actions, the boat gun's speed.

The seed is fixed, but the generator is stepped every frame and by every actor, so outcomes depend on timing and on
how many actors are about **(inferred)**. Cutscenes save and restore the generator (`PlayCutscene`, 6:`$6307`). In
link play both consoles must keep the same sequence; a mismatch soft-resets (`LinkCheckSync`).

---

## 15. Two players (link cable)

Unverified: none of it runs in single play, and nobody ran two consoles (ENGINE 19). From the code:

- Player 2 has its own copy of the `$d6xx` block at `$d680` and plays slot `$e1`; talk is drawn only for player 1
  (FORMATS 10, ENGINE 18).
- The players can hurt each other only with the assist level at 0 (5.6), which in link play is fixed at the higher
  difficulty (13).
- A dead player re-enters through `LinkRespawnViaAreaChange` or `LinkRespawnViaWarp`; if no path fits, the code traps
  into the debug monitor (`DestroyObject`).
- Saving merges the flags of both players (`SaveGame`).

---

## 16. Bugs, quirks and hidden things

- **The test kit.** On the champion cards, holding exactly Start, B and A (`hHeld` = `$0b`) while picking the
  bottom-right card stores champion `$0b` (`SelectChampion`, 2:`$6038`). `InitNewGameState` then gives 14 items (bow,
  staff, crossbow, pendant, `$38`, axe, `$2f`, `$35`, sword, `$31`, fly swatter?, soup, `$40`, `$3e`; `GiveAllItems`,
  2:`$4237`), 99 coins, 72 health and 72 magic, and a speed byte of `$ff`, but sets `wChampion` to 1 for the sprite.
  Read only; not tried.
- **Visited areas are counted 7 bits a byte.** Both `CountVisitedAreas` (0:`$368f`) and `CheckStoryProgress`
  (3:`$63d1`) rotate each byte only 7 times, so the area of each group of 8 whose number ends in binary 111 (`$07`,
  `$0f`, ..., `$b7`) never counts. At most 161 of the 184 areas count. The labels' comment says "7 bits per byte are
  counted"; whether it is intended is not known.
- **The 50-area rule** for the death penalty uses that same count.
- **Effects are dropped while a song plays** unless the forced entry is used (ENGINE 17, probed).
- **The magic test** lets an 8-point item work with 1 point (7.3).
- **Armour id `$27`** would make `ReduceDamageByArmor` loop 255 times; nothing gives `$27` as armour (only
  `$29`-`$2c` are stored), so it cannot happen **(inferred)**.
- **Developer names**: in area `$af` (Origin) six speakers are drawn with first names stored at 5:`$45f1`
  (ENGINE 18).
- **The debug monitor**: impossible states (a bad scene id, a bad cutscene command, an overworld monster that failed
  to spawn, a link respawn with no path) open a "GAMEBOY MONITOR" with a memory editor (ENGINE 19, seen).

---

## 17. Compared with Runes of Virtue

Only from this repo's own documents ([ROV2-START.md](ROV2-START.md) 2, [LESSONS-LEARNED.md](LESSONS-LEARNED.md),
last section); no comparison of rules was made:

- The code was largely rewritten: 1.8% of RoV1's executed code occurs in RoV2, and only 16 routines matched RoV1's by
  shape (save RAM, high scores, BCD, random, link boot), 3 of which do something else here.
- The save RAM format and its two checksums are as in RoV1 (notes-c4 2). ENGINE 3 says the random generator is the
  same as RoV1's (but see 14).
- The text format, the graphics of people and creatures, and the bank switching are new (ROV2-START 2).

---

## 18. Open questions

1. **The "ghost" state** (12.2): the code, `actors.csv` and the whirlpool point to a boat, while ENGINE 10, the
   labels (`CheckGhostContact`, `RevivePlayer`) and notes-c5 3 call it a ghost. Check in the emulator what touching
   type 47 shows, and whether the player can then cross water.
2. **What happens after a death** (12.1): the talk with speaker `$58` in area `$ff` decides it; read it with
   `tools/rov2_text.py`.
3. **`NextRandom`** (14): the code adds the constant bytes, the comment and ENGINE 3 say XOR, and ENGINE 3 says it
   matches RoV1's. Compare the instructions with rov1's `Random`.
4. **Armour** (5.4): ENGINE 10 says "1/8 per armour level"; the code stops (item - `$27`)/8, so 2/8 for leather.
5. **The star** (7.2): ENGINE 9 and notes-c3 3 say "+8 to a second stat"; `PickUpItem` adds 8 to magic.
6. **"PickUpItem refuses when the inventory is full"** (ENGINE 9): true except for `$22`-`$25`, which are always
   taken (7.1).
7. **"The starting sword"** (FORMATS 8): champion 0, the one the coverage route picks, starts with item `$32`
   (axe by eye, damage 8), not the sword (`$30`, damage 16). The measured 8 fits `$32`.
8. **The whirlpool**: the `labels.csv` comment of `HandleWhirlpool` says "type `$1c` (whirlpool)", but the code
   compares the contacting object's **sprite** (`$c4`) with `$1c`, the sprite the boat state gives (12.2).
9. **Champion names**: the card-to-number mapping is code; the names per card are from one screenshot (notes-c4 1).
10. **Shields** (5.5): which attack flags block, cost magic or reflect.
11. **The lure and item `$3f`** (7.3): how `$cf09` is set and which behaviours follow it.
12. **Prices** (8): that 1:`$40a0` holds the prices on the signs.
13. **Item names**: every item is known by number; names are by eye (`objects.csv`), and several are "?" or missing
    (`$2b`, `$2e`, `$2f`, `$31`, `$35`, `$38`, `$39`, `$40`, `$43`-`$48`). Item `$45` protects from burning cells (9.3).
    `objects.csv` calls `$2c` (byte 2 `$0c`) a door, while `PickUpItem` and `ReduceDamageByArmor` treat it as the best
    armour.
14. **Flags**: what flags 9-40 mean beyond the engine uses of 10.2, and which flags mark the shrines.
15. **Areas `$19`/`$1a`** and the trip of behaviour 35 (11.5).
16. **The overworld patch** (11.6): what it opens on the map.
17. **Monster friendly fire** (5.6) and whether townsfolk can be killed (6.6): read, not seen.
18. **`$ffb3`**: it suppresses both the story cutscenes and the clearing of the lord flags; its meaning is open.
19. **Uncapped maximums** (2.3): health and magic maxima are raised by 8 with no cap.
20. From the existing docs, still open there: missile kinds and their flight (ENGINE 21), kind-2 actions `$2a`,
    `$2e`, `$2f` and list 6 (FORMATS 3, 9), `$d6c0` (player 2's visited bits or the high scores, ENGINE 14).
