INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank02", ROMX[$4000], BANK[2]

L_02_4000::
    jr L_02_4038
L_02_4002::
    jp L_02_7306
L_02_4005::
    jp L_02_4496
L_02_4008::
    jp L_02_448e
L_02_400b::
    jp L_02_4507
L_02_400e::
    jp L_02_493b
L_02_4011::
    jp L_02_46f1
L_02_4014::
    jp L_02_4e9e
L_02_4017::
    jp L_02_58b3
L_02_401a::
    jp L_02_5944
L_02_401d::
    jp L_02_56b7
L_02_4020::
    jp L_02_4ada
L_02_4023::
    jp L_02_43e1
L_02_4026::
    jp L_02_4553
L_02_4029::
    jp L_02_6c17
L_02_402c::
    jp L_02_5748
L_02_402f::
    jp L_02_6d05
L_02_4032::
    jp L_02_6d7f
L_02_4035::
    jp L_02_4902
L_02_4038::
    ldh a, [rLCDC]
    or a, a
    jr z, L_02_4049
    xor a, a
    ldh [rIE], a
L_02_4040::
    ldh a, [rLY]
    cp a, $91
    jr nz, L_02_4040
    xor a, a
    ldh [rLCDC], a
L_02_4049::
    ld hl, hLinked
    ld b, [hl]
    ld hl, $c213
    ld c, [hl]
    push bc
    ld hl, $c000
    ld b, $1e
    call ClearPages
    pop bc
    ld hl, hLinked
    ld [hl], b
    ld hl, $c213
    ld a, b
    or a, a
    jr z, .L_02_4067
    ld [hl], c
.L_02_4067:
    ld hl, $9800
    ld bc, $08ef
    call FillPages
    ld bc, $608f
    xor a, a
.L_02_4074:
    ldh [c], a
    inc c
    dec b
    jr nz, .L_02_4074
    ld bc, $3010
.L_02_407c:
    ldh [c], a
    inc c
    dec b
    jr nz, .L_02_407c
    ld hl, $c210
    ld a, $c3
    ld [wFarCallStub], a
    ld [hl+], a
    ld a, $fd
    ld [hl+], a
    ld a, $0b
    ld [hl], a
    ld bc, $0c80
    ld hl, D_02_4149
.L_02_4096:
    ld a, [hl+]
    ldh [c], a
    inc c
    dec b
    jr nz, .L_02_4096
    xor a, a
    ldh [rIF], a
    ld a, $80
    ld [$ce02], a
    ei
    ld a, $09
    ldh [rIE], a
    call L_02_41db
    xor a, a
    ldh [rSCY], a
    ldh [rSCX], a
    ldh [rWY], a
    ld a, $97
    ldh [rWX], a
    ld hl, $8f80
    ld bc, $0080
    call FillBytes
    ld hl, $c2b0
    ld bc, rNR10
    call FillBytes
    ld hl, hRandom
    ld [hl], $93
    inc l
    ld [hl], $b7
    inc l
    ld [hl], $0d
    inc l
    ld [hl], $d4
    ld a, $fe
    ld [wPrevArea], a
    ld l, $95
    farcall SoundPlayEntry
    call L_02_4e73
    call L_02_606f
    call L_02_5291
    farcall L_03_4012
    call L_02_606f
    call L_02_4553
    call L_02_6214
    call L_02_4196
    jr nz, .L_02_4103
    call L_02_41db
    call z, L_02_4196
.L_02_4103:
    ld hl, hRandom
    ld [hl], $93
    inc l
    ld [hl], $b7
    inc l
    ld [hl], $0d
    inc l
    ld [hl], $d4
    ld a, $ff
    ld [$c9b0], a
    ldh a, [hLinked]
    or a, a
    ret z
    ld hl, $c950
    ld de, $d660
    ld c, $60
    call L_02_4452
    ld hl, wInventory
    call ChecksumBlock
    ld [hl], a
    ld a, $ff
    ld [$c260], a
    ld [$cf45], a
    xor a, a
    ldh [rOBP0], a
    jp L_02_6df3
D_02_413a::
    INCBIN "assets/bank_02/413a.bin"
D_02_4149::
    INCBIN "assets/bank_02/4149.bin"
L_02_4196::
    ldh a, [hLinked]
    or a, a
    ret nz
    ld a, [$c214]
    or a, a
    ret z
L_02_419f::
    di
    ld a, $ff
    ldh [hLinked], a
    xor a, a
    ld [$c214], a
    ld [$c215], a
    dec a
    ld [$c223], a
    ld [$c21f], a
    ld [$c216], a
    ld [$c218], a
    ld a, [$c213]
    cp a, $80
    jr z, .L_02_41d0
    ld a, $20
    ldh [rLYC], a
    ld a, $40
    ldh [rSTAT], a
    ld a, $0b
    ldh [rIE], a
    ld de, $0c93
    jr .L_02_41d3
.L_02_41d0:
    ld de, $0d1e
.L_02_41d3:
    ld hl, $c211
    ld [hl], e
    inc l
    ld [hl], d
    ei
    ret
L_02_41db::
    ldh a, [hLinked]
    or a, a
    ret nz
    di
    ld a, $ff
    ldh [rSB], a
    ld a, $81
    ldh [rSC], a
    ld [$c213], a
    ei
    ld hl, $01f4
.L_02_41ef:
    ld a, [$c216]
    cp a, $40
    jr z, .L_02_420c
    dec l
    jr nz, .L_02_41ef
    dec h
    jr nz, .L_02_41ef
    di
    xor a, a
    ld [$c214], a
    ld a, $40
    ldh [rSB], a
    ld a, $80
    ldh [rSC], a
    ei
    xor a, a
    ret
.L_02_420c:
    xor a, a
    di
    ld a, $80
    ld [$c213], a
    jp L_02_419f
L_02_4216::
    ld hl, D_02_413a
    ld de, $9c00
    call WaitForVBlank
.L_02_421f:
    ld a, [hl+]
    or a, a
    jp z, SoundUpdateIfPending
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    ld a, e
    add a, $1f
    ld e, a
    jr nc, .L_02_422f
    inc d
.L_02_422f:
    jr .L_02_421f
L_02_4231::
    ld [hl+], a
    ld a, $01
    ld [de], a
    inc e
    ret
L_02_4237::
    ld hl, wInventory
    ld de, $d620
    ld a, $34
    call L_02_4231
    ld a, $37
    call L_02_4231
    ld a, $33
    call L_02_4231
    ld a, $36
    call L_02_4231
    ld a, $38
    call L_02_4231
    ld a, $32
    call L_02_4231
    ld a, $2f
    call L_02_4231
    ld a, $35
    call L_02_4231
    ld a, $30
    call L_02_4231
    ld a, $31
    call L_02_4231
    ld a, $42
    call L_02_4231
    ld a, $20
    call L_02_4231
    ld a, $40
    call L_02_4231
    ld a, $3e
    call L_02_4231
    dec e
    ld a, $99
    ld [de], a
    inc e
    ld a, $99
    ld [$d632], a
    ld a, $48
    ld [$d634], a
    ld [$d633], a
    ld [$cce0], a
    ld [$d636], a
    ld [$d635], a
    ld a, $01
    ld [$d619], a
    ld a, $ff
    ld [$d637], a
    ld [$c8e0], a
    ret
L_02_42ac::
    farcall SoundFadeOutIfPlayingEntry
    call L_02_6076
    ld a, $e4
    ldh [rBGP], a
    ld a, $c4
    ldh [rOBP0], a
    ld hl, $d660
    ld de, $c950
    ld c, $60
    call L_02_4452
    ld hl, $cce0
    ld a, [$d633]
    ld [hl], a
    ld de, $d63e
    ld h, $c1
    ld a, [de]
    ld [hl], a
    inc h
    inc e
    ld a, [de]
    ld [hl], a
    ld h, $c4
    ld a, [$d619]
    call L_00_04f4
    ld [hl], a
    inc h
    ld [hl], $0b
    ld h, $ce
    ld [hl], $40
    ld a, [$d637]
    ld [$c8e0], a
    ld a, [$d63d]
    ld [wActorAggression], a
    farcall L_00_0b6a, 1
    call L_02_6cf9
    jp SavePlayerPositions
L_02_42fe::
    ld bc, $001a
    ld a, c
    add a, a
    add a, c
    ld c, a
    ld hl, $5c2b
    ld de, $c950
    ld a, $03
    call FarCopyBytes
    ld a, $5e
    ld [wCurArea], a
    ld a, $04
    ld [$d639], a
    ld a, $7f
    ld [$d63c], a
    ld a, [$d619]
    cp a, $0b
    jr nz, .L_02_432c
    call L_02_4237
    jp .L_02_43b3
.L_02_432c:
    or a, a
    jr z, .L_02_4345
    dec a
    jr z, .L_02_4367
    dec a
    jr z, .L_02_4356
    ld hl, $3000
    push hl
    ld hl, $1812
    ld de, $1229
    ld bc, $2f1f
    xor a, a
    jr .L_02_4376
.L_02_4345:
    ld hl, $3230
    push hl
    ld hl, $1515
    ld de, $1500
    ld bc, $2727
    ld a, $20
    jr .L_02_4376
.L_02_4356:
    ld hl, $3730
    push hl
    ld hl, $1518
    ld de, $1500
    ld bc, $272f
    ld a, $21
    jr .L_02_4376
.L_02_4367:
    ld hl, $3460
    push hl
    ld hl, $1215
    ld de, $1800
    ld bc, $1f27
    ld a, $20
.L_02_4376:
    ld [wInventory], a
    or a, a
    jr z, .L_02_4381
    ld a, $01
    ld [$d620], a
.L_02_4381:
    ld a, h
    ld [$d613], a
    ld a, l
    ld [$d614], a
    ld a, d
    ld [$d615], a
    ld a, e
    ld [$d616], a
    ld a, b
    ld [$d634], a
    ld [$d633], a
    ld [$cce0], a
    ld a, c
    ld [$d636], a
    ld [$d635], a
    pop hl
    ld a, l
    ld [$d637], a
    ld [$c8e0], a
    ld a, h
    ld [$d618], a
    ld a, $30
    ld [$d632], a
.L_02_43b3:
    ld a, $5f
    ld [$d611], a
    ld a, $01
    ld [$d631], a
    ld hl, $c1e0
    ld [hl], $1e
    inc h
    ld [hl], $12
    ld h, $c4
    ld a, [$d619]
    call L_00_04f4
    ld [hl], a
    inc h
    ld [hl], $0b
    ld h, $ce
    ld [hl], $40
    ld a, [$d63d]
    ld [wActorAggression], a
    call L_02_6cf9
    call L_02_60d7
L_02_43e1::
    ldh a, [hAreaFlags]
    and a, $08
    ret nz
    call L_02_6102
    ld hl, $cce0
    ld a, [hl]
    ld [$d633], a
    ld de, $d63e
    ld h, $c1
    ld a, [hl]
    ld [de], a
    inc h
    inc e
    ld a, [hl]
    ld [de], a
    ld a, [wCurArea]
    ld [$d612], a
    ld hl, wInventory
    ld de, wTalkBuffer
    ld c, $fe
    call L_02_4452
    call L_02_609c
    ld hl, wTalkBuffer
    ld de, wInventory
    ld c, $60
    call L_02_4452
    ldh a, [hLinked]
    or a, a
    jr z, .L_02_443c
    ld hl, $d638
    ld de, $cf47
    ld c, $05
.L_02_4427:
    ld a, [de]
    xor a, [hl]
    ld b, a
    ld a, [hl]
    ld h, $d4
    set 7, l
    xor a, [hl]
    res 7, l
    ld h, $d6
    cpl
    and a, b
    xor a, [hl]
    ld [hl+], a
    inc e
    dec c
    jr nz, .L_02_4427
.L_02_443c:
    ld hl, $c950
    ld de, $d660
    ld c, $60
    call L_02_4452
    call L_02_60d7
    ld de, wInventory
    ld hl, wTalkBuffer
    ld c, $fe
L_02_4452::
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, L_02_4452
    ret
L_02_4459::
    ld d, b
    add a, e
    bit 7, a
    ret nz
    ld l, a
L_02_445f::
    ld a, [hl]
    and a, d
    ret z
    ld a, c
    cp a, $ff
    ret z
    ld a, l
    ld l, c
    ld h, $d4
    ld [hl], a
    inc h
    ld [hl], d
    ld h, $d7
    inc c
    ret
L_02_4471::
    ld l, e
    ld d, b
    rrc d
    jr nc, L_02_445f
    ldh a, [hScrollStepX]
    ld l, a
    and a, e
    cp a, l
    ret z
    ld l, e
    inc l
    jr L_02_445f
L_02_4481::
    ld l, e
    ld d, b
    rlc d
    jr nc, L_02_445f
    ldh a, [hScrollStepX]
    and a, l
    ret z
    dec l
    jr L_02_445f
L_02_448e::
    ld c, $80
    xor a, a
    ld [$c26e], a
    jr L_02_449d
L_02_4496::
    ld c, $00
    ldh a, [hAreaFlags]
    and a, $20
    ret nz
L_02_449d::
    ld de, $0201
    ldh a, [hMapWidthHalf]
    cp a, $20
    jr z, .L_02_44a9
    ld de, $0403
.L_02_44a9:
    ld a, d
    ldh [hScrollStepY], a
    ld a, e
    ldh [hScrollStepX], a
    ld a, l
    and a, $07
    ld b, a
    ld a, $80
    inc b
.L_02_44b6:
    dec b
    jr z, .L_02_44bc
    rrca
    jr .L_02_44b6
.L_02_44bc:
    ld b, a
    ld a, l
    rrc h
    rra
    rrc h
    rra
    rra
    and a, $7f
    ld l, a
    ld h, $d7
    bit 7, c
    ld c, $00
    jr z, .L_02_44d6
    ld a, [hl]
    and a, b
    jr z, .L_02_44e1
    jr .L_02_44d9
.L_02_44d6:
    ld a, [hl]
    and a, b
    ret z
.L_02_44d9:
    ld a, [hl]
    xor a, b
    ld [hl], a
    ld a, $01
    ld [$c26e], a
.L_02_44e1:
    ld e, l
    ldh a, [hScrollStepY]
    cpl
    inc a
    call L_02_4459
    ldh a, [hScrollStepY]
    call L_02_4459
    call L_02_4471
    call L_02_4481
.L_02_44f4:
    ld a, c
    or a, a
    ret z
    dec c
    ld l, c
    ld h, $d4
    ld a, [hl]
    inc h
    ld b, [hl]
    ld l, a
    ld h, $d7
    ld a, [hl]
    and a, b
    jr z, .L_02_44f4
    jr .L_02_44d9
L_02_4507::
    ldh a, [hAreaFlags]
    and a, $20
    jr z, .L_02_4516
    ld hl, wCellHidden
    ld bc, $0080
    jp FillBytes
.L_02_4516:
    ld de, wCellHidden
    ld hl, wMap
.L_02_451c:
    ld bc, $0008
.L_02_451f:
    ld a, [hl+]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $94
    jr z, .L_02_452d
    cp a, $95
    jr nz, .L_02_4530
.L_02_452d:
    scf
    jr .L_02_4542
.L_02_4530:
    cp a, $42
    jr c, .L_02_4540
    cp a, $46
    jr c, .L_02_4542
    cp a, $80
    jr c, .L_02_4540
    cp a, $86
    jr c, .L_02_4542
.L_02_4540:
    scf
    ccf
.L_02_4542:
    ccf
    rl b
    dec c
    jr nz, .L_02_451f
    ld a, b
    ld [de], a
    inc e
    ld a, [wMapLastPage]
    inc a
    cp a, h
    jr nz, .L_02_451c
    ret
L_02_4553::
    call L_02_4216
    ld hl, $9c0e
    ld d, h
    ld e, l
    call WaitForVBlank
    xor a, a
    ld [hl+], a
    ld c, $10
    ld a, $04
.L_02_4564:
    ld [hl+], a
    dec c
    jr nz, .L_02_4564
    rrca
    ld [hl], a
    ld c, $10
.L_02_456c:
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_4573
    inc h
.L_02_4573:
    ld a, e
    add a, $20
    ld e, a
    jr nc, .L_02_457a
    inc d
.L_02_457a:
    ld a, $05
    ld [de], a
    ld a, $07
    ld [hl], a
    dec c
    jr nz, .L_02_456c
    ld l, $2e
    ld a, $01
    ld [hl+], a
    ld c, $10
    ld a, $06
.L_02_458c:
    ld [hl+], a
    dec c
    jr nz, .L_02_458c
    rrca
    ld [hl], a
    jp SoundUpdateIfPending
L_02_4595::
    rlca
    rlca
    ld b, a
    ld h, $dd
    di
    ldh a, [hBgQueueWrite]
    ld l, a
    ld [hl], e
    inc l
    ld [hl], d
    inc l
    ld a, b
    ld [hl+], a
    ld a, l
    inc a
    jr z, .L_02_45a9
    dec a
.L_02_45a9:
    ldh [hBgQueueWrite], a
    ei
    ret
L_02_45ad::
    ld b, a
    swap a
    call L_02_45b4
    ld a, b
L_02_45b4::
    and a, $0f
    add a, $dc
    ld [hl+], a
    ret
L_02_45ba::
    ld a, [de]
    inc e
    ld b, a
    swap a
    call L_02_45c3
    ld a, b
L_02_45c3::
    and a, $0f
    jr nz, .L_02_45cb
    bit 7, c
    jr z, .L_02_45cf
.L_02_45cb:
    add a, $dc
    ld [hl], a
    dec c
.L_02_45cf:
    inc l
    ret
L_02_45d1::
    ld c, $00
    call L_02_45ba
    call L_02_45ba
    call L_02_45ba
    ld a, $dc
    ld [hl], a
    ret
L_02_45e0::
    bit 7, c
    jr z, .L_02_45e5
    ld [hl], a
.L_02_45e5:
    inc l
    ld [hl], a
    ret
L_02_45e8::
    and a, $7f
    ld e, a
    ld hl, $c000
    ld c, $ff
.L_02_45f0:
    inc c
    sub a, $06
    jr nc, .L_02_45f0
    add a, $06
    ld b, a
    ld a, c
    add a, $02
    swap a
    ld c, a
    ld [hl+], a
    ld a, b
    swap a
    add a, $20
    ld [hl+], a
    inc l
    inc l
    inc l
    add a, $08
    ld [hl-], a
    ld a, c
    ld [hl], a
    ld a, e
    add a, $20
    ld e, a
    ld d, $d6
    call WaitVideoIdle
    call WaitForVBlank
    ld hl, $9d1a
    ld a, [de]
    call L_02_45ad
    call $ff80
    jp SoundUpdateIfPending
L_02_4626::
    ld hl, wTalkBuffer
    ld d, h
    ld bc, $0028
    call FillBytes
    call GetBgCellIndexHere
    ld b, $0a
    ld h, $de
.L_02_4637:
    ld c, $0a
    push hl
.L_02_463a:
    ld a, [hl]
    cp a, $28
    jr nc, .L_02_4643
    ld e, a
    ld a, $01
    ld [de], a
.L_02_4643:
    call NextBgCellInRow
    dec c
    jr nz, .L_02_463a
    pop hl
    ld a, l
    add a, $10
    ld l, a
    dec b
    jr nz, .L_02_4637
    ld hl, wTalkBuffer
    ld bc, $0028
.L_02_4657:
    ld a, [hl+]
    add a, b
    ld b, a
    dec c
    jr nz, .L_02_4657
    ld [$c261], a
    ret
L_02_4661::
    set 5, l
    ld a, [hl]
    or a, a
    jr z, .L_02_466d
    sub a, $01
    daa
    ld [hl], a
    or a, a
    ret nz
.L_02_466d:
    res 5, l
    ld [hl], a
    ret
L_02_4671::
    push hl
    ld hl, $c250
    ld a, [hl]
    call L_02_45e8
    pop hl
    ld a, l
    and a, $7f
    ld c, a
    ld de, $9c51
    ld b, $06
    ld a, l
    and a, $7f
    ld c, a
    jr z, .L_02_4697
.L_02_4689:
    inc e
    inc e
    dec b
    jr nz, .L_02_4694
    ld b, $06
    ld a, e
    add a, $34
    ld e, a
.L_02_4694:
    dec c
    jr nz, .L_02_4689
.L_02_4697:
    push de
    ld a, [hl]
    or a, a
    jr nz, .L_02_469e
    ld a, $05
.L_02_469e:
    ld [wMetatileVariant], a
    call GetMetatileSlotEntry
    pop de
    jp L_02_4595
