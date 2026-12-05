INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank0e", ROMX[$4000], BANK[14]

D_0e_4000::
    INCBIN "assets/bank_0e/4000.bin"
