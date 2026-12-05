INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank08", ROMX[$4000], BANK[8]

D_08_4000::
    INCBIN "assets/bank_08/4000.bin"
