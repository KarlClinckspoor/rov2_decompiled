INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank0a", ROMX[$4000], BANK[10]

D_0a_4000::
    INCBIN "assets/bank_0a/4000.bin"
