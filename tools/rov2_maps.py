#!/usr/bin/env python3
"""Decode every area of Runes of Virtue II from your ROM (docs/FORMATS.md §1-§4).

    python3 -I tools/rov2_maps.py                 # one line per area
    python3 -I tools/rov2_maps.py --json FILE     # every area: header, palette, grid, the lists after the map
    python3 -I tools/rov2_maps.py --grid 5e       # one area's grid as hex
    python3 -I tools/rov2_maps.py --verify [IDS]  # load each area in tools/emu.py and compare wMap ($d000)
    python3 -I tools/rov2_maps.py --png DIR       # every area as DIR/area_NN.png, DIR/britannia.png, DIR/metatiles.png
    python3 -I tools/rov2_maps.py --links         # every warp with the cell it lands on (FORMATS.md §6)
    python3 -I tools/rov2_maps.py --places        # the areas grouped by the overworld entrance they belong to (§7)
    python3 -I tools/rov2_maps.py --verify-links  # take every warp in tools/emu.py and compare where the player lands

The decoder follows the game's code: L_00_0acc (0:$0acc) finds the record, L_03_5ee0 (3:$5ee0, bank 3 entry 0)
decodes the map and the lists. It reads only the ROM.
"""
import argparse, hashlib, json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHA1 = "99c4fbf832edb9b58960ec744ae784b55c7d63d2"
BANK = 0x4000
NAREAS = 0xB8           # $00-$58 from bank 14, $59-$b7 from bank 8
SPLIT = 0x59


class Stream:
    """A ROM pointer that moves to the next bank of the chain past $7fff, as L_00_0a8c does:
    bank 14 continues in bank 10, any other bank in the bank below it."""

    def __init__(self, rom, bank, addr):
        self.rom, self.bank, self.addr = rom, bank, addr

    def fix(self):
        if self.addr >= 0x8000:
            self.addr -= BANK
            self.bank = 0x0A if self.bank == 0x0E else self.bank - 1

    def byte(self):
        v = self.rom[self.bank * BANK + self.addr - BANK]
        self.addr += 1
        self.fix()
        return v


def record(rom, area):
    """(bank, addr, bytes) of area's record: records are a 2-byte big-endian length and that many bytes."""
    s = Stream(rom, 0x0E, 0x4000) if area < SPLIT else Stream(rom, 0x08, 0x4000)
    for _ in range(area if area < SPLIT else area - SPLIT):
        n = s.byte() << 8 | s.byte()
        s.addr += n
        s.fix()
    n = s.byte() << 8 | s.byte()
    at = (s.bank, s.addr)
    return at[0], at[1], bytes(s.byte() for _ in range(n))


def size(flags):
    """Width and height in cells: bit 0 = 32 wide (else 16), bit 1 = 32 high (else 16). L_03_5dcf."""
    return (32 if flags & 1 else 16), (32 if flags & 2 else 16)


