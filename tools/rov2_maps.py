#!/usr/bin/env python3
"""Decode every area of Runes of Virtue II from your ROM (docs/FORMATS.md §1-§4).

    python3 -I tools/rov2_maps.py                 # one line per area
    python3 -I tools/rov2_maps.py --json FILE     # every area: header, palette, grid, the lists after the map
    python3 -I tools/rov2_maps.py --grid 5e       # one area's grid as hex
    python3 -I tools/rov2_maps.py --verify [IDS]  # load each area in tools/emu.py and compare wMap ($d000)
    python3 -I tools/rov2_maps.py --png DIR       # every area as DIR/area_NN.png, and DIR/metatiles.png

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
    """A warp entry: x = byte 0 bits 0-4, y = byte 1 bits 0-4, arrival warp = byte 0 bits 5-7 | byte 1 bit 5 << 3."""
    return dict(x=e[0] & 0x1F, y=e[1] & 0x1F, arrive=(e[0] >> 5) | (e[1] & 0x20) >> 2, b1hi=e[1] >> 6, area=e[2])


METATILES = (15, 0x4000)   # cell value v -> 4 tiles at 15:$4000 + 64 v: top-left, bottom-left, top-right, bottom-right
SHADES = (255, 170, 85, 0)


def metatile(rom, v):
    """16 x 16 shade indices (0 = white) of metatile v (FORMATS.md §4)."""
    o = METATILES[0] * BANK + METATILES[1] - BANK + 64 * v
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


def render(rom, d, tiles=None):
    tiles = tiles or [metatile(rom, v) for v in range(256)]
    w, h = d["width"], d["height"]
    rows = [[0] * (16 * w) for _ in range(16 * h)]
    for i, v in enumerate(d["grid"]):
        cx, cy = 16 * (i % w), 16 * (i // w)
        for y in range(16):
            rows[cy + y][cx:cx + 16] = tiles[v][y]
    return rows


def load_rom(path):
    rom = open(path, "rb").read()
    if hashlib.sha1(rom).hexdigest() != SHA1:
        sys.exit(f"{path} is not Ultima - Runes of Virtue II (USA), SHA-1 {SHA1}")
    return rom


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
    a = ap.parse_args()
    rom = load_rom(a.rom)
    if a.verify:
        ids = range(NAREAS) if a.verify == "all" else [int(x, 16) for x in a.verify.split(",")]
        sys.exit(0 if verify(rom, list(ids)) else 1)
    areas = all_areas(rom)
    if a.png:
        os.makedirs(a.png, exist_ok=True)
        tiles = [metatile(rom, v) for v in range(256)]
        sheet = [[0] * 256 for _ in range(256)]
        for v in range(256):
            for y in range(16):
                sheet[16 * (v // 16) + y][16 * (v % 16):16 * (v % 16) + 16] = tiles[v][y]
        write_png(os.path.join(a.png, "metatiles.png"), 256, 256, sheet)
        for d in areas:
            write_png(os.path.join(a.png, f"area_{d['id']:02x}.png"), 16 * d["width"], 16 * d["height"], render(rom, d, tiles))
        print(f"wrote {len(areas)} areas and metatiles.png to {a.png}")
        return
    if a.grid:
        d = areas[int(a.grid, 16)]
        for y in range(d["height"]):
            print(" ".join(f"{v:02x}" for v in d["grid"][y * d["width"]:(y + 1) * d["width"]]))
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
