# Naming conventions

For `labels.csv` (routines and data), `src/constants.inc` (RAM) and the comments beside them. Taken from
rov1_decompiled's `docs/NAMING.md` (same engine family, same tools), adapted to this game. `docs/PLAN-NAMING.md`
says when a routine counts as named; this file says how the names are written.

## Routines

- `CamelCase` verb phrase: `LoadArea`, `PlaySound`, `WaitVBlank`. The verb comes first.
- Keep the game's own terms (FORMATS.md): area, entry (the 3-byte area list items), actor, item, event, trigger,
  disguise, flag, talk, speaker, cutscene, metatile, the overworld, Britannia.
- Subsystem prefixes where they help reading: `Sound…` (the driver in bank 4), `Talk…`/`Text…` (bank 5),
  `Cutscene…` (bank 6), `Actor…` (objects and their AI), `Event…` (FORMATS 3), `Map…`/`Area…`, `Oam…`/`Lcd…`,
  `Link…` (serial / two-player), `Save…`.
- A name must be backed by evidence: what the routine reads and writes, who calls it, and for anything not
  obvious a check in the emulator (`tools/probe.py`).
- **A wrong name is worse than no name.** If the meaning isn't clear, leave the routine as `L_bb_aaaa`.
  Never `Unk…` or `Maybe…` for a routine.
- Dead code gets a real name (`UnusedFoo`) only if what it does is clear.
- Every named routine gets a one-line comment: what it does, and its in/out registers when they carry meaning
  (`A = actor type`, `HL = wMap address`). The comment may cite FORMATS (`FORMATS 3`).
- Each bank starts with a table of `jp` stubs that other banks call (`L_01_4112: jp L_01_726c`). Name the target
  after what it does (`RunEventRecord`) and its stub `<Target>Entry` (`RunEventRecordEntry`).

## Local labels

- Branch targets inside a routine are generated as `.L_bb_aaaa`. Naming them is optional, welcome in big routines:
  a `labels.csv` row with a `.camelCase` name (RGBDS local label). Names must not repeat within one routine.
  A target reached from another routine is qualified automatically (`Owner.local`).
- Do not rename a local label to a global one: that changes the routine count on the card.

## RAM (`src/constants.inc`)

- `wCamelCase` for WRAM ($C000–$DFFF), `hCamelCase` for HRAM ($FF80–$FFFE), `CONSTANT_CASE` for constants.
- Name a variable from at least two uses, or one use plus an emulator check. Arrays and object fields get their
  extent and stride in the comment (`wObjX EQU $c100 ; x in half-cells, one byte per object slot, $100 stride`).
- Unknown parts of a known structure stay numbers.

## Data labels

- Data blocks keep `D_bb_aaaa` until their format is known, then a `CamelCase` noun (`ActorTypes`).
  `Unk_…` is allowed for data, not for routines.

## Mechanics

- Names go in `labels.csv` (`bank,addr,name,comment`; quote a comment that holds a comma). The tracer refuses
  duplicate names and warns about a label that is not at an instruction start.
- Regenerate with `make disasm`; then `make compare`, `make check` and `python3 tools/progress.py --check` must pass.
- `src/` is generated: never hand-edit it.