L_02_46a8::
    cp a, $26
    ret z
    cp a, $27
    ret z
    cp a, $28
    ret z
    cp a, $20
    jr z, .L_02_46b8
    cp a, $21
    ret nz
.L_02_46b8:
    ld de, $d634
    bit 7, l
    jr z, .L_02_46c1
    set 7, e
.L_02_46c1:
    cp a, $20
    jr z, .L_02_46cd
    sfx $1b
    inc e
    inc e
    ld a, [de]
    dec e
    jr .L_02_46db
.L_02_46cd:
    sfx $1a
    ld a, [de]
    ld b, a
    ld a, l
    rlca
    and a, $01
    add a, $e0
    ld e, a
    ld d, $cc
    ld a, b
.L_02_46db:
    ld [de], a
    call L_02_4661
    ld a, l
    rlca
    jr nc, .L_02_46e5
    xor a, a
    ret
.L_02_46e5:
    res 5, l
    call L_02_4671
    ld a, $02
    call RequestVBlankUpdate
    xor a, a
    ret
L_02_46f1::
    ld a, l
    ld [$c253], a
    ld a, h
    ld h, $c2
    ld b, a
    or a, a
    jr nz, .L_02_4701
    ld a, [hl]
    and a, $7f
    ld [hl], a
    ret
.L_02_4701:
    ld a, [hl]
    ld c, a
    rlca
    ret c
    ld a, b
    rla
    jr nc, .L_02_471d
    ld a, c
    add a, $06
    cp a, $12
    jr c, .L_02_4712
    sub a, $12
.L_02_4712:
    or a, $80
    ld [hl], a
    ld a, l
    cp a, $55
    ret z
    ld a, [hl]
    jp L_02_45e8
.L_02_471d:
    rla
    jr nc, .L_02_472b
    ld a, c
    sub a, $06
    cp a, $12
    jr c, .L_02_4712
    add a, $12
    jr .L_02_4712
.L_02_472b:
    rla
    jr nc, .L_02_4738
    ld a, c
    dec a
    cp a, $ff
    jr nz, .L_02_4712
    ld a, $11
    jr .L_02_4712
.L_02_4738:
    rla
    jr nc, .L_02_4744
    ld a, c
    inc a
    cp a, $12
    jr nz, .L_02_4712
    xor a, a
    jr .L_02_4712
.L_02_4744:
    rla
    jr nc, .L_02_4766
    ld de, $c3e0
    ld a, l
    cp a, $50
    jr z, .L_02_4750
    inc e
.L_02_4750:
    ld a, [de]
    or a, a
    ret nz
    ld a, [hl]
    or a, $80
    ld [hl], a
    ld a, l
    cp a, $50
    jp z, L_02_4ada
    ld a, [$c252]
    and a, $fd
    ld [$c252], a
    ret
.L_02_4766:
    rla
    jp nc, .L_02_47fb
    ldh a, [hAreaFlags]
    and a, $10
    ret nz
    ld a, [$c261]
    cp a, $23
    ret nc
    ld de, wItemCells
    ld c, $10
.L_02_477a:
    ld a, [de]
    inc a
    jr z, .L_02_4783
    inc e
    dec c
    jr nz, .L_02_477a
    ret
.L_02_4783:
    ld a, [hl]
    or a, $80
    ld [hl], a
    and a, $1f
    ld c, a
    ld a, l
    ld hl, wInventory
    cp a, $50
    jr z, .L_02_4794
    ld l, $80
.L_02_4794:
    ld a, l
    add a, c
    ld l, a
    ld a, [hl]
    or a, a
    ret z
    cp a, $5f
    ret z
    push de
    push hl
    ld a, l
    rlca
    and a, $01
    add a, $e0
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    call HalfCellsToMapAddr
    ld a, [hl]
.L_02_47af:
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $ef
    jr c, .L_02_47c2
    sub a, $ef
    add a, $b0
    ld c, a
    ld b, $c5
    ld a, [bc]
    jr .L_02_47af
.L_02_47c2:
    ld b, h
    ld c, l
    pop hl
    pop de
    cp a, $1f
    jr z, .L_02_47d4
    cp a, $60
    jr z, .L_02_47d4
    cp a, $88
    ret c
    cp a, $8e
    ret nc
.L_02_47d4:
    push hl
    push bc
    ld a, [bc]
    ld b, a
    ld a, [hl]
    ld [de], a
    ld [wMetatileVariant], a
    call L_02_4661
    inc d
    ld a, b
    ld [de], a
    inc d
    xor a, a
    ld [de], a
    ld d, $c7
    ld a, $30
    ld [de], a
    pop hl
    ld a, e
    sub a, $b0
    add a, $ef
    call ReplaceMapCell
    pop hl
    ld a, l
    rlca
    ret c
    jp .L_02_48f8
.L_02_47fb:
    rla
    jp nc, .L_02_48fb
    ld c, $00
.L_02_4801:
    ld b, [hl]
    ld a, [hl]
    or a, $80
    ld [hl], a
    ld a, l
    ld hl, wInventory
    cp a, $50
    jr z, .L_02_4810
    ld l, $80
.L_02_4810:
    ld d, h
    ld a, l
    add a, b
    ld l, a
    and a, $80
    add a, $17
    add a, c
    ld e, a
    ld a, [hl]
    cp a, $5f
    jr nz, .L_02_4839
    ld a, e
    and a, $7f
    sub a, $17
    inc a
    ld [$c262], a
    sfx $33
    ld a, l
    and a, $80
    jp z, L_02_4ada
    ld a, [$c252]
    and a, $fd
    ld [$c252], a
    ret
.L_02_4839:
    call L_02_46a8
    ret z
    ld a, [de]
    cp a, $5d
    ret z
    cp a, $5c
    ret z
    push bc
    ld b, a
    cp a, [hl]
    jr nz, .L_02_4855
    set 5, l
    ld a, [hl]
    res 5, l
    cp a, $99
    jr z, .L_02_489c
    xor a, a
    jr .L_02_48ae
.L_02_4855:
    set 5, l
    ld a, [hl]
    or a, a
    jr z, .L_02_48ab
    sub a, $01
    daa
    ld [hl], a
    or a, a
    jr z, .L_02_48ab
    res 5, l
    ld a, b
    or a, a
    jr z, .L_02_48ab
    ld a, [hl]
    cp a, b
    jr z, .L_02_48ab
    push hl
    ld a, l
    and a, $80
    ld l, a
    ld c, $11
.L_02_4873:
    ld a, [hl]
    cp a, b
    jr nz, .L_02_4880
    set 5, l
    ld a, [hl]
    res 5, l
    cp a, $99
    jr nz, .L_02_489e
.L_02_4880:
    inc l
    dec c
    jr nz, .L_02_4873
    ld a, l
    and a, $80
    ld l, a
    ld c, $11
.L_02_488a:
    ld a, [hl]
    or a, a
    jr z, .L_02_489e
    inc l
    dec c
    jr nz, .L_02_488a
    pop hl
    set 5, l
    ld a, [hl]
    add a, $01
    daa
    ld [hl], a
    res 5, l
.L_02_489c:
    pop bc
    ret
.L_02_489e:
    ld [hl], b
    call L_00_09dc
    ld b, l
    pop hl
    ld a, [hl]
    ld [de], a
    ld h, $d6
    ld l, b
    jr .L_02_48eb
.L_02_48ab:
    res 5, l
    ld a, [hl]
.L_02_48ae:
    ld [de], a
    set 5, l
    ld a, [hl]
    res 5, l
    or a, a
    jr nz, .L_02_48e6
    ld a, b
    or a, a
    jr z, .L_02_48e5
    push hl
    ld a, l
    and a, $80
    ld l, a
    ld c, $11
.L_02_48c2:
    ld a, [hl+]
    cp a, b
    jr nz, .L_02_48e1
    dec l
    set 5, l
    ld a, [hl]
    cp a, $99
    jr nz, .L_02_48d3
    res 5, l
    inc l
    jr .L_02_48e1
.L_02_48d3:
    call L_00_09dc
    pop hl
    ld [hl], $00
    set 5, l
    ld [hl], $00
    res 5, l
    jr .L_02_48eb
.L_02_48e1:
    dec c
    jr nz, .L_02_48c2
    pop hl
.L_02_48e5:
    ld [hl], b
.L_02_48e6:
    ld a, b
    or a, a
    call nz, L_00_09dc
.L_02_48eb:
    ld a, l
    rlca
    pop bc
    ret c
    ld a, $08
    dec c
    jr nz, .L_02_48f5
    rlca
.L_02_48f5:
    call RequestVBlankUpdate
.L_02_48f8:
    jp L_02_4671
.L_02_48fb:
    ld c, $01
    rla
    jp c, .L_02_4801
    ret
L_02_4902::
    ld hl, $c150
    ld bc, $7f28
    call FillBytes
    ld c, $21
    ld de, $c12f
.L_02_4910:
    ld a, [de]
    cp a, $20
    jr c, .L_02_4936
    cp a, $29
    jr c, .L_02_4921
    cp a, $2d
    jr c, .L_02_4936
    cp a, $49
    jr nc, .L_02_4936
.L_02_4921:
    ld b, $11
    ld hl, wInventory
.L_02_4926:
    cp a, [hl]
    jr z, .L_02_4936
    inc l
    dec b
    jr nz, .L_02_4926
    ld a, e
    sub a, $28
    add a, $50
    ld l, a
    ld h, d
    ld [hl], $00
.L_02_4936:
    inc e
    dec c
    jr nz, .L_02_4910
    ret
L_02_493b::
    call L_02_4626
    ld a, [$c252]
    or a, $01
    ld [$c252], a
    call WaitVideoIdle
    call ResetMetatileCache
    call ResetSpritesAndMissiles
    call WaitVideoIdle
    xor a, a
    ldh [rBGP], a
    ld a, $cf
    ldh [rLCDC], a
    ld a, $70
    ldh [rSCX], a
    xor a, a
    ldh [rSCY], a
    ld hl, D_02_71b1
.L_02_4963:
    ld a, [hl+]
    or a, a
    jr z, .L_02_496e
    push hl
    call GetMetatileSlotVariantEntry
    pop hl
    jr .L_02_4963
.L_02_496e:
    call WaitVideoIdle
    call WaitForVBlank
    ld hl, $9dce
    ld a, $08
    ld [hl+], a
    ld a, $06
    ld c, $10
.L_02_497e:
    ld [hl+], a
    dec c
    jr nz, .L_02_497e
    ld a, $0a
    ld [hl], a
    ld hl, $9d2e
    ld a, $08
    ld [hl+], a
    ld a, $06
    ld c, $10
.L_02_498f:
    ld [hl+], a
    dec c
    jr nz, .L_02_498f
    ld a, $0a
    ld [hl], a
    ld hl, $9d55
    ld a, $e6
    ld [hl+], a
    ld a, $0f
    ld [hl+], a
    inc l
    inc l
    ld a, $18
    ld [hl+], a
    inc a
    ld [hl+], a
    inc l
    ld a, [$d613]
    call L_02_45ad
    ld l, $79
    ld a, $12
    ld [hl+], a
    ld a, $0e
    ld [hl+], a
    inc l
    ld a, [$d614]
    call L_02_45ad
    ld l, $99
    ld a, $15
    ld [hl+], a
    ld a, $13
    ld [hl+], a
    inc l
    ld a, [$d615]
    call L_02_45ad
    ld l, $b5
    ld a, $18
    ld [hl+], a
    ld a, $ee
    ld [hl+], a
    ld de, $d61a
    call L_02_45d1
    ld hl, $9d11
    ld a, $0e
    ld [hl+], a
    ld a, $1a
    ld [hl+], a
    ld a, $e6
    ld [hl+], a
    ld a, $10
    ld [hl+], a
    ld a, $19
    ld [hl+], a
    ld a, $12
    ld [hl+], a
    ld a, $19
    ld [hl+], a
    ld a, $11
    ld [hl+], a
    ld a, $ee
    ld [hl], a
    call SoundUpdateIfPending
    ld a, $e4
    ldh [rBGP], a
    ld hl, wInventory
    ld de, $9c51
    ld bc, $0612
.L_02_4a07:
    ld a, [hl+]
    or a, a
    jr z, .L_02_4a17
    push hl
    push bc
    push de
    call GetMetatileSlotVariantEntry
    pop de
    call L_02_4595
    pop bc
    pop hl
.L_02_4a17:
    inc e
    inc e
    dec b
    jr nz, .L_02_4a22
    ld b, $06
    ld a, e
    add a, $34
    ld e, a
.L_02_4a22:
    dec c
    jr nz, .L_02_4a07
    call WaitVideoIdle
    ld a, $01
    ld [$c226], a
    ld a, [$d63a]
    ld b, a
    ld c, $18
    ld de, $9def
.L_02_4a36:
    rl b
    jr nc, .L_02_4a45
    push bc
    push de
    ld a, c
    call GetMetatileSlotVariantEntry
    pop de
    call L_02_4595
    pop bc
.L_02_4a45:
    inc c
    inc e
    inc e
    ld a, c
    cp a, $20
    jr nz, .L_02_4a36
    ld a, [$d616]
    or a, a
    jr z, .L_02_4a5c
    call GetMetatileSlotVariantEntry
    ld de, $9d75
    call L_02_4595
.L_02_4a5c:
    call WaitVideoIdle
    xor a, a
    ld [$c226], a
    ld de, $9d50
    ld a, [$d619]
    rlca
    rlca
    add a, $60
    ld b, a
    ld c, $04
.L_02_4a70:
    push bc
    push de
    ld a, b
    call GetMetatileSlotVariantEntry
    pop de
    call L_02_4595
    pop bc
    inc b
    inc e
    inc e
    ld a, c
    cp a, $03
    jr nz, .L_02_4a85
    ld e, $90
.L_02_4a85:
    dec c
    jr nz, .L_02_4a70
    ld hl, D_02_72c0
    ld de, $8000
    ld bc, $0901
    call CopyTilesToVram
    ld a, $ff
    ld [wSpriteKeys], a
    xor a, a
    ld [$c002], a
    add a, $02
    ld [$c006], a
    ld a, [$c250]
    or a, $80
    ld [$c250], a
    jp L_02_45e8
L_02_4aad::
    ld hl, $9c2f
    ld c, $02
.L_02_4ab2:
    call WaitForVBlank
    ld b, $08
.L_02_4ab7:
    ld a, $ef
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld a, l
    add a, $10
    ld l, a
    jr nc, .L_02_4ad0
    inc h
.L_02_4ad0:
    dec b
    jr nz, .L_02_4ab7
    call SoundUpdateIfPending
    dec c
    jr nz, .L_02_4ab2
    ret
L_02_4ada::
    call WaitVideoIdle
    call ResetMetatileCache
    call ResetSpritesAndMissiles
    call L_02_4aad
    xor a, a
    ldh [rBGP], a
    ld a, [$c252]
    and a, $7e
    ld [$c252], a
    ldh a, [hScrollX]
    ldh [rSCX], a
    ldh a, [hScrollY]
    ldh [rSCY], a
    farcall RedrawScreenEntry, 1
    call WaitVideoIdle
    farcall L_00_0386, 1
    ld a, [$c262]
    or a, a
    jr nz, .L_02_4b17
    ld hl, $d639
    bit 5, [hl]
    jr nz, .L_02_4b17
    ld a, $e4
    ldh [rBGP], a
    jr .L_02_4b1b
.L_02_4b17:
    xor a, a
    ldh [rOBP0], a
    inc a
.L_02_4b1b:
    ldh [hOamDmaPending], a
    jp EnableLcd
L_02_4b20::
    ret
L_02_4b21::
    ldh a, [hScrollStepX]
    ld c, a
    inc a
    cp a, $06
    jr nz, .L_02_4b2a
    xor a, a
.L_02_4b2a:
    ldh [hScrollStepX], a
    ld hl, $9adc
    inc c
    dec c
    jr z, .L_02_4b4b
    ld hl, $9b96
    dec c
    jr z, .L_02_4b4b
    ld l, $1a
    dec c
    jr z, .L_02_4b4b
    ld l, $d4
    dec c
    jr z, .L_02_4b4b
    ld l, $58
    dec c
    jr z, .L_02_4b4b
    ld hl, $9a9e
.L_02_4b4b:
    ld a, $fc
    cp a, [hl]
    jr z, .L_02_4b60
    ld [hl+], a
    ld [hl], $fe
    ld a, l
    add a, $1f
    ld l, a
    jr nc, .L_02_4b5a
    inc h
.L_02_4b5a:
    ld [hl], $fd
    inc l
    ld [hl], $ff
    ret
.L_02_4b60:
    ld [hl], $bc
    inc l
    ld [hl], $be
    ld a, l
    add a, $1f
    ld l, a
    jr nc, .L_02_4b6c
    inc h
.L_02_4b6c:
    ld [hl], $bd
    inc l
    ld [hl], $bf
    ret
L_02_4b72::
    call L_02_4c0a
    ldh a, [hScrollStepY]
    ld c, a
    inc a
    cp a, $28
    jr nz, .L_02_4b7e
    xor a, a
.L_02_4b7e:
    ldh [hScrollStepY], a
    ld a, c
    cp a, $14
    jr c, .L_02_4b92
    sub a, $14
    ld c, a
    add a, $50
    cp a, $5a
    jr c, .L_02_4b96
    add a, $07
    jr .L_02_4b96
.L_02_4b92:
    add a, $6c
    jr .L_02_4b96
.L_02_4b96:
    rrca
    rrca
    ld l, a
    and a, $3f
    or a, $40
    ld h, a
    ld a, l
    and a, $c0
    ld l, a
    ld a, c
    add a, $24
    cp a, $2e
    jr c, .L_02_4bab
    add a, $07
.L_02_4bab:
    rrca
    rrca
    ld e, a
    and a, $3f
    add a, $90
    cp a, $98
    jr c, .L_02_4bb8
    sub a, $10
.L_02_4bb8:
    ld d, a
    ld a, e
    and a, $c0
    ld e, a
    ld bc, $0b01
    jp CopyTilesToVram
L_02_4bc3::
    ld de, $3020
    ld c, $00
    call L_02_4bd7
    ld de, $2030
    call L_02_4bd4
    ld de, $2040
L_02_4bd4::
    call L_02_4bdd
L_02_4bd7::
    call L_02_4bdd
    call L_02_4bdd
L_02_4bdd::
    ld [hl], d
    inc l
    ld [hl], e
    inc l
    ld [hl], c
    inc l
    inc l
    ld a, d
    ld [hl+], a
    add a, $10
    ld d, a
    ld a, e
    add a, $08
    ld [hl+], a
    inc c
    inc c
    ld [hl], c
    inc c
    inc c
    inc l
    inc l
    ret
L_02_4bf5::
    ld hl, $c000
    ld d, $1c
.L_02_4bfa:
    ld a, [hl]
    or a, a
    jr z, .L_02_4c02
    dec [hl]
    inc l
    dec [hl]
    dec l
.L_02_4c02:
    inc l
    inc l
    inc l
    inc l
    dec d
    jr nz, .L_02_4bfa
    ret
L_02_4c0a::
    ldh a, [rSCX]
    cp a, $40
    jr c, .L_02_4c70
    ldh a, [$ff96]
    ld c, a
    ldh a, [$ff91]
    inc a
    ldh [$ff91], a
    and a, $0f
    cp a, c
    jr nz, .L_02_4c3f
    add a, $0b
    and a, $0f
    ldh [$ff96], a
    and a, $07
    swap a
    add a, $08
    ld e, a
    ld d, $01
    call L_02_4c82
    ld a, e
    add a, $10
    ld e, a
    call L_02_4c82
    ld a, e
    add a, $10
    ld e, a
    ld d, $11
    call L_02_4c82
.L_02_4c3f:
    ldh a, [rSCX]
    cp a, $60
    jr nz, .L_02_4c70
    ld hl, $c070
    ld b, $00
    ldh a, [$ff91]
    and a, $07
    jr nz, .L_02_4c51
    dec b
.L_02_4c51:
    ld d, $0c
.L_02_4c53:
    ld a, [hl]
    or a, a
    jr z, .L_02_4c68
    ld a, [hl]
    cp a, $50
    jr c, .L_02_4c60
    ld [hl], $00
    jr .L_02_4c68
.L_02_4c60:
    inc [hl]
    bit 7, b
    jr z, .L_02_4c68
    inc l
    inc [hl]
    dec l
.L_02_4c68:
    inc l
    inc l
    inc l
    inc l
    dec d
    jr nz, .L_02_4c53
    ret
.L_02_4c70:
    ld hl, $c070
    ld d, $0c
