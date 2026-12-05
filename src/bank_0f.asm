INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank0f", ROMX[$4000], BANK[15]

D_0f_4000::
    INCBIN "assets/bank_0f/4000.bin"
