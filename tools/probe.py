#!/usr/bin/env python3
"""Probe one routine in the headless emulator (PLAN-NAMING.md step A2): break at its entry, run until it
returns, and report the registers and every RAM/IO byte it changed, with the PC of the last writer.

    python3 -I tools/probe.py 1:726c --area 26                # break when an event record runs in area $26
    python3 -I tools/probe.py 0:0400 --force --regs de=0a0c   # force-call from the main loop's halt
    python3 -I tools/probe.py 1:4e5e --shot                   # screenshot after the routine returns

Ported from rov1_decompiled (same engine). Plays the intro route of tools/coverage.py into the game. --area HEX
teleports there with the game's own warp routine (coverage.teleport; --arrive N picks the destination entry), then
waits 60 frames. --poke ADDR=VAL writes RAM before the run (repeatable). --hold BUTTON holds a button while waiting
for a normal entry (e.g. walk into a trigger). Without --force, steps until the routine is entered normally (cap --frames);
with --force, waits for the main loop's halt and calls the routine with the registers from --regs (a,b,c,d,e,h,l
and hl/de/bc as 16-bit), returning to the loop afterwards.

The diff includes interrupt side effects (hVBlankFlag, OAM DMA): the writer PCs tell them apart.
"""
import argparse, os, pickle, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from emu import GB, BTN
from coverage import INTRO, play, teleport

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CALLS = {0xCD, 0xC4, 0xCC, 0xD4, 0xDC}
RETS = {0xC9, 0xC0, 0xC8, 0xD0, 0xD8}
COND = {0xC0: (0x80, False), 0xC8: (0x80, True), 0xD0: (0x10, False), 0xD8: (0x10, True),
        0xC4: (0x80, False), 0xCC: (0x80, True), 0xD4: (0x10, False), 0xDC: (0x10, True)}


def snapshot(gb):
    return dict(wram=bytes(gb.wram), hram=bytes(gb.hram), io=bytes(gb.io),
                oam=bytes(gb.oam), vram=bytes(gb.vram))


def regs(gb):
    return dict(a=gb.a, f=gb.f, b=gb.b, c=gb.c, d=gb.d, e=gb.e, h=gb.h, l=gb.l, sp=gb.sp, pc=gb.pc)


def set_regs(gb, spec):
    for kv in spec.split(","):
        if not kv:
            continue
        k, v = kv.split("=")
        v = int(v, 16)
        if k == "hl":
            gb.h, gb.l = v >> 8, v & 0xFF
        elif k == "de":
            gb.d, gb.e = v >> 8, v & 0xFF
        elif k == "bc":
            gb.b, gb.c = v >> 8, v & 0xFF
        elif k in ("a", "f", "b", "c", "d", "e", "h", "l"):
            setattr(gb, k, v)
        else:
            sys.exit(f"unknown register {k}")