.L_02_4c75:
    ld a, [hl]
    or a, a
    jr z, .L_02_4c7a
    inc [hl]
.L_02_4c7a:
    inc l
    inc l
    inc l
    inc l
    dec d
    jr nz, .L_02_4c75
    ret
L_02_4c82::
    ld hl, $c070
    ld b, $06
.L_02_4c87:
    ld a, [hl]
    or a, a
    jr z, .L_02_4c97
    cp a, $a0
    jr nc, .L_02_4c97
    ld a, l
    add a, $08
    ld l, a
    dec b
    jr nz, .L_02_4c87
    ret
.L_02_4c97:
    ld c, $70
    jp L_02_4bdd
L_02_4c9c::
    cp a, b
    jr nz, .L_02_4cb3
    cp a, $17
    jr nz, .L_02_4ca4
    inc d
.L_02_4ca4:
    ld a, c
.L_02_4ca5:
    rlca
    rlca
    push hl
    ld [hl+], a
    inc l
    inc l
    inc l
    inc a
    inc a
    ld [hl], a
    pop hl
    ld a, $ff
    ret
.L_02_4cb3:
    cp a, c
    ret nz
    ld a, b
    cp a, $17
    jr nz, .L_02_4cbb
    inc d
.L_02_4cbb:
    ld a, b
    jr .L_02_4ca5
L_02_4cbe::
    ld hl, $c000
    ld de, $150d
.L_02_4cc4:
    ld a, [hl+]
    inc l
    or a, a
    jr z, .L_02_4d0e
    ld a, [hl]
    rrca
    rrca
    and a, $3f
    ld bc, $000b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    inc c
    inc b
    inc b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    inc c
    inc b
    call L_02_4c9c
    ld b, $17
    ld c, d
    call L_02_4c9c
    ld b, $17
    ld c, d
    call L_02_4c9c
.L_02_4d0e:
    inc l
    inc l
    inc l
    inc l
    inc l
    inc l
    dec e
    jr nz, .L_02_4cc4
    ret
L_02_4d18::
    ld hl, $c002
    ld e, $0e
.L_02_4d1d:
    ld a, [hl]
    cp a, $38
    jr c, .L_02_4d26
    sub a, $38
    jr .L_02_4d28
.L_02_4d26:
    add a, $38
.L_02_4d28:
    ld [hl+], a
    add a, $02
    inc l
    inc l
    inc l
    ld [hl+], a
    inc l
    inc l
    inc l
    dec e
    jr nz, .L_02_4d1d
    ret
L_02_4d36::
    ld hl, $c000
    ld d, $1c
.L_02_4d3b:
    ld a, [hl]
    or a, a
    jr z, .L_02_4d43
    inc [hl]
    inc l
    dec [hl]
    dec l
.L_02_4d43:
    inc l
    inc l
    inc l
    inc l
    dec d
    jr nz, .L_02_4d3b
    ret
L_02_4d4b::
    push hl
    ld hl, $c000
    ld c, $70
    xor a, a
.L_02_4d52:
    ld [hl+], a
    dec c
    jr nz, .L_02_4d52
    inc a
    ldh [hOamDmaPending], a
    pop hl
    ld de, $8000
    ld c, $07
    ld a, h
    or a, a
    jp nz, .L_02_4e07
    ld hl, $6600
    ld bc, $0b01
    call CopyTilesToVram
    push de
    call WaitForVBlank
    call SoundUpdateIfPending
    call L_02_4b72
    call $ff80
    pop de
    ld hl, D_02_7b00
    ld c, $0a
.L_02_4d80:
    push bc
    push de
    ld bc, $0b01
    call CopyTilesToVram
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_02_4d90
    inc d
.L_02_4d90:
    push hl
    push de
    call L_02_4b72
    call L_02_4b20
    pop de
    pop hl
    push de
    ld bc, $0b01
    call CopyTilesToVram
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_02_4da9
    inc d
.L_02_4da9:
    push hl
    push de
    call L_02_4b72
    call $ff80
    pop de
    pop hl
    pop bc
    dec c
    jr nz, .L_02_4d80
    push de
    ld hl, D_02_7e40
    ld bc, $0901
    call CopyTilesToVram
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_02_4dc9
    inc d
.L_02_4dc9:
    push hl
    push de
    call WaitForVBlank
    call SoundUpdateIfPending
    call L_02_4b72
    call L_02_4b20
    pop de
    pop hl
    ld bc, $0902
    call CopyTilesToVram
    push hl
    push de
    call L_02_4b72
    call $ff80
    pop de
    pop hl
    ld bc, $0902
    call CopyTilesToVram
    push hl
    push de
    call L_02_4b72
    call L_02_4b20
    pop de
    pop hl
    ld bc, $0902
    call CopyTilesToVram
    call L_02_4b72
    call $ff80
    jr .L_02_4e2c
.L_02_4e07:
    push bc
    ld bc, $0b02
    call CopyTilesToVram
    push hl
    push de
    call L_02_4b72
    call $ff80
    pop de
    pop hl
    ld bc, $0b02
    call CopyTilesToVram
    push hl
    push de
    call L_02_4b72
    call L_02_4b20
    pop de
    pop hl
    pop bc
    dec c
    jr nz, .L_02_4e07
.L_02_4e2c:
    ld hl, $c000
    ld de, $30a0
    ld c, $00
    call L_02_4bdd
    ld de, ApplyCellEffects
    call L_02_4bd4
    ld de, $10c0
    call L_02_4bdd
    call L_02_4bd4
    ld de, $10d0
    call L_02_4bd4
    ld a, $01
    ldh [hOamDmaPending], a
    ld b, $96
.L_02_4e52:
    push bc
    ld a, b
    and a, $07
    call z, L_02_4d18
    call L_02_4b72
    call $ff80
    call L_02_4b72
    call L_02_4b72
    call L_02_4b72
    call L_02_4b20
    pop bc
    call L_02_4d36
    dec b
    jr nz, .L_02_4e52
    ret
L_02_4e73::
    ld hl, $4000
    ld de, $8dc0
    ld bc, $0c01
    call CopyTilesToVram
    ld hl, $4040
    ld de, $8e00
    ld bc, $0c06
    jp CopyTilesToVram
L_02_4e8b::
    call L_02_4e73
    ld a, [$c252]
    and a, $cf
    ld [$c252], a
    ld a, $18
    call RequestVBlankUpdate
    jp L_02_57b2
L_02_4e9e::
    ld a, h
    add a, $03
    ld e, a
    ld d, $ce
    ld a, l
    ld [de], a
    push hl
    ld l, h
    ld bc, $1020
    call L_02_588d
    pop hl
    jr z, .L_02_4ec0
    ld b, l
    ld hl, $ce05
    ld a, [hl]
    and a, $01
    ld [hl], a
    ld a, b
    cp a, $02
    ret nz
    set 7, [hl]
    ret
.L_02_4ec0:
    ld a, $c5
    ldh [rLCDC], a
    ld a, l
    or a, a
    jr z, .L_02_4edf
    dec a
    jp z, L_02_5594
    dec a
    jp z, L_02_5333
    dec a
    jp z, L_02_65b4
    dec a
    jp z, L_02_6b0b
    dec a
    jp z, L_02_6c4e
    jp L_00_0538
.L_02_4edf:
    farcall SoundResetEntry
    sfx $4f
    ld hl, $4b00
    ld de, $9000
    ld bc, $0b40
    call CopyTilesToVram
    ld hl, $6000
    ld de, $8000
    ld bc, $0b18
    call CopyTilesToVram
    ld hl, wTalkBuffer
    ld b, $01
    call ClearPages
    ld hl, wTalkBuffer
    ld de, $8440
    ld bc, $0301
    call CopyTilesToVram
    ld hl, wTalkBuffer
    ld de, $85c0
    ld bc, $0301
    call CopyTilesToVram
    ld a, $03
    ld hl, $537d
    ld de, wTalkBuffer
    ld bc, $0100
    call FarCopyBytes
    ld hl, $65c0
    ld de, $8700
    ld bc, $0b01
    call CopyTilesToVram
    ld hl, wTalkBuffer
    ld de, $9800
    ld b, $04
.L_02_4f3f:
    push de
    ld de, $d500
    ld c, $40
.L_02_4f45:
    ld a, [hl+]
    sub a, $2c
    rlca
    rlca
    ld [de], a
    inc e
    inc a
    inc a
    ld [de], a
    dec e
    dec a
    set 5, e
    ld [de], a
    inc a
    inc a
    inc e
    ld [de], a
    res 5, e
    inc e
    ld a, e
    and a, $1f
    jr nz, .L_02_4f64
    ld a, e
    add a, $20
    ld e, a
.L_02_4f64:
    dec c
    jr nz, .L_02_4f45
    pop de
    push de
    push hl
    push bc
    ld hl, $d500
    ld bc, $0304
    call CopyTilesToVram
    pop bc
    pop hl
    pop de
    inc d
    dec b
    jr nz, .L_02_4f3f
    ld a, $e4
    ldh [rBGP], a
    xor a, a
    ldh [rSCX], a
    ldh [rSCY], a
    ldh [hScrollStepY], a
    ldh [hScrollStepX], a
    ldh [$ff91], a
    ld a, $07
    ldh [$ff96], a
    call L_02_5291
    ld l, $00
    call L_02_4bc3
    ld de, $4050
    ld c, $5c
    call L_02_4bdd
    ld de, $4060
    ld c, $5c
    call L_02_4bdd
    ld de, D_02_7060
    call L_02_4c82
    ld de, $8050
    call L_02_4c82
    ld de, $8070
    call L_02_4c82
    ld a, $c7
    ldh [rLCDC], a
    ldh [hOamDmaPending], a
    ld bc, $0007
.L_02_4fc1:
    push bc
    ld a, b
    cp a, $20
    call z, L_02_50e8
    pop bc
    push bc
    ld a, b
    and a, $0f
    cp a, c
    jr nz, .L_02_5002
    pop bc
    add a, $0b
    and a, $0f
    ld c, a
    push bc
    call L_02_4cbe
    ld hl, $c062
    ld a, [hl]
    cp a, $58
    jr nz, .L_02_5002
    dec l
    ld e, [hl]
    dec l
    ld a, [hl]
    add a, $10
    ld d, a
    push de
    call L_02_4c82
    pop de
    ld a, d
    add a, $10
    ld d, a
    ld a, e
    sub a, $10
    ld e, a
    push de
    call L_02_4c82
    pop de
    ld a, e
    add a, $20
    ld e, a
    call L_02_4c82
.L_02_5002:
    call L_02_4b72
    call $ff80
    call L_02_4b72
    call L_02_4b72
    call L_02_4b72
    call L_02_4b20
    call L_02_4bf5
    pop bc
    inc b
    ld a, b
    ldh [rSCX], a
    ldh [rSCY], a
    cp a, $60
    jr nz, .L_02_4fc1
    ld hl, $d63b
    bit 2, [hl]
    jr z, .L_02_5040
    ld hl, RstReset
    call L_02_4d4b
    ld hl, $6600
    call L_02_4d4b
    ld hl, $6d00
    call L_02_4d4b
    ld hl, $7400
    jr .L_02_5053
.L_02_5040:
    ld hl, $6600
    call L_02_4d4b
    ld hl, $7400
    ld a, [$d638]
    and a, $30
    jr z, .L_02_5053
    ld hl, $6d00
.L_02_5053:
    call L_02_4d4b
    ld b, $32
.L_02_5058:
    push bc
    call L_02_4b72
    call $ff80
    call L_02_4b72
    call L_02_4b72
    call L_02_4b20
    pop bc
    dec b
    jr nz, .L_02_5058
    xor a, a
    ldh [rBGP], a
    call L_02_4e8b
    ld de, $1000
    xor a, a
    call AddBcdToCounter
    ld de, $1000
    ldh a, [hLinked]
    or a, a
    ld a, $80
    call nz, AddBcdToCounter
    ld hl, $c5e2
    bit 1, [hl]
    call nz, RemoveObject
    ld a, [wCurArea]
    push af
    ld a, $fe
    ld [wCurArea], a
    ld hl, $d63b
    bit 2, [hl]
    ld l, $57
    jr nz, .L_02_50c6
    ld a, [$d638]
    ld l, $5c
    rlca
    jr c, .L_02_50c6
    ld l, $5f
    rlca
    jr c, .L_02_50c6
    ld l, $69
    rlca
    jr c, .L_02_50c6
    ld l, $73
    rlca
    jr c, .L_02_50c6
    ld l, $62
    rlca
    jr c, .L_02_50c6
    ld l, $6a
    rlca
    jr c, .L_02_50c6
    ld l, $6e
    rlca
    jr c, .L_02_50c6
    ld l, $65
.L_02_50c6:
    ld a, l
    inc a
    ld [wTalkSpeaker], a
    push af
    ld l, $00
    call L_02_58b3
    ldh a, [hLinked]
    or a, a
    jr z, .L_02_50e0
    pop af
    push af
    ld [$c9bb], a
    ld l, $01
    call L_02_58b3
.L_02_50e0:
    pop af
    pop af
    ld [wCurArea], a
    jp L_02_57b2
L_02_50e8::
    ld hl, $d63b
    bit 2, [hl]
    ld l, $92
    jr nz, .L_02_5119
    ld a, [$d638]
    ld l, $86
    rlca
    jr c, .L_02_5119
    ld l, $8c
    rlca
    jr c, .L_02_5119
    ld l, $90
    rlca
    jr c, .L_02_5119
    ld l, $87
    rlca
    jr c, .L_02_5119
    ld l, $85
    rlca
    jr c, .L_02_5119
    ld l, $8a
    rlca
    jr c, .L_02_5119
    ld l, $84
    rlca
    jr c, .L_02_5119
    ld l, $89
.L_02_5119:
    farcall SoundPlayIfIdleEntry
    ld l, $46
    farcall SoundPlayEntryB
    ret
L_02_5124::
    call L_02_5127
L_02_5127::
    ld b, $09
    call WaitForVBlank
.L_02_512c:
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    ld a, e
    add a, $17
    ld e, a
    jr nc, .L_02_5150
    inc d
.L_02_5150:
    dec b
    jr nz, .L_02_512c
    jp SoundUpdateIfPending
L_02_5156::
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    add a, e
    ld [hl+], a
    ld a, l
    add a, $10
    ld l, a
    jr nc, .L_02_517c
    inc h
.L_02_517c:
    ret
L_02_517d::
    ldh a, [hAreaFlags]
    and a, $03
    cp a, $03
    jp z, .L_02_5217
    or a, a
    jr z, .L_02_51d6
    dec a
    jr z, .L_02_51ad
    ld a, e
    and a, $01
    ld b, $f0
    jr z, .L_02_5195
    ld b, $0f
.L_02_5195:
    ld hl, wTalkBuffer
    bit 1, e
    jr z, .L_02_519e
    ld l, $20
.L_02_519e:
    ld a, e
    rlca
    rlca
    rlca
    rlca
    jr nc, .L_02_51a6
    inc h
.L_02_51a6:
    and a, $c0
    or a, l
    ld l, a
    jp .L_02_523e
.L_02_51ad:
    ld a, e
    and a, $03
    ld b, $c0
    jr z, .L_02_51c0
    ld b, $30
    dec a
    jr z, .L_02_51c0
    ld b, $0c
    dec a
    jr z, .L_02_51c0
    ld b, $03
.L_02_51c0:
    ld hl, wTalkBuffer
    bit 2, e
    jr z, .L_02_51c9
    ld l, $20
.L_02_51c9:
    ld a, e
    rlca
    rlca
    rlca
    jr nc, .L_02_51d0
    inc h
.L_02_51d0:
    and a, $c0
    or a, l
    ld l, a
    jr .L_02_51f4
.L_02_51d6:
    ld a, e
    and a, $01
    ld b, $f0
    jr z, .L_02_51df
    ld b, $0f
.L_02_51df:
    ld hl, wTalkBuffer
    bit 1, e
    jr z, .L_02_51e8
    ld l, $20
.L_02_51e8:
    ld a, e
    rlca
    rlca
    rlca
    rlca
    jr nc, .L_02_51f0
    inc h
.L_02_51f0:
    and a, $c0
    or a, l
    ld l, a
.L_02_51f4:
    ld a, d
    and a, $07
    rlca
    rlca
    add a, l
    ld l, a
    rl c
    jr nc, .L_02_520e
    ld a, b
    cpl
    and a, [hl]
    ld [hl+], a
    ld a, [hl]
    or a, b
    ld [hl+], a
    ld a, b
    cpl
    and a, [hl]
    ld [hl+], a
    ld a, [hl]
    or a, b
    ld [hl+], a
    ret
.L_02_520e:
    inc l
    ld a, [hl]
    or a, b
    ld [hl+], a
    inc l
    ld a, [hl]
    or a, b
    ld [hl+], a
    ret
.L_02_5217:
    ld a, e
    and a, $03
    ld b, $c0
    jr z, .L_02_522a
    ld b, $30
    dec a
    jr z, .L_02_522a
    ld b, $0c
    dec a
    jr z, .L_02_522a
    ld b, $03
.L_02_522a:
    ld hl, wTalkBuffer
    bit 2, e
    jr z, .L_02_5233
    ld l, $20
.L_02_5233:
    ld a, e
    rlca
    rlca
    rlca
    jr nc, .L_02_523a
    inc h
.L_02_523a:
    and a, $c0
    or a, l
    ld l, a
.L_02_523e:
    ld a, d
    and a, $0f
    rlca
    add a, l
    ld l, a
    rl c
    jr nc, .L_02_524c
    ld a, b
    cpl
    and a, [hl]
    ld [hl], a
.L_02_524c:
    inc l
    ld a, [hl]
    or a, b
    ld [hl], a
    ret
L_02_5251::
    ld a, [wCurArea]
    cp a, $5f
    ret z
    ldh a, [hAreaFlags]
    ld b, a
    ld hl, $c5e0
    ld de, $c000
.L_02_5260:
    bit 1, [hl]
    jr z, .L_02_5280
    ld h, $c2
    ld a, [hl]
    bit 1, b
    jr nz, .L_02_526c
    rlca
.L_02_526c:
    add a, $30
    ld [de], a
    inc e
    dec h
    ld a, [hl]
    rlca
    bit 0, b
    jr nz, .L_02_5278
    rlca
.L_02_5278:
    add a, $10
    ld [de], a
    inc e
    inc e
    inc e
    ld h, $c5
.L_02_5280:
    inc l
    jr nz, .L_02_5260
    ld h, d
    ld l, e
    ld c, $00
.L_02_5287:
    ld [hl], c
    inc l
    ld a, l
    cp a, $a0
    jr nz, .L_02_5287
    ldh [hOamDmaPending], a
    ret
L_02_5291::
    ld hl, $c000
    ld c, $a0
    xor a, a
.L_02_5297:
    ld [hl+], a
    dec c
    jr nz, .L_02_5297
    ret
L_02_529c::
    xor a, a
    ld [$cf44], a
    ld hl, D_02_7300
    ld de, $9080
    ld bc, $091e
    call CopyTilesToVram
    ld hl, D_02_7a80
    ld de, $8800
    ld bc, $090f
    call CopyTilesToVram
    call WaitVideoIdle
    ld c, $10
    ld de, $8000
    ld hl, D_02_72da
    call WaitForVBlank
.L_02_52c6:
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_02_52c6
    call SoundUpdateIfPending
    call L_02_5291
    ld c, $08
    ld hl, $c000
    ld de, D_02_72ea
    ld a, [$d63c]
    cpl
    ld b, a
    ld a, [$d63a]
    cpl
    and a, b
    ld b, a
    ld a, [$d638]
    cpl
    and a, b
    ld b, a
.L_02_52eb:
    ld a, b
    rlca
    ld b, a
    ld a, [de]
    inc de
    jr nc, .L_02_52f8
    ld [hl+], a
    ld a, [de]
    ld [hl+], a
    xor a, a
    ld [hl+], a
    ld [hl+], a
.L_02_52f8:
    inc de
    dec c
    jr nz, .L_02_52eb
    ld a, $01
    ld [$c226], a
    ldh [hOamDmaPending], a
    ld de, $9c2f
    ld hl, D_02_729a
    ld c, $08
.L_02_530b:
    ld b, $08
    push de
.L_02_530e:
    push bc
    ld a, [hl+]
    push hl
    call L_02_4595
    pop hl
    pop bc
    inc e
    inc e
    dec b
    jr nz, .L_02_530e
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_02_5323
    inc d
.L_02_5323:
    dec c
    jr nz, .L_02_530b
    call WaitVideoIdle
    xor a, a
    ld [$c226], a
    call L_02_5875
    jp L_02_557b