def decode(data):
    """Decode one record into a dict (see docs/FORMATS.md §2)."""
    flags, byte1, npal = data[0], data[1], data[2]
    pal = list(data[3:3 + npal])
    w, h = size(flags)
    pos, cur, left = 4 + npal, data[3 + npal], 8

    def bits(k):
        nonlocal pos, cur, left
        v = 0
        for _ in range(k):
            v = v << 1 | cur >> 7
            cur = cur << 1 & 0xFF
            left -= 1
            if left == 0:
                cur, left = data[pos], 8
                pos += 1
        return v

    idx = []
    for _ in range(w * h):                      # codes: 2 bits 0-2; 3 -> 3 bits 3-9; 7 -> 4 bits 10-24; 15 -> 6 bits 25-88
        v, base = bits(2), 0
        if v == 3:
            v, base = bits(3), 3
            if v == 7:
                v, base = bits(4), 10
                if v == 15:
                    v, base = bits(6), 25
        idx.append(base + v)
    if max(idx) >= npal:
        raise ValueError("palette index out of range")
    grid = [pal[i] for i in idx]
    end = pos - 1 if left == 8 else pos        # a byte is fetched only when the next bit is needed (L_03_6053)
    out = dict(flags=flags, byte1=byte1, width=w, height=h, palette=pal, grid=grid, map_end=end)
    rest = data[end:]
    if flags & 0x10:                            # the lists come from 3:$69c9 instead (L_03_6067)
        out["tail"] = list(rest)
        return out
    i = 0
    n = rest[i]; i += 1
    out["entries"] = [list(rest[i + 3 * k:i + 3 * k + 3]) for k in range(n & 0x7F)]; i += 3 * (n & 0x7F)
    m = rest[i]; i += 1
    out["list_c540"] = list(rest[i:i + (m & 0x1F)]); i += m & 0x1F
    k = rest[i]; i += 1
    out["list_c400"] = [list(rest[i + 3 * j:i + 3 * j + 3]) for j in range(k >> 4)]; i += 3 * (k >> 4)
    out["list_c42e"] = [list(rest[i + 5 * j:i + 5 * j + 5]) for j in range(k & 15)]; i += 5 * (k & 15)
    c = (m >> 5) & 7
    out["list_c750"] = [list(rest[i + 2 * j:i + 2 * j + 2]) for j in range(c)]; i += 2 * c
    if n & 0x80:
        c = (rest[i] & 7) + 1
        out["list_cf38"] = list(rest[i + 1:i + 1 + c]); i += 1 + c
    if i != len(rest):
        raise ValueError(f"{len(rest) - i} bytes left after the lists")
    return out


def warp(e):
    """A warp entry: x = byte 0 bits 0-4, y = byte 1 bits 0-4, arrival = byte 0 bits 5-7 << 1 | byte 1 bit 5
    (TakeWarp: the destination entry it lands on, or 15 for an edge exit)."""
    return dict(x=e[0] & 0x1F, y=e[1] & 0x1F, arrive=(e[0] >> 5) << 1 | (e[1] >> 5) & 1, b1hi=e[1] >> 6, area=e[2])


METATILES = (15, 0x4000)   # cell value v -> 4 tiles at 15:$4000 + 64 v: top-left, bottom-left, top-right, bottom-right
SHADES = (255, 170, 85, 0)


OUTDOOR = (11, 0x4000)     # 44 more metatiles: the outdoor graphics (FORMATS.md §4)
OUTDOOR_SCENES = (0x6C, 0x8B, 0x8C, 0xAB, 0xAE)   # the cutscene loader (6:$66fa) gives these outdoor set 1


def outdoor_set(d):
    """Which outdoor set an area draws with (0:$14d4): 1 with flags bit 4 (the overworld), 2 with only bit 3, else 0."""
    return 1 if d["flags"] & 0x10 or d["id"] in OUTDOOR_SCENES else 2 if d["flags"] & 0x08 else 0


def tile_index(v, oset):
    """Metatile drawn for cell value v: v, or 256 + n for outdoor metatile n of bank 11."""
    if oset:
        base = 0x11 if 0x11 <= v < 0x1F else 0x1E if 0x2C <= v < 0x31 else 0x21 if v in (0x34, 0x35) else 0x27 if v == 0x3C else None
        if base is not None:
            return 256 + v - base + (0x16 if oset == 2 else 0)
    return v


def metatile(rom, v):
    """16 x 16 shade indices (0 = white) of metatile v (FORMATS.md §4); 256 + n is outdoor metatile n."""
    bank, addr = (METATILES[0], METATILES[1] + 64 * v) if v < 256 else (OUTDOOR[0], OUTDOOR[1] + 64 * (v - 256))
    o = bank * BANK + addr - BANK
    px = [[0] * 16 for _ in range(16)]
    for t, (tx, ty) in enumerate(((0, 0), (0, 8), (8, 0), (8, 8))):
        for y in range(8):
            lo, hi = rom[o + 16 * t + 2 * y], rom[o + 16 * t + 2 * y + 1]
            for x in range(8):
                px[ty + y][tx + x] = (hi >> (7 - x) & 1) << 1 | (lo >> (7 - x) & 1)
    return px


