INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank05", ROMX[$4000], BANK[5]

L_05_4000::
    jp L_05_402b
L_05_4003::
    jp L_05_4032
L_05_4006::
    push bc
    ld b, $00
.L_05_4009:
    ld a, [hl+]
    or a, a
    jr nz, .L_05_4016
    ld a, b
    dec b
    or a, a
    jr nz, .L_05_4009
    pop bc
    or a, $ff
    ret
.L_05_4016:
    cp a, $ff
    jr z, .L_05_4029
    cp a, $fe
    jr z, .L_05_4029
    cp a, $fa
    jr z, .L_05_4026
    cp a, $f9
    jr nz, .L_05_4009
.L_05_4026:
    inc b
    jr .L_05_4009
.L_05_4029:
    pop bc
    ret
L_05_402b::
    ld hl, D_05_4616
    ld c, $00
    jr L_05_4034
L_05_4032::
    ld c, $ff
L_05_4034::
    push hl
    ld hl, $c9bc
    ld de, $c9ba
    ld a, [$ce01]
    or a, a
    jr z, .L_05_4044
    inc l
    inc l
    inc e
.L_05_4044:
    xor a, a
    ld [hl+], a
    ld [hl], a
    pop hl
    bit 7, c
    jr nz, .L_05_4075
    ld a, [de]
    dec a
    ld b, a
.L_05_404f:
    ld a, [hl+]
    inc a
    jr nz, .L_05_404f
    ld a, [hl+]
    cp a, $ff
    ret z
    cp a, b
    jr nz, .L_05_404f
    ld de, $9c75
    call L_05_4416
    call L_00_0336
    ld a, [wCurArea]
    ld b, a
.L_05_4067:
    ld a, [hl+]
    inc a
    ret z
    inc a
    jr nz, .L_05_4067
    ld a, [hl+]
    cp a, $01
    jr z, .L_05_4075
    cp a, b
    jr nz, .L_05_4067
.L_05_4075:
    ld b, $00
    ld de, $d400
L_05_407a::
    ld a, [hl+]
    or a, a
    jr z, .L_05_409c
    cp a, $46
    jr nc, .L_05_4086
    ld [de], a
    inc e
    jr L_05_407a
.L_05_4086:
    cp a, $ed
    jr nc, .L_05_40a5
    sub a, $46
    push hl
    ld hl, D_05_4616
    ld c, a
    inc c
    inc b
.L_05_4093:
    dec c
    jr z, L_05_407a
.L_05_4096:
    ld a, [hl+]
    or a, a
    jr nz, .L_05_4096
    jr .L_05_4093
.L_05_409c:
    ld a, b
    or a, a
    jp z, L_05_4550
    dec b
    pop hl
    jr L_05_407a
.L_05_40a5:
    inc a
    jr z, .L_05_409c
    inc a
    jr z, .L_05_409c
    inc a
    jr z, .L_05_40c6
    inc a
    jr z, .L_05_40d3
    inc a
    jr z, .L_05_40dc
    inc a
    jr z, .L_05_40e8
    inc a
    jr z, .L_05_40f5
    inc a
    jr z, .L_05_40fd
    inc a
    jr z, .L_05_4108
    inc a
    jr z, .L_05_413c
    jp .L_05_4156
.L_05_40c6:
    ld a, [hl+]
    push hl
    call L_05_44b0
    call L_05_44ca
    or a, [hl]
.L_05_40cf:
    ld [hl], a
    pop hl
    jr L_05_407a
.L_05_40d3:
    ld a, [hl+]
    push hl
    call L_05_44b0
    cpl
    and a, [hl]
    jr .L_05_40cf
.L_05_40dc:
    ld a, [hl+]
    push hl
    call L_05_44b0
    and a, [hl]
    ld [$ce00], a
    pop hl
    jr L_05_407a
.L_05_40e8:
    ld a, [$ce00]
    or a, a
    jr nz, L_05_407a
