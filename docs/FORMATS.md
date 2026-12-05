# Runes of Virtue II: data formats

Numbered sections, so other repos (UltimaCartographer's extractor) can cite them. Addresses are `bank:addr`. Every
count here is checked by `python3 -I tools/rov2_maps.py` (the decoder) and, for the maps, against the game itself
(`--verify`: each area is loaded in `tools/emu.py` and `wMap` compared as soon as `LoadArea` has decoded it: all 184
areas match cell for cell). What is not yet understood is
marked **open**.

## 1. Areas and where their records are

- There are **184 areas**, numbered `$00`–`$B7`. The current one is `wCurArea` (`$c20b`); the previous one is kept in
  `$c20c`.
- The game enters an area through `L_00_2564` (A = area), which far-calls bank 3's entry 0 (`L_03_5ee0`). Warps go
  through `L_00_24ce` (§3).
- Each area is one **record**: a 2-byte **big-endian** length, then that many bytes. Records are packed one after
  another in two chains (`L_00_0acc`):

  | Areas | Count | Chain starts at | Banks, in order |
  |---|---|---|---|
  | `$00`–`$58` | 89 | 14:`$4000` | 14, 10 |
  | `$59`–`$B7` | 95 | 8:`$4000` | 8, 7 |

  To reach area *n*, skip *n* records (`$59` less for the second chain). When a pointer passes `$7fff` it continues
  at `$4000` of the next bank of the chain (`L_00_0a8c`): bank 14 is followed by bank **10**, any other bank by the
  bank **below** it. A record may cross a bank boundary.
- The record is copied to RAM so that it ends at `$d5c0` (start = `$d5c0` − length, kept in `$cf0e`/`$cf0f`) and
  decoded from there.
- **Britannia** (the overworld) is areas `$00`–`$08`: nine 32×32 sections (flags `$b3`), three to a row in id order,
  each starting **23 cells** after the previous one, so neighbouring sections share 9 columns or rows. The shared
  cells are identical (all 3,456 of them), and the map **wraps**: column 69 is column 0 again, row 69 row 0 (no
  conflicting cell among the 4,761). So Britannia is one **69×69 torus**, section *s* starting at cell (23·(*s* mod 3),
  23·(*s* div 3)). The game loads one section at a time into `wMap` and switches as the player walks (seen in the
  emulator: walking east from section `$00`, `wCurArea` becomes `$01` and `wMap` holds section `$01` exactly).
- Positions on the overworld (`$c1e0`/`$c2e0`) are **global half-cells**, 0–137, and odd when the player stands on a
  cell: cell = ((*h* + 9) div 2) mod 69 in the layout above. Checked in the emulator: leaving Lord British's castle the
  player is at (43, 63), standing on the castle gate, cell (26, 36) (section `$03`, local (26, 13)).
- Walkability on the overworld is a bitmap of half-cells at 3:`$4015`: bit *i* = 144·*y* + *x* (138 of each 144 used),
  most significant bit first (mask table 1:`$4145`); set = blocked (`L_00_1861`).

## 2. The record

| Offset | Size | What |
|---|---|---|
| 0 | 1 | flags (below) |
| 1 | 1 | stored in `$c206` (**open**) |
| 2 | 1 | *P*: palette size |
| 3 | *P* | palette: the cell values the map uses |
| 3 + *P* | … | the map: a bitstream of palette indices, then the lists (§3) |

**Flags** (`L_03_5dcf`, kept in `hAreaFlags` `$ff97` and `$ffb4`):

| Bit | Meaning |
|---|---|
| 0 | 32 cells wide (else 16) |
| 1 | 32 cells high (else 16) |
| 3 | clears `$c209` (**open**) |
| 4 | the lists after the map are not read from the record but from 3:`$69c9`; such records end with 6 more bytes (**open**). 9 areas: `$00`–`$08` |
| 2, 5–7 | **open** |

Sizes: 104 areas are 16×16, 15 are 32×16, 16 are 16×32 and 49 are 32×32.

**The map** is width × height cells, row by row, written to `wMap` (`$d000`) with a stride equal to the width (16
or 32 bytes). Bits are read **most significant first**, starting with the byte after the palette; a new byte is
fetched only when the next bit is needed. Each cell is a prefix code giving a palette index:

| Read | Value | Index |
|---|---|---|
| 2 bits | 0–2 | 0–2 |
| 2 bits = 3, then 3 bits | 0–6 | 3–9 |
| … 3 bits = 7, then 4 bits | 0–14 | 10–24 |
| … 4 bits = 15, then 6 bits | 0–63 | 25–88 |

The cell is `palette[index]`. Every index of every area is inside its palette. The map ends at the byte holding its
last bit; `$c749`/`$c74a` keep where it ended (used when the game reloads the lists without the map).

## 3. The lists after the map

Read by `L_03_5ee0` from the byte after the map, unless flag bit 4 is set. For the other **175 areas** they account
for every byte of the record.

| Order | Size | Copied to | What |
|---|---|---|---|
| 1 | 1 | `$c20d` (bits 0–6) | *N* = bits 0–6: number of entries; bit 7: list 7 is present |
| 2 | 3*N* | `$c300` | entries (below) |
| 3 | 1 | | *M*: bits 0–4 = length of list 4, bits 5–7 = entries of list 6 |
| 4 | *M* & `$1f` | `$c540` (its first 8 bytes also to `$cf38`) | **open** |
| 5 | 1 | | *K*: bits 4–7 = entries of list 5a, bits 0–3 = entries of list 5b |
| 5a | 3 each | `$c400` | **open** |
| 5b | 5 each | `$c42e` | **open** |
| 6 | 2 each | `$c750` | **open** |
| 7 | 1 + ((byte & 7) + 1) | `$cf38` | only when *N* bit 7 is set: a byte, then (byte & 7) + 1 bytes |

**Entries** (`$c300`, 3 bytes): 3,163 in all. Byte 1 bits 6–7 give the **kind**:

| Kind | Count | What |
|---|---|---|
| 3 | 333 | **warp**: the game compares (x, y) with the player's cell (0:`$2442`) and calls `TakeWarp` with byte 2 = destination area. Every warp is inside its area and leads to an area `$00`–`$b7` |
| 0 | 774 | **items and fixtures** on the map, §9 |
| 1 | 1,489 | **actors** (monsters, people, some moving objects), §8 |
| 2 | 567 | **price tags** and invisible spots, §9 |

The overworld sections have no entries of their own: theirs are the 24 **entrances** of 3:`$69c9` (§6).

Fields:

| Byte | Bits | What |
|---|---|---|
| 0 | 0–4 | x (cell) |
| 0 | 5–7 | *arrival*, bits 1–3 |
| 1 | 0–4 | y (cell) |
| 1 | 5 | *arrival*, bit 0 |
| 1 | 6–7 | kind |
| 2 | | destination area (warps) |

*arrival* = (byte 0 >> 5) << 1 | (byte 1 >> 5) & 1 (`TakeWarp`: `and $e0, swap` and `and $20, swap, rrca`). What
it means is in §6.

## 4. Metatiles

A cell value *v* is drawn as the 16×16 metatile at **15:`$4000` + 64·*v***: four 2bpp tiles in the order top-left,
bottom-left, top-right, bottom-right. The 256 metatiles fill bank 15 exactly. Checked in the emulator: every 16×16
block of the BG map in two areas matched a metatile at a 64-byte boundary of bank 15, and 71 of 72 visible blocks
equal the `wMap` cell under them (the other is an object drawn over the map). When an area loads, only the metatiles
not already in VRAM are copied (seen in the ROM reads).

**Outdoor graphics** (`0:$14d4`). When the area flags (kept in `$ffb4`) have bit 3 or 4 set, cells `$11`–`$1e`,
`$2c`–`$30`, `$34`, `$35` and `$3c` are drawn from bank 11 instead, at 11:`$4000` + 64·*n*, with *n* = *v* − `$11`,
*v* − `$1e`, *v* − `$21` or *v* − `$27` for the four groups. With bit 4 (the overworld) *n* is used as is (metatiles
0–`$15`); with bit 3 alone (areas `$19`, `$1a`) *n* + `$16`. So the overworld's mountains, forests and coasts are not
the bank-15 metatiles of the same numbers. Checked in the emulator: all 81 visible blocks of an overworld screen match.
The cutscene script's command `$08` (`6:$66fa`) loads an area with the player at a given position and sets bit 4 for
areas `$6c`, `$8b`, `$8c`, `$ab` and `$ae`, all among the areas no warp reaches (§7): those, at least, are cutscene
scenes.

`python3 -I tools/rov2_maps.py --png DIR` renders every area and the metatile sheet.

## 5. RAM

| Address | What |
|---|---|
| `$c1e0`, `$c2e0` | player x, y in half-cells (8 pixels); objects are arrays with a `$100` stride (`$c1e0 + i`, `$c2e0 + i`, `$c3e0 + i`, …), the player at index 0 |
| `$c20b` | `wCurArea` |
| `$c20c` | the previous area |
| `$c220` | far-call stub (`jp nnnn`; operand at `$c221`/`$c222`, patched by `FarCall`) |
| `$c300` | the area's entries (§3) |
| `$d000` | `wMap`, up to 32×32 cells |
| `$d900` | the previous area's map (swapped back when the game returns to it, `L_03_5ce3`) |
| `$ff8c`, `$ff8d` | buttons held, buttons newly pressed |
| `$ff8e` | `hCurBank`: the mapped ROM bank (`rst $08`) |

## 6. Warps and the overworld entrances

`TakeWarp` (0:`$24ce`) loads the destination area, then places the player:

- ***arrival* = 15**: the player keeps their position, the warp's own cell (`WrapToEdge`, 0:`$19e8`: a coordinate of
  0 would become the far edge and the far edge 0, but no such warp is on an edge). **11 warps**, all between
  floors drawn on the same grid: `$0d`↔`$0e` (4 each way) and `$1b`↔`$1c` land on the stairs back; `$5d` (10, 17) →
  `$5c` has nothing at that cell (one-way).
