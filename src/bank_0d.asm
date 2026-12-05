INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank0d", ROMX[$4000], BANK[13]

D_0d_4000::
    INCBIN "assets/bank_0d/4000.bin"