.L_05_40ee:
    call L_05_4006
    jr z, .L_05_409c
    jr L_05_407a
.L_05_40f5:
    ld a, [$ce00]
    or a, a
    jr z, .L_05_4105
    jr .L_05_40ee
.L_05_40fd:
    call L_00_04fd
    and a, $10
    ld [$ce00], a
.L_05_4105:
    jp L_05_407a
.L_05_4108:
    xor a, a
    ld [$ce00], a
    ld a, [hl+]
    ld c, $11
    push hl
    ld hl, $d600
    call L_05_4531
.L_05_4116:
    cp a, [hl]
    jr nz, .L_05_411f
.L_05_4119:
    ld [$ce00], a
    pop hl
    jr .L_05_4105
.L_05_411f:
    inc l
    dec c
    jr nz, .L_05_4116
    ld hl, $d616
    call L_05_4531
    cp a, [hl]
    jr z, .L_05_4119
    ld hl, $d617
    call L_05_4531
    cp a, [hl]
    jr z, .L_05_4119
    inc l
    cp a, [hl]
    jr z, .L_05_4119
    pop hl
    jr .L_05_4105
.L_05_413c:
    xor a, a
    ld [$ce00], a
    call L_05_4527
    push hl
    ld hl, $d632
    call L_05_4531
    ld a, [hl]
    pop hl
    cp a, c
    jr c, .L_05_4105
    ld a, $01
    ld [$ce00], a
    jr .L_05_4105
.L_05_4156:
    inc a
    jr z, .L_05_4165
    inc a
    jr z, .L_05_4194
    inc a
    jr z, .L_05_4181
    inc a
    jr z, L_05_41d5
    jp L_05_4200
.L_05_4165:
    call L_05_4527
    push hl
    ld hl, $d632
    call L_05_4531
    ld a, [hl]
    sub a, c
    daa
.L_05_4172:
    ld [hl], a
    bit 7, l
    pop hl
    jr nz, .L_05_4105
    ld a, $01
    push bc
    call L_00_03b6
    pop bc
    jr .L_05_4105
.L_05_4181:
    call L_05_4527
    push hl
    ld hl, $d632
    call L_05_4531
    ld a, [hl]
    add a, c
    daa
    jr nc, .L_05_4172
    ld a, $99
    jr .L_05_4172
.L_05_4194:
    ld a, [hl+]
    push bc
    ld c, a
    push hl
    ld hl, $d600
    call L_05_4531
    ld a, c
    cp a, $29
    jr c, .L_05_41b4
    cp a, $2d
    jr nc, .L_05_41b4
    ld a, l
    and a, $80
    add a, $16
    ld l, a
    ld a, [hl]
    cp a, c
    jr nc, L_05_41be
    ld [hl], c
    jr L_05_41be
.L_05_41b4:
    ld b, $11
L_05_41b6::
    ld a, [hl]
    or a, a
    jr nz, L_05_41c3
    ld [hl], c
L_05_41bb::
    call L_00_09dc
L_05_41be::
    pop hl
    pop bc
L_05_41c0::
    jp L_05_407a
L_05_41c3::
    cp a, c
    jr nz, .L_05_41cf
    set 5, l
    ld a, [hl]
    cp a, $99
    jr nz, L_05_41bb
    res 5, l
.L_05_41cf:
    inc l
    dec b
    jr nz, L_05_41b6
    jr L_05_41be
L_05_41d5::
    ld a, [hl+]
    push bc
    ld c, a
    push hl
    ld hl, $d600
    call L_05_4531
    ld b, $11
.L_05_41e1:
    ld a, [hl]
    cp a, c
    jr nz, .L_05_41fa
    set 5, l
    ld a, [hl]
    or a, a
    jr z, .L_05_41f8
    sub a, $01
    daa
    ld [hl], a
    or a, a
    jr nz, L_05_41be
    res 5, l
    ld [hl], $00
    jr L_05_41be
