INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank0c", ROMX[$4000], BANK[12]

D_0c_4000::
    INCBIN "assets/bank_0c/4000.bin"