L_02_5333::
    ld a, $80
    ld [$ce05], a
    ld a, $07
    call GetMetatileSlotVariantEntry
    ld a, $08
    call GetMetatileSlotVariantEntry
    ld a, [wCurArea]
    cp a, $5f
    jp z, L_02_529c
    ld a, $09
    call GetMetatileSlotVariantEntry
L_02_534f::
    xor a, a
    ld [$cf44], a
    ld a, $01
    ld hl, $4000
    ld de, $c000
    ld bc, $00a0
    call FarCopyBytes
    ld de, RstReset
    ld b, $91
.L_02_5366:
    ld c, $10
    ldh a, [hAreaFlags]
    and a, $02
    jr nz, .L_02_5370
    ld c, $08
.L_02_5370:
    push bc
    ld hl, wTalkBuffer
    ld b, $02
    ld a, $ff
    ld c, $00
.L_02_537a:
    ld [hl+], a
    ld [hl], c
    inc l
    jr nz, .L_02_537a
    inc h
    dec b
    jr nz, .L_02_537a
.L_02_5383:
    push de
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $81
    jr z, .L_02_5399
    cp a, $83
    jr z, .L_02_5399
    cp a, $85
    jr nz, .L_02_539a
.L_02_5399:
    xor a, a
.L_02_539a:
    pop de
    ld b, a
    ld h, $c0
    ld c, a
    srl a
    ld l, a
    ld a, [hl]
    bit 0, b
    jr nz, .L_02_53a9
    swap a
.L_02_53a9:
    ld b, a
    ld a, $08
    bit 0, d
    jr z, .L_02_53b2
    ld a, $02
.L_02_53b2:
    bit 0, e
    jr z, .L_02_53b7
    rrca
.L_02_53b7:
    and a, b
    jr z, .L_02_53fb
    ld a, c
    cp a, $3d
    jr z, .L_02_53e3
    cp a, $3e
    jr z, .L_02_53f7
    cp a, $3f
    jr z, .L_02_53f7
    cp a, $2c
    jr c, .L_02_53df
    cp a, $30
    jr c, .L_02_53e3
    cp a, $63
    jr c, .L_02_53df
    cp a, $65
    jr c, .L_02_53e3
    cp a, $80
    jr c, .L_02_53df
    cp a, $a0
    jr c, .L_02_53e3
.L_02_53df:
    ld a, $80
    jr .L_02_53f7
.L_02_53e3:
    rrca
    rrca
    rrca
    and a, $1f
    add a, $80
    ld l, a
    ld a, c
    and a, $07
    ld c, a
    inc c
    ld a, [hl]
.L_02_53f1:
    dec c
    jr z, .L_02_53f7
    rlca
    jr .L_02_53f1
.L_02_53f7:
    ld c, a
    call L_02_517d
.L_02_53fb:
    inc e
    ldh a, [hMapWidthHalf]
    cp a, e
    jr nz, .L_02_5383
    ld e, $00
    inc d
    pop bc
    dec c
    push bc
    jp nz, .L_02_5383
    push de
    ld d, b
    ld e, $00
    ld hl, wTalkBuffer
    ld bc, $0208
    call CopyTilesToVram
    pop de
    pop bc
    inc b
    inc b
    ld a, b
    cp a, $98
    jr nz, .L_02_5422
    ld b, $88
.L_02_5422:
    ld a, [wMapHeight]
    cp a, d
    jp nz, .L_02_5366
    ld hl, $9c8f
    ld de, $1002
    call WaitForVBlank
.L_02_5432:
    ld a, d
    call L_02_5156
    ld a, d
    inc a
    call L_02_5156
    ld a, d
    add a, $20
    ld d, a
    rlca
    jr nc, .L_02_5432
    call SoundUpdateIfPending
    ld a, [wOutsideCell]
    cp a, $d5
    call nc, ResolveEventCell
    ld b, a
    ld h, $c0
    srl a
    ld l, a
    ld a, [hl]
    bit 0, b
    jr nz, .L_02_545a
    swap a
.L_02_545a:
    ld b, a
    and a, $0f
    jr z, .L_02_5461
    ld a, $ff
.L_02_5461:
    ld d, a
    ld c, $00
    bit 7, d
    jr z, .L_02_5469
    inc c
.L_02_5469:
    ld hl, $9050
    ld b, $08
    push de
    ld de, $90c0
    call WaitForVBlank
.L_02_5475:
    ld a, [hl+]
    or a, $01
    ld [de], a
    inc e
    ld a, [hl+]
    or a, c
    ld [de], a
    inc e
    dec b
    jr nz, .L_02_5475
    rrc c
    ld hl, $9070
    ld b, $08
.L_02_5488:
    ld a, [hl+]
    or a, $80
    ld [de], a
    inc e
    ld a, [hl+]
    or a, c
    ld [de], a
    inc e
    dec b
    jr nz, .L_02_5488
    call SoundUpdateIfPending
    pop de
    ld hl, $9c8e
    ld bc, $0c08
    call WaitForVBlank
.L_02_54a1:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_54a9
    inc h
.L_02_54a9:
    dec c
    jr nz, .L_02_54a1
    ld hl, $9c9f
    ld c, $08
    inc b
.L_02_54b2:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_54ba
    inc h
.L_02_54ba:
    dec c
    jr nz, .L_02_54b2
    ld hl, $8000
    ldh a, [hAreaFlags]
    ld e, a
    ld bc, $7000
    bit 0, e
    jr nz, .L_02_54cc
    ld b, $7e
.L_02_54cc:
    bit 1, e
    jr nz, .L_02_54d1
    ld c, b
.L_02_54d1:
    ld a, b
    ld [hl+], a
    ld [hl+], a
    ld a, c
    ld [hl+], a
    ld [hl+], a
    ld c, $0c
    xor a, a
.L_02_54da:
    ld [hl+], a
    dec c
    jr nz, .L_02_54da
    call SoundUpdateIfPending
    ld hl, wTalkBuffer
    xor a, a
    ld c, $80
.L_02_54e7:
    ld [hl+], a
    dec c
    jr nz, .L_02_54e7
    ld bc, rLCDC
    bit 7, d
    jr z, .L_02_54f3
    ld a, b
.L_02_54f3:
    ld [hl], b
    inc l
    ld [hl+], a
    dec c
    jr nz, .L_02_54f3
    ld b, $01
    call ClearPages
    ld hl, $d40e
    ld bc, rP1
    bit 7, d
    jr z, .L_02_5509
    ld c, b
.L_02_5509:
    ld de, $080c
.L_02_550c:
    ld [hl], b
    inc l
    ld [hl], c
    inc l
    ld a, l
    and a, $0f
    jr nz, .L_02_550c
    ld a, l
    add a, e
    ld l, a
    dec e
    dec e
    dec d
    jr nz, .L_02_550c
    ld de, $070c
    ld hl, $d49e
    ld bc, $0000
.L_02_5526:
    ld [hl], b
    inc l
    ld [hl], c
    inc l
    ld a, l
    and a, $0f
    jr nz, .L_02_5526
    ld a, l
    add a, e
    ld l, a
    dec e
    dec e
    dec d
    jr nz, .L_02_5526
    ld de, $8a00
    ld hl, wTalkBuffer
    ld bc, $0204
    call CopyTilesToVram
    call WaitForVBlank
    ld hl, $9dce
    ld [hl], $05
    ld l, $df
    ld [hl], $07
    ld hl, $9c6f
    ld c, $08
    ld a, $a0
.L_02_5556:
    ld [hl+], a
    inc a
    dec c
    jr nz, .L_02_5556
    ld c, $08
.L_02_555d:
    dec a
    ld [hl+], a
    dec c
    jr nz, .L_02_555d
    ld a, $af
    ld hl, $9d8f
    ld c, $08
.L_02_5569:
    ld [hl+], a
    dec a
    dec c
    jr nz, .L_02_5569
    ld c, $08
.L_02_5570:
    inc a
    ld [hl+], a
    dec c
    jr nz, .L_02_5570
    call SoundUpdateIfPending
    call L_02_5291
L_02_557b::
    call L_02_5251
    ld a, $e4
    ldh [rBGP], a
    ld a, $8b
    ldh [rLCDC], a
    ld a, $70
    ldh [rSCX], a
    xor a, a
    ldh [rSCY], a
    ldh [rOBP0], a
    ld a, $80
    ldh [hOamDmaPending], a
    ret
L_02_5594::
    ld hl, $54d7
    ld de, $9000
    ld bc, $0314
    call CopyTilesToVram
    ld hl, $54d7
    ld de, $9500
    ld c, $03
.L_02_55a8:
    push hl
    push de
    ld de, wTalkBuffer
    ld b, $02
    ld a, c
    cp a, $01
    jr nz, .L_02_55b5
    dec b
.L_02_55b5:
    push bc
    ld c, $00
    ld a, $03
    call FarCopyBytes
    pop bc
    push bc
    ld hl, wTalkBuffer
.L_02_55c2:
    ld a, [hl]
    ld de, RstBankSwitch
.L_02_55c6:
    rlca
    rr d
    dec e
    jr nz, .L_02_55c6
    ld [hl], d
    inc l
    jr nz, .L_02_55c2
    inc h
    dec b
    jr nz, .L_02_55c2
    pop bc
    pop de
    push bc
    ld hl, wTalkBuffer
    ld a, b
    rlca
    rlca
    ld c, a
    ld b, $03
    call CopyTilesToVram
    pop bc
    pop hl
    inc h
    inc h
    dec c
    jr nz, .L_02_55a8
    ld a, $03
    ld hl, $59d7
    ld de, wTalkBuffer
    ld bc, $00b4
    call FarCopyBytes
    ld hl, wTalkBuffer
    ld de, $9800
    call L_02_5124
    ld hl, wTalkBuffer
    ld de, $d509
    ld bc, $0ab4
.L_02_560a:
    ld a, [hl]
    add a, $50
    ld [de], a
    dec e
    dec b
    jr nz, .L_02_5618
    ld b, $0a
    ld a, e
    add a, $14
    ld e, a
.L_02_5618:
    inc l
    dec c
    jr nz, .L_02_560a
    ld hl, $d500
    ld de, $980a
    call L_02_5124
    call WaitForVBlank
    ld hl, D_02_71e7
    ld de, $8a00
    ld a, $20
    call CopyBytesA
    ld hl, $99ca
    ld a, $a0
    ld [hl+], a
    inc a
    ld [hl], a
    call SoundUpdateIfPending
    ld hl, $5a8b
    ld de, $8000
    ld bc, $0304
    call CopyTilesToVram
    ld hl, $5b4b
    ld de, $8100
    ld bc, $0304
    call CopyTilesToVram
    ld hl, D_02_7207
    ld de, $c000
    ld a, $20
    call CopyBytesA
    xor a, a
    ld [$ce06], a
    ld hl, $c020
    call L_02_582d
    ld l, $44
    call L_02_582d
    ld l, $68
    call L_02_582d
    ld l, $22
    xor a, a
    call L_02_585c
    ld l, $46
    ld a, $01
    call L_02_585c
    ld l, $6a
    ld a, $02
    call L_02_585c
    ld hl, $ce07
    ld a, $04
    ld [hl+], a
    ld a, $18
    ld [hl+], a
    ld [hl], $2c
    ld a, $e4
    ldh [rBGP], a
    ld a, $83
    ldh [rLCDC], a
    ld a, $1b
    ldh [rOBP0], a
    ldh [hOamDmaPending], a
    xor a, a
    ldh [rSCX], a
    ldh [rSCY], a
    ld [$ce05], a
    sfx $8f
    ld a, $08
    ld hl, $ce0b
    ld [hl+], a
    ld [hl], $fc
    inc l
    ld [hl], a
    ret
L_02_56b7::
    ld c, l
    ld b, h
    ld hl, $ce05
    ld a, b
    or a, a
    jr nz, .L_02_56c6
    ld a, c
    inc a
    or a, [hl]
    ld [hl], a
    jr .L_02_56cb
.L_02_56c6:
    ld a, c
    inc a
    and a, [hl]
    jr nz, .L_02_5727
.L_02_56cb:
    ld a, c
    or a, a
    ret nz
    ld a, [hl]
    rlca
    jr nc, .L_02_56f1
    ld a, [wActorPhase]
    or a, a
    ret nz
    ldh a, [rOBP0]
    cpl
    ldh [rOBP0], a
    ld a, [$cf44]
    or a, a
    jp z, L_02_5251
    ld a, [wCurArea]
    cp a, $5f
    jp z, L_02_5251
    call WaitVideoIdle
    jp L_02_534f
.L_02_56f1:
    call L_02_57ca
    ld a, [$ce0b]
    dec a
    ld [$ce0b], a
    ret nz
    ld hl, $ce0b
    ld [hl], $08
    inc l
    ld b, [hl]
    inc l
    ld c, [hl]
    ld hl, $c002
    ld e, $08
.L_02_570a:
    ld a, [hl]
    add a, b
    ld [hl+], a
    inc l
    inc l
    inc l
    dec e
    jr nz, .L_02_570a
    ld a, b
    add a, c
    bit 2, c
    ld c, a
    jr z, .L_02_571e
    ld a, b
    cpl
    inc a
    ld b, a
.L_02_571e:
    ld hl, $ce0c
    ld [hl], b
    inc l
    ld [hl], c
    ldh [hOamDmaPending], a
    ret
.L_02_5727:
    ld b, [hl]
    ld hl, $c252
    ld de, wTalkSpeaker
    ld a, $20
    bit 0, c
    jr z, .L_02_5736
    inc e
    rrca
.L_02_5736:
    cpl
    and a, [hl]
    ld [hl], a
    bit 0, c
    jr nz, .L_02_5741
    ld a, $c4
    ldh [rOBP0], a
.L_02_5741:
    ld a, b
    rlca
    jr nc, L_02_578b
    bit 0, c
    ret nz
L_02_5748::
    ld hl, $9c8e
    ld bc, $0508
    call WaitForVBlank
.L_02_5751:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5759
    inc h
.L_02_5759:
    dec c
    jr nz, .L_02_5751
    ld hl, $9c9f
    ld bc, $0708
.L_02_5762:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_576a
    inc h
.L_02_576a:
    dec c
    jr nz, .L_02_5762
    call SoundUpdateIfPending
    ld hl, $de00
    ld a, $ff
.L_02_5775:
    ld [hl], a
    inc l
    jr nz, .L_02_5775
    call WaitVideoIdle
    ld hl, wSpriteKeys
    ld bc, rWAVE
    call FillBytes
    call L_02_4ada
    jp L_00_09a4
L_02_578b::
    ld a, [wCurArea]
    push af
    ld a, $ff
    ld [wCurArea], a
    ld a, $fb
    ld [wPrevArea], a
    ld a, $58
    ld [de], a
    bit 0, c
    jr nz, .L_02_57a5
    push bc
    call L_02_4aad
    pop bc
.L_02_57a5:
    ld l, c
    call L_02_58b3
    pop af
    ld [wCurArea], a
    ld a, [wTalkPlayer]
    or a, a
    ret nz
L_02_57b2::
    ld hl, $de00
    ld a, $ff
.L_02_57b7:
    ld [hl], a
    inc l
    jr nz, .L_02_57b7
    call WaitVideoIdle
    call L_00_09a4
    ld hl, wSpriteKeys
    ld bc, rWAVE
    jp FillBytes
L_02_57ca::
    ld hl, $c020
    ldh a, [hFrameRandom]
    ld b, a
    and a, $03
    jr nz, .L_02_57f1
    rlc b
    rlc b
    ld a, b
    and a, $03
    jr nz, .L_02_57f1
    rlc b
    rlc b
    ld a, b
    and a, $03
    jr nz, .L_02_57f1
    rlc b
    rlc b
    ld a, b
    and a, $03
    jr nz, .L_02_57f1
    ld a, $02
.L_02_57f1:
    dec a
    jr z, .L_02_57fb
    ld l, $44
    dec a
    jr z, .L_02_57fb
    ld l, $68
.L_02_57fb:
    ld a, b
    and a, $f0
    call z, L_02_582d
    ld hl, $ce07
.L_02_5804:
    ld a, [hl]
    inc a
    cp a, $40
    jr nz, .L_02_580b
    xor a, a
.L_02_580b:
    ld [hl+], a
    push hl
    swap a
    and a, $03
    ld c, a
    ld a, l
    ld hl, $c022
    dec a
    jr z, .L_02_5820
    ld l, $46
    dec a
    jr z, .L_02_5820
    ld l, $6a
.L_02_5820:
    ld a, c
    call L_02_585c
    pop hl
    ld a, l
    cp a, $0a
    jr nz, .L_02_5804
    ldh [hOamDmaPending], a
    ret
L_02_582d::
    ld a, [$ce06]
.L_02_5830:
    push af
    add a, $5e
    ld c, a
    ld a, $72
    adc a, $00
    ld b, a
    ld a, [bc]
    or a, a
    jr nz, .L_02_5841
    pop af
    xor a, a
    jr .L_02_5830
.L_02_5841:
    inc bc
    ld d, a
    ld a, [bc]
    ld e, a
    pop af
    inc a
    inc a
    ld [$ce06], a
    ld bc, $7227
.L_02_584e:
    ld a, [bc]
    or a, a
    ret z
    inc bc
    add a, d
    ld [hl+], a
    ld a, [bc]
    inc bc
    add a, e
    ld [hl+], a
    inc l
    inc l
    jr .L_02_584e
L_02_585c::
    ld c, a
    rlca
    rlca
    rlca
    add a, c
    add a, $3a
    ld e, a
    ld a, $72
    adc a, $00
    ld d, a
    ld c, $09
.L_02_586b:
    ld a, [de]
    inc de
    ld [hl+], a
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_02_586b
    ret
L_02_5875::
    call WaitForVBlank
    ld hl, $9dce
    ld [hl], $05
    ld l, $df
    ld [hl], $07
    ld hl, $9d2e
    ld [hl], $05
    ld l, $3f
    ld [hl], $07
    jp SoundUpdateIfPending
L_02_588d::
    ld a, l
    ld [wTalkPlayer], a
    or a, a
    jr z, .L_02_589c
    ld a, [$c252]
    or a, b
    ld [$c252], a
    ret
.L_02_589c:
    ld a, [$c252]
    or a, c
    ld [$c252], a
    call WaitVideoIdle
    call ResetMetatileCache
    call ResetSpritesAndMissiles
    call WaitVideoIdle
    xor a, a
    ldh [rBGP], a
    ret
L_02_58b3::
    ld bc, $4080
    call L_02_588d
    jp nz, .L_02_5933
    ld a, $cf
    ldh [rLCDC], a
    ld a, $70
    ldh [rSCX], a
    xor a, a
    ldh [rSCY], a
    ld a, $07
.L_02_58c9:
    push af
    call GetMetatileSlotVariantEntry
    pop af
    inc a
    cp a, $18
    jr nz, .L_02_58c9
    ld c, $80
    ld a, [wTalkSpeaker]
    cp a, $09
    jr c, .L_02_58ed
    ld c, $84
    cp a, $11
    jr c, .L_02_58ed
    sub a, $53
    add a, $b9
    ld l, a
    ld a, $71
    adc a, $00
    ld h, a
    ld c, [hl]
.L_02_58ed:
    push bc
    ld b, $04
.L_02_58f0:
    push bc
    ld a, c
    call GetMetatileSlotVariantEntry
    pop bc
    inc c
    dec b
    jr nz, .L_02_58f0
    call L_02_5875
    pop bc
    ld a, c
    push af
    call GetMetatileSlotVariantEntry
    ld de, $9c50
    call L_02_4595
    pop af
    inc a
    push af
    call GetMetatileSlotVariantEntry
    ld de, $9c52
    call L_02_4595
    pop af
    inc a
    push af
    call GetMetatileSlotVariantEntry
    ld de, $9c90
    call L_02_4595
    pop af
    inc a
    call GetMetatileSlotVariantEntry
    ld de, $9c92
    call L_02_4595
    call WaitVideoIdle
    ld a, $e4
    ldh [rBGP], a
.L_02_5933:
    farcall TalkRunSpeakerEntry
    ld hl, wTalkSpeaker
    ld a, [wTalkPlayer]
    or a, a
    jr z, .L_02_5941
    inc l
.L_02_5941:
    set 7, [hl]
    ret
L_02_5944::
    ld c, l
    ld b, h
    ld a, b
    or a, a
    jr nz, .L_02_5955
    ld hl, wTalkSpeaker
    ld a, c
    or a, a
    jr z, .L_02_5952
    inc l
.L_02_5952:
    res 7, [hl]
    ret