.L_05_41f8:
    res 5, l
.L_05_41fa:
    inc l
    dec b
    jr nz, .L_05_41e1
    jr L_05_41be
L_05_4200::
    inc a
    jp z, L_05_4333
    inc a
    jr z, .L_05_4214
    inc a
    jr z, L_05_425a
    inc a
    jr z, L_05_4262
    inc a
    jp z, L_05_4276
    jp L_00_0538
.L_05_4214:
    call L_05_4311
    ld hl, D_05_45ea
L_05_421a::
    ld de, $9dcf
    ld a, $0b
    call L_05_457b
    inc e
    ld bc, $0000
.L_05_4226:
    ld d, $9d
    ld a, [hl+]
    or a, a
    jr nz, .L_05_4233
    ld a, b
    or a, a
    ret z
    dec b
    pop hl
    jr .L_05_4226
.L_05_4233:
    cp a, $46
    jr c, .L_05_4249
    sub a, $46
    push hl
    ld hl, D_05_4616
    ld d, a
    inc d
    inc b
.L_05_4240:
    dec d
    jr z, .L_05_4226
.L_05_4243:
    ld a, [hl+]
    or a, a
    jr nz, .L_05_4243
    jr .L_05_4240
.L_05_4249:
    cp a, $28
    jr nz, .L_05_4255
    bit 0, c
    ret nz
    inc c
    ld e, $f1
    jr .L_05_4226
.L_05_4255:
    call L_05_4571
    jr .L_05_4226
L_05_425a::
    push de
    call L_05_421a
    pop de
    jp L_05_4311
L_05_4262::
    call L_05_4527
    push hl
    push bc
    push de
    ld b, a
    ld hl, $d400
    ld [hl], a
    call L_00_0626
    pop de
    pop bc
    pop hl
    jp L_05_407a
L_05_4276::
    ld a, [hl+]
    cp a, $10
    jp nc, .L_05_4302
    dec a
    jp z, EntryTable
    dec a
    jr z, .L_05_4293
    dec a
    jr z, .L_05_4297
    dec a
    jr z, .L_05_42c0
    dec a
    jr z, .L_05_42dd
    dec a
    jp z, L_05_4311
    jp L_05_435d
.L_05_4293:
    inc hl
.L_05_4294:
    jp L_05_407a
.L_05_4297:
    push hl
    push bc
    ld c, $00
    call L_05_453c
    ld a, l
    and a, $80
    add a, $34
    ld l, a
    ld a, [hl]
    add a, $08
    ld [hl-], a
    ld [hl], a
    ld h, a
    ld a, l
    and a, $80
    rlca
    add a, $e0
    ld l, a
    ld a, h
    ld h, $cc
    ld [hl], a
    bit 0, l
    ld a, $02
    call z, L_00_03b6
    pop bc
    pop hl
    jr .L_05_4294
.L_05_42c0:
    push hl
    push bc
    ld c, $01
    call L_05_453c
    ld a, l
    and a, $80
    add a, $36
    ld l, a
    ld a, [hl]
    add a, $08
    ld [hl-], a
    ld [hl], a
    bit 7, l
    ld a, $02
    call z, L_00_03b6
    pop bc
    pop hl
    jr .L_05_4294
.L_05_42dd:
    push hl
    push bc
    ld c, $02
    call L_05_453c
    ld a, l
    and a, $80
    add a, $37
    ld l, a
    ld a, [hl]
    add a, $33
    jr nc, .L_05_42f1
    ld a, $ff
.L_05_42f1:
    ld [hl], a
    ld h, a
    ld a, l
    and a, $80
    rlca
    add a, $e0
    ld l, a
    ld a, h
    ld h, $c8
    ld [hl], a
    pop bc
    pop hl
    jr .L_05_4294
