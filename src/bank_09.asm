INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank09", ROMX[$4000], BANK[9]

D_09_4000::
    INCBIN "assets/bank_09/4000.bin"