def diff(gb, before, writes):
    """Changed bytes per region; RAM/IO changes carry the last writer PC from the watch log."""
    last = {}
    for pc, addr, val in writes:
        last[addr] = (pc, val)
    out = []
    for name, now in (("wram", bytes(gb.wram)), ("hram", bytes(gb.hram)), ("io", bytes(gb.io))):
        base = {"wram": 0xC000, "hram": 0xFF80, "io": 0xFF00}[name]
        old = before[name]
        for i, (o, n) in enumerate(zip(old, now)):
            if o != n:
                addr = base + i
                w = last.get(addr)
                tag = f"  last writer pc={w[0]:04x}" if w else ""
                out.append(f"[{addr:04x}] {o:02x} -> {n:02x}{tag}")
    for name in ("oam", "vram"):
        n = sum(1 for o, x in zip(before[name], getattr(gb, name)) if o != x)
        if n:
            out.append(f"{name}: {n} bytes changed")
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("target", help="bank:addr of the routine")
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.gb"))
    ap.add_argument("--area", help="area id (hex) to teleport to before probing (e.g. 26)")
    ap.add_argument("--arrive", type=int, default=0, help="the destination entry to arrive on (with --area)")
    ap.add_argument("--hold", help="button held while waiting for a normal entry (up, down, left, right, a, b)")
    ap.add_argument("--poke", action="append", default=[], help="ADDR=VAL written before the run")
    ap.add_argument("--regs", default="", help="register values at entry, e.g. a=32,hl=c600")
    ap.add_argument("--force", action="store_true", help="force-call from the main loop's halt")
    ap.add_argument("--frames", type=int, default=1200, help="cap on frames waited for a normal entry")
    ap.add_argument("--steps", type=int, default=4000000, help="cap on steps inside the routine")
    ap.add_argument("--shot", action="store_true", help="screenshot after return (build/shots/probe.png)")
    a = ap.parse_args()
    tb, ta = a.target.split(":")
    tb, ta = int(tb), int(ta, 16)

    gb = GB(open(a.rom, "rb").read())
    cache = os.path.join(ROOT, "build", "probe_intro.pkl")    # the state after the intro (build/ is git-ignored)
    if os.path.exists(cache):
        with open(cache, "rb") as f:
            gb = pickle.load(f)
    else:
        play(gb, INTRO)
        os.makedirs(os.path.dirname(cache), exist_ok=True)
        with open(cache, "wb") as f:
            pickle.dump(gb, f)
    print(f"after the intro: area {gb.rd(0xC20B):02x}")      # wCurArea
    if a.area:
        if not teleport(gb, int(a.area, 16), a.arrive):
            sys.exit("teleport: the idle loop was never reached")
        play(gb, [(60, None)])
        print(f"area: now in {gb.rd(0xC20B):02x}, player at half-cells ({gb.rd(0xC1E0)}, {gb.rd(0xC2E0)})")
    for p in a.poke:
        addr, val = p.split("=")
        gb.wr(int(addr, 16), int(val, 16))

    # wait for entry
    entry = None
    entry_bank = gb.bank
    if a.force:
        for _ in range(a.frames * 70224 // 4):
            gb.tick()
            if gb.halted:
                break
        if not gb.halted:
            sys.exit("main loop never halted")
        gb.halted = False
        set_regs(gb, a.regs)
        gb.push(gb.pc)                      # return to the loop after the routine's ret
        gb.pc = ta
        if ta >= 0x4000:
            gb.bank = tb
            gb.wr(0xFF8E, tb)               # hCurBank: far calls map it back on return (rov2's rst $08 keeps it)
        entry = regs(gb)
        ret_addr, entry_sp = gb.rd16(gb.sp), gb.sp
    else:
        gb.joy = BTN[a.hold] if a.hold else 0
        for _ in range(a.frames * 70224 // 4):
            if gb.pc == ta and (ta < 0x4000 or gb.bank == tb) and not gb.halted:
                entry = regs(gb)
                break
            gb.tick()
        gb.joy = 0
        if entry is None:
            sys.exit(f"{a.target} not entered within {a.frames} frames")
        ret_addr, entry_sp = gb.rd16(gb.sp), gb.sp
    print(f"entry at frame {gb.frame}: " + " ".join(f"{k}={v:04x}" if k in ("sp", "pc") else f"{k}={v:02x}"
                                                    for k, v in entry.items()))
    print(f"return address {ret_addr:04x}, sp {entry_sp:04x}")

    before = snapshot(gb)
    gb.watch = set(range(0xC000, 0xE000)) | set(range(0xFF00, 0xFFFF))
    gb.writes = []
    depth, steps = 1, 0
    while steps < a.steps:
        # an interrupt serviced this step executes no opcode at pc: don't count it
        if not (gb.ime and (gb.io[0x0F] & gb.ie & 0x1F)):
            op = gb.rom_at(gb.pc) if gb.pc < 0x8000 else gb.rd(gb.pc)
            taken = lambda op: op not in COND or bool(gb.f & COND[op][0]) == COND[op][1]
            if op in CALLS and taken(op):
                depth += 1
            elif op in RETS and taken(op):
                depth -= 1
        gb.tick()
        steps += 1
        if depth == 0 or (gb.pc == ret_addr and gb.sp == entry_sp + 2):
            break
    else:
        print(f"WARNING: step cap reached (depth {depth}); the routine may not return (tail jump?)")
    gb.bank = entry_bank
    print(f"exit after {steps} steps, frame {gb.frame}: " +
          " ".join(f"{k}={v:04x}" if k in ("sp", "pc") else f"{k}={v:02x}" for k, v in regs(gb).items()))
    print("changed:")
    for line in diff(gb, before, gb.writes):
        print(" ", line)
    if a.shot:
        gb.save_png(os.path.join(ROOT, "build", "shots", "probe.png"))
        print("wrote build/shots/probe.png")


if __name__ == "__main__":
    main()