.L_05_4302:
    add a, $70
    push hl
    push bc
    push de
    ld l, a
    farcall L_04_4003
    pop de
    pop bc
    pop hl
    jr .L_05_4294
L_05_4311::
    ld a, b
    or a, a
    jp nz, L_05_41c0
    push de
    ld de, $c9bc
    ld bc, $c9ba
    ld a, [$ce01]
    or a, a
    jr z, .L_05_4326
    inc c
    inc e
    inc e
.L_05_4326:
    ld a, l
    ld [de], a
    inc e
    ld a, h
    ld [de], a
    ld a, [bc]
    or a, $80
    ld [bc], a
    pop de
    jp L_05_4592
L_05_4333::
    xor a, a
    ld [$ce00], a
    ld a, [hl+]
    push de
    dec a
    ld e, a
    ld a, [hl+]
    dec a
    ld d, a
    push hl
    call L_05_43f3
    jr nz, .L_05_4358
    ld h, $c1
    ld a, [hl]
    srl a
    cp a, e
    jr nz, .L_05_4358
    inc h
    ld a, [hl]
    srl a
    cp a, d
    jr nz, .L_05_4358
    ld a, $01
    ld [$ce00], a
.L_05_4358:
    pop hl
    pop de
L_05_435a::
    jp L_05_407a
L_05_435d::
    dec a
    jr z, .L_05_4375
    dec a
    jr z, .L_05_4385
    dec a
    jr z, .L_05_4391
    dec a
    jr z, .L_05_43a1
    dec a
    jr z, .L_05_43b3
    dec a
    jr z, .L_05_43bf
    dec a
    jr z, .L_05_43dd
    jp L_00_0538
.L_05_4375:
    push hl
    call L_05_43f3
    jr nz, .L_05_4382
    ld h, $ce
    set 0, [hl]
.L_05_437f:
    call L_05_440b
.L_05_4382:
    pop hl
    jr L_05_435a
.L_05_4385:
    push hl
    call L_05_43f3
    jr nz, .L_05_4382
    ld h, $ce
    res 0, [hl]
    jr .L_05_437f
.L_05_4391:
    push hl
    call L_05_43f3
    jr nz, .L_05_4382
    ld h, $ce
    ld a, [hl]
    and a, $01
    ld [$ce00], a
    jr .L_05_4382
.L_05_43a1:
    push bc
    call L_05_4527
    push hl
    call L_05_43f3
    jr nz, .L_05_43ae
    ld h, $c4
    ld [hl], c
.L_05_43ae:
    pop hl
    pop bc
.L_05_43b0:
    jp L_05_407a
.L_05_43b3:
    push hl
    push bc
    push de
    farcall L_04_4000
    pop de
    pop bc
    pop hl
    jr .L_05_43b0
.L_05_43bf:
    push bc
    push hl
    ld hl, $d636
    call L_05_4531
    ld a, [hl-]
    ld [hl-], a
    ld b, [hl]
    ld a, l
    and a, $80
    rlca
    add a, $e0
    ld l, a
    ld h, $cc
    ld [hl], b
    ld a, $02
    bit 0, l
    call z, L_00_03b6
    jr .L_05_43ae
.L_05_43dd:
    push hl
    xor a, a
    ld [$ce00], a
    ld hl, $d63a
    call L_05_4531
    ld a, [hl]
    pop hl
    cp a, $ff
    jr nz, .L_05_43b0
    ld [$ce00], a
    jr .L_05_43b0
L_05_43f3::
    ld a, [$ce01]
    ld hl, $c9ba
    or a, a
    jr z, .L_05_43fd
    inc l
.L_05_43fd:
    ld a, [hl]
    and a, $7f
    ld hl, $cde0
.L_05_4403:
    cp a, [hl]
    ret z
    inc l
    jr nz, .L_05_4403
    or a, $ff
    ret
L_05_440b::
    push hl
    push bc
    push de
    farcall L_00_09f8, 1
    pop de
    pop bc
    pop hl
    ret