- **Into an ordinary area**: on the destination's entry number *arrival* (`$c300` + 3·*arrival*), at its (x, y)
  cell (`L_00_22e5`: half-cell = 2·cell). **290 warps**; every *arrival* is inside its destination's list. 240 of them
  land on a warp that leads straight back; most of the others land on kind-2 entries.
- **Into Britannia** (flag bit 4): the game looks for the entrance whose destination is the area being left
  (`L_00_1a23`, after renaming `$2d`→`$29`, `$42`→`$2f`, `$56`→`$43`, `$66`→`$57`, `$a6`→`$88`, `$b3`→`$aa` at
  0:`$2507`: the upper floors of a place leave by its ground-floor entrance) and puts the player at that entrance's
  position. **31 warps**. The one with no entrance (area `$27` at (9, 12)) keeps entrance *arrival*, here entrance 0.
  Which section the warp names does not matter; the section follows from the position.

**Entrances**: 3:`$69c9` is a count byte (`$18`), then 24 entries of kind 3 whose x is the entrance number 0–23 and
byte 2 the destination; then the lists of §3, mostly empty. Their positions are at **1:`$415f`**: a byte count (48),
then (x, y) in global half-cells for each entrance (copied to `$c500`; the player's position is compared with them
at 0:`$23e7`). Converted to cells (§1), every one sits on an entrance tile (a door, cave mouth or shrine), and
entrance 1 (area `$5d`, Lord British's castle) is on the castle gate.

`python3 -I tools/rov2_maps.py --links` lists every entrance and every warp with the cell it lands on;
`--verify-links` takes every warp in the emulator (standing on it, from its own area) and compares where the player is
when the main loop resumes: **all 333 land where this section says**, overworld positions to the half-cell.

## 7. Places and their names

**Cavern names**: 2:`$6f2e` is a list of (area, zero-terminated ASCII name), ended by an area of 0. `L_02_6a2d` looks
up `$ffad` in it and draws the name under a picture: the title scene `LoadArea` starts (far call `L_02_4014`) when the
area is in 3:`$69c0` (the same 8 areas, ended by 0), `$cf35` is set and the player comes from Britannia or area `$6a`.

| Area | Name |
|---|---|
| `$09` | The Cavern of Hatred |
| `$29` | Cavern of Dishonor |
| `$35` | Cavern of Injustice |
| `$2f` | Cave of Selfishness |
| `$43` | The Cavern of Deceit |
| `$57` | Cavern of Cowardice |
| `$6d` | The Cavern of Pride |
| `$88` | Great Stygian Abyss |

No other place names are stored as a table; towns appear only in the cutscene text (bank 6: "in Yew", "in Jhelom",
"in Skara Brae", "Lord British's Castle").

**Places** (`python3 -I tools/rov2_maps.py --places`): the areas grouped by the overworld entrance they belong to. An
area with a warp to Britannia belongs to the entrance the game puts the player on (§6, so the upper floors that
leave by a ground floor's entrance go with it); every other area to the nearest of those by warps, all entrances at
the same distance counting. 157 of the 175 areas outside Britannia are placed:

- each of the 24 entrances has its own areas, the 8 caverns among them;
- area `$11` is shared by entrances 1–9: a 16×16 room with warps to all nine (Lord British's castle and eight
  others);
- areas `$47`, `$4e`–`$55` are shared by entrances 1 and 17: a way between Lord British's castle (`$5d` → `$55`) and
  the Cavern of Deceit (`$56`, which leaves by `$43`'s entrance).

Lord British's castle is entrance 1's place (`$5c`–`$5f`): the intro ends on "Lord British's Castle..." and play
starts in `$5e`. **18 areas** are reached by no warp: `$19 $1a $5a $5b $67 $68 $6b $6c $70 $8a`–`$8e $ab`–`$ae`.
Several appear as byte 2 of kind-1 entries in town areas (`$13` (6, 9) → `$68`, `$14` (4, 20) → `$67`), so
kind 1 may include doors; **open** until kind 1 is decoded.

## 8. Actors (entries of kind 1)

Set up when the area loads (`L_01_6d06` → `L_01_7442`), one entry at a time:

- **byte 2** bit 7 set: skipped here (181 entries; **open**). Otherwise byte 2 is the **actor type** (113 types used,
  0–126).
- the 4-bit field (bits as for *arrival*, §3): bit 0 puts the actor on a **random square** (`L_00_0718`: (x − 16,
  y − 16) added to a cell taken from `$c25a`/`$c25b`, probably the random state; nothing if that falls outside the
  area; 4 entries, two of them at (16, 16), i.e. anywhere); field >> 1, plus 1, is how many to create, at (x, y) and then around it in the order of the offsets at 1:`$419b`
  (9 nibble pairs), skipping blocked cells.
- type *t* has a 12-byte record at **1:`$41f5` + 12·*t*** (`L_00_076e`; the second branch, types `$40` and up,
  continues the same table). `L_01_7339` gets a pointer to byte 1 and copies: byte 1 (plus a frame offset in A) to
  `$c4xx`, the **sprite**; byte 2 to `$c5xx`, byte 3 to `$c8xx`, byte 6 & `$f0` to `$cbxx`, byte 7 to `$ccxx`;
  `$cdxx` = *t* + 1. Byte 0 is not the sprite (it is shared by many types).
- **sprite** *s* is the 16×16 picture at **13:`$4000` + 64·*s***, four tiles in the order of §4, colour 0 clear
  (OBJ size 8×16; *s* + 1 and on are its other frames). Checked: for 109 of 111 types the `$c4xx` seen in the
  emulator is byte 1, the other 2 a later frame of it; and the screen's sprite tiles were found at that address. Objects are slots
  `$e1`–`$ff` of the arrays at `$c0xx`…`$cfxx` (the player is `$e0`; x, y in `$c1xx`, `$c2xx`, half-cells).

Checked in the emulator: for each type, one area with it was entered with the player put next to the entry, and the
actor was found in its slot at the entry's position. 93 types were on screen as a sprite (monsters, townspeople);
18 (types 6, 15, 17, 18, 21, 34, 39, 41, 42, 43, 57, 58, 68, 75, 77, 78, 123, 124) had no sprite and stood inside
walls: probably invisible (traps, triggers or spawners; **open**); 2 (10, 92) were not found. Type 92 is Lord
Tholden, made only once flag 1 is set (a condition, §9).

**Stats** (record bytes; checked in the emulator by standing beside a monster and by hitting it):

- byte 0: the **behaviour**, an index into the jump table that `L_01_483d` calls for every actor each frame.
- byte 7: **hit points** (`$ccxx`): the starting value matched byte 7 for all 13 types measured, and each hit of the
  starting sword took 8. `$7f` is tested specially by some behaviours (probably cannot be killed).
- byte 4 ≥ `$80`: **contact damage** 4 · (low nibble + 1), taken from the player's hit points (`$cce0`, 39 at the
  start): 5 of 5 measured (bat 4; snake, rat, slime 8; tiger 12; spider 20). Below `$80` it equals byte 5 and
  probably names an attack (skeleton, troll, gazer 8, mage 16 measured; **open**).
- byte 11 (`$cexx`): bits 5–7 mark **large** monsters, drawn from several sprites, every second one (the odd ones are
  the next frame), row by row: type 20 is 3×2 sprites (`$e4`, `$e6`, `$e8` / `$ea`, `$ec`, `$ee`), 23 is 1×2, 24 is
  2×2, the frog (30) 2×1 (seen in the emulator from the sprite tiles in VRAM). The shape is not in the record.
- bytes 2, 3, 6 (`$c5xx`, `$c8xx`, `$cbxx`), 8–10: **open**.

Actor names (from the sprites, by eye) are in `actors.csv`; three type numbers there were corrected from the list
they came from and are marked so.

## 9. Items, fixtures and price tags (entries of kinds 0 and 2): observations

Seen in the emulator, one screenshot per byte-2 value with the entry's cell on screen; the code is only partly read.
174 entries (137 of kind 0, 17 of kind 2, and the 20 actors of §8 with byte 2 bit 7 set) lie outside their area's
map, mostly with byte 2 ≥ `$80`: probably kept until an event places them (**open**).

**Kind 0**, byte 2 < `$80` (`L_01_6cad`): an **item**. The map cell is saved in `$c5xx` and replaced by a dynamic
cell `$ef` + *n* (*n* = the object's number from slot `$b0`); `$c4xx` = byte 2 + `$20`, `$c6xx` = the 4-bit field.
The item is drawn as metatile byte 2 + `$20` of **bank 12** (12:`$4000` + 64·(*v* + `$20`), the same layout as §4):
soup, potion, heart, star, coin, gem, keys, armour, weapons… Checked in the emulator: every item entry's cell becomes
an item cell, and the screen square matched the bank-12 metatile on all 256 pixels for every value with a clear view.
(Earlier screenshot sheets showed some values as "nothing on a wall": their boxes were misplaced, and the guess that
`$02` marks secret passages was wrong: `$02` is a heart.) Bank 12 holds the cutscene faces after the items.

**Kind 0, byte 2 `$80`–`$bf`: a hidden item**, item byte 2 & `$7f`, in a chest (cell `$47`) or under the square;
the cell is left as it is. Opening the chest (walking into it from the right side) turns the square into an item
cell holding that item: checked for `$82` (heart), `$83` (star), `$88` (key), `$9e` (item `$1e`). `$80`, `$81` lie on
gravestones in Empath Abbey and did not open by walking into them (**open**). 138 entries.

**Kind 0, byte 2 ≥ `$c0`: an item on a random square** (probably): 201 entries, nearly all at (16, 16), which for
actors (§8) means anywhere. In area `$2d`, whose list holds `$c4`, a coin (item `$04` = byte 2 & `$1f`) appeared on
a free square during play. Killing monsters did not make these appear.

**Kind 2** (`L_01_6d59`): byte 2 `$40`–`$48` is a sign or book that speaks (§10).  byte 2 < `$0f` is a **price tag**, kept in the list at `$c1b0` with its `wMap` address;
the sign drawn shows 5, 10, 15, 25, 35, 50, 60, 7, 1 for byte 2 = 0, 1, 2, 4, 5, 6, 7, 10, 11. Byte 2 `$0f` is
skipped; `$10`–`$1f` (when byte 0 bit 5 is clear) and `$30`–`$39` call `L_01_6f91`.

**Flags** (`L_01_6f91`): with byte 1 bit 5 clear, byte 2 `$30`–`$34` sets, `$35`–`$39` clears and `$3a`–`$3e` tests
bit (byte 0 >> 5) of the byte `$d638` + ((byte 2 & 15) mod 5), the mask being `$80` >> bit. That is flag
*F* = 8·((byte 2 & 15) mod 5) + (byte 0 >> 5) + 1 as the talk numbers them (§10: flag *F* is bit `$80` >> ((*F* − 1)
& 7) of `$d638` + (*F* − 1) >> 3), so the map and the talk share them.

**Conditions** (`L_01_6b2e`, called for every entry of every kind while the area is set up): a kind-2 entry with
byte 1 bit 5 clear and byte 2 `$3a`–`$3e` tests its flag; if the test fails, the **next entry is skipped**. The next
entry is made only while the flag is clear, or while it is set if the area's flags have bit 2. 29 conditions; they
gate 19 actors and 10 kind-2 entries. Example: area `$0b` (Britain) has Lord Tholden (type 92) at (16, 6) only once
flag 1 is set, the flag his rescue sets (Lord British: "[if flag 01] We are glad to see thee again, Lord Tholden");
each town's lord is gated the same way, by flags 1–8.

Most other values show nothing on screen (in water, trees or walls): likely triggers checked during play
(**open**: 309 entries `$49` and up, 100 `$10`–`$1f`, 82 `$20`–`$2f`; following them with the emulator found no actor
walking between them, so they are not paths). The visible ones sit on things to interact with: a piano (`$58`), stone
heads (`$82`, `$a2`), webs (`$23`), a boulder (`$50`), a mushroom (`$d0`).

What each byte-2 value shows (named by eye from the screenshots) is in `objects.csv`: the thing seen, or, for kind
2, what the square is when nothing shows (wall, floor, water…).

## 10. Text

`python3 -I tools/rov2_text.py` prints all the talk (`--dict` the phrase dictionary, `--json OUT` both).

**Characters** (talk): `$01` space, `$02`–`$0b` 0–9, `$0c`–`$25` A–Z, `$26` `.`, `$27` `?`, `$28` `,` (in a speaker's
name, a line break: `L_05_4249`), `$29` `!`, `$2a`–`$43` a–z, `$44` `-`, `$45` `'`. The cutscene script (bank 6, from
`6:$6a3d`) and the cavern titles (§7) are plain ASCII instead, with `$` a line break and `&` + a byte a control code.

**Talk** (bank 5, interpreter `L_05_407a`). 5:`$4616` starts with the **phrase dictionary**: 162 strings ending in
`$00`; byte `$46` + *n* stands for phrase *n*, and phrases may use phrases. The first `$ff` ends it; then one
block per **speaker**: an id byte, the speaker's name up to `$fe` (drawn as the box's title), then records, each an
**area** byte (`$01` = any area) and text, separated by `$fe`; `$ff` ends the speaker. `L_05_402b` looks for the
speaker [`$c9ba`] − 1, then the first record for `wCurArea` or `$01`. 46 speakers.

- The **speaker id is the actor type** (`$c9ba` = `$cdxx` = type + 1): 87 Lord British, 88 Sherry the Mouse, 89
  Chuckles the Jester, 90 Nystul the Wizard, 85 Cooper the Blacksmith…
- **Signs and books** are map spots (kind 2, §9): byte 2 `$40` + *k* is speaker *k* + 1 ("A Sign", 1–3 used), `$48`
  speaker 9 ("A Book").
- In text, bytes < `$46` are characters, `$00` ends a branch, `$ed` and up are **commands** (argument bytes in
  brackets): `$fd`/`$fc` (1) set/clear a flag, `$fb` (1) test a flag, `$fa` then / `$f9` else (skip to the branch's
  `$00` if the test failed / passed; `L_05_4006` keeps count of nesting), `$f8` a test, `$f7` (1) has item, `$f6` (2)
  coins ≥ (two digits, each + 1), `$f5` (2) pay, `$f4` (1) give item, `$f3` (2) add coins, `$f2` (1) take item, `$f1`
  (2) is the speaker at (x, y), `$f0`/`$ef` a menu, `$ee` (2), `$ed` (1) other actions. **Item numbers** are the
  item's bank-12 metatile (§9): `$3f` = byte 2 `$1f` + `$20`, the cheese.

**Town names**, from the talk: area `$0b` Britain, `$0d` Trinsic, `$12` Jhelom, `$13` Yew, `$14` New Magincia, `$15`
Skara Brae, `$16` Minoc, `$17` Moonglow, `$0f` The Lyceum, `$1b` Empath Abbey, `$1e` Serpent's Hold, `$2e` Buccaneer's
Den, `$af` Origin (the signs' "Welcome to…", and each town's lord and people). The game keeps no table of them.