.L_02_5955:
    ld hl, wTalkResume
    ld de, wTalkSpeaker
    ld a, c
    or a, a
    jr z, .L_02_5962
    inc l
    inc l
    inc e
.L_02_5962:
    ld a, [de]
    rlca
    ret c
    ld a, [de]
    or a, $80
    ld [de], a
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    or a, h
    jr nz, .L_02_597e
    ld [de], a
    ld a, c
    or a, a
    jp z, L_02_4ada
    ld a, [$c252]
    and a, $bf
    ld [$c252], a
    ret
.L_02_597e:
    dec hl
    call L_00_09e6
    cp a, $06
    jr z, L_02_59c5
    ld a, b
    and a, $f0
    jr nz, .L_02_5997
    ld a, [de]
    and a, $40
    ld [wTalkTest], a
    ld a, [de]
    or a, $40
    ld [de], a
    jr L_02_59c5
.L_02_5997:
    ld a, e
    cp a, $ba
    jr nz, L_02_59c0
    ld bc, $ef0b
    ld a, [de]
    xor a, $40
    ld [de], a
    and a, $40
    jr z, .L_02_59aa
    ld bc, $0bef
.L_02_59aa:
    ld de, $9dcf
    call L_02_59b3
    ld e, $ef
    ld b, c
L_02_59b3::
    ldh a, [rLY]
    cp a, $91
    jr c, L_02_59b3
    cp a, $9a
    jr nc, L_02_59b3
    ld a, b
    ld [de], a
    ret
L_02_59c0::
    ld a, [de]
    xor a, $40
    ld [de], a
    ret
L_02_59c5::
    push hl
    ld a, c
    ld [wTalkPlayer], a
    or a, a
    jr nz, L_02_59ef
    ld hl, $9cef
    ld c, $02
L_02_59d2::
    call WaitForVBlank
    ld b, $05
L_02_59d7::
    ld a, $ef
    ld d, $10
.L_02_59db:
    ld [hl+], a
    dec d
    jr nz, .L_02_59db
    ld a, l
    add a, $10
    ld l, a
    jr nc, .L_02_59e6
    inc h
.L_02_59e6:
    dec b
    jr nz, L_02_59d7
    call SoundUpdateIfPending
    dec c
    jr nz, L_02_59d2
L_02_59ef::
    pop hl
    farcall TalkRunScriptEntry
    ret
L_02_59f5::
    call L_02_5a09
    inc de
    inc de
    call L_02_5a09
    ld a, e
    add a, $3e
    ld e, a
    jr nc, .L_02_5a04
    inc d
.L_02_5a04:
    call L_02_5a09
    inc de
    inc de
L_02_5a09::
    ld a, c
    inc c
    jp L_02_4595
L_02_5a0e::
    ld [hl+], a
    ld [hl], b
    inc l
    ld [hl], c
    inc l
    inc l
    ld [hl+], a
    ld a, b
    add a, $08
    ld [hl+], a
    ld a, c
    add a, $02
    ld [hl+], a
    inc l
    ret
L_02_5a1f::
    call WaitForVBlank
    ld hl, $9800
    ld a, $70
    ld c, $12
    ld [hl+], a
    inc a
.L_02_5a2b:
    ld [hl+], a
    dec c
    jr nz, .L_02_5a2b
    inc a
    ld [hl], a
    ld hl, $9833
    ld bc, $7311
.L_02_5a37:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5a3f
    inc h
.L_02_5a3f:
    dec c
    jr nz, .L_02_5a37
    ld c, $12
    ld a, $74
    ld [hl-], a
    inc a
.L_02_5a48:
    ld [hl-], a
    dec c
    jr nz, .L_02_5a48
    inc a
    ld [hl], a
    ld hl, $9820
    ld bc, $7711
.L_02_5a54:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5a5c
    inc h
.L_02_5a5c:
    dec c
    jr nz, .L_02_5a54
    call SoundUpdateIfPending
    call WaitForVBlank
    ld hl, $9920
    ld c, $12
    ld a, $78
    ld [hl+], a
    inc a
.L_02_5a6e:
    ld [hl+], a
    dec c
    jr nz, .L_02_5a6e
    inc a
    ld [hl], a
    ld hl, $980a
    inc a
    ld [hl], a
    ld l, $2a
    ld bc, $7c11
.L_02_5a7e:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5a86
    inc h
.L_02_5a86:
    dec c
    jr nz, .L_02_5a7e
    ld [hl], $7d
    ld hl, $992a
    ld [hl], $7e
    jp SoundUpdateIfPending
L_02_5a93::
    call WaitForVBlank
    ld hl, $992a
    ld c, $08
    ld [hl], $6e
    inc l
    ld a, $69
.L_02_5aa0:
    ld [hl+], a
    dec c
    jr nz, .L_02_5aa0
    inc a
    ld [hl], a
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5aad
    inc h
.L_02_5aad:
    ld bc, $6308
.L_02_5ab0:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5ab8
    inc h
.L_02_5ab8:
    dec c
    jr nz, .L_02_5ab0
    ld hl, $992a
    ld [hl], $6e
    ld l, $4a
    ld bc, $6c08
.L_02_5ac5:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5acd
    inc h
.L_02_5acd:
    dec c
    jr nz, .L_02_5ac5
    ld [hl], $6d
    inc l
    ld c, $08
    ld a, $65
.L_02_5ad7:
    ld [hl+], a
    dec c
    jr nz, .L_02_5ad7
    dec a
    ld [hl], a
    ld hl, $c020
    ld [hl], $4d
    inc l
    ld [hl], $58
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    inc l
    ld [hl], $4d
    inc l
    ld [hl], $a5
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    inc l
    ld [hl], $00
    inc l
    inc l
    inc l
    inc l
    inc l
    ld [hl], $00
    jp SoundUpdateIfPending
L_02_5b04::
    call WaitForVBlank
    ld hl, $9940
    ld bc, $6708
.L_02_5b0d:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5b15
    inc h
.L_02_5b15:
    dec c
    jr nz, .L_02_5b0d
    ld c, $09
    ld a, $66
    ld [hl+], a
    dec a
.L_02_5b1e:
    ld [hl+], a
    dec c
    jr nz, .L_02_5b1e
    ld hl, $9920
    ld c, $09
    ld a, $68
    ld [hl+], a
    inc a
.L_02_5b2b:
    ld [hl+], a
    dec c
    jr nz, .L_02_5b2b
    ld [hl], $6e
    ld hl, $994a
    ld bc, $6c08
.L_02_5b37:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5b3f
    inc h
.L_02_5b3f:
    dec c
    jr nz, .L_02_5b37
    ld [hl], $6d
    ld hl, $c020
    ld [hl], $4d
    inc l
    ld [hl], $08
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    inc l
    ld [hl], $4d
    inc l
    ld [hl], $58
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    inc l
    ld [hl], $56
    inc l
    ld [hl], $5b
    inc l
    ld [hl], $20
    inc l
    ld [hl], $10
    inc l
    ld [hl], $9d
    inc l
    ld [hl], $5b
    inc l
    ld [hl], $20
    inc l
    ld [hl], $10
    jp SoundUpdateIfPending
L_02_5b79::
    ldh a, [hScrollStepY]
    or a, a
    jr z, .L_02_5b87
    dec a
    jr z, .L_02_5c00
    dec a
    jr z, L_02_5b04
    jp L_02_5a93
.L_02_5b87:
    call WaitForVBlank
    ld hl, $9800
    ld a, $60
    ld c, $09
    ld [hl+], a
    inc a
.L_02_5b93:
    ld [hl+], a
    dec c
    jr nz, .L_02_5b93
    ld hl, $9820
    ld bc, $6708
.L_02_5b9d:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5ba5
    inc h
.L_02_5ba5:
    dec c
    jr nz, .L_02_5b9d
    ld hl, $9920
    ld c, $09
    ld a, $68
    ld [hl+], a
    inc a
.L_02_5bb1:
    ld [hl+], a
    dec c
    jr nz, .L_02_5bb1
    ld hl, $980a
    ld [hl], $6b
    ld l, $2a
    ld bc, $6c08
.L_02_5bbf:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5bc7
    inc h
.L_02_5bc7:
    dec c
    jr nz, .L_02_5bbf
    ld [hl], $6e
    ld hl, $c020
    ld [hl], $10
    inc l
    inc a
    ld a, $5b
    ld [hl+], a
    ld [hl], $20
    inc l
    ld [hl], $10
    inc l
    ld [hl], $56
    inc l
    ld [hl+], a
    ld [hl], $20
    inc l
    ld [hl], $10
    inc l
    ld [hl], $59
    inc l
    ld [hl], $58
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    inc l
    ld [hl], $59
    inc l
    ld [hl], $08
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    jp SoundUpdateIfPending
.L_02_5c00:
    call WaitForVBlank
    ld hl, $980b
    ld a, $61
    ld c, $08
.L_02_5c0a:
    ld [hl+], a
    dec c
    jr nz, .L_02_5c0a
    inc a
    ld [hl], a
    ld hl, $9833
    ld bc, $6308
.L_02_5c16:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5c1e
    inc h
.L_02_5c1e:
    dec c
    jr nz, .L_02_5c16
    ld hl, $992a
    ld c, $08
    ld [hl], $6e
    inc l
    ld a, $69
L_02_5c2b::
    ld [hl+], a
    dec c
    jr nz, L_02_5c2b
    inc a
    ld [hl], a
    ld hl, $980a
    ld [hl], $6b
    ld l, $2a
    ld bc, $6c08
.L_02_5c3b:
    ld [hl], b
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_02_5c43
    inc h
.L_02_5c43:
    dec c
    jr nz, .L_02_5c3b
    ld hl, $c020
    ld [hl], $59
    inc l
    ld [hl], $58
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    inc l
    ld [hl], $59
    inc l
    ld [hl], $a5
    inc l
    ld [hl], $22
    inc l
    ld [hl], $10
    inc l
    ld [hl], $00
    inc l
    inc l
    inc l
    inc l
    inc l
    ld [hl], $00
    jp SoundUpdateIfPending
L_02_5c6d::
    call WaitForVBlank
    call Copy64Bytes
    inc e
    call Copy64Bytes
    call SoundUpdateIfPending
    call WaitForVBlank
    inc e
    call Copy64Bytes
    inc e
    call Copy64Bytes
    jp SoundUpdateIfPending
L_02_5c88::
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
    call L_02_6076
    ld hl, wTalkBuffer
    ld b, $01
    call ClearPages
    call L_02_609c
    jr nz, .L_02_5cca
    call L_02_606f
    call L_02_5291
    farcall L_03_400c
    ld a, [wFoundFloorCell]
    or a, a
    jr z, .L_02_5cb6
    call L_02_606f
    call L_02_4553
    or a, $ff
    ret
.L_02_5cb6:
    call L_02_64e3
    ld hl, $d6c0
    call L_02_64a5
    ld hl, $d6c0
    ld de, $d4c0
.L_02_5cc5:
    ld a, [hl+]
    ld [de], a
    inc e
    jr nz, .L_02_5cc5
.L_02_5cca:
    ld hl, wInventory
    ld b, $01
    call ClearPages
    ld hl, $d6c0
    ld de, $d4c0
.L_02_5cd8:
    ld a, [de]
    ld [hl+], a
    inc e
    jr nz, .L_02_5cd8
    ld a, $87
    ldh [rLCDC], a
    ld hl, $5800
    ld de, $9000
    ld bc, $0c10
    call CopyTilesToVram
    ld hl, $4c80
    ld de, $9400
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $9440
    ld hl, $4dc0
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $9480
    ld hl, $4d00
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $94c0
    ld hl, $4c00
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $9500
    ld hl, $4a40
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $9540
    ld hl, $40c0
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $9580
    ld hl, $4240
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $8000
    ld hl, $5000
    ld bc, $0d02
    call CopyTilesToVram
    ld de, $8080
    ld hl, $5480
    ld bc, $0d02
    call CopyTilesToVram
    ld de, $8100
    ld hl, $5240
    ld bc, $0d02
    call CopyTilesToVram
    ld de, $8180
    ld hl, $56c0
    ld bc, $0d02
    call CopyTilesToVram
    ld de, $8800
    ld hl, $4800
    ld bc, $0c02
    call CopyTilesToVram
    ld de, $8880
    ld hl, $4280
    ld bc, $0c06
    call CopyTilesToVram
    ld de, $8a00
    ld hl, $4440
    ld bc, $0c06
    call CopyTilesToVram
    ld a, $01
    ld [$c226], a
    ld c, $00
    ld de, $9841
    call L_02_59f5
    ld de, $9961
    call L_02_59f5
    ld de, $984b
    call L_02_59f5
    ld de, $996b
    call L_02_59f5
    ld de, $9847
    call L_02_5a09
    ld de, $9851
    call L_02_5a09
    ld de, $9967
    call L_02_5a09
    ld de, $9971
    call L_02_5a09
    ld de, $99b1
    call L_02_5a09
    ld de, $9887
    ld c, $20
    call L_02_5a09
    dec c
    ld de, $99a7
    call L_02_5a09
    ld de, $9891
    call L_02_5a09
    call WaitVideoIdle
    xor a, a
    ld [$c226], a
    ld hl, $98c1
    call WaitForVBlank
    ld a, $56
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld l, $cb
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld hl, $99e1
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld l, $eb
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld hl, $98e1
    ld a, $54
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld l, $eb
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld hl, $9a01
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld l, $0b
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld hl, $9901
    ld a, $59
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld l, $0b
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld hl, $9a21
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld l, $2b
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    call SoundUpdateIfPending
    ld hl, $c000
    ld bc, $4000
    ld a, $44
    call L_02_5a0e
    ld bc, $9208
    ld a, $44
    call L_02_5a0e
    ld bc, $4210
    ld a, $8a
    call L_02_5a0e
    ld bc, $9218
    ld a, $8a
    call L_02_5a0e
    ld bc, rTAC
    ld hl, wTalkBuffer
    xor a, a
.L_02_5e7e:
    ld [hl], a
    inc l
    jr nz, .L_02_5e7e
.L_02_5e82:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5e82
    inc l
    ld [hl], $e0
    inc l
    ld bc, rTAC
.L_02_5e8f:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5e8f
    inc l
    inc l
    ld bc, rTAC
.L_02_5e9a:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5e9a
    inc l
    ld [hl], $07
    inc l
    ld bc, $0708
.L_02_5ea7:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5ea7
    ld bc, rTAC
    inc l
    ld [hl], $07
    inc l
.L_02_5eb4:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5eb4
    ld bc, rTAC
    inc l
    inc l
.L_02_5ebf:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5ebf
    ld bc, rTAC
    inc l
    ld [hl], $e0
    inc l
.L_02_5ecc:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5ecc
    ld bc, $e008
.L_02_5ed5:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5ed5
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    ld a, $ff
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    inc l
    inc l
    inc l
    inc l
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    inc l
    inc l
    inc l
    inc l
    inc l
    ld b, $07
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    ld a, $ff
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    ld bc, $e007
.L_02_5f1e:
    inc l
    ld [hl+], a
    dec c
    jr nz, .L_02_5f1e
    inc l
    ld [hl], b
    inc l
    ld c, $08
.L_02_5f28:
    inc l
    ld [hl], b
    inc l
    dec c
    jr nz, .L_02_5f28
    ld c, $07
    inc l
    ld [hl], b
    inc l
.L_02_5f33:
    inc l
    ld [hl+], a
    dec c
    jr nz, .L_02_5f33
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    ld a, $ff
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    inc l
    inc l
    ld [hl], b
    call WaitForVBlank
    ld hl, D_02_7277
.L_02_5f54:
    ld a, [hl+]
    or a, a
    jr z, .L_02_5f63
    ld e, a
    ld a, [hl+]
    ld d, a
.L_02_5f5b:
    ld a, [hl+]
    or a, a
    jr z, .L_02_5f54
    ld [de], a
    inc e
    jr .L_02_5f5b
.L_02_5f63:
    call SoundUpdateIfPending
    ld de, wTalkBuffer
    ld hl, $9700
    call L_02_5c6d
    ld hl, $d500
    xor a, a
.L_02_5f73:
    ld [hl], a
    inc l
    jr nz, .L_02_5f73
    ld de, $d500
    ld hl, $9600
    call L_02_5c6d
    ld hl, wMap
    xor a, a
.L_02_5f84:
    ld [hl], a
    inc l
    jr nz, .L_02_5f84
    dec a
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    inc l
    ld [hl+], a
    ld l, $20
    ld a, $e0
    ld c, $08
.L_02_5f95:
    inc l
    ld [hl+], a
    dec c
    jr nz, .L_02_5f95
    ld de, wMap
    ld hl, $8200
    call L_02_5c6d
    call L_02_5a1f
    ld a, $04
    ldh [rSCY], a
    xor a, a
    ldh [hScrollStepY], a
    call L_02_5b79
    ld a, $e4
    ldh [rBGP], a
    ldh [rOBP1], a
    ld a, $c4
    ldh [rOBP0], a
    ldh [hOamDmaPending], a
    ld bc, $0010
.L_02_5fbf:
    push bc
    call ReadJoypad
    pop bc
    and a, $fc
    jr nz, .L_02_6003
    ld b, $00
.L_02_5fca:
    ld a, c
    rrca
    rrca
    jr nc, .L_02_5fde
    ld de, $d500
    rrca
    jr nc, .L_02_5fd6
    dec d
.L_02_5fd6:
    ld hl, $9600
    call L_02_5c6d
    jr .L_02_5fe4
.L_02_5fde:
    ldh a, [rLY]
    cp a, $8c
    jr nz, .L_02_5fde
.L_02_5fe4:
    dec c
    jr nz, .L_02_5fbf
    ld d, $02
    ld c, $10
    ld hl, $c002
    ldh a, [hScrollStepY]
    rlca
    rlca
    rlca
    add a, l
    ld l, a
.L_02_5ff5:
    ld a, [hl]
    xor a, $04
    ld [hl+], a
    inc l
    inc l
    inc l
    dec d
    jr nz, .L_02_5ff5
    ldh [hOamDmaPending], a
    jr .L_02_5fbf
.L_02_6003:
    ld d, a
    ld a, b
    or a, a
    jr nz, .L_02_5fca
    ld a, d
    ld b, a
    and a, $0c
    jr nz, .L_02_6038
    ld a, b
    and a, $30
    jr z, .L_02_6028
    call L_02_5a1f
    ldh a, [hScrollStepY]
    xor a, $01
.L_02_601a:
    ldh [hScrollStepY], a
    call L_02_5b79
    ld a, $01
    ldh [hOamDmaPending], a
    ld b, a
    ld c, $02
    jr .L_02_5fbf
.L_02_6028:
    ld a, b
    and a, $c0
    jr z, .L_02_6036
    call L_02_5a1f
    ldh a, [hScrollStepY]
    xor a, $02
    jr .L_02_601a
.L_02_6036:
    jr .L_02_5fbf
.L_02_6038:
    ldh a, [hScrollStepY]
    cp a, $03
    jr nz, .L_02_6044
    ldh a, [hHeld]
    cp a, $0b
    jr z, .L_02_6052
.L_02_6044:
    ldh a, [hScrollStepY]
    or a, a
    jr z, .L_02_6052
    cp a, $03
    jr z, .L_02_6052
    dec a
    jr nz, .L_02_6052
    ld a, $02
.L_02_6052:
    ld [$d619], a
    xor a, a
    ldh [rOBP1], a
    ldh [rBGP], a
    ldh [rSCY], a
    ld hl, $c000
.L_02_605f:
    ld [hl], a
    inc l
    jr nz, .L_02_605f
    inc a
    ldh [hOamDmaPending], a
    call L_02_6076
    ld a, $e4
    ldh [rBGP], a
    xor a, a
    ret
L_02_606f::
    ld d, $ef
    ld hl, $9c00
    jr L_02_607b
L_02_6076::
    ld d, $ef
L_02_6078::
    ld hl, $9800
L_02_607b::
    ld c, $04
.L_02_607d:
    call WaitForVBlank
    ld a, d
.L_02_6081:
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    inc l
    jr nz, .L_02_6081
    call SoundUpdateIfPending
    inc h
    dec c
    jr nz, .L_02_607d
    ret
L_02_6090::
    ld a, [hl+]
    and a, $0f
    ld b, a
    ld a, [hl+]
    and a, $0f
    swap a
    or a, b
    ld b, a
    ret
L_02_609c::
    ld a, $0a
    ld de, RstReset
    ld [de], a
    ld c, e
    ld hl, $a000
