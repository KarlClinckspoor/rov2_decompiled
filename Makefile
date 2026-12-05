# Build Ultima: Runes of Virtue II (USA) from source with RGBDS 1.0 and compare it with the original.
#   make            assemble and link build/rov2.gb
#   make compare    ...and check it is byte-identical to the original (SHA-1)
#   make check      round-trip the disassembler's output with the in-repo encoder (no RGBDS needed)
#   make disasm     regenerate src/bank_*.asm and assets/ from baserom.gb (until the source is edited by hand)
#   make assets     extract assets/ (the data regions src/ INCBINs) from baserom.gb; needed once after cloning
ROM  := build/rov2.gb
SHA1 := 99c4fbf832edb9b58960ec744ae784b55c7d63d2
SRCS := $(wildcard src/bank_*.asm)
OBJS := $(patsubst src/%.asm,build/%.o,$(SRCS))
PYTHON ?= python3

all: $(ROM)

compare: $(ROM)
	@$(PYTHON) -I tools/check_rom.py $(ROM)

$(ROM): $(OBJS)
	rgblink -p 0xFF -n build/rov2.sym -m build/rov2.map -o $@ $(OBJS)

build/%.o: src/%.asm src/hardware.inc src/constants.inc src/macros.inc | build
	rgbasm -o $@ $<

build:
	mkdir -p build

check:
	$(PYTHON) -I tools/gb_dis.py --check

disasm:
	$(PYTHON) -I tools/gb_dis.py --write

assets:
	$(PYTHON) -I tools/extract_assets.py

clean:
	rm -rf build

.PHONY: all compare check disasm assets clean