L_05_4416::
    ld a, [wCurArea]
    cp a, $af
    jr nz, .L_05_4465
    ld bc, $c9ba
    ld a, [$ce01]
    or a, a
    jr z, .L_05_4427
    inc c
.L_05_4427:
    ld a, [bc]
    dec a
    ld bc, $45f1
    cp a, $67
    jr z, .L_05_4453
    ld bc, $45f7
    cp a, $5c
    jr z, .L_05_4453
    ld bc, $45ff
    cp a, $6b
    jr z, .L_05_4453
    ld bc, $4604
    cp a, $62
    jr z, .L_05_4453
    ld bc, $4609
    cp a, $6e
    jr z, .L_05_4453
    ld bc, $460f
    cp a, $5f
    jr nz, .L_05_4465
.L_05_4453:
    ld a, [hl+]
    or a, a
    jr nz, .L_05_4453
    push hl
    ld h, b
    ld l, c
.L_05_445a:
    ld a, [hl+]
    or a, a
    jr z, .L_05_4463
    call L_05_4574
    jr .L_05_445a
.L_05_4463:
    pop hl
    ret
.L_05_4465:
    ld bc, $0000
.L_05_4468:
    ld a, [hl+]
    cp a, $46
    jr c, .L_05_4483
    sub a, $46
    push hl
    inc b
    push bc
    ld hl, D_05_4616
    ld c, a
    inc c
.L_05_4477:
    dec c
    jr z, .L_05_4480
.L_05_447a:
    ld a, [hl+]
    or a, a
    jr nz, .L_05_447a
    jr .L_05_4477
.L_05_4480:
    pop bc
    jr .L_05_4468
.L_05_4483:
    or a, a
    jr nz, .L_05_448d
    ld a, b
    or a, a
    ret z
    pop hl
    dec b
    jr .L_05_4468
.L_05_448d:
    dec a
    jr nz, .L_05_44a3
    ld a, c
    cp a, $03
    ld a, $00
    jr c, .L_05_44a3
    ld a, e
    sub a, c
    add a, $20
    ld e, a
    jr nc, .L_05_449f
    inc d
.L_05_449f:
    ld c, $00
    jr .L_05_4468
.L_05_44a3:
    cp a, $27
    jr nz, .L_05_44aa
    inc e
    jr .L_05_44ad
.L_05_44aa:
    call L_05_4574
.L_05_44ad:
    inc c
    jr .L_05_4468
L_05_44b0::
    dec a
    ld h, a
    rrca
    rrca
    rrca
    and a, $07
    add a, $38
    ld l, a
    ld a, h
    and a, $07
    ld h, a
    ld a, $80
    inc h
.L_05_44c1:
    dec h
    jr z, .L_05_44c7
    rrca
    jr .L_05_44c1
.L_05_44c7:
    ld h, $d6
    ret
L_05_44ca::
    push bc
    ld b, a
    ld a, l
    cp a, $38
    jr z, .L_05_44d4
    ld a, b
    pop bc
    ret
.L_05_44d4:
    push bc
    ld a, [$c5e2]
    and a, $02
    jr nz, .L_05_44fc
    push hl
    push de
    ld de, $c9ba
    ld a, [$ce01]
    or a, a
    jr z, .L_05_44e8
    inc e
.L_05_44e8:
    ld a, [de]
    ld hl, $c5e3
.L_05_44ec:
    bit 1, [hl]
    jr z, .L_05_44f7
    ld h, $cd
    cp a, [hl]
    ld h, $c5
    jr z, .L_05_4501
.L_05_44f7:
    inc l
    jr nz, .L_05_44ec
    pop de
    pop hl
.L_05_44fc:
    xor a, a
    pop bc
    ld a, b
    pop bc
    ret