.L_02_60a6:
    call L_02_6090
    ld a, b
    xor a, d
    rlca
    ld d, a
    ld a, b
    add a, e
    ld e, a
    ld a, b
    ld b, $d6
    ld [bc], a
    inc c
    ld a, c
    cp a, $fe
    jr nz, .L_02_60a6
    call L_02_6090
    inc d
    cp a, d
    jr nz, .L_02_60c5
    call L_02_6090
    cp a, e
.L_02_60c5:
    push af
    xor a, a
    ld [$0000], a
    pop af
    ret
L_02_60cc::
    ld b, a
    and a, $0f
    ld [hl+], a
    ld a, b
    swap a
    and a, $0f
    ld [hl+], a
    ret
L_02_60d7::
    ld a, $0a
    ld de, RstReset
    ld [de], a
    ld c, e
    ld hl, $a000
.L_02_60e1:
    ld b, $d6
    ld a, [bc]
    call L_02_60cc
    ld a, b
    xor a, d
    rlca
    ld d, a
    ld a, b
    add a, e
    ld e, a
    inc c
    ld a, c
    cp a, $fe
    jr nz, .L_02_60e1
    ld a, d
    inc a
    call L_02_60cc
    ld a, e
    call L_02_60cc
    xor a, a
    ld [$0000], a
    ret
L_02_6102::
    ldh a, [hLinked]
    or a, a
    jr z, .L_02_610c
    ldh a, [hAreaFlags]
    and a, $18
    ret nz
.L_02_610c:
    ld a, [wCurArea]
    ld b, a
    rrca
    rrca
    rrca
    and a, $1f
    add a, $40
    ld l, a
    ld h, $d6
    ld a, b
    and a, $07
    ld b, a
    inc b
    ld a, $80
.L_02_6121:
    dec b
    jr z, .L_02_6127
    rrca
    jr .L_02_6121
.L_02_6127:
    ld b, [hl]
    ld c, a
    or a, b
    ld [hl], a
    ld a, c
    and a, b
    jr nz, .L_02_613e
    push hl
    push bc
    ld de, Entry
    xor a, a
    call AddBcdToCounter
    pop bc
    pop hl
    ldh a, [hLinked]
    or a, a
    ret z
.L_02_613e:
    set 7, l
    ld a, c
    ld b, [hl]
    or a, b
    ld [hl], a
    ld a, c
    and a, b
    ret nz
    ld a, $80
    ld de, Entry
    jp AddBcdToCounter
L_02_614f::
    push bc
    push de
    call L_02_4bdd
    pop de
    ld a, c
    pop bc
    ld c, a
    ld a, e
    add a, $10
    ld e, a
    dec b
    jr nz, L_02_614f
    ret
L_02_6160::
    ld c, $06
L_02_6162::
    ld b, $06
    ld hl, $c080
L_02_6167::
    dec [hl]
    inc l
    bit 0, c
    jr nz, L_02_616e
    inc [hl]
L_02_616e::
    inc l
    inc l
    inc l
    dec b
    jr nz, L_02_6167
    ld a, $01
    ldh [hOamDmaPending], a
    call WaitVideoIdle
    dec c
    jr nz, L_02_6162
    ret
L_02_617f::
    ld d, a
    ld c, $1b
.L_02_6182:
    ld b, $06
    ld hl, $c080
.L_02_6187:
    inc [hl]
    bit 1, d
    jr z, .L_02_618e
    dec [hl]
    dec [hl]
.L_02_618e:
    inc l
    inc l
    inc l
    inc l
    dec b
    jr nz, .L_02_6187
    ld a, $01
    ldh [hOamDmaPending], a
    call WaitVideoIdle
    dec c
    jr nz, .L_02_6182
L_02_619f::
    ld c, $06
.L_02_61a1:
    ld b, $06
    ld hl, $c080
.L_02_61a6:
    inc [hl]
    inc l
    bit 0, c
    jr nz, .L_02_61ad
    dec [hl]
.L_02_61ad:
    inc l
    inc l
    inc l
    dec b
    jr nz, .L_02_61a6
    ld a, $01
    ldh [hOamDmaPending], a
    call WaitVideoIdle
    dec c
    jr nz, .L_02_61a1
    ret
L_02_61be::
    ld b, $06
    ld hl, $c080
.L_02_61c3:
    bit 7, e
    jr z, .L_02_61ca
    dec [hl]
    jr .L_02_61cf
.L_02_61ca:
    bit 0, e
    jr z, .L_02_61cf
    inc [hl]
.L_02_61cf:
    inc l
    inc [hl]
    bit 0, d
    jr nz, .L_02_61d7
    dec [hl]
    dec [hl]
.L_02_61d7:
    inc l
    inc l
    inc l
    dec b
    jr nz, .L_02_61c3
    ld a, $01
    ldh [hOamDmaPending], a
    jp WaitVideoIdle
L_02_61e4::
    ld d, a
    ld c, $19
.L_02_61e7:
    ld e, $00
    ld a, c
    and a, $03
    jr nz, .L_02_61f0
    ld e, $80
.L_02_61f0:
    call L_02_61be
    dec c
    jr nz, .L_02_61e7
    ld c, $17
    ld e, $00
.L_02_61fa:
    call L_02_61be
    dec c
    jr nz, .L_02_61fa
    ld c, $19
.L_02_6202:
    ld e, $00
    ld a, c
    and a, $03
    jr nz, .L_02_620b
    ld e, $01
.L_02_620b:
    call L_02_61be
    dec c
    jr nz, .L_02_6202
    jp L_02_619f
L_02_6214::
    ld b, $00
.L_02_6216:
    push bc
    ld hl, $4000
    ld de, $9000
    ld bc, $0940
    call CopyTilesToVram
    ld hl, $5000
    ld de, $8000
    ld bc, $0912
    call CopyTilesToVram
    ld a, $03
    ld hl, $547d
    ld de, wTalkBuffer
    ld bc, $005a
    call FarCopyBytes
    call WaitVideoIdle
    ld b, $09
    ld hl, $9800
    ld de, wTalkBuffer
.L_02_6248:
    call WaitForVBlank
    ld c, $0a
.L_02_624d:
    ld a, [de]
    rlca
    rlca
    inc e
    ld [hl+], a
    add a, $02
    ld [hl-], a
    set 5, l
    dec a
    ld [hl+], a
    add a, $02
    ld [hl+], a
    res 5, l
    dec c
    jr nz, .L_02_624d
    ld a, l
    add a, $2c
    ld l, a
    jr nc, .L_02_6268
    inc h
.L_02_6268:
    call SoundUpdateIfPending
    dec b
    jr nz, .L_02_6248
    call L_02_5291
    ld bc, $0500
    ld l, c
    ld de, $1008
    call L_02_614f
    ld de, $2018
    ld b, $05
    call L_02_614f
    ld b, $03
    ld de, $3018
    call L_02_614f
    ld c, $34
    ld de, $6015
    call L_02_4bdd
    ld c, $34
    ld de, D_02_7c15
    call L_02_4bdd
    ld c, $34
    ld de, D_02_7c5e
    call L_02_4bdd
    ld a, c
    pop bc
    push bc
    ld c, a
    inc b
    dec b
    jr z, .L_02_62d6
    dec b
    jr nz, .L_02_62c2
    ld de, $616e
    call L_02_4bdd
    ld de, D_02_715e
    call L_02_4bdd
    ld de, D_02_716e
    call L_02_4bdd
    jr .L_02_62e8
.L_02_62c2:
    ld de, $466e
    call L_02_4bdd
    ld de, $565e
    call L_02_4bdd
    ld de, $566e
    call L_02_4bdd
    jr .L_02_62e8
.L_02_62d6:
    ld de, $6125
    call L_02_4bdd
    ld de, D_02_7115
    call L_02_4bdd
    ld de, D_02_7125
    call L_02_4bdd
.L_02_62e8:
    ld b, $06
    ld hl, $c083
    ld a, $10
.L_02_62ef:
    ld [hl+], a
    inc l
    inc l
    inc l
    dec b
    jr nz, .L_02_62ef
    ld a, $87
    ldh [rLCDC], a
    ld a, $e4
    ldh [rBGP], a
    ld a, $e1
    ldh [rOBP0], a
    ld a, $c4
    ldh [rOBP1], a
    ldh [hOamDmaPending], a
    pop bc
    ld c, $ff
.L_02_630b:
    push bc
.L_02_630c:
    call ReadJoypad
    pop bc
    or a, a
    jr nz, .L_02_6316
    ld c, a
    jr .L_02_630b
.L_02_6316:
    ld d, a
    ld a, c
    or a, a
    jr nz, .L_02_630b
    ld c, d
    ld a, d
    and a, $0c
    jr nz, .L_02_6349
    ld a, d
    and a, $30
    jr nz, .L_02_633a
    ld a, d
    and a, $c0
    jr z, .L_02_630b
    push bc
    call L_02_6160
    pop bc
    ld a, b
    xor a, $02
    ld b, a
    push bc
    call L_02_617f
    jr .L_02_630c
.L_02_633a:
    push bc
    call L_02_6160
    pop bc
    ld a, b
    xor a, $01
    ld b, a
    push bc
    call L_02_61e4
    jr .L_02_630c
.L_02_6349:
    push bc
    call L_02_5291
    inc a
    ldh [hOamDmaPending], a
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
    ldh [rOBP1], a
    call L_02_4e73
    ld a, $18
    call RequestVBlankUpdate
    call WaitVideoIdle
    call L_02_4196
    jr nz, .L_02_636d
    call L_02_41db
    call z, L_02_4196
.L_02_636d:
    pop bc
    inc b
    dec b
    jr nz, .L_02_637a
    call L_02_609c
    jp z, L_02_42ac
    ld b, $02
.L_02_637a:
    dec b
    jr nz, .L_02_6385
    call L_02_63ca
    ld b, $01
    jp .L_02_6216
.L_02_6385:
    dec b
    jr nz, .L_02_63a7
    call L_02_5c88
    jp nz, L_02_6214
    call L_02_606f
    call L_02_5291
    farcall L_03_4003
    ld l, $ff
    farcall L_06_6000
    call L_02_42fe
    ld a, $fd
    ld [wCurArea], a
    ret
.L_02_63a7:
    farcall L_06_6003
    ld b, $03
    jp .L_02_6216
L_02_63b0::
    inc l
    ld a, [de]
    inc e
    or a, a
    jr nz, .L_02_63b9
    ld [hl], $e6
    ret
.L_02_63b9:
    cp a, $1a
    jr nz, .L_02_63c0
    ld [hl], $ef
    ret
.L_02_63c0:
    dec a
    jr nz, .L_02_63c6
    ld [hl], $e7
    ret
.L_02_63c6:
    add a, $7f
    ld [hl], a
    ret
L_02_63ca::
    call L_02_6076
    call L_02_65a9
    ld a, $87
    ldh [rLCDC], a
    ldh [hOamDmaPending], a
    call L_02_609c
    jr z, .L_02_63e3
    ld hl, wInventory
    ld b, $01
    call ClearPages
.L_02_63e3:
    ld hl, $d6c0
    ld de, $d4c0
    ld a, $40
    call CopyBytesA
    ld hl, $d61a
    ld de, $d4c0
    call L_02_64e9
    ld hl, $d4c0
    call L_02_64a5
    ld hl, $41c0
    ld de, $9000
    ld bc, $0c02
    call CopyTilesToVram
    ld hl, $4280
    ld de, $8800
    ld bc, $0c0e
    call CopyTilesToVram
    ld hl, D_02_72fa
    ld de, $9864
    call WaitForVBlank
.L_02_641e:
    ld a, [hl+]
    or a, a
    jr z, .L_02_6428
    add a, $3b
    ld [de], a
    inc e
    jr .L_02_641e
.L_02_6428:
    call SoundUpdateIfPending
    ld hl, $9800
    ld c, $12
    ld de, RstSoundNear
    call WaitForVBlank
    ld [hl], $00
    inc l
    ld a, $04
.L_02_643b:
    ld [hl+], a
    dec c
    jr nz, .L_02_643b
    ld [hl], $02
    ld l, $20
    ld a, $05
    ld c, $10
.L_02_6447:
    ld [hl], a
    add hl, de
    dec c
    jr nz, .L_02_6447
    ld [hl], $01
    inc l
    ld a, $06
    ld c, $12
.L_02_6453:
    ld [hl+], a
    dec c
    jr nz, .L_02_6453
    ld [hl], $03
    ld hl, $9833
    ld a, $07
    ld c, $10
.L_02_6460:
    ld [hl], a
    add hl, de
    dec c
    jr nz, .L_02_6460
    call SoundUpdateIfPending
    ld hl, $98a2
    ld de, $d4f6
    ld c, $0a
.L_02_6470:
    push bc
    push hl
    push de
    call WaitForVBlank
    call L_02_45d1
    inc l
    call L_02_63b0
    call L_02_63b0
    call L_02_63b0
    call SoundUpdateIfPending
    pop de
    ld a, e
    sub a, $06
    ld e, a
    pop hl
    ld bc, $0020
    add hl, bc
    pop bc
    dec c
    jr nz, .L_02_6470
    ld a, $e4
    ldh [rBGP], a
    ld a, $c4
    ldh [rOBP0], a
    call WaitForButtonPress
    xor a, a
    ldh [rOBP0], a
    ldh [rBGP], a
    ret
L_02_64a5::
    ld c, $00
    push hl
    ld d, h
    ld e, $09
.L_02_64ab:
    push de
    ld a, l
    add a, $06
    ld e, a
    push hl
    push de
    ld b, $03
.L_02_64b4:
    ld a, [de]
    cp a, [hl]
    jr c, .L_02_64c3
    jr nz, .L_02_64bf
    inc e
    inc l
    dec b
    jr nz, .L_02_64b4
.L_02_64bf:
    pop de
    pop hl
    jr .L_02_64d5
.L_02_64c3:
    pop de
    pop hl
    push hl
    ld b, $06
.L_02_64c8:
    ld a, [de]
    ld c, a
    ld a, [hl]
    ld [de], a
    ld a, c
    ld [hl+], a
    inc e
    dec b
    jr nz, .L_02_64c8
    pop hl
    ld c, $01
.L_02_64d5:
    pop de
    ld a, l
    add a, $06
    ld l, a
    dec e
    jr nz, .L_02_64ab
    pop hl
    ld a, c
    or a, a
    ret z
    jr L_02_64a5
L_02_64e3::
    ld hl, $d61a
    ld de, $d6c0
L_02_64e9::
    ld c, $06
.L_02_64eb:
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_02_64eb
    ret
L_02_64f2::
    xor a, a
    sub a, e
    ld l, a
    ld a, $08
    sbc a, d
    rl l
    rla
    rlca
    rlca
    ld c, a
    push de
    push bc
    ld a, e
    and a, $7f
    ld hl, D_02_7131
    add a, l
    ld l, a
    jr nc, .L_02_650b
    inc h
.L_02_650b:
    ld a, [hl]
    call L_02_6769
    ld a, h
    rl l
    rla
    rl l
    rla
    add a, $50
    pop bc
    pop de
    ld d, a
    push de
    ld a, e
    add a, $20
    and a, $7f
    ld hl, D_02_7131
    add a, l
    ld l, a
    jr nc, .L_02_6529
    inc h
.L_02_6529:
    ld a, [hl]
    call L_02_6769
    ld a, h
    rl l
    rla
    rl l
    rla
    add a, $50
    pop de
    ld e, a
    ret
L_02_6539::
    ld hl, wTalkBuffer
.L_02_653c:
    ld e, [hl]
    inc l
    ld d, [hl]
    inc l
    ld a, d
    or a, e
    jr z, .L_02_65a1
    ld a, d
    cp a, $80
    jr c, .L_02_6557
    inc de
    ld a, d
    or a, e
    jr nz, .L_02_654f
    inc de
.L_02_654f:
    dec l
    dec l
    ld [hl], e
    inc l
    ld [hl], d
    inc l
    jr .L_02_65a1
.L_02_6557:
    cp a, $07
    jr nz, .L_02_6574
    xor a, a
    dec l
    dec l
    ld [hl+], a
    ld [hl+], a
    push hl
    ld a, l
    sub a, $02
    rlca
    rlca
    ld l, a
    ld h, $c0
    xor a, a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    pop hl
    jr .L_02_65a1
.L_02_6574:
    or a, a
    jr nz, .L_02_6578
    inc a
.L_02_6578:
    push de
    rlca
    inc a
    add a, e
    ld e, a
    jr nc, .L_02_6580
    inc d
.L_02_6580:
    dec l
    dec l
    ld [hl], e
    inc l
    ld [hl], d
    inc l
    pop de
    push hl
    call L_02_64f2
    pop hl
    push hl
    ld a, l
    sub a, $02
    rlca
    rlca
    ld l, a
    ld h, $c0
    ld [hl], d
    inc l
    ld a, e
    ld [hl+], a
    inc l
    inc l
    ld [hl], d
    inc l
    add a, $08
    ld [hl], a
    pop hl
.L_02_65a1:
    ld a, l
    cp a, $0e
    jr nz, .L_02_653c
    ldh [hOamDmaPending], a
    ret
L_02_65a9::
    ld hl, $c000
    ld c, $a0
    xor a, a
.L_02_65af:
    ld [hl+], a
    dec c
    jr nz, .L_02_65af
    ret
L_02_65b4::
    ld a, [$c252]
    and a, $a1
    ld [$c252], a
    farcall SoundResetEntry
    sfx $47
    ld hl, $5440
    ld de, $8000
    ld bc, $0901
    call CopyTilesToVram
    ld hl, $4f80
    ld de, $8040
    ld bc, $0d01
    call CopyTilesToVram
    ld hl, $5880
    ld de, $8080
    ld bc, $0902
    call CopyTilesToVram
    ld hl, D_02_6f80
    ld de, $8100
    ld bc, $0d01
    call CopyTilesToVram
    ld hl, $5900
    ld de, $8140
    ld bc, $0903
    call CopyTilesToVram
    ld hl, $5480
    ld de, $9000
    ld bc, $0901
    call CopyTilesToVram
    ld a, $aa
    ldh [rBGP], a
    ld hl, $54c0
    ld de, $9100
    ld b, $0f
.L_02_6616:
    push bc
    push hl
    push de
    ld a, $09
    ld de, wTalkBuffer
    ld bc, $0040
    call FarCopyBytes
    ld de, $d440
    ld a, $60
    call L_02_67cd
    ld de, $d480
    ld a, $40
    call L_02_67cd
    ld de, $d4c0
    ld a, $20
    call L_02_67cd
    pop de
    push de
    ld hl, wTalkBuffer
    ld bc, $0304
    call CopyTilesToVram
    pop de
    inc d
    ld a, d
    cp a, $98
    jr nz, .L_02_6651
    sub a, $10
    ld d, a
.L_02_6651:
    pop hl
    ld a, l
    add a, $40
    ld l, a
    jr nc, .L_02_6659
    inc h
.L_02_6659:
    pop bc
    dec b
    jr nz, .L_02_6616
    ld d, $00
    call L_02_6078
    ld de, $9802
    ld hl, D_02_70f1
    ld c, $08
.L_02_666a:
    ld b, $08
    push de
.L_02_666d:
    push bc
    ld a, [hl+]
    push hl
    call L_02_4595
    pop hl
    pop bc
    inc e
    inc e
    dec b
    jr nz, .L_02_666d
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_02_6682
    inc d
.L_02_6682:
    ld a, c
    cp a, $04
    call z, WaitVideoIdle
    dec c
    jr nz, .L_02_666a
    call L_02_65a9
    ld a, $01
    ldh [hOamDmaPending], a
    call WaitVideoIdle
    ld l, $00
    ld c, l
    ld de, $5050
    call L_02_4bd4
    ld de, RstReset
    call L_02_4bdd
    ld de, RstReset
    ld c, $08
    call L_02_4bdd
    ld c, $04
    call L_02_4bdd
    ld c, $14
    call L_02_4bd7
    ld hl, D_02_70e3
    ld de, wTalkBuffer
    ld a, $0e
    call CopyBytesA
    ld a, $e4
    ldh [rBGP], a
    xor a, a
    ldh [rSCX], a
    ld a, $c4
    ldh [rOBP0], a
    ld a, $f8
    ldh [rSCY], a
    ld a, $c7
    ldh [rLCDC], a
    sfx $8d
.L_02_66d6:
    ld b, $06
.L_02_66d8:
    ldh a, [rLY]
    cp a, $10
    jr z, .L_02_66d8
.L_02_66de:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_02_66de
    dec b
    jr nz, .L_02_66d8
    call L_02_6539
    ld hl, $c000
    ld a, [hl]
    or a, a
    jr nz, .L_02_66fc
    ld l, $38
    ld c, $18
    xor a, a
