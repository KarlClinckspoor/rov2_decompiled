# Ultima: Runes of Virtue II (USA): disassembly plan

Goal: a documented, byte-matching rebuild of the ROM, and an extractor that gets every map out of it for
UltimaCartographer. The phases are rov1_decompiled's (its `PLAN.md`); what differs for this ROM is in
`docs/ROV2-START.md` §2 and §4.

| Phase | What | Done when |
|---|---|---|
| 0 | Repo, toolchain, build | `make compare` runs |
| 1 | First disassembly that rebuilds | `make compare` byte-identical (the baseline commit) |
| 2 | Separate code from data | an emulator coverage run of every area agrees with the tracer |
| 3 | Map the engine, maps first | every area decoded and rendered, checked against the emulator's map buffer; `docs/FORMATS.md` |
| 4 | Assets that rebuild | maps, text and graphics editable, `make check` rebuilds every piece |
| 5 | UltimaCartographer | `js/games/rov2/` and its data test, written from `docs/FORMATS.md` |
| 6 | Full documentation | routines named, RAM charted |

Policies: the ROM, `assets/` and `build/` stay out of git; Python that reads the ROM runs with `-I`; unlicensed prior
work gives facts only; `docs/HANDOFF.md` is updated at the end of every phase.
