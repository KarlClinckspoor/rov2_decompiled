INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank07", ROMX[$4000], BANK[7]

D_07_4000::
    INCBIN "assets/bank_07/4000.bin"
