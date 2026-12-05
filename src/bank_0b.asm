INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank0b", ROMX[$4000], BANK[11]

D_0b_4000::
    INCBIN "assets/bank_0b/4000.bin"
