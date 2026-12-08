# Handoff

State of the work, for whoever continues it. Read `docs/ROV2-START.md` first (the brief this repo started from),
then this. Update it at the end of every phase.

## State (2026-12-05)

- **Phases 0–1 done.** `make compare` is byte-identical with RGBDS 1.0; `make check` round-trips with the in-repo
  encoder. `src/` is generated (`make disasm`) from the ROM and the CSV inputs; don't edit it by hand yet.
- **Phase 2 well along.** The tracer follows `rst $08` bank switches, `rst $10` far calls (`farcall Label`), `rst $18`
  / `rst $20` (`sfx` / `sfx_near`, one inline byte), the entry tables (seeds.csv) and runtime coverage: coverage.csv
  is a full run of `tools/coverage.py` over all 184 areas (20,802 instruction starts), and every executed start is
  code in the output. Banks 7–15 still have no traced code.
- **Phase 3: maps and warps done.** `tools/rov2_maps.py` decodes all 184 area records (map, the lists after it) and
  renders them with the bank-15 metatiles; `--links` gives every warp's landing cell and the 24 overworld entrances
  (FORMATS §6), `--verify-links` takes every warp in the emulator, `--places` groups the areas by entrance with the
  game's cavern names (§7). `docs/FORMATS.md` §1–7 is the contract. Objects, people and text are next.
- **Phase 5 well along.** UltimaCartographer has `tools/extract-rov2.mjs`, `js/games/rov2/index.js` (Britannia as
  one 69×69 torus with its 24 entrances, every area, every warp linked to the square it lands on) and
  `tests/rov2-data.test.mjs` (21 checks), on its branch `ccr-cce86520-ur44u1` (local commits, not pushed; `main`
  there also holds the first rov2 commit, unpushed). Checked with Firefox headless (Britannia renders) and a Node
  run of every map's `cell()` (357 links, all to a square inside a listed map).
- The ROM came as `Ultima - Runes of Virtue II (USA).zip` in the repo root (git-ignored); `baserom.gb` is unzipped
  from it.

## Proven facts (all from the ROM and the emulator)

- The brief's §2 holds: rst helpers, vectors, entry tables. Also a bank-6 entry table at 6:`$6000` (3 jumps), a
  bank-1 jump table at 1:`$410c`…, and bank 2's table runs to `$4035` (18 jumps). Far calls: 94 traced, 75 of them
  into entry-table slots; some target bank-0 routines with a data bank (`farcall L_00_0386, 1`), and the tracer maps
  that bank while tracing them.
- Route into play (`tools/coverage.py` `INTRO`): title, Start (New Game), Start (first champion), Start (initials),
  A (Easy), then the intro cutscene with A pressed about once a second; Lord British's castle (area `$5e`) is
  playable at frame 11,790.
- The main loop idles at `IdleLoop` (0:`$1036`, `halt` at `$103e`).
- Teleport: from the idle loop, push `$1036`, push `$c1e0` (L = the player's object slot, which `PlaceOnArrival`
  writes; `$ffab` too), set HL to a fake entry + 1 and PC to `TakeWarp` (0:`$24ce`); entry = ((arrival >> 1) << 5,
  (arrival & 1) << 5, area); `coverage.teleport()` does it. An earlier version pushed the fake entry's address as
  HL, so the position went to object slot `$f1` and every overworld warp seemed to land in section `$00`. The
  warp is injected at the first instruction that reaches `IdleLoop` (`$1036`) or its halt (`$103f`): in busy areas
  (`$45`, `$56`, `$89`, `$8f`, `$92`, `$94`, `$9f`, `$a4`) the loop overruns, finds `$ffa7` ≥ 2 and never halts.
- Some warps play a cutscene first: `$6a` → `$6d` shows "The Cavern of Pride" over a picture and waits for A.
- Maps: `tools/rov2_maps.py --verify` loads every area in the emulator and compares `wMap` the moment `LoadArea`
  finishes the map loop (3:`$6053`): **184 of 184 match cell for cell**, overworld sections included. A few seconds
  later about half the areas differ in 1–7 cells: objects written over kind-0 entries, and animated or moving cells.
- Britannia: sections `$00`–`$08`, 3 a row, 23 cells apart, overlaps identical; the game streams sections (walking
  east from `$00` switches `wCurArea` to `$01` with `wMap` = section `$01`). Player positions are global half-cells.
