INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank0e", ROMX[$4000], BANK[14]

AreaRecordsA::  ; records of areas $00-$58 (FORMATS 1); continue in bank 10
    INCBIN "assets/bank_0e/4000_AreaRecordsA.bin"