.L_02_66f6:
    ld [hl+], a
    dec c
    jr nz, .L_02_66f6
    jr .L_02_673c
.L_02_66fc:
    sub a, $10
    ld [hl+], a
    ld d, a
    ld a, [hl]
    sub a, $10
    ld [hl+], a
    ld e, a
    inc l
    inc l
    ld a, [hl]
    sub a, $10
    ld [hl+], a
    ld a, [hl]
    sub a, $10
    ld [hl], a
    ld hl, $c038
    ld [hl], d
    inc l
    ld a, e
    add a, $10
    ld [hl+], a
    ld b, a
    inc l
    inc l
    ld [hl], d
    inc l
    add a, $08
    ld [hl+], a
    ld c, a
    inc l
    inc l
    ld a, d
    add a, $10
    ld d, a
    ld [hl+], a
    ld [hl], e
    inc l
    inc l
    inc l
    ld [hl+], a
    ld a, e
    add a, $08
    ld [hl+], a
    inc l
    inc l
    ld [hl], d
    inc l
    ld [hl], b
    inc l
    inc l
    inc l
    ld [hl], d
    inc l
    ld [hl], c
.L_02_673c:
    ldh a, [rBGP]
    and a, $3f
    rrca
    rrca
    ld c, a
    and a, $c0
    rrca
    rrca
    or a, c
    and a, $3f
    or a, $80
    ldh [rBGP], a
    ld a, [$d40b]
    cp a, $03
    jr nz, .L_02_66d6
    call L_02_65a9
    ld a, $aa
    ldh [rBGP], a
    ldh [hOamDmaPending], a
    call L_02_4e8b
    call L_02_4ada
    ld a, $80
    ldh [rLCDC], a
    ret
L_02_6769::
    ld h, a
    xor a, c
    push af
    bit 7, h
    jr z, .L_02_6774
    ld a, h
    cpl
    inc a
    ld h, a
.L_02_6774:
    bit 7, c
    jr z, .L_02_677c
    ld a, c
    cpl
    inc a
    ld c, a
.L_02_677c:
    xor a, a
    sla h
    sla h
    jr nc, .L_02_6787
    add a, c
    jr nc, .L_02_6787
    inc h
.L_02_6787:
    add a, a
    rl h
    jr nc, .L_02_6790
    add a, c
    jr nc, .L_02_6790
    inc h
.L_02_6790:
    add a, a
    rl h
    jr nc, .L_02_6799
    add a, c
    jr nc, .L_02_6799
    inc h
.L_02_6799:
    add a, a
    rl h
    jr nc, .L_02_67a2
    add a, c
    jr nc, .L_02_67a2
    inc h
.L_02_67a2:
    add a, a
    rl h
    jr nc, .L_02_67ab
    add a, c
    jr nc, .L_02_67ab
    inc h
.L_02_67ab:
    add a, a
    rl h
    jr nc, .L_02_67b4
    add a, c
    jr nc, .L_02_67b4
    inc h
.L_02_67b4:
    add a, a
    rl h
    jr nc, .L_02_67bd
    add a, c
    jr nc, .L_02_67bd
    inc h
.L_02_67bd:
    ld l, a
    pop af
    rla
    jr nc, .L_02_67cc
    ld a, l
    cpl
    ld l, a
    ld a, h
    cpl
    ld h, a
    inc l
    jr nz, .L_02_67cc
    inc h
.L_02_67cc:
    ret
L_02_67cd::
    push de
    push af
    ld c, $f0
    ld b, $08
    ld a, $80
.L_02_67d5:
    ldh [c], a
    rrca
    inc c
    dec b
    jr nz, .L_02_67d5
    pop af
    and a, $7f
    ld b, a
    ld hl, D_02_7131
    add a, l
    ld l, a
    jr nc, .L_02_67e7
    inc h
.L_02_67e7:
    ld a, [hl]
    ld [$ce10], a
    ld hl, D_02_7131
    ld a, b
    add a, $20
    and a, $7f
    add a, l
    ld l, a
    jr nc, .L_02_67f8
    inc h
.L_02_67f8:
    ld a, [hl]
    ld [$ce11], a
    ld hl, $d500
    xor a, a
    ld c, $40
.L_02_6802:
    ld [hl+], a
    dec c
    jr nz, .L_02_6802
    ld bc, $0080
    ld a, $f1
    ld [$ce12], a
.L_02_680e:
    ld [$ce13], a
    push bc
    ld c, a
    ld a, [$ce11]
    call L_02_6769
    ld e, l
    ld d, h
    ld a, [$ce12]
    ld c, a
    ld a, [$ce10]
    call L_02_6769
    ld a, e
    sub a, l
    ld l, a
    ld a, d
    sbc a, h
    add a, $04
    ld h, a
    ld a, l
    rla
    ld a, h
    rla
    cp a, $10
    jr nc, .L_02_688a
    push af
    ld a, [$ce13]
    ld c, a
    ld a, [$ce10]
    call L_02_6769
    ld e, l
    ld d, h
    ld a, [$ce12]
    ld c, a
    ld a, [$ce11]
    call L_02_6769
    pop af
    or a, $f0
    ld c, a
    ld a, e
    add a, l
    ld l, a
    ld a, d
    adc a, h
    add a, $04
    ld h, a
    ld a, l
    rla
    ld a, h
    rla
    cp a, $10
    jr nc, .L_02_688a
    ld h, $d4
    rlca
    bit 3, c
    jr z, .L_02_686b
    res 3, c
    add a, $20
.L_02_686b:
    ld l, a
    ldh a, [c]
    and a, [hl]
    ld d, a
    inc l
    ldh a, [c]
    and a, [hl]
    inc h
    ld e, a
    or a, d
    jr z, .L_02_688a
    pop bc
    ld l, b
    ld a, d
    or a, a
    jr z, .L_02_6880
    ld a, [hl]
    or a, c
    ld [hl], a
.L_02_6880:
    ld a, e
    or a, a
    jr z, .L_02_688b
    inc l
    ld a, [hl]
    or a, c
    ld [hl], a
    jr .L_02_688b
.L_02_688a:
    pop bc
.L_02_688b:
    rrc c
    jr nc, .L_02_689d
    ld a, b
    xor a, $20
    bit 5, b
    jr z, .L_02_689c
    inc a
    inc a
    cp a, $20
    jr z, .L_02_68b4
.L_02_689c:
    ld b, a
.L_02_689d:
    ld a, [$ce13]
    add a, $02
    cp a, $11
    jp nz, .L_02_680e
    ld a, [$ce12]
    add a, $02
    ld [$ce12], a
    ld a, $f1
    jp .L_02_680e
.L_02_68b4:
    pop de
    ld hl, $d500
    ld a, $40
    jp CopyBytesA
L_02_68bd::
    ld c, $04
.L_02_68bf:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_02_68bf
.L_02_68c5:
    ldh a, [rLY]
    cp a, $10
    jr z, .L_02_68c5
    dec c
    jr nz, .L_02_68bf
    ret
L_02_68cf::
    ld b, $04
.L_02_68d1:
    ld hl, $c000
    ld c, $0e
.L_02_68d6:
    inc l
    dec [hl]
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_02_68d6
    call L_02_6937
    call L_02_696f
    call L_02_6921
    ld a, $01
    ldh [hOamDmaPending], a
    call L_02_68bd
    call L_02_6921
    dec b
    jr nz, .L_02_68d1
    ret
L_02_68f5::
    ld hl, $c002
    ld bc, $180c
    ld a, [hl]
    cp a, $18
    jr c, .L_02_6902
    ld b, $e8
.L_02_6902:
    ld a, [hl]
    add a, b
    ld [hl+], a
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_02_6902
    ldh [hOamDmaPending], a
    ret
L_02_690e::
    ld c, $0e
    ld hl, $c000
.L_02_6913:
    inc [hl]
    inc [hl]
    inc l
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_02_6913
    ld a, $01
    ldh [hOamDmaPending], a
    ret
L_02_6921::
    ld hl, $c032
    ld a, [hl]
    add a, $04
    cp a, $44
    jr nz, .L_02_692d
    ld a, $38
.L_02_692d:
    ld [hl+], a
    inc l
    inc l
    inc l
    add a, $02
    ld [hl], a
    ldh [hOamDmaPending], a
    ret
L_02_6937::
    ld c, $07
    ld hl, wTalkBuffer
    ld de, $c03a
.L_02_693f:
    ld a, [hl]
    or a, a
    jr z, .L_02_6964
    dec a
    ld [hl], a
    or a, a
    jr nz, .L_02_6964
    push bc
    push hl
    inc l
    ld a, [hl+]
    ld l, [hl]
    ld h, a
    ld a, [hl+]
    ld [de], a
    push de
    inc e
    inc e
    inc e
    inc e
    add a, $02
    ld [de], a
    pop de
    ld a, [hl+]
    ld b, h
    ld c, l
    pop hl
    push hl
    ld [hl+], a
    ld [hl], b
    inc l
    ld [hl], c
    pop hl
    pop bc
.L_02_6964:
    ld a, e
    add a, $08
    ld e, a
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_02_693f
    ret
L_02_696f::
    push bc
    ld c, $04
    ld hl, $d480
    ld b, $38
.L_02_6977:
    ld d, [hl]
    inc l
    ld a, [hl+]
    ld e, a
    or a, d
    jr z, .L_02_698a
    push hl
    ld h, $c0
    ld l, b
    call L_02_6993
    inc l
    call L_02_6993
    pop hl
.L_02_698a:
    ld a, b
    add a, $08
    ld b, a
    dec c
    jr nz, .L_02_6977
    pop bc
    ret
L_02_6993::
    ld a, [hl]
    add a, d
    ld [hl+], a
    ld a, [hl]
    add a, e
    ld [hl+], a
    ld a, [hl]
    xor a, $04
    ld [hl+], a
    ret
L_02_699e::
    ld c, $04
    ld hl, wTalkBuffer
    ld de, $d480
.L_02_69a6:
    ld a, [hl+]
    or a, a
    jr nz, .L_02_69bd
    push hl
    push de
    ld a, [de]
    ld b, a
    inc e
    ld a, [de]
    call L_02_69c5
    pop de
    pop hl
    ldh a, [$ff96]
    ld [de], a
    inc e
    ldh a, [$ffac]
    ld [de], a
    dec e
.L_02_69bd:
    inc e
    inc e
    inc l
    inc l
    dec c
    jr nz, .L_02_69a6
    ret
L_02_69c5::
    or a, b
    jr nz, .L_02_69e1
    push hl
    dec l
    ld a, l
    ld hl, RstReset
    or a, a
    jr z, .L_02_69d7
.L_02_69d1:
    inc l
    inc l
    sub a, $03
    jr nz, .L_02_69d1
.L_02_69d7:
    ld de, D_02_7023
    add hl, de
    ld e, [hl]
    inc hl
    ld d, [hl]
    pop hl
    jr .L_02_69e5
.L_02_69e1:
    ld d, [hl]
    inc l
    ld e, [hl]
    dec l
.L_02_69e5:
    ld a, [de]
    ldh [$ff96], a
    inc de
    ld a, [de]
    cp a, $80
    jr nz, .L_02_6a0e
    push hl
    dec l
    ld a, l
    ld l, $00
    or a, a
    jr z, .L_02_69fb
.L_02_69f6:
    inc l
    sub a, $03
    jr nz, .L_02_69f6
.L_02_69fb:
    ld a, l
    rlca
    rlca
    rlca
    add a, $3b
    ld l, a
    ld h, $c0
    ld a, $80
    ld [hl+], a
    inc l
    inc l
    inc l
    ld [hl], a
    pop hl
    inc de
    ld a, [de]
.L_02_6a0e:
    ldh [$ffac], a
    inc de
    ld h, a
    ldh a, [$ff96]
    or a, h
    ld h, $d4
    jr nz, .L_02_6a1c
    dec a
    dec l
    ld [hl+], a
.L_02_6a1c:
    cp a, $07
    jr nz, .L_02_6a29
    push de
    push bc
    push hl
    call WaitForButtonPress
    pop hl
    pop bc
    pop de
.L_02_6a29:
    ld [hl], d
    inc l
    ld [hl], e
    ret
DrawCavernTitle::  ; draw the name of cavern [hFFAD] from CavernNames (FORMATS 7)
    ldh a, [hActorMoveVector]
    ld b, a
    ld hl, CavernNames
.L_02_6a33:
    ld a, [hl+]
    or a, a
    jr nz, .L_02_6a3c
    ld hl, CavernNames
    jr .L_02_6a45
.L_02_6a3c:
    cp a, b
    jr z, .L_02_6a45
.L_02_6a3f:
    ld a, [hl+]
    or a, a
    jr nz, .L_02_6a3f
    jr .L_02_6a33
.L_02_6a45:
    ld de, $8800
    ld c, $00
.L_02_6a4a:
    ld a, [hl+]
    or a, a
    ret z
    push hl
    push de
    push bc
    ld hl, $4080
    ld b, $20
    cp a, $41
    jr z, .L_02_6a92
    ld b, $30
    cp a, $42
    jr z, .L_02_6a92
    ld hl, $4100
    ld b, $30
    cp a, $20
    jr z, .L_02_6a92
    cp a, $61
    jr nc, .L_02_6a73
    ld hl, $4280
    sub a, $43
    jr .L_02_6a78
.L_02_6a73:
    ld hl, $4440
    sub a, $61
.L_02_6a78:
    ld c, a
    and a, $fc
    swap a
    ld d, a
    and a, $c0
    ld e, a
    ld a, d
    and a, $0f
    add a, h
    ld h, a
    ld a, l
    add a, e
    ld l, a
    jr nc, .L_02_6a8c
    inc h
.L_02_6a8c:
    ld a, c
    and a, $03
    swap a
    ld b, a
.L_02_6a92:
    push bc
    ld a, $0c
    ld de, wTalkBuffer
    ld bc, $0040
    call FarCopyBytes
    pop bc
    pop de
    push de
    ld c, $10
    ld h, $d4
    ld l, b
    ld d, $d5
    ld a, e
    and a, $0f
    swap a
    ld e, a
.L_02_6aae:
    ld a, [hl+]
    cpl
    ld [de], a
    inc e
    dec c
    jr nz, .L_02_6aae
    pop bc
    pop de
    pop hl
    inc c
    ld a, [hl]
    or a, a
    jr z, .L_02_6ac2
    ld a, c
    and a, $0f
    jr nz, .L_02_6a4a
.L_02_6ac2:
    push hl
    push de
    push bc
    ld hl, $d500
    ld bc, $0304
    call CopyTilesToVram
    pop bc
    pop de
    pop hl
    inc d
    jp .L_02_6a4a
L_02_6ad5::
    ldh a, [$ffa8]
    ld c, a
    ld a, $14
    sub a, c
    srl a
    add a, $20
    ld l, a
    ld h, $9a
    call WaitForVBlank
    ld a, $80
.L_02_6ae7:
    ld [hl+], a
    inc a
    dec c
    jr nz, .L_02_6ae7
    jp SoundUpdateIfPending
L_02_6aef::
    ld b, $0a
    push de
.L_02_6af2:
    push bc
    ld a, [hl+]
    push hl
    call L_02_4595
    pop hl
    pop bc
    inc e
    inc e
    dec b
    jr nz, .L_02_6af2
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_02_6b07
    inc d
.L_02_6b07:
    dec c
    jr nz, L_02_6aef
    ret
L_02_6b0b::
    ld hl, $6680
    ld de, $9000
    ld bc, $0920
    call CopyTilesToVram
    ld hl, D_02_6e80
    ld de, $8000
    ld bc, $0911
    call CopyTilesToVram
    ld hl, $5a80
    ld de, $8480
    ld bc, $0d02
    call CopyTilesToVram
    ld hl, wTalkBuffer
    ld b, $01
    call ClearPages
    ld hl, wTalkBuffer
    ld de, $87c0
    ld bc, $0301
    call CopyTilesToVram
    call WaitVideoIdle
    ld c, $04
    ld hl, D_02_7089
    ld de, $9800
    call L_02_6aef
    call WaitVideoIdle
    ld c, $05
    call L_02_6aef
    call WaitVideoIdle
    call DrawCavernTitle
    ld a, c
    ldh [$ffa8], a
    call L_02_5291
    ld l, $00
    ld de, $3266
    ld c, $00
    call L_02_4bd7
    ld de, $3276
    call L_02_4bd7
    ld de, $2463
    ld c, $38
    call L_02_4bdd
    ld a, l
    ldh [hScrollStepX], a
    ld hl, D_02_6fd8
    ld a, $00
    ldh [$ff91], a
.L_02_6b87:
    ld a, [hl+]
    ld d, a
    ld a, [hl+]
    ld e, a
    ld a, [hl+]
    ldh [hScrollStepY], a
    ld a, [hl+]
    push hl
    push af
    ld b, h
    ld c, l
    ldh a, [$ff91]
    ld l, a
    ld h, $d4
    pop af
    ld [hl+], a
    ld [hl], b
    inc l
    ld [hl], c
    inc l
    ld a, l
    ldh [$ff91], a
    ldh a, [hScrollStepY]
    ld c, a
    ldh a, [hScrollStepX]
    ld l, a
    ld h, $c0
    call L_02_4bdd
    ld a, l
    ldh [hScrollStepX], a
    pop hl
.L_02_6bb0:
    ld a, [hl+]
    or a, a
    jr nz, .L_02_6bb0
    ld a, [hl]
    or a, a
    jr nz, .L_02_6b87
    ld a, $87
    ldh [rLCDC], a
    xor a, a
    ldh [rSCX], a
    ldh [rSCY], a
    ld a, $e4
    ldh [rBGP], a
    ldh [hOamDmaPending], a
    ld a, $c4
    ldh [rOBP0], a
    farcall SoundResetEntry
    sfx $8b
    ld b, $14
.L_02_6bd3:
    call L_02_68bd
    call L_02_6921
    dec b
    jr nz, .L_02_6bd3
    call L_02_68f5
    ld bc, $001e
.L_02_6be2:
    push bc
    ld a, c
    cp a, $0f
    call z, L_02_6ad5
    call L_02_68cf
    call L_02_68f5
    call L_02_690e
    call L_02_699e
    pop bc
    dec c
    jr nz, .L_02_6be2
    call L_02_65a9
    xor a, a
    ldh [rBGP], a
    inc a
    ldh [hOamDmaPending], a
    call L_02_4e8b
    ld hl, $d639
    set 5, [hl]
    call L_02_4ada
    ld a, $80
    ldh [rLCDC], a
    ld hl, $d639
    res 5, [hl]
    ret
L_02_6c17::
    ld hl, wShakeStep
    ld a, [hl]
    or a, a
    ret nz
    ld [hl], $01
    sfx $36
    ld hl, $c5e0
.L_02_6c24:
    bit 1, [hl]
    jr z, .L_02_6c40
    ld h, $ce
    bit 7, [hl]
    jr nz, .L_02_6c3e
    ld h, $cb
    ld a, [hl]
    or a, $0f
    ld [hl], a
    ld h, $ce
    ld a, [hl]
    or a, $02
    ld [hl], a
    ld h, $c0
    set 3, [hl]
.L_02_6c3e:
    ld h, $c5
.L_02_6c40:
    inc l
    jr nz, .L_02_6c24
    ret
L_02_6c44::
    ld c, $08
.L_02_6c46:
    ld [hl], d
    inc l
    ld [hl], e
    inc l
    dec c
    jr nz, .L_02_6c46
    ret
L_02_6c4e::
    ld hl, wTalkBuffer
    ld bc, rNR10
    call FillBytes
    ld de, rP1
    call L_02_6c44
    ld de, $00ff
    call L_02_6c44
    ld bc, $0010
    call FillBytes
    ld hl, wTalkBuffer
    ld de, $9000
    ld bc, $0301
    call CopyTilesToVram
    call WaitVideoIdle
    ld hl, D_02_6e7a
    ld de, $9800
    ld b, $09
.L_02_6c80:
    call WaitForVBlank
    ld c, $0a
.L_02_6c85:
    ld a, [hl]
    and a, $f0
    swap a
    ld [de], a
    inc e
    ld a, [hl+]
    and a, $0f
    ld [de], a
    inc de
    dec c
    jr nz, .L_02_6c85
    ld a, e
    add a, $0c
    ld e, a
    jr nc, .L_02_6c9b
    inc d
.L_02_6c9b:
    ld c, $0a
