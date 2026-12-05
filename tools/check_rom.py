#!/usr/bin/env python3
"""Compare a built ROM with the original: python3 tools/check_rom.py build/rov2.gb [baserom.gb]"""
import hashlib, os, sys

WANT = "99c4fbf832edb9b58960ec744ae784b55c7d63d2"
built = open(sys.argv[1], "rb").read()
got = hashlib.sha1(built).hexdigest()
if got == WANT:
    print(f"OK: {sys.argv[1]} is byte-identical to Ultima - Runes of Virtue II (USA) ({got})")
    sys.exit(0)
print(f"MISMATCH: {got} != {WANT}")
orig = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(__file__), "..", "baserom.gb")
if os.path.exists(orig):
    o = open(orig, "rb").read()
    d = [i for i in range(min(len(o), len(built))) if o[i] != built[i]]
    if d:
        print(f"{len(d)} differing bytes; first at file offset ${d[0]:05x} (bank {d[0] // 0x4000}, "
              f"${d[0] % 0x4000 + (0x4000 if d[0] >= 0x4000 else 0):04x})")
    else:
        print(f"sizes differ: {len(built)} vs {len(o)}")
sys.exit(1)