def write_png(path, w, h, rows):
    """Greyscale PNG from rows of shade indices."""
    import struct, zlib
    raw = b"".join(b"\0" + bytes(SHADES[v] for v in r) for r in rows)
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 0, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


FIRST_SPECIAL = 0xD5   # cells $d5-$ee are an area's event cells, drawn as list 4's cell (L_00_032a; FORMATS.md 3)


def disguise(d, v):
    """The cell that cell v is drawn as: an event cell $d5 + k looks like the area's list-4 byte k."""
    k = v - FIRST_SPECIAL
    look = d.get("list_c540") or []
    return look[k] if 0 <= k < len(look) and v < 0xEF else v


def events(d):
    """The area's event records (lists 5a and 5b, L_00_1f1e): [(trigger, [(op, arg)])]. The trigger is a cell value
    (fired when the player walks into such a cell, 0:$20aa) or $f0 + n for a game event; each op is
    ('make', entry index) for byte $fe, ('list6', c) for $ef, ('find', cell) when both bytes are equal (remember
    the first such cell, $c25a), else ('replace', (b, c)): every cell b becomes c (L_01_726c)."""
    out = []
    for r in d.get("list_c400", []) + d.get("list_c42e", []):
        ops = []
        for b, c in zip(r[1::2], r[2::2]):
            ops.append(("make", c) if b == 0xFE else ("list6", c) if b == 0xEF else ("find", b) if b == c else ("replace", (b, c)))
        out.append((r[0], ops))
    return out