.L_02_6c9d:
    ld a, [hl]
    and a, $f0
    swap a
    ld [de], a
    inc e
    ld a, [hl+]
    and a, $0f
    ld [de], a
    inc de
    dec c
    jr nz, .L_02_6c9d
    ld a, e
    add a, $0c
    ld e, a
    jr nc, .L_02_6cb3
    inc d
.L_02_6cb3:
    call SoundUpdateIfPending
    dec b
    jr nz, .L_02_6c80
    ld a, $81
    ldh [rLCDC], a
    xor a, a
    ldh [rSCX], a
    ldh [rSCY], a
    ld a, $e4
    ldh [rBGP], a
    ld bc, $8003
.L_02_6cc9:
    dec b
    jr z, .L_02_6ceb
.L_02_6ccc:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_02_6ccc
.L_02_6cd2:
    ldh a, [rLY]
    cp a, $10
    jr z, .L_02_6cd2
    dec c
    jr nz, .L_02_6cc9
    ld c, $03
    call WaitForVBlank
    ldh a, [rBGP]
    rlca
    rlca
    ldh [rBGP], a
    call SoundUpdateIfPending
    jr .L_02_6cc9
.L_02_6ceb:
    ld a, $e4
    ldh [rBGP], a
    ld a, $c4
    ldh [rOBP0], a
    call L_02_4e8b
    jp L_02_4ada
L_02_6cf9::
    ld hl, $d63b
    res 0, [hl]
    ldh a, [hLinked]
    or a, a
    ret z
    set 0, [hl]
    ret
L_02_6d05::
    ld a, [$cf05]
    or a, a
    jr z, .L_02_6d17
    sub a, $e0
    ld l, $02
    ld h, a
    xor a, a
    ld [$cf05], a
    call L_02_4e9e
.L_02_6d17:
    ld h, $cf
    ld a, [wActorPhase]
    rlca
    add a, $10
    ld l, a
.L_02_6d20:
    ld a, [hl+]
    or a, a
    jr z, .L_02_6d49
    ld e, a
    call NextRandom
    and a, $fc
    cp a, $a4
    jr nz, .L_02_6d49
    ld d, [hl]
    push hl
    ld h, $5f
    farcall SpawnMissileRing, 1
    call NextRandom
    and a, $3c
    cp a, $18
    jr nz, .L_02_6d48
    ldh a, [hAreaFlags]
    and a, $10
    jr nz, .L_02_6d48
    call L_02_6c17
.L_02_6d48:
    pop hl
.L_02_6d49:
    ld a, l
    add a, $05
    ld l, a
    cp a, $30
    jr c, .L_02_6d20
    ret
L_02_6d52::
    ld a, [de]
    inc a
    cp a, $c8
    jr nz, .L_02_6d7d
    ld a, e
    sub a, $58
    rrca
    ld b, a
    add a, $19
    ld l, a
    ld h, $d6
    ld a, [hl]
    cp a, $02
    jr nz, .L_02_6d7c
    ld a, b
    add a, $36
    ld l, a
    ld b, [hl]
    dec l
    ld a, [hl]
    cp a, b
    jr z, .L_02_6d7c
    inc a
    ld [hl], a
    bit 7, l
    jr nz, .L_02_6d7c
    ld a, $02
    call RequestVBlankUpdate
.L_02_6d7c:
    xor a, a
.L_02_6d7d:
    ld [de], a
    ret
L_02_6d7f::
    ld de, $cf58
    call L_02_6d52
    inc e
    ldh a, [hLinked]
    or a, a
    call nz, L_02_6d52
    ld hl, $c7b0
    ld c, $10
.L_02_6d91:
    ld a, [hl]
    or a, a
    jr z, .L_02_6d96
    dec [hl]
.L_02_6d96:
    inc l
    dec c
    jr nz, .L_02_6d91
    ld hl, wCooldownList
    ld c, $10
.L_02_6d9f:
    ld a, [hl+]
    or a, a
    jr z, .L_02_6da9
    dec [hl]
    jr nz, .L_02_6da9
    xor a, a
    dec l
    ld [hl+], a
.L_02_6da9:
    inc l
    dec c
    jr nz, .L_02_6d9f
    ld hl, $00e0
.L_02_6db0:
    rst $28
    ld h, $c5
    bit 1, [hl]
    jr z, .L_02_6dd8
    ld h, $cb
    ld a, [hl]
    ld b, a
    and a, $0f
    jr z, .L_02_6dd8
    dec b
    ld [hl], b
    ld a, b
    and a, $0f
    jr nz, .L_02_6dd8
    ld h, $ce
    ld a, [hl]
    ld b, a
    and a, $1e
    jr z, .L_02_6ddd
    ld a, b
    sub a, $02
    ld [hl], a
    ld h, $cb
    ld a, [hl]
    or a, $0f
    ld [hl], a
.L_02_6dd8:
    rst $28
    inc l
    jr nz, .L_02_6db0
    ret
.L_02_6ddd:
    ld h, $cb
    push hl
    ld h, $c0
    bit 3, [hl]
    jr z, .L_02_6dea
    res 3, [hl]
    jr .L_02_6df0
.L_02_6dea:
    ld a, l
    ldh [hCurObject], a
    call L_00_0be2
.L_02_6df0:
    pop hl
    jr .L_02_6dd8
L_02_6df3::
    call WaitVideoIdle
    call ResetMetatileCache
    call ResetSpritesAndMissiles
    call WaitVideoIdle
    xor a, a
    ldh [rBGP], a
    ld a, $cf
    ldh [rLCDC], a
    ld a, $70
    ldh [rSCX], a
    xor a, a
    ldh [rSCY], a
    ld a, $01
    ld [$c252], a
    call L_02_5875
    ld a, $07
.L_02_6e17:
    push af
    call GetMetatileSlotVariantEntry
    pop af
    inc a
    cp a, $18
    jr nz, .L_02_6e17
    call WaitVideoIdle
    ld de, $9d10
    ld hl, D_02_6e60
    call WaitForVBlank
.L_02_6e2d:
    ld a, [hl+]
    or a, a
    jr z, .L_02_6e58
    cp a, $20
    jr z, .L_02_6e55
    cp a, $31
    jr nz, .L_02_6e42
    ld a, [$c213]
    and a, $01
    add a, $dd
    jr .L_02_6e54
.L_02_6e42:
    cp a, $24
    jr nz, .L_02_6e4a
    ld e, $50
    jr .L_02_6e2d
.L_02_6e4a:
    cp a, $61
    jr nc, .L_02_6e52
    sub a, $37
    jr .L_02_6e54
.L_02_6e52:
    sub a, $39
.L_02_6e54:
    ld [de], a
.L_02_6e55:
    inc e
    jr .L_02_6e2d
.L_02_6e58:
    call SoundUpdateIfPending
    ld a, $e4
    ldh [rBGP], a
    ret
D_02_6e60::
    INCBIN "assets/bank_02/6e60.bin"
D_02_6e7a::
    INCBIN "assets/bank_02/6e7a.bin"
D_02_6e80::
    INCBIN "assets/bank_02/6e80.bin"
CavernNames::  ; (area, zero-terminated name) for the 8 caverns, ended by 0 (FORMATS 7)
    INCBIN "assets/bank_02/6f2e_CavernNames.bin"
D_02_6f80::
    INCBIN "assets/bank_02/6f80.bin"
D_02_6fd8::
    INCBIN "assets/bank_02/6fd8.bin"
D_02_7023::
    INCBIN "assets/bank_02/7023.bin"
D_02_7060::
    INCBIN "assets/bank_02/7060.bin"
D_02_7089::
    INCBIN "assets/bank_02/7089.bin"
D_02_70e3::
    INCBIN "assets/bank_02/70e3.bin"
D_02_70f1::
    INCBIN "assets/bank_02/70f1.bin"
D_02_7115::
    INCBIN "assets/bank_02/7115.bin"
D_02_7125::
    INCBIN "assets/bank_02/7125.bin"
D_02_7131::
    INCBIN "assets/bank_02/7131.bin"
D_02_715e::
    INCBIN "assets/bank_02/715e.bin"
D_02_716e::
    INCBIN "assets/bank_02/716e.bin"
D_02_71b1::
    INCBIN "assets/bank_02/71b1.bin"
D_02_71e7::
    INCBIN "assets/bank_02/71e7.bin"
D_02_7207::
    INCBIN "assets/bank_02/7207.bin"
D_02_7277::
    INCBIN "assets/bank_02/7277.bin"
D_02_729a::
    INCBIN "assets/bank_02/729a.bin"
D_02_72c0::
    INCBIN "assets/bank_02/72c0.bin"
D_02_72da::
    INCBIN "assets/bank_02/72da.bin"
D_02_72ea::
    INCBIN "assets/bank_02/72ea.bin"
D_02_72fa::
    INCBIN "assets/bank_02/72fa.bin"
D_02_7300::
    INCBIN "assets/bank_02/7300.bin"
L_02_7306::
    di
    ld [$df07], a
    ld a, h
    ld [$df0b], a
    ld a, l
    ld [$df0a], a
    pop hl
    push hl
    ld [$df00], sp
    ld sp, $df0a
    ld a, [$df07]
    push hl
    push af
    push bc
    push de
    ld a, [$df00]
    ld l, a
    ld a, [$df01]
    ld h, a
    ld sp, hl
    call L_02_74f1
    xor a, a
    ldh [rNR50], a
    ldh [rNR52], a
    ldh [rSC], a
    ldh [rIE], a
    ldh [rSTAT], a
    ldh a, [rLCDC]
    or a, a
    jr z, .L_02_7347
.L_02_733d:
    ldh a, [rLY]
    cp a, $91
    jr nz, .L_02_733d
    ld a, $00
    ldh [rLCDC], a
.L_02_7347:
    ld hl, D_02_75e5
    ld de, $9000
    ld bc, $0268
.L_02_7350:
    ld a, [hl+]
    ld [de], a
    inc de
    dec bc
    ld a, b
    or a, c
    jr nz, .L_02_7350
    call L_02_73b2
    ld a, $00
    ldh [rSCY], a
    ldh [rSCX], a
    ld a, $f3
    ldh [rBGP], a
    ld a, $81
    ldh [rLCDC], a
    call L_02_7845
    call L_02_74f1
    jp EntryTable
L_02_7372::
    ld sp, $df00
    pop hl
    pop de
    pop bc
    pop af
    ld sp, hl
    ld a, [$df0a]
    ld l, a
    ld a, [$df0b]
    ld h, a
    ld a, [$df07]
    jp EntryTable
L_02_7388::
    cp a, $20
    jr nz, .L_02_7390
    ld a, $00
    ld [hl+], a
    ret
.L_02_7390:
    cp a, $41
    jr c, .L_02_7398
    sub a, $36
    ld [hl+], a
    ret
.L_02_7398:
    sub a, $2f
    ld [hl+], a
    ret
L_02_739c::
    ld a, [de]
    inc de
    call L_02_7388
    dec b
    jr nz, L_02_739c
    ret
L_02_73a5::
    ld b, a
    swap a
    and a, $0f
    inc a
    ld [hl+], a
    ld a, b
    and a, $0f
    inc a
    ld [hl+], a
    ret
L_02_73b2::
    ld hl, $9800
    ld de, HalfCellsToMapAddr
    ld b, $00
.L_02_73ba:
    ld a, b
    ld [hl+], a
    dec de
    ld a, e
    or a, d
    jr nz, .L_02_73ba
    ld hl, $9802
    ld de, D_02_752a
    ld b, $10
    call L_02_739c
    ld hl, $9848
    ld de, D_02_7545
    ld c, $10
.L_02_73d4:
    ld b, $07
    call L_02_739c
    inc hl
    push hl
    ld a, [de]
    inc de
    ld l, a
    ld a, [de]
    inc de
    ld h, a
    ld a, [de]
    inc de
    cp a, $01
    jr z, .L_02_73f7
    ld a, [hl+]
    ld b, [hl]
    pop hl
    push af
    ld a, b
    call L_02_73a5
    pop af
    call L_02_73a5
    ld a, $14
    jr .L_02_73fe
.L_02_73f7:
    ld a, [hl]
    pop hl
    call L_02_73a5
    ld a, $16
.L_02_73fe:
    add a, l
    ld l, a
    ld a, $00
    adc a, h
    ld h, a
    dec c
    jr nz, .L_02_73d4
    ld hl, $9840
    ld de, D_02_753a
    ld b, $02
    call L_02_739c
    inc hl
    ld a, [$df09]
    call L_02_73a5
    ld a, [$df08]
    call L_02_73a5
    ld a, $19
    add a, l
    ld l, a
    ld a, $00
    adc a, h
    ld h, a
    ld b, $02
    call L_02_739c
    inc hl
    ld a, [$df01]
    call L_02_73a5
    ld a, [$df00]
    call L_02_73a5
    ld a, $3a
    add a, l
    ld l, a
    ld a, $00
    adc a, h
    ld h, a
    ld b, $01
    call L_02_739c
    inc hl
    ld a, [$df07]
    call L_02_73a5
    ld a, $1d
    add a, l
    ld l, a
    ld a, $00
    adc a, h
    ld h, a
    ld a, [$df06]
    bit 4, a
    ld a, $20
    jr z, .L_02_7460
    ld a, $43
.L_02_7460:
    call L_02_7388
    ld a, [$df06]
    bit 5, a
    ld a, $20
    jr z, .L_02_746e
    ld a, $48
.L_02_746e:
    call L_02_7388
    ld a, [$df06]
    bit 6, a
    ld a, $20
    jr z, .L_02_747c
    ld a, $4e
.L_02_747c:
    call L_02_7388
    ld a, [$df06]
    bit 7, a
    ld a, $20
    jr z, .L_02_748a
    ld a, $5a
.L_02_748a:
    call L_02_7388
    ld hl, $9900
    ld b, $02
    call L_02_739c
    inc hl
    ld a, [$df05]
    call L_02_73a5
    ld a, [$df04]
    call L_02_73a5
    ld a, $19
    add a, l
    ld l, a
    ld a, $00
    adc a, h
    ld h, a
    ld b, $02
    call L_02_739c
    inc hl
    ld a, [$df03]
    call L_02_73a5
    ld a, [$df02]
    call L_02_73a5
    ld a, $19
    add a, l
    ld l, a
    ld a, $00
    adc a, h
    ld h, a
    ld b, $02
    call L_02_739c
    inc hl
    ld a, [$df0b]
    call L_02_73a5
    ld a, [$df0a]
    call L_02_73a5
    ret
L_02_74d7::
    ld a, $00
    ldh [hHeld], a
    ldh [hPressed], a
.L_02_74dd:
    xor a, a
    call L_02_74f9
    ldh a, [hPressed]
    cp a, $00
    jr z, .L_02_74dd
.L_02_74e7:
    call L_02_74f9
    ldh a, [hPressed]
    cp a, $00
    jr nz, .L_02_74e7
    ret
L_02_74f1::
    call L_02_74f9
    ld a, c
    or a, a
    jr nz, L_02_74f1
    ret
L_02_74f9::
    ld a, $20
    ldh [rP1], a
    ldh a, [rP1]
    ldh a, [rP1]
    cpl
    and a, $0f
    swap a
    ld b, a
    ld a, $10
    ldh [rP1], a
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    ldh a, [rP1]
    cpl
    and a, $0f
    or a, b
    ld c, a
    ldh a, [hHeld]
    xor a, c
    and a, c
    ldh [hPressed], a
    ld a, c
    ldh [hHeld], a
    ld a, $30
    ldh [rP1], a
    ret
D_02_752a::
    INCBIN "assets/bank_02/752a.bin"
D_02_753a::
    INCBIN "assets/bank_02/753a.bin"
D_02_7545::
    INCBIN "assets/bank_02/7545.bin"
D_02_75e5::
    INCBIN "assets/bank_02/75e5.bin"
L_02_7845::
    xor a, a
    ld [$df10], a
.L_02_7849:
    ldh a, [rLY]
    cp a, $91
    jr nz, .L_02_7849
    ld a, [$df0c]
    ld l, a
    ld a, [$df0d]
    ld h, a
    ld a, [hl]
    ld [$df0e], a
    ld hl, $99a0
    ld a, [$df0d]
    call L_02_73a5
    ld a, [$df0c]
    call L_02_73a5
    inc hl
    ld a, [$df0e]
    call L_02_73a5
    ld hl, $99c0
    ld de, D_02_79af
    ld b, $07
    call L_02_739c
    ld a, [$df10]
    add a, $c0
    ld l, a
    ld a, $99
    adc a, $00
    ld h, a
    ld a, $5b
    call L_02_7388
.L_02_788c:
    call L_02_74f9
    ldh a, [hPressed]
    and a, $04
    ret nz
    ldh a, [hPressed]
    and a, $08
    jr z, .L_02_78aa
    ld a, $0a
    ld [$0000], a
    ld a, [$a000]
    cpl
    ld [$a000], a
    xor a, a
    ld [$0000], a
.L_02_78aa:
    ldh a, [hPressed]
    and a, $10
    jr z, .L_02_78c5
    ld a, [$df10]
    inc a
    cp a, $04
    jr nz, .L_02_78b9
    inc a
.L_02_78b9:
    cp a, $07
    jr nz, .L_02_78bf
    ld a, $00
.L_02_78bf:
    ld [$df10], a
    jp .L_02_7849
.L_02_78c5:
    ldh a, [hPressed]
    and a, $20
    jr z, .L_02_78e0
    ld a, [$df10]
    dec a
    cp a, $04
    jr nz, .L_02_78d4
    dec a
.L_02_78d4:
    cp a, $ff
    jr nz, .L_02_78da
    ld a, $06
.L_02_78da:
    ld [$df10], a
    jp .L_02_7849
.L_02_78e0:
    ldh a, [hPressed]
    and a, $40
    jr z, .L_02_794b
    ld a, [$df10]
    cp a, $00
    jr nz, .L_02_78f8
    ld a, [$df0d]
    add a, $10
    ld [$df0d], a
    jp .L_02_7849
.L_02_78f8:
    cp a, $01
    jr nz, .L_02_7907
    ld a, [$df0d]
    add a, $01
    ld [$df0d], a
    jp .L_02_7849
.L_02_7907:
    cp a, $02
    jr nz, .L_02_7916
    ld a, [$df0c]
    add a, $10
    ld [$df0c], a
    jp .L_02_7849
.L_02_7916:
    cp a, $03
    jr nz, .L_02_7925
    ld a, [$df0c]
    add a, $01
    ld [$df0c], a
    jp .L_02_7849
.L_02_7925:
    cp a, $05
    jr nz, .L_02_793f
    ld a, [$df0e]
    add a, $10
    ld [$df0e], a
    ld b, a
.L_02_7932:
    ld a, [$df0c]
    ld l, a
    ld a, [$df0d]
    ld h, a
    ld a, b
    ld [hl], a
    jp .L_02_7849
.L_02_793f:
    ld a, [$df0e]
    add a, $01
    ld [$df0e], a
    ld b, a
    jp .L_02_7932
.L_02_794b:
    ldh a, [hPressed]
    and a, $80
    jr nz, .L_02_7954
    jp .L_02_788c
.L_02_7954:
    ld a, [$df10]
    cp a, $00
    jr nz, .L_02_7966
    ld a, [$df0d]
    sub a, $10
    ld [$df0d], a
    jp .L_02_7849
.L_02_7966:
    cp a, $01
    jr nz, .L_02_7975
    ld a, [$df0d]
    sub a, $01
    ld [$df0d], a
    jp .L_02_7849
.L_02_7975:
    cp a, $02
    jr nz, .L_02_7984
    ld a, [$df0c]
    sub a, $10
    ld [$df0c], a
    jp .L_02_7849
.L_02_7984:
    cp a, $03
    jr nz, .L_02_7993
    ld a, [$df0c]
    sub a, $01
    ld [$df0c], a
    jp .L_02_7849
.L_02_7993:
    cp a, $05
    jr nz, .L_02_79a3
    ld a, [$df0e]
    sub a, $10
    ld [$df0e], a
    ld b, a
    jp .L_02_7932
.L_02_79a3:
    ld a, [$df0e]
    sub a, $01
    ld [$df0e], a
    ld b, a
    jp .L_02_7932
D_02_79af::
    INCBIN "assets/bank_02/79af.bin"
D_02_7a80::
    INCBIN "assets/bank_02/7a80.bin"
D_02_7b00::
    INCBIN "assets/bank_02/7b00.bin"
D_02_7c15::
    INCBIN "assets/bank_02/7c15.bin"
D_02_7c5e::
    INCBIN "assets/bank_02/7c5e.bin"
D_02_7e40::
    INCBIN "assets/bank_02/7e40.bin"
