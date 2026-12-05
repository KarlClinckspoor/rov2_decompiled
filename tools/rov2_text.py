#!/usr/bin/env python3
"""Decode the talk of Ultima: Runes of Virtue II (bank 5, FORMATS.md 10).

    python3 -I tools/rov2_text.py [--rom baserom.gb] [--dict] [--json OUT]

5:$4616 starts with the phrase dictionary: 0-terminated strings, phrase n is referred to by byte $46 + n (phrases may
refer to phrases). The first $ff ends it; then one block per speaker: an id byte (L_05_402b compares it with
[$c9ba] - 1), the speaker's name up to $fe (drawn as the box title at $9c75), then records, each an area byte ($01 =
any area) and text, separated by $fe; $ff ends the speaker. In text, bytes < $46 are characters, $46-$ec phrases,
$ed and up the commands of the interpreter at L_05_407a.
"""
import argparse, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rov2_maps as M

DICT = (5, 0x4616)
# characters: $01 space, $0c-$25 A-Z, $2a-$43 a-z; the rest found from the words they sit in
CHARS = {0x01: ' ', 0x26: '.', 0x27: '?', 0x28: ',', 0x29: '!', 0x44: '-', 0x45: "'"}
for i in range(26):
    CHARS[0x0C + i] = chr(65 + i)
    CHARS[0x2A + i] = chr(97 + i)
for i in range(10):
    CHARS[0x02 + i] = str(i)

# command byte -> (name, argument bytes); L_05_40a5 and on
CMDS = {0xFD: ('set flag', 1), 0xFC: ('clear flag', 1), 0xFB: ('if flag', 1), 0xFA: ('then', 0), 0xF9: ('else', 0),
        0xF8: ('if test', 0), 0xF7: ('if has item', 1), 0xF6: ('if coins >=', 2), 0xF5: ('pay coins', 2),
        0xF4: ('give item', 1), 0xF3: ('add coins', 2), 0xF2: ('take item', 1), 0xF1: ('if at', 2), 0xF0: ('menu', 0),
        0xEF: ('menu 2', 0), 0xEE: ('show', 2), 0xED: ('do', 1)}


def phrases(rom):
    o, out = M.rom_off(*DICT), []
    while rom[o] != 0xFF:
        e = rom.index(0, o)
        out.append(bytes(rom[o:e]))
        o = e + 1
    return out, o


def text(b, ph, depth=0):
    """Readable text of bytes b: characters, phrases expanded, commands as [name args]."""
    out, i = [], 0
    while i < len(b):
        c = b[i]; i += 1
        if c == 0:
            out.append(' | ')   # ends a branch of [if ...][then] / [else]
        elif c < 0x46:
            out.append(CHARS.get(c, '{%02x}' % c))
        elif c < 0xED:
            n = c - 0x46
            out.append(text(ph[n], ph, depth + 1) if n < len(ph) and depth < 8 else '{phrase %d}' % n)
        else:
            name, k = CMDS.get(c, ('cmd %02x' % c, 0))
            args = b[i:i + k]; i += k
            if c in (0xF6, 0xF5, 0xF3) and len(args) == 2:   # two digits, each + 1 (L_05_4527)
                out.append('[%s %d%d]' % (name, args[0] - 1, args[1] - 1))
            else:
                out.append('[%s%s]' % (name, ''.join(' %02x' % a for a in args)))
    return ''.join(out)


def speakers(rom):
    """[(id, name, [(area, text)])] of the talk."""
    ph, o = phrases(rom)
    out = []
    o += 1   # the $ff after the dictionary
    while rom[o] != 0xFF:
        sid = rom[o]; o += 1
        e = o
        while rom[e] not in (0xFE, 0xFF):
            e += 1
        name = text(rom[o:e], ph).replace(',', ' ').replace(' | ', '').strip()   # $28 is a line break in a title (L_05_4249)
        recs = []
        while rom[e] == 0xFE:
            o = e + 1
            area = rom[o]; o += 1
            e = o
            while rom[e] not in (0xFE, 0xFF):
                # skip command arguments, which may be $fe/$ff-like values
                c = rom[e]
                e += 1 + (CMDS[c][1] if c in CMDS else 0)
            recs.append((area, text(rom[o:e], ph)))
        out.append((sid, name, recs))
        o = e + 1
    return out


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--rom', default='baserom.gb')
    a.add_argument('--dict', action='store_true')
    a.add_argument('--json')
    args = a.parse_args()
    rom = M.load_rom(args.rom)
    ph, end = phrases(rom)
    if args.dict:
        for n, p in enumerate(ph):
            print(f'{0x46 + n:02x} {text(p, ph)!r}')
        print(f'{len(ph)} phrases, dictionary ends at {end:#x}')
        return
    sp = speakers(rom)
    if args.json:
        json.dump([{'id': s, 'name': n, 'talk': [{'area': ar, 'text': t} for ar, t in r]} for s, n, r in sp], open(args.json, 'w'), indent=1)
    for s, n, r in sp:
        print(f'== speaker {s:02x}: {n}')
        for ar, t in r:
            print(f'  [{"any area" if ar == 1 else "area %02x" % ar}] {t}')


if __name__ == '__main__':
    main()
