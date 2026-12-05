# Handoff

State of the work, for whoever continues it. Read `docs/ROV2-START.md` first (the brief this repo started from),
then this. Update it at the end of every phase.

## State (2026-12-05)

- **Phases 0–1 done.** `make compare` is byte-identical with RGBDS 1.0; `make check` round-trips with the in-repo
  encoder. `src/` is generated (`make disasm`) from the ROM and the CSV inputs; don't edit it by hand yet.
- **Phase 2 started.** The tracer follows `rst $08` bank switches, `rst $10` far calls (`farcall Label`), `rst $18`
  / `rst $20` (`sfx` / `sfx_near`, one inline byte), the entry tables (seeds.csv) and runtime coverage
  (coverage.csv from `tools/coverage.py`, a run over all 184 areas).
- **Phase 3 started: the maps are decoded.** `tools/rov2_maps.py` decodes all 184 area records (map + the lists
  after it); `docs/FORMATS.md` §1–4 is the contract. Two areas were checked cell for cell against the emulator's
  map buffer by hand ($5e, $5d); `tools/rov2_maps.py --verify` does it for every area.

## Proven facts (all from the ROM and the emulator)

- The brief's §2 holds: rst helpers, vectors, entry tables. Also a bank-6 entry table at 6:`$6000` (3 jumps),
  and bank 2's table runs to `$4035` (18 jumps). Far calls: 94 traced, 75 of them into entry-table slots; some
  target bank-0 routines with a data bank (`farcall L_00_0386, 1`), and the tracer maps that bank while tracing
  them.
- Route into play (`tools/coverage.py` `INTRO`): title, Start (New Game), Start (first champion), Start
  (initials), A (Easy), then the intro cutscene with A pressed about once a second; Lord British's castle (area
  `$5e`) is playable at frame 11,790. The intro's scripted scenes run through areas too.
- The main loop idles at `IdleLoop` (0:`$1036`, `halt` at `$103e`).
- Teleport: from the idle loop, push `$1036`, push HL, set HL to a fake entry + 1 and PC to `TakeWarp`
  (0:`$24ce`); entry = (arrival << 5, (arrival & 8) << 2, area). No code is written to RAM (a stub at `$dc00` was
  overwritten during the load and crashed the game into a reset).
- Map format, area chains, entry layout and RAM: `docs/FORMATS.md`.
- The intro cutscene text is plain ASCII in bank 6 (6:`$6a3d` "I'm bored." …); Lord British's lines etc. may be the
  same. NPC talk is still to be found.

## Next steps

1. Fold the full coverage run into the tracer (commit coverage.csv); check `gb_dis.py` prints no missed starts.
2. `tools/rov2_maps.py --verify` over all areas; fix whatever differs. The overworld sections `$01`–`$08` report
   `wCurArea` = `$00` after the warp: find out whether the overworld is one area made of nine sections.
3. Metatile graphics: find how a cell value becomes 4 tiles (look at the routine that draws `wMap` into the BG map),
   then render every area to PNG.
4. The open fields in FORMATS §2–3: lists `$c540`, `$c400`, `$c42e`, `$c750`, `$cf38`; entries whose byte 2 is
   `$b8` or more; flags bits 2, 3, 5–7; record byte 1.
5. Text (brief §5 step 7): the cutscene interpreter is in bank 6, in the code just before the script at
   6:`$6a3d` (a chain of `cp $09` … `cp $13` tests for the control bytes); then NPC talk.

## Loose ends

- `refs.csv`, `data.csv`, `ptables.csv` are still empty: data inside code banks is found only by the tracer's
  heuristics. Banks 7–15 have no traced code yet except what far calls reach.
- The `ld hl, AreaRecordsB` in `FindAreaRecord` serves both chains (bank 8 or 14 is mapped first); the label names
  bank 8's.
