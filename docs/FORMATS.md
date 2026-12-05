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
  cells are identical (all 3,456 of them), and together the sections make one **78×78** map. The game loads one
  section at a time into `wMap` and switches as the player walks (seen in the emulator: walking east from section
  `$00`, `wCurArea` becomes `$01` and `wMap` holds section `$01` exactly). Positions on the overworld (`$c1e0`/`$c2e0`)
  are global, not per section.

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
| 0 | 774 | objects set up at (x, y) by `L_01_6ba4` (byte 2 bit 7 clear: type byte 2 + `$20`) (**open**) |
| 1 | 1,489 | set up by `L_01_7442` with the 4-bit field and byte 2 (**open**) |
| 2 | 567 | **open** |

The overworld sections have no entries of their own: their 24 entrances come from 3:`$69c9` (a count byte `$18`, then
24 entries of kind 3 whose x is just the index 0–23 and byte 2 the destination: Lord British's castle is `$5d`).
Where each entrance sits on the map is **open** (3:`$6a15` is a likely table).

Fields:

| Byte | Bits | What |
|---|---|---|
| 0 | 0–4 | x (cell) |
| 0 | 5–7 | arrival entry, bits 0–2 |
| 1 | 0–4 | y (cell) |
| 1 | 5 | arrival entry, bit 3 |
| 1 | 6–7 | **open** |
| 2 | | destination area |

For a warp, `TakeWarp` loads area byte 2 and places the player using the 4-bit *arrival* field (`$f` is special:
`L_00_19e8`). How *arrival* picks the cell is **open**: it is not simply an index into the destination's entries or
its warps (that reading leads back to the source for only some warps).

## 4. Metatiles

A cell value *v* is drawn as the 16×16 metatile at **15:`$4000` + 64·*v***: four 2bpp tiles in the order top-left,
bottom-left, top-right, bottom-right. The 256 metatiles fill bank 15 exactly. Checked in the emulator: every 16×16
block of the BG map in two areas matched a metatile at a 64-byte boundary of bank 15, and 71 of 72 visible blocks
equal the `wMap` cell under them (the other is an object drawn over the map). When an area loads, only the metatiles
not already in VRAM are copied (seen in the ROM reads).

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