def render(rom, d, tiles=None, oset=None):
    tiles = tiles or [metatile(rom, v) for v in range(300)]
    oset = outdoor_set(d) if oset is None else oset
    w, h = d["width"], d["height"]
    rows = [[0] * (16 * w) for _ in range(16 * h)]
    for i, v in enumerate(d["grid"]):
        v = disguise(d, v)
        cx, cy = 16 * (i % w), 16 * (i // w)
        for y in range(16):
            rows[cy + y][cx:cx + 16] = tiles[tile_index(v, oset)][y]
    return rows


def load_rom(path):
    rom = open(path, "rb").read()
    if hashlib.sha1(rom).hexdigest() != SHA1:
        sys.exit(f"{path} is not Ultima - Runes of Virtue II (USA), SHA-1 {SHA1}")
    return rom


# ---------- Britannia and the warps (FORMATS.md §1, §6) ----------
WORLD = 69                 # Britannia is a 69 x 69 torus of cells: sections $00-$08, 3 a row, 23 cells apart
ENTRANCES = (3, 0x69C9)    # the overworld's entry list: a count, then (index, $c0, destination area) each
POSITIONS = (1, 0x415F)    # a byte count, then (x, y) in global half-cells for each entrance (copied to $c500)
EXIT_ALIAS = {0x2D: 0x29, 0x42: 0x2F, 0x56: 0x43, 0x66: 0x57, 0xA6: 0x88, 0xB3: 0xAA}   # TakeWarp, 0:$2507


def rom_off(bank, addr):
    return addr if addr < BANK else bank * BANK + addr - BANK


def world(areas):
    """Britannia as WORLD rows of WORLD cells, from the nine sections."""
    g = [[0] * WORLD for _ in range(WORLD)]
    for s in range(9):
        ox, oy = 23 * (s % 3), 23 * (s // 3)
        for i, v in enumerate(areas[s]["grid"]):
            g[(oy + i // 32) % WORLD][(ox + i % 32) % WORLD] = v
    return g


def half_to_cell(h):
    """A global overworld coordinate (half-cells, odd on a cell) to the cell of world(): checked in the emulator, the
    player leaving Lord British's castle stands at (43, 63) on the gate, cell (26, 36)."""
    return (h + 9) // 2 % WORLD


def entrances(rom):
    """The 24 overworld entrances: (index, destination area, x, y) with x, y cells of world()."""
    o, p = rom_off(*ENTRANCES), rom_off(*POSITIONS)
    n = rom[o] & 0x7F
    assert rom[p] == 2 * n
    return [(k, rom[o + 3 + 3 * k], half_to_cell(rom[p + 1 + 2 * k]), half_to_cell(rom[p + 2 + 2 * k]))
            for k in range(n)]


def links(rom, areas):
    """Every warp: (from area, x, y, to area, arrival, landing x, landing y, how). A landing in Britannia is a cell of
    world(); elsewhere a cell of the destination. how: 'entry' (the destination's entry *arrival*), 'same' (arrival
    15: the player keeps the warp's cell, wrapped to the far side only from an edge), 'entrance' (the overworld entrance whose
    destination is the area left), 'fallback' (no such entrance: the overworld entry *arrival*)."""
    ent = entrances(rom)
    out = []
    for a in areas:
        for e in a.get("entries", []):
            if e[1] >> 6 != 3:
                continue
            w = warp(e)
            to, arr = w["area"], w["arrive"]
            if arr == 15:      # WrapToEdge: 0 becomes the far edge, the far edge 0
                d = areas[to]
                lx = d["width"] - 1 if w["x"] == 0 else 0 if w["x"] == a["width"] - 1 else w["x"]
                ly = d["height"] - 1 if w["y"] == 0 else 0 if w["y"] == a["height"] - 1 else w["y"]
                out.append((a["id"], w["x"], w["y"], to, arr, lx, ly, "same"))
            elif areas[to]["flags"] & 0x10:
                src = EXIT_ALIAS.get(a["id"], a["id"])
                hit = [k for k in ent if k[1] == src]
                k, how = (hit[0], "entrance") if hit else (ent[arr], "fallback")
                out.append((a["id"], w["x"], w["y"], to, arr, k[2], k[3], how))
            else:
                t = areas[to]["entries"][arr]
                out.append((a["id"], w["x"], w["y"], to, arr, t[0] & 0x1F, t[1] & 0x1F, "entry"))
    return out


def verify_links(rom, only=None):
    """Take every warp in the emulator (coverage.teleport from the source area, through the game's TakeWarp) and
    compare the player's position with links(). Overworld landings are compared in half-cells."""
    import copy
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from emu import GB
    import coverage
    areas = all_areas(rom)
    gb = GB(rom)
    coverage.play(gb, coverage.INTRO)
    start, bad, n = copy.deepcopy(gb), 0, 0
    pos = rom_off(*POSITIONS)
    for src, x, y, to, arr, lx, ly, how in links(rom, areas):
        if only and src not in only:
            continue
        g = copy.deepcopy(start)
        coverage.teleport(g, src)
        for _ in range(60):
            g.joy = 0
            g.run_frame()
        g.wr(0xC1E0, 2 * x)         # stand on the warp, as the player does when the game takes it
        g.wr(0xC2E0, 2 * y)
        if not coverage.teleport(g, to, arr):
            bad += 1
            n += 1
            print(f"{src:02x} ({x:2d},{y:2d}) -> {to:02x}: the game never reached its idle loop  MISMATCH", flush=True)
            continue
        # read the position when TakeWarp has finished and the main loop is back at its top, before the player's
        # own movement changes it
        got, step = None, g.step

        def watch():
            nonlocal got
            if got is None and g.pc == coverage.IDLE_TOP:
                got = (g.rd(0xC1E0), g.rd(0xC2E0))
            return step()
        g.step = watch
        for f in range(3000):  # A now and then gets through the cutscenes some warps play ($6a -> $6d)
            if got:
                break
            g.joy = coverage.BTN["a"] if f % 40 < 4 else 0
            g.run_frame()
        if got is None:
            bad += 1
            n += 1
            print(f"{src:02x} ({x:2d},{y:2d}) -> {to:02x}: the warp never finished  MISMATCH", flush=True)
            continue
        if how in ("entrance", "fallback"):
            k = next(k for k in entrances(rom) if (k[2], k[3]) == (lx, ly))[0]
            want = (rom[pos + 1 + 2 * k], rom[pos + 2 + 2 * k])
        else:
            want = (2 * lx, 2 * ly)
        n += 1
        # the game nudges the player off a blocked cell (L_00_2338: steps of 2 half-cells), so allow that
        ok = abs(got[0] - want[0]) <= 2 and abs(got[1] - want[1]) <= 2
        bad += not ok
        print(f"{src:02x} ({x:2d},{y:2d}) -> {to:02x} arrival {arr:2d}: want {want}, player at {got}"
              + ("" if got == want else "  (nudged)" if ok else "  MISMATCH"), flush=True)
    print(f"{n - bad} of {n} warps land where links() says")
    return bad == 0


CAVERN_NAMES = (2, 0x6F2E)   # (area, zero-terminated name) pairs, ended by a 0 area: the title L_02_6a2d draws


def cavern_names(rom):
    """{area: name} for the eight caverns whose title the game shows on entering them (FORMATS.md §7)."""
    o, out = rom_off(*CAVERN_NAMES), {}
    while rom[o]:
        e = rom.index(0, o + 1)
        out[rom[o]] = rom[o + 1:e].decode("ascii")
        o = e + 1
    return out


def places(rom, areas):
    """Group the areas into places (FORMATS.md §7): {area: set of entrance numbers}. An area with an exit to Britannia
    belongs to the entrance the game puts the player on (§6); the others to the nearest such area by warps, every
    entrance at the same distance counting (several entrances = shared). Areas no warp reaches are left out."""
    import collections
    adj = collections.defaultdict(set)
    seeds = collections.defaultdict(set)
    for k, dest, _, _ in entrances(rom):
        seeds[dest].add(k)
    pos = {(x, y): k for k, _, x, y in entrances(rom)}
    for src, x, y, to, arr, lx, ly, how in links(rom, areas):
        if areas[to]["flags"] & 0x10:
            seeds[src].add(pos[(lx, ly)])
        elif not areas[src]["flags"] & 0x10:
            adj[src].add(to)
            adj[to].add(src)
    owner = {a: set(k) for a, k in seeds.items()}
    dist = {a: 0 for a in seeds}
    frontier = sorted(seeds)
    while frontier:
        nxt = set()
        for a in frontier:
            for b in adj[a]:
                if b not in dist:
                    dist[b] = dist[a] + 1
                    owner[b] = set()
                    nxt.add(b)
                if dist[b] == dist[a] + 1:
                    owner[b] |= owner[a]
        frontier = sorted(nxt)
    return owner


def all_areas(rom):
    out = []
    for a in range(NAREAS):
        b, ad, data = record(rom, a)
        d = decode(data)
        d.update(id=a, bank=b, addr=ad, length=len(data))
        out.append(d)
    return out


MAP_DONE = (3, 0x6053)     # in LoadArea, the first instruction after the map loop


def verify(rom, ids):
    """Enter each area in the emulator (tools/coverage.py's route and warp) and compare wMap with the decoded grid at
    the moment LoadArea has decoded it, before the objects are put on the map and the game starts changing cells."""
    import copy
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from emu import GB
    import coverage
    gb = GB(rom)
    coverage.play(gb, coverage.INTRO)
    start, bad = copy.deepcopy(gb), 0
    for a in ids:
        g = copy.deepcopy(start)
        coverage.teleport(g, a)
        snap, step = None, g.step

        def watch():
            nonlocal snap
            if snap is None and g.pc == MAP_DONE[1] and g.bank == MAP_DONE[0]:
                snap = (g.rd(0xC20B), [g.rd(0xD000 + k) for k in range(1024)])
            return step()
        g.step = watch
        for _ in range(300):
            if snap:
                break
            g.joy = 0
            g.run_frame()
        d = decode(record(rom, a)[2])
        if snap is None:
            bad += 1
            print(f"area {a:02x}: the map loop never finished", flush=True)
            continue
        cur, ram = snap
        diff = sum(1 for x, y in zip(ram, d["grid"]) if x != y)
        bad += diff > 0 or cur != a
        print(f"area {a:02x}: loaded {cur:02x}, {diff} of {len(d['grid'])} cells differ", flush=True)
    print(f"{len(ids) - bad} of {len(ids)} areas match the emulator's map buffer")
    return bad == 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rom", default=os.path.join(ROOT, "baserom.gb"))
    ap.add_argument("--json")
    ap.add_argument("--grid")
    ap.add_argument("--verify", nargs="?", const="all")
    ap.add_argument("--png")
    ap.add_argument("--links", action="store_true")
    ap.add_argument("--places", action="store_true")
    ap.add_argument("--verify-links", nargs="?", const="all")
    a = ap.parse_args()
    rom = load_rom(a.rom)
    if a.verify_links:
        only = None if a.verify_links == "all" else {int(x, 16) for x in a.verify_links.split(",")}
        sys.exit(0 if verify_links(rom, only) else 1)
    if a.verify:
        ids = range(NAREAS) if a.verify == "all" else [int(x, 16) for x in a.verify.split(",")]
        sys.exit(0 if verify(rom, list(ids)) else 1)
    areas = all_areas(rom)
    if a.png:
        os.makedirs(a.png, exist_ok=True)
        tiles = [metatile(rom, v) for v in range(300)]
        sheet = [[0] * 256 for _ in range(256)]
        for v in range(256):
            for y in range(16):
                sheet[16 * (v // 16) + y][16 * (v % 16):16 * (v % 16) + 16] = tiles[v][y]
        write_png(os.path.join(a.png, "metatiles.png"), 256, 256, sheet)
        for d in areas:
            write_png(os.path.join(a.png, f"area_{d['id']:02x}.png"), 16 * d["width"], 16 * d["height"], render(rom, d, tiles))
        g = world(areas)
        write_png(os.path.join(a.png, "britannia.png"), 16 * WORLD, 16 * WORLD,
                  render(rom, dict(width=WORLD, height=WORLD, grid=[v for r in g for v in r]), tiles, 1))
        print(f"wrote {len(areas)} areas, britannia.png and metatiles.png to {a.png}")
        return
    if a.grid:
        d = areas[int(a.grid, 16)]
        for y in range(d["height"]):
            print(" ".join(f"{v:02x}" for v in d["grid"][y * d["width"]:(y + 1) * d["width"]]))
        return
    if a.links:
        for k, dest, x, y in entrances(rom):
            print(f"entrance {k:2d} at Britannia ({x:2d},{y:2d}) -> area {dest:02x}")
        ls = links(rom, areas)
        for src, x, y, to, arr, lx, ly, how in ls:
            print(f"{src:02x} ({x:2d},{y:2d}) -> {to:02x} arrival {arr:2d}: "
                  + f"lands at ({lx:2d},{ly:2d})" + ("" if how == "entry" else f" ({how})"))
        import collections
        print(dict(collections.Counter(l[7] for l in ls)))
        return
    if a.places:
        import collections
        names, own, by = cavern_names(rom), places(rom, areas), collections.defaultdict(list)
        for ar, ks in own.items():
            by[tuple(sorted(ks))].append(ar)
        dest = {k: d for k, d, _, _ in entrances(rom)}
        for ks, ars in sorted(by.items()):
            named = [names[x] for x in ars if x in names]
            print(f"entrance {','.join(map(str, ks)):>8}: {len(ars):2d} areas "
                  + " ".join(f"{x:02x}" for x in sorted(ars)) + (f"  ({'; '.join(named)})" if named else ""))
        left = [x for x in range(9, NAREAS) if x not in own]
        print(f"no warp reaches {len(left)} areas: " + " ".join(f"{x:02x}" for x in left))
        return
    if a.json:
        os.makedirs(os.path.dirname(os.path.abspath(a.json)), exist_ok=True)
        with open(a.json, "w") as f:
            json.dump(areas, f)
        print(f"wrote {len(areas)} areas to {a.json}")
        return
    for d in areas:
        print(f"{d['id']:02x} {d['bank']:2d}:{d['addr']:04x} len {d['length']:4d} flags {d['flags']:02x} "
              f"{d['width']}x{d['height']} palette {len(d['palette']):2d} entries {len(d.get("entries", [])):2d}"
              + ("  lists from 3:$69c9" if d["flags"] & 0x10 else ""))


if __name__ == "__main__":
    main()
