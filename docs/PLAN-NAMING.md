# Plan: name the routines

Started 2026-12-07, after rov1_decompiled finished the same campaign (19 → 440 of 445 routines named in one session;
`../rov1_decompiled/docs/LESSONS-LEARNED.md`, "The naming campaign"). The card (`docs/progress.svg`) turns a tile
green when its routine has a real name instead of the tracer's `L_bb_aaaa`.

**Result (2026-12-07): 805 of 810 routines named (99.4%)**, in one session with seven Sonnet lanes (C1–C7), two at a
time, each merged after review. The total moved twice, for stated reasons: 819 → 864 when the ported tracer fix
exposed 45 hidden routines, and 864 → 810 when 54 branch tails became local labels (C7: 44, integrator: 10).
The 5 left are not routines: 2:`$45e0` (8 bytes of dead code with no caller) and 3:`$794b`, `$79b6`, `$79ba`,
`$79cd` (talk text after bank 3's code, traced as code because a `dw` table points at it; a `data.csv` range would fix
it). An audit lane (C6) checked 40 earlier names: 37 right, 3 imprecise, 0 wrong. About 100 RAM names were applied.

## 1. What "done" means (as in rov1)

1. A name in `labels.csv` that says what the routine does (`docs/NAMING.md`) and a one-line comment.
2. Evidence: what it reads and writes, who calls it, and for anything not obvious a check in the emulator.
3. Its RAM named as far as the meaning is known (`src/constants.inc`).
4. `make compare`, `make check` and `tools/progress.py --check` pass.

A wrong name is worse than none; unclear routines stay `L_bb_aaaa`.

## 2. Groundwork carried over from rov1 (done 2026-12-07)

- **Tracer fixes** in `tools/gb_dis.py` / `tools/sm83.py`: executed starts after a terminator are routines (45
  routines were hidden: 819 → 864), named local labels don't split scopes and are qualified across scopes, the
  emitter warns about labels not at an instruction start (none), the encoder takes lowercase names and tries exact
  templates first.
- **Tools**: `tools/xref.py` (callers, callees, RAM; `--ram ADDR`; `--order`), `tools/probe.py` (run one routine in
  the emulator and diff the RAM; `--area HEX` teleports, `--hold BTN`, `--force --regs`; caches the post-intro
  state in `build/probe_intro.pkl`), `tools/merge_names.py` (checks and applies lane proposals),
  `tools/emu.py` gained `tick()` (one instruction with LCD timing).
- **`tools/match_rov1.py`**: compares every routine with rov1's 440 named ones (addresses masked). Only 16 match
  (save RAM, high scores, BCD, random, link boot): the sequel's engine is mostly new code, so rov1's names give
  candidates for those 16 only (`names/rov1-matches.csv`); its method carries over, its names mostly don't.

## 3. Lanes (Phase B), two at a time

Workers propose (`names/proposed-<lane>.csv`, `names/notes-<lane>.md`); the integrator merges completed lanes with
`tools/merge_names.py --lanes`, spot-checks ~10% against the code, regenerates, runs the gates and commits. Brief:
`docs/BRIEF-naming.md`. Unnamed routines at the start: bank 0: 295, 1: 195, 2: 176, 3: 32, 4: 50, 5: 36, 6: 37.

| Wave | Lane | Scope |
|---|---|---|
| 1 | C1 core | bank 0's most-called routines and their leaves (xref `--order`), interrupts, LCD/OAM, joypad, bank switching, copy/fill, math, random, map addressing |
| 1 | C2 sound+talk | bank 4 (sound driver) and bank 5 (talk interpreter, FORMATS 10) |
| 2 | C3 actors+events | bank 1: object slots, actor set-up and AI, items, events and actions (FORMATS 3, 8, 9) |
| 2 | C4 screens+areas | banks 2, 3, 6: area loading (FORMATS 1–7), save RAM, high scores, menus/screens, cutscenes |
| 3 | C5 rest of bank 0 | what C1 left: player movement, warps, combat, HUD, inventory |
| 3 | C6 leftovers | everything still unnamed, plus an audit sample of earlier lanes |
