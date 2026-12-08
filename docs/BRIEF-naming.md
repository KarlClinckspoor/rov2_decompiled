# Brief: naming lanes (PLAN-NAMING.md §3)

You are one naming lane. The integrator (the session that started you) merges your proposals, runs the gates and
reviews a sample of your names against the code. **You propose; you do not apply.**

## Goal

Give every routine in your scope a true name and a one-line comment, backed by evidence, plus names for the RAM
you understood. A wrong name is worse than no name: if a routine is still unclear after reading and probing, leave
it unnamed and say why in your notes. Never `Unk…`/`Maybe…` for routines. Breadth matters: aim to cover your whole
scope, spending probes only where reading the code leaves real doubt.

## Read first

1. `docs/NAMING.md` (conventions) and `docs/PLAN-NAMING.md` §1.
2. `docs/FORMATS.md`: the decoded data formats, with routine addresses. Match routines to the format part they
   implement; many routines are already described there by address (e.g. `L_01_726c` runs one event record).
3. `docs/HANDOFF.md` for the state of the project.
4. `names/rov1-matches.csv`: rov2 routines whose code matches a routine named in the first game
   (`../rov1_decompiled`, same tools, read-only). Candidates only: confirm in the rov2 code before proposing.
5. Your lane's section below.

## Commands

```sh
python3 -I tools/xref.py 1:726c          # callers, callees, RAM it touches, and its source
python3 -I tools/xref.py --ram c25a      # every routine that reads/writes a RAM address
python3 -I tools/xref.py --order         # leaves first, most-called first
python3 -I tools/probe.py 0:0400 --area 26 --frames 300          # break when entered normally, diff the RAM
python3 -I tools/probe.py 0:0400 --force --regs de=0a0c          # call it from the main loop's halt
python3 -I tools/probe.py 1:726c --area 26 --hold up --shot      # hold a button while waiting; screenshot
```

The code is in `src/bank_NN.asm` (generated). A probe takes a few seconds (the post-intro state is cached in
`build/probe_intro.pkl`; do not delete it). Area ids, entries and RAM are in FORMATS.

## Rules

- Write ONLY `names/proposed-<lane>.csv`, `names/notes-<lane>.md`, and scratch files under `build/<lane>/`.
- Do NOT edit `labels.csv`, `src/`, `docs/`, the other CSV inputs or the tools. Do NOT run `make`,
  `tools/gb_dis.py --write` or `tools/coverage.py` (they rewrite shared files). Do NOT commit or push.
- Another lane runs at the same time in this working tree: never touch its files, never kill processes by name
  (only a PID you started yourself).
- Run Python with `-I`.
- CSV: header `bank,addr,name,comment`; bank as a decimal number, addr as 4 lowercase hex digits; **always quote
  the comment field** (`"..."`), since comments contain commas. Write the CSV as you go (it is merged only when
  you have finished).
- Names: see NAMING.md. A routine's comment says what it does and its in/out registers when they mean something.
- RAM proposals go in the notes as `DEF wName EQU $addr ; meaning` lines. Name a variable only from two uses, or
  one use plus a probe.
- Local labels in big routines: optional `.camelCase` rows in the CSV.
- A routine that belongs to another lane's scope: propose it anyway and flag it `cross-lane` in the notes.
- Behaviour claims must be read in the code or checked in the emulator; mark anything else `unverified`.

## Output contract

1. `names/proposed-<lane>.csv` as above.
2. `names/notes-<lane>.md`, under 400 lines: how each subsystem works (for a future `docs/ENGINE.md`), RAM
   proposals, evidence for non-obvious names, routines left unnamed and why, open questions.
3. Final message, under 25 lines: counts (named / left unnamed of your scope), the three most important findings,
   anything the integrator must decide.

## Lanes

- **C1 core** (bank 0, about 150 routines): the most-called routines first (`xref.py --order`: `L_00_05b6`,
  `L_00_0336`, `L_00_0400` (half-cells → wMap address), `L_00_032a` (event-cell disguise, FORMATS 3),
  `L_00_0821`, `L_00_03b6`, `L_00_0802`, `L_00_04fd`, `L_00_06f8` …) and their leaves; the interrupt handlers,
  VBlank/LCD/OAM DMA, joypad, the rst helpers' bodies (`FarCall`, `PlaySound`), bank switching, copy/fill,
  arithmetic, random numbers, map/cell addressing, the bank-0 helpers for objects (`L_00_0424` replace cell,
  `L_00_0718`, `L_00_0616` game events, `L_00_1f11`/`L_00_1f1e`/`L_00_1ec6` triggers: FORMATS 3). Leave the
  game-logic routines of bank 0 (player movement, warps, combat, HUD) for a later lane unless they are leaves.
- **C2 sound+talk** (banks 4 and 5, 86 routines): bank 4 is the sound driver (`PlaySound` → 4:`$4003`): entry
  points, per-frame update, channels, notes, envelopes, its tables; probe by calling the entries and watching
  `$FF10`–`$FF3F`. Bank 5 is the talk: the interpreter `L_05_407a` and its commands (FORMATS 10 lists them),
  text drawing, the speaker lookup `L_05_402b`, menus; and whatever else is in bank 5 (rov1-matches says
  5:`$440b` resembles rov1's `PlayMusicSaveRegs`).
- **C3 actors+events** (bank 1, 195 routines): object slots and their arrays (`$c0xx`–`$cfxx`, FORMATS 5, 8),
  actor set-up (`L_01_7442`, `InitActor`), the behaviour dispatcher `L_01_483d` and the behaviours, items
  (`L_01_75d8`), area-entry set-up (`L_01_6b2e` conditions, `L_01_6cad`…), events (`L_01_726c`, `L_01_7279`,
  `L_01_6f91` actions, `L_01_754c` random placement): FORMATS 3, 8, 9.
- **C4 screens+areas** (banks 2, 3, 6, 245 routines): bank 3 area loading (`LoadArea`, `L_03_5ee0` lists,
  FORMATS 1–7), bank 2 (save RAM, high scores, death, link boot, tile rotation per rov1-matches; menus and
  screens), bank 6 cutscenes (`L_06_66fa` loads an area for a scene; the script interpreter around 6:`$6779`).
- **C5 bank 0 rest** and **C6 leftovers/audit**: later waves; the integrator writes their scope from what is left.