.L_05_4501:
    call L_05_440b
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, L_00_0540
    ld [hl], $00
    ld h, $c0
    res 7, [hl]
    ld d, h
    ld e, $e2
    ld c, $10
.L_05_4516:
    ld a, [hl]
    ld [de], a
    inc d
    inc h
    dec c
    jr nz, .L_05_4516
    farcall L_00_0566, 1
    pop de
    pop hl
    pop bc
    ld a, b
    pop bc
    ret
L_05_4527::
    ld a, [hl+]
    dec a
    swap a
    ld c, a
    ld a, [hl+]
    dec a
    or a, c
    ld c, a
    ret
L_05_4531::
    push af
    ld a, [$ce01]
    or a, a
    jr z, .L_05_453a
    set 7, l
.L_05_453a:
    pop af
    ret
L_05_453c::
    ld hl, $d613
    ld b, $00
    add hl, bc
    ld a, [$ce01]
    or a, a
    jr z, .L_05_454a
    set 7, l
.L_05_454a:
    ld a, [hl]
    add a, $03
    daa
    ld [hl], a
    ret
L_05_4550::
    ld a, e
    or a, a
    jp nz, L_05_4592
    ld hl, $c9ba
    ld a, [$ce01]
    or a, a
    jr z, .L_05_456a
    inc l
    ld [hl], $00
    ld a, [$c252]
    and a, $bf
    ld [$c252], a
    ret
.L_05_456a:
    ld [hl], $00
    farcall L_02_4020
    ret
L_05_4571::
    dec a
    jr z, L_05_4590
L_05_4574::
    dec a
    cp a, $0c
    jr nc, L_05_457b
    add a, $dc
L_05_457b::
    push af
    ld a, [$ce01]
    or a, a
    jr z, .L_05_4584
    pop af
    ret
.L_05_4584:
    ldh a, [rLY]
    cp a, $91
    jr c, .L_05_4584
    cp a, $9a
    jr nc, .L_05_4584
    pop af
    ld [de], a
L_05_4590::
    inc e
    ret
L_05_4592::
    xor a, a
    ld [de], a
    ld de, $9cef
    ld hl, $d400
    push de
    ld b, $01
    inc hl
.L_05_459e:
    dec hl
    push hl
    ld a, e
    and a, $1f
    sub a, $0f
    ld c, a
    ld a, $11
    sub a, c
    ld c, a
    jr c, .L_05_45bc
    jr z, .L_05_45bc
.L_05_45ae:
    ld a, [hl+]
    or a, a
    jr z, .L_05_45cf
    cp a, $01
    jr nz, .L_05_45b9
    dec b
    jr z, .L_05_45cf
.L_05_45b9:
    dec c
    jr nz, .L_05_45ae
.L_05_45bc:
    pop hl
    pop de
    ld a, e
    add a, $20
    ld e, a
    ld a, $00
    adc a, d
    ld d, a
    push de
.L_05_45c7:
    ld a, [hl]
    cp a, $01
    jr nz, .L_05_45d0
    inc hl
    jr .L_05_45c7
.L_05_45cf:
    pop hl
.L_05_45d0:
    ld a, [hl]
    cp a, $01
    jr nz, .L_05_45d9
    call L_05_4571
    inc hl
.L_05_45d9:
    ld a, [hl+]
    or a, a
    jr nz, .L_05_45df
    pop bc
    ret
.L_05_45df:
    ld b, $02
    cp a, $01
    jr z, .L_05_459e
    call L_05_4571
    jr .L_05_45d9
D_05_45ea::
    INCBIN "assets/bank_05/45ea.bin"
D_05_4616::
    INCBIN "assets/bank_05/4616.bin"
    dw L_00_2d2a
    dw L_00_3b2e
    dw L_00_263c
    INCBIN "assets/bank_05/6ba9.bin"
    dw L_00_2e31
    dw L_00_1701
    dw L_00_2d2a
    INCBIN "assets/bank_05/738c.bin"
