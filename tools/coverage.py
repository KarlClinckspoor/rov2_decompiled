#!/usr/bin/env python3
"""Runtime coverage: play Runes of Virtue II headless in tools/emu.py and record which ROM bytes run as code.

    python3 tools/coverage.py [--areas all|5e,5d,...] [--walk FRAMES] [--seed N] [--jobs N]

Route: title, New Game, the first champion, initials, Easy, then the intro cutscene (A pressed throughout) until
Lord British's castle (area $5e) is playable, about 11,800 frames. From there each area id $00-$b7 is entered by
calling the game's own warp routine L_00_24ce (0:$24ce) from the idle loop (0:$103f) with HL pointing at a fake
3-byte warp entry (arrival warp 0, the area), and the player wanders with random buttons for --walk frames.
wCurArea ($c20b) is checked after each warp.

Writes coverage.csv (bank,addr of every executed instruction start in ROM, committed: addresses only, no game data)
and build/reads.tsv (ROM bytes read as data, bank addr, compressed into ranges). gb_dis.py uses coverage.csv as seeds.
"""
import argparse, copy, multiprocessing, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from emu import GB, BTN

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INTRO = ([(700, None), (6, "start"), (120, None), (6, "a"), (120, None),             # title screen
          (6, "start"), (120, None), (6, "a"), (200, None), (6, "start"), (200, None),  # champion, initials
          (6, "a"), (300, None), (6, "start"), (300, None)]                           # difficulty
         + [(6, "a"), (200, None)] * 8 + [(6, "a"), (60, None)] * 120 + [(120, None)])  # the intro cutscene
NAREAS = 0xB8
IDLE, IDLE_TOP, WARP, FAKE = 0x103F, 0x1036, 0x24CE, 0xC0F0


def teleport(gb, area, arrive=0):
    """Wait for the idle loop, then run the game's warp routine on a fake entry (arrival, -, area). The warp is set up
    at the instruction where the game reaches the idle loop, not only between frames: in busy areas (`$45`, `$56`,
    `$6a`) the main loop overruns its frame, finds hFFA7 >= 2 and goes round without halting, so it is only ever seen at
    IdleLoop's first instruction (IDLE_TOP), never at the halt."""
    done = []
    inner = gb.__dict__.get("step")             # a wrapper someone already put on step, if any

    def hook():
        if gb.pc in (IDLE, IDLE_TOP) and not done:
            inject(gb, area, arrive)
            done.append(True)
        return (inner or type(gb).step.__get__(gb))()
    gb.step = hook
    try:
        for _ in range(600):
            if gb.pc == IDLE and not done:
                inject(gb, area, arrive)
                done.append(True)
            if done:
                break
            gb.joy = 0
            gb.run_frame()
    finally:
        if inner:
            gb.step = inner
        else:
            del gb.step
    return bool(done)


def inject(gb, area, arrive):
    for i, v in enumerate([(arrive >> 1) << 5, (arrive & 1) << 5, area]):
        gb.wr(FAKE + i, v)
    gb.halted = False
    gb.push(0x1036)                 # L_00_2562 pops HL and returns here, into the idle loop
    slot = gb.rd(0xC21D) or 0xE0    # the player object's slot (L_00_248d takes it from $c21d; 0 at the idle loop)
    gb.wr(0xFFAB, slot)
    gb.push(0xC100 | slot)          # the HL that L_00_248d pushes before it joins TakeWarp: L = the slot
    gb.h, gb.l = (FAKE + 1) >> 8, (FAKE + 1) & 0xFF
    gb.pc = WARP


def play(gb, steps):
    for n, b in steps:
        for i in range(n):
            gb.joy = BTN[b] if b else 0
            gb.run_frame()


def wander(gb, frames, rng):
    keys = ["up", "down", "left", "right", "up", "down", "left", "right", "a", "b", "start", "select"]
    f = 0
    while f < frames:
        k, n = rng.choice(keys), rng.randint(4, 40)
        for i in range(n):
            gb.joy = BTN[k] if k not in ("start", "select") or i < 4 else 0
            gb.run_frame()
        f += n
        if k in ("start", "select"):        # menus: close them again
            for _ in range(30):
                gb.joy = 0
                gb.run_frame()
            gb.joy = BTN["b"]
            for _ in range(6):
                gb.run_frame()
            f += 36


def visit(start, todo, walk, seed):
    rng = random.Random(seed)
    cov, reads = set(), set()
    for area in todo:
        g = copy.deepcopy(start)
        g.coverage, g.reads = set(), set()
        ok = teleport(g, area)
        play(g, [(200, None)])
        got = g.rd(0xC20B)
        try:
            wander(g, walk, rng)
        except RuntimeError as e:                         # an illegal opcode: the game crashed in this area
            print(f"  {area:02x}: {e}", flush=True)
        new = len(g.coverage - cov)
        cov |= g.coverage
        reads |= g.reads
        print(f"area {area:02x}: {'arrived in ' + format(got, '02x') if ok else 'no idle loop'}, +{new} instructions",
              flush=True)
    return cov, reads


def ranges(cells):
    out = []
    for b, a in sorted(cells):
        if out and out[-1][0] == b and out[-1][2] == a:
            out[-1][2] = a + 1
        else:
            out.append([b, a, a + 1])
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.gb"))
    ap.add_argument("--areas", default="all")
    ap.add_argument("--walk", type=int, default=900)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 2) - 1))
    a = ap.parse_args()
    rng = random.Random(a.seed)
    gb = GB(open(a.rom, "rb").read())
    gb.coverage, gb.reads = set(), set()
    play(gb, INTRO)
    if gb.rd(0xC20B) != 0x5E:
        sys.exit(f"intro did not reach Lord British's castle (area {gb.rd(0xC20B):02x})")
    print(f"intro done at frame {gb.frame}", flush=True)
    start = copy.deepcopy(gb)
    if a.areas == "all":
        todo = list(range(NAREAS))
    else:
        todo = [int(x, 16) for x in a.areas.split(",")]
    cov, reads = set(gb.coverage), set(gb.reads)
    chunks = [todo[i::a.jobs] for i in range(a.jobs)]
    with multiprocessing.Pool(a.jobs) as pool:
        for c, r in pool.starmap(visit, [(start, ch, a.walk, a.seed + i) for i, ch in enumerate(chunks)]):
            cov |= c
            reads |= r
    rom_cov = sorted((b, pc) for b, pc in cov if pc < 0x8000)     # code in WRAM ($c210, $c220) is left out
    with open(os.path.join(ROOT, "coverage.csv"), "w", newline="\n") as f:
        f.write("# bank,addr -- instruction starts executed in tools/emu.py by tools/coverage.py (addresses only)\nbank,addr\n")
        for b, pc in rom_cov:
            f.write(f"{b},{pc:04x}\n")
    os.makedirs(os.path.join(ROOT, "build"), exist_ok=True)
    with open(os.path.join(ROOT, "build", "reads.tsv"), "w", newline="\n") as f:
        f.write("bank\tstart\tend\n")
        for b, s, e in ranges(reads):
            f.write(f"{b}\t{s:04x}\t{e:04x}\n")
    print(f"{len(rom_cov)} instruction starts in ROM; {len(reads)} ROM bytes read as data")


if __name__ == "__main__":
    main()