- Metatiles: cell value v → 15:`$4000` + 64v, tiles TL BL TR BR (matched against the BG map in VRAM).
- Warps are entries of kind 3 (byte 1 bits 6–7), matched against the player's cell at 0:`$2442`. Checked visually:
  in Lord British's castle they sit on the ladders.
- Warp landings (FORMATS §6): *arrival* = byte 0 bits 5–7 << 1 | byte 1 bit 5 (the old doc had the bits the other
  way round, which is why it "wasn't an index"). It is the destination's entry number; 15 keeps the position; into
  Britannia the entrance whose destination is the area left. Britannia wraps at 69; overworld half-cell *h* is cell
  (*h* + 9)/2 mod 69, fixed by a screenshot of the player on Lord British's castle gate.
- The intro cutscene text is plain ASCII in bank 6 (6:`$6a3d` "I'm bored." …).

## Next steps

0. **Naming campaign** (`docs/PLAN-NAMING.md`, started 2026-12-07): rov1's groundwork is ported (tracer fixes,
   `xref`/`probe`/`merge_names`/`match_rov1`). Lanes run two at a time and only write `names/proposed-<lane>.csv`
   and `names/notes-<lane>.md`. Wave 1 (C1 bank-0 core, C2 banks 4–5) is merged with 49 RAM names: 240 of 864
   routines named (27.8%). Waves 2 (C3 bank 1, C4 banks 2/3/6) merged with 37 more RAM names: 640 of 864 (74.1%).
   Running: C5 (the 183 bank-0 routines left) and C6 (leftovers outside bank 0 plus an audit of 40 earlier names;
   its renames come in `names/renames-c6.csv`, applied by hand in labels.csv). Not named on purpose: `$c256`
   (scratch, kept as wFoundFloorCell), `$d6c0` (player 2's visited bits or the high scores?), `wLinkBlockReady`
   and `wBlockedByLink` (unverified). To integrate a lane that
   has **finished**: `python3 -I tools/merge_names.py --lanes c1` (report), review ~10% of its rows against the code,
   `--apply`, then `make disasm && make compare && make check && python3 tools/progress.py`, commit. Then start
   the next wave (C3 bank 1, C4 banks 2/3/6), then C5/C6.
1. **The cutscene script**: format and commands are in FORMATS 11 (from lane C4). What is left: decode each script
   into which area each scene loads and what it shows, and put the 18 unreached areas in the Cartographer under
   their scene. (Old note:) bank 6, from 6:`$6a3d`, plain ASCII with `&` control codes; command `$08` loads an area
   (`6:$66fa`); reading it should place the 18 areas no warp reaches (5 are known scenes: FORMATS 4).
2. **Events** are decoded (FORMATS 3, "Event cells and events"; 9, "Actions"): the lists after the entries are
   disguises, event records (trigger + make entry / replace cells / mark cell / list 6) and list 6. What is left:
   list 6 and the `$ef` operation (`L_01_72b8`); triggers `$fa`–`$fc`; kind-2 actions `$20`, `$22`–`$24`, `$2a`,
   `$2e`; the missiles of each nibble (only `$80` arrows named) and the path table at 1:`$40c0`; the 9 hidden actors
   no event makes (list 6?); the 18 actor types inside walls; non-contact attacks (record byte 4 < `$80`).
   Emulator recipes that work: attack = hold the direction and A together; open a chest or set off a trigger by
   walking into it; the scratchpad scripts `ev.py` / `evstrip.py` are easy to remake from FORMATS 3 (walk into the
   trigger cell, hook 1:`$7279` to see which entries are made, diff the object slots and `wMap`).
3. **Talk commands** `$ed`–`$f1`, `$f8` (FORMATS 10) and what the flags mean (quest state).
4. The open fields in FORMATS §2–3: flags bits 2, 5–7; record byte 1; the 6 bytes after the overworld maps.

## Loose ends

- The 6 bytes after each overworld map, and the lists after the 24 entrances at 3:`$69c9`, are unexplained.
- `refs.csv`, `data.csv`, `ptables.csv` are still empty: data inside code banks is found only by the tracer's
  heuristics.
- The `ld hl, AreaRecordsB` in `FindAreaRecord` serves both chains (bank 8 or 14 is mapped first); the label names
  bank 8's.
