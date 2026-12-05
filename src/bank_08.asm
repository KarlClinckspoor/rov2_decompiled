INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank08", ROMX[$4000], BANK[8]

AreaRecordsB::  ; records of areas $59-$b7, 2-byte big-endian length each (FORMATS 1); continue in bank 7
    INCBIN "assets/bank_08/4000_AreaRecordsB.bin"
