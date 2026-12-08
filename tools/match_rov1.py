#!/usr/bin/env python3
"""Find rov2 routines whose code matches a routine already named in rov1_decompiled (the same engine).

    python3 -I tools/match_rov1.py [--rov1 ../rov1_decompiled] [--min 0.85]

Both repositories' tracers are loaded (each with its own CSV inputs and ROM). Every routine becomes a token
sequence: the opcode bytes, with 8-bit immediates kept and every address, relative jump and far-call operand
masked, so code that only moved (other RAM layout, other ROM addresses) still compares equal. For each unnamed
rov2 routine the best rov1 named routine is reported when the sequences are identical, or similar by at least
--min (difflib ratio, routines of 6 instructions and more).

Writes names/rov1-matches.csv: bank,addr,rov1_name,score,rov1_comment. These are CANDIDATES for the naming lanes,
not names: a lane confirms each one against the rov2 code (same callers' roles, same RAM meaning) before
proposing it, because similar code can serve another purpose in the sequel.
"""
import argparse, csv, difflib, importlib.util, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load_tracer(repo):
    spec = importlib.util.spec_from_file_location(f"gb_dis_{os.path.basename(repo)}", os.path.join(repo, "tools", "gb_dis.py"))
    sys.path.insert(0, os.path.join(repo, "tools"))
    sys.modules.pop("sm83", None)                 # each tracer imports its own encoder
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    sys.path.pop(0)
    rom = mod.Rom(os.path.join(repo, "baserom.gb"))
    rom.trace()
    return mod, rom


def tokens(mod, rom, b, a, size):
    base, start = b * mod.BANK, (0 if b == 0 else mod.BANK)
    out, pc = [], a
    while pc < a + size and (b, pc) in rom.insns:
        n, kind, tgt, tb = rom.insns[(b, pc)]
        o = base + pc - start
        op = rom.data[o]
        if op == 0xCB:
            out.append(("cb", rom.data[o + 1]))
        elif n == 2 and kind not in mod.BRANCH and kind not in ("sfx", "sfx_near"):
            out.append((op, rom.data[o + 1]))      # 8-bit immediate or ldh offset: kept
        else:
            out.append((op,))                       # addresses, jumps, far calls, sound numbers: masked
        pc += n
    return tuple(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rov1", default=os.path.join(os.path.dirname(ROOT), "rov1_decompiled"))
    ap.add_argument("--min", type=float, default=0.85)
    a = ap.parse_args()
    m1, r1 = load_tracer(os.path.abspath(a.rov1))
    m2, r2 = load_tracer(ROOT)
    named1 = []
    for b, ad, size in r1.functions():
        nm = r1.names.get((b, ad))
        if nm and not nm.startswith(("L_", "Unk", "Maybe")):
            named1.append((nm, r1.comments.get((b, ad), ""), tokens(m1, r1, b, ad, size)))
    exact = {}
    for nm, cm, t in named1:
        exact.setdefault(t, []).append((nm, cm))
    rows, n_exact, n_near = [], 0, 0
    for b, ad, size in r2.functions():
        if (b, ad) in r2.names:
            continue
        t = tokens(m2, r2, b, ad, size)
        if len(t) < 3:
            continue
        if t in exact:
            nm = "|".join(x[0] for x in exact[t])
            rows.append((b, f"{ad:04x}", nm, "1.00", exact[t][0][1]))
            n_exact += 1
            continue
        if len(t) < 6:
            continue
        best = (0, None)
        sm = difflib.SequenceMatcher(autojunk=False)
        sm.set_seq2(t)
        for nm, cm, t1 in named1:
            if abs(len(t1) - len(t)) > 0.3 * len(t):
                continue
            sm.set_seq1(t1)
            if sm.real_quick_ratio() < a.min or sm.quick_ratio() < a.min:
                continue
            r = sm.ratio()
            if r > best[0]:
                best = (r, (nm, cm))
        if best[0] >= a.min:
            rows.append((b, f"{ad:04x}", best[1][0], f"{best[0]:.2f}", best[1][1]))
            n_near += 1
    os.makedirs(os.path.join(ROOT, "names"), exist_ok=True)
    with open(os.path.join(ROOT, "names", "rov1-matches.csv"), "w", newline="") as f:
        w = csv.writer(f, quoting=csv.QUOTE_MINIMAL)
        w.writerow(["bank", "addr", "rov1_name", "score", "rov1_comment"])
        w.writerows(rows)
    total = sum(1 for b, ad, _ in r2.functions() if (b, ad) not in r2.names)
    print(f"{n_exact} identical and {n_near} similar (>= {a.min}) of {total} unnamed rov2 routines -> names/rov1-matches.csv")


if __name__ == "__main__":
    main()
