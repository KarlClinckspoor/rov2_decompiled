INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank04", ROMX[$4000], BANK[4]

L_04_4000::
    jp L_04_4560
L_04_4003::
    jp L_04_4669
L_04_4006::
    jp L_04_41cc
L_04_4009::
    jp L_04_466d
L_04_400c::
    jp L_04_46c8
L_04_400f::
    jp L_04_4634
L_04_4012::
    jp L_04_466d
L_04_4015::
    jp L_04_463e
L_04_4018::
    push af
    ld e, $a2
    ld a, [de]
    ld e, a
    ld a, l
    ld [de], a
    inc e
    ld a, h
    ld [de], a
    inc e
    pop af
    ld [de], a
    inc e
    ld a, e
    ld e, $a2
    ld [de], a
    ret
L_04_402b::
    push hl
    ld hl, D_04_73e6
    add a, a
    add a, l
    ld l, a
    jr nc, .L_04_4035
    inc h
.L_04_4035:
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    ld bc, $1030
.L_04_403b:
    ld a, [hl+]
    ldh [c], a
    inc c
    dec b
    jr nz, .L_04_403b
    ld a, $80
    ldh [rNR30], a
    pop hl
    ret
L_04_4047::
    push bc
    ld a, [$ca5d]
    bit 7, a
    jr nz, .L_04_4057
    inc a
    cp a, $15
    jr nz, .L_04_405e
    dec a
    or a, $80
.L_04_4057:
    dec a
    cp a, $8c
    jr nz, .L_04_405e
    ld a, $0d
.L_04_405e:
    ld [$ca5d], a
    and a, $7f
    call L_04_402b
    pop bc
    ret
L_04_4068::
    ld a, [hl+]
    ld [$ca5a], a
    xor a, a
    ld [$ca59], a
    jp L_04_414d
L_04_4073::
    ld a, [hl+]
    ld [$ca5c], a
    ld a, $11
    ldh [rNR50], a
    jp L_04_414d
L_04_407e::
    ld e, $9b
    ld a, [hl+]
    ld [de], a
    ld e, $b5
    ld a, [hl+]
    ld [de], a
    jr L_04_40f5
L_04_4088::
    ld a, [hl+]
    ld e, $a1
    ld [de], a
    jr L_04_40f5
L_04_408e::
    ld a, [$c9b0]
    or a, a
    jp nz, L_04_4560
    jr L_04_40f5
L_04_4097::
    dec a
    jp nz, L_04_411f
    dec e
    dec e
    jr L_04_4119
L_04_409f::
    ld a, [hl+]
    dec a
    jr z, .L_04_40c6
    dec a
    jr z, L_04_4088
    dec a
    jp z, L_04_412e
    dec a
    jr z, L_04_40f7
    dec a
    jr z, .L_04_40b8
    dec a
    jr z, L_04_408e
    dec a
    jr z, L_04_4068
    jr L_04_4073
.L_04_40b8:
    ld a, [hl+]
    ld e, $96
    ld [de], a
    ld a, [hl+]
    ld e, $92
    ld [de], a
    ld e, $90
    ld a, [hl+]
    ld [de], a
    jr L_04_40f5
.L_04_40c6:
    ld a, [hl+]
    push af
    and a, $80
    ld [$ca5e], a
    pop af
    and a, $7f
    ld [$ca5d], a
    call L_04_402b
    jr L_04_40f5
L_04_40d8::
    ld a, [hl+]
    rlca
    rlca
    and a, $07
    jr z, L_04_409f
    dec a
    jr z, L_04_414a
    dec a
    jr z, L_04_413b
    dec a
    jr z, L_04_4109
    dec a
    jr z, L_04_407e
    dec a
    jr z, L_04_40fc
    dec a
    jr z, L_04_4128
    ld a, [hl+]
    ld e, $a3
    ld [de], a
L_04_40f5::
    jr L_04_414d
L_04_40f7::
    ld a, [hl+]
    ldh [rNR32], a
    jr L_04_414d
L_04_40fc::
    ld e, $90
    xor a, a
    ld [de], a
    ld e, $98
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    jr L_04_414d
L_04_4109::
    ld e, $a2
    ld a, [de]
    ld e, a
    dec e
    ld a, [de]
    or a, a
    jp nz, L_04_4097
    dec e
    ld a, [de]
    ld h, a
    dec e
    ld a, [de]
    ld l, a
L_04_4119::
    ld a, e
    ld e, $a2
    ld [de], a
    jr L_04_414d
L_04_411f::
    ld [de], a
    dec e
    ld a, [de]
    ld h, a
    dec e
    ld a, [de]
    ld l, a
    jr L_04_414d
L_04_4128::
    ld a, [hl+]
    call L_04_4018
    jr L_04_414d
L_04_412e::
    ld a, $ca
    ld c, $11
    cp a, d
    jr z, .L_04_4137
    ld c, $16
.L_04_4137:
    ld a, [hl+]
    ldh [c], a
    jr L_04_414d
L_04_413b::
    ld c, [hl]
    inc hl
    ld b, [hl]
    inc hl
    xor a, a
    call L_04_4018
    ld l, c
    ld h, b
    jr L_04_414d
L_04_4147::
    dec [hl]
    ret nz
    inc l
L_04_414a::
    ld a, [hl+]
    ld h, [hl]
    ld l, a
L_04_414d::
    ld a, [hl]
    and a, $3f
    cp a, $3d
    jp nc, L_04_40d8
    push hl
    cp a, $3c
    jr z, .L_04_41ad
    ld h, d
    ld l, $a3
    add a, [hl]
    ld c, a
    ld e, $90
    ld a, [de]
    or a, a
    jr z, .L_04_4173
    ld e, $97
    ld a, c
    ld [de], a
    ld e, $93
    xor a, a
    ld [de], a
    dec a
    ld e, $91
    ld [de], a
    jr .L_04_419d
.L_04_4173:
    ld a, d
    cp a, $cc
    jr nz, .L_04_417f
    ld a, [$ca5e]
    or a, a
    call nz, L_04_4047
.L_04_417f:
    ld a, c
    add a, a
    ld hl, D_04_4738
    add a, l
    ld l, a
    jr nc, .L_04_4189
    inc h
.L_04_4189:
    ld a, [hl+]
    ld e, $94
    ld [de], a
    ld a, [hl]
    inc e
    ld [de], a
    ld h, d
    ld e, $98
    ld a, [de]
    ld l, $96
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl], a
    call L_04_4379
.L_04_419d:
    ld h, d
    ld l, $a0
    ld [hl], $80
    ld l, $9c
    ld a, $01
    ld [hl-], a
    ld a, [hl-]
    ld [hl], a
    ld l, $b5
    ld a, [hl-]
    ld [hl], a
.L_04_41ad:
    pop hl
    ld a, [hl+]
    ld bc, $ca60
    rlca
    rlca
    and a, $03
    jr nz, .L_04_41bc
    ld a, [hl+]
    ld bc, $ca63
.L_04_41bc:
    add a, c
    ld c, a
    jr nc, .L_04_41c1
    inc b
.L_04_41c1:
    ld a, [bc]
    ld e, $9d
    ld [de], a
    inc e
    ld a, l
    ld [de], a
    inc e
    ld a, h
    ld [de], a
    ret
L_04_41cc::
    ld a, [$ca50]
    or a, a
    ret nz
    ld a, [$ca5a]
    or a, a
    jr nz, .L_04_41e1
    ld a, [$ca5c]
    or a, a
    jr nz, .L_04_41e1
    ld a, $77
    ldh [rNR50], a
.L_04_41e1:
    ld d, $ca
.L_04_41e3:
    ld h, d
    ld e, $90
    ld a, [de]
    or a, a
    jr z, .L_04_41f3
    ld l, $93
    add a, [hl]
    ld [hl], a
    call c, L_04_434f
    jr .L_04_4208
.L_04_41f3:
    ld l, $91
    dec [hl]
    jr nz, .L_04_41fc
    call L_04_4379
    ld h, d
.L_04_41fc:
    ld l, $92
    ld a, [hl+]
    ld c, a
    ld a, [hl+]
    ld b, a
    ld a, [hl]
    add a, c
    ld [hl+], a
    ld a, [hl]
    adc a, b
    ld [hl-], a
.L_04_4208:
    ld l, $9d
    call L_04_4147
    ld l, $9c
    ld h, d
    dec [hl]
    call z, L_04_43b6
    ld l, $a0
    ld b, [hl]
    ld l, $95
    ld e, [hl]
    dec l
    ld l, [hl]
    ld a, d
    ld c, $14
    sub a, $ca
    jr z, .L_04_4240
    ld c, $19
    dec a
    jr z, .L_04_4240
    dec a
    jp nz, .L_04_433a
    set 6, b
    ld c, e
    ld e, $a1
    ld a, [de]
    bit 7, b
    jr z, .L_04_4238
    ldh [rNR31], a
.L_04_4238:
    or a, a
    jr nz, .L_04_423d
    res 6, b
.L_04_423d:
    ld e, c
    ld c, $1e
.L_04_4240:
    ld a, e
    call L_04_439c
.L_04_4244:
    ld e, $a0
    xor a, a
    ld [de], a
    inc d
    ld a, d
    cp a, $ce
    jp c, .L_04_41e3
    call L_04_442b
    ld a, [$ca5a]
    or a, a
    jr z, .L_04_4275
    ld c, a
    ld a, [$ca59]
    add a, c
    ld [$ca59], a
    jr nc, .L_04_4275
    ldh a, [rNR50]
    ld c, a
    and a, $07
    jr z, .L_04_4272
    ld a, c
    sub a, $11
    and a, $77
    ldh [rNR50], a
    jr .L_04_4275
.L_04_4272:
    call L_04_4560
.L_04_4275:
    ld a, [$ca5c]
    or a, a
    jr z, .L_04_429b
    ld c, a
    ld a, [$ca5b]
    add a, c
    ld [$ca5b], a
    jr nc, .L_04_429b
    ldh a, [rNR50]
    ld c, a
    and a, $07
    cp a, $07
    jr z, .L_04_4297
    ld a, c
    add a, $11
    and a, $77
    ldh [rNR50], a
    jr .L_04_429b
.L_04_4297:
    xor a, a
    ld [$ca5c], a
.L_04_429b:
    ld d, $ca
.L_04_429d:
    ld e, $b1
    ld a, [de]
    cp a, $ff
    jr z, .L_04_42f4
    or a, a
    jr z, .L_04_42f4
    dec a
    ld [de], a
    or a, a
    jr nz, .L_04_42f4
    ld h, d
    ld l, $9a
    ld [hl], $83
    ld l, $b4
    ld [hl], $49
    ld l, $9c
    ld [hl], $01
    ld l, $96
    ld [hl], $5c
    inc l
    ld [hl], $53
    ld l, $91
    ld [hl], $01
    ld c, $12
    ld a, d
    sub a, $ca
    jr z, .L_04_42e1
    ld c, $17
    dec a
    jr z, .L_04_42e1
    ld c, $1c
    dec a
    jr nz, .L_04_42df
    ldh [rNR30], a
    ldh [rNR34], a
    ld a, $80
    ldh [rNR30], a
    jr .L_04_42e1
.L_04_42df:
    ld c, $21
.L_04_42e1:
    xor a, a
    ldh [c], a
    ld e, $b2
    ld a, [de]
    and a, $20
    jr z, .L_04_42f4
    ld e, $b3
    ld a, [de]
    inc a
    ld l, a
    push de
    call L_04_445d
    pop de
.L_04_42f4:
    inc d
    ld a, d
    cp a, $ce
    jp c, .L_04_429d
    ld d, $cc
    ld e, $b1
    ld a, [de]
    or a, a
    ret z
    ld a, [$ca54]
    cp a, $01
    ret z
    ld c, a
    ld a, [$ca55]
    ld b, a
    ld a, [$ca57]
    inc a
    cp a, b
    jr nz, .L_04_4336
    ld a, [$ca56]
    inc a
    cp a, c
    jr nz, .L_04_431c
    xor a, a
.L_04_431c:
    ld [$ca56], a
    ld c, a
    ld e, $a0
    ld a, $80
    ld [de], a
    ld e, $91
    ld a, $01
    ld [de], a
    ld a, $00
    ldh [rNR30], a
    ld a, [$ca58]
    add a, c
    call L_04_402b
    xor a, a
.L_04_4336:
    ld [$ca57], a
    ret
.L_04_433a:
    ld c, $23
    ld a, b
    ldh [c], a
    dec c
    ld a, e
    rlca
    rlca
    rlca
    cpl
    and a, $03
    ld b, a
    ld e, $a1
    ld a, [de]
    or a, b
    ldh [c], a
    jp .L_04_4244
L_04_434f::
    ld e, $91
    ld a, [de]
    ld l, $92
    inc a
    cp a, [hl]
    jr nz, .L_04_4359
    xor a, a
.L_04_4359:
    ld [de], a
    ld l, $96
    add a, [hl]
    ld l, a
    ld a, $48
    adc a, $00
    ld h, a
    ld e, $97
    ld a, [de]
    add a, [hl]
    add a, a
    ld hl, D_04_4738
    add a, l
    ld l, a
    jr nc, .L_04_4370
    inc h
.L_04_4370:
    ld a, [hl+]
    ld e, $94
    ld [de], a
    ld a, [hl]
    inc e
    ld [de], a
    ld h, d
    ret
L_04_4379::
    ld l, $96
    ld e, $91
    ld a, [hl+]
    ld h, [hl]
.L_04_437f:
    ld l, a
    ld a, [hl+]
    cp a, $38
    jr nz, .L_04_438c
    ld a, [hl+]
    add a, l
    jr c, .L_04_437f
    dec h
    jr .L_04_437f
.L_04_438c:
    ld [de], a
    ld a, [hl+]
    inc e
    ld [de], a
    ld a, [hl+]
    inc e
    ld [de], a
    ld a, l
    inc e
    inc e
    inc e
    ld [de], a
    ld a, h
    inc e
    ld [de], a
    ret
L_04_439c::
    srl a
    rr l
    srl a
    rr l
    srl a
    rr l
    srl a
    rr l
    srl a
    rr l
    or a, b
    ldh [c], a
    ld a, l
    dec c
    ldh [c], a
    ret
L_04_43b6::
    ld a, d
    cp a, $cc
    ret z
    ld l, $9a
    ld a, [hl]
    ld l, $b4
    ld h, [hl]
    ld l, a
.L_04_43c1:
    ld a, [hl+]
    inc a
    jr nz, .L_04_43ce
    ld a, [hl+]
    push de
    ld e, a
    ld d, $ff
    add hl, de
    pop de
    jr .L_04_43c1
.L_04_43ce:
    dec a
    ld e, $9c
    ld [de], a
    ld c, $12
    ld a, d
    sub a, $ca
    jr z, .L_04_43e0
    ld c, $17
    dec a
    jr z, .L_04_43e0
    ld c, $21
.L_04_43e0:
    ld b, $00
    ld a, [hl]
    and a, $f7
    jr z, .L_04_43eb
    ld a, [hl]
    ldh [c], a
    ld b, $80
.L_04_43eb:
    inc hl
    ld a, l
    ld e, $9a
    ld [de], a
    ld e, $b4
    ld a, h
    ld [de], a
    ld h, d
    ld l, $a0
    ld [hl], b
    ret
L_04_43f9::
    ld a, [$ca5f]
    cp a, $26
    jr z, .L_04_440f
    cp a, $29
    jr z, .L_04_440f
    cp a, $2a
    jr z, .L_04_440f
    cp a, $30
    jr z, .L_04_440f
    cp a, $3b
    ret nz
.L_04_440f:
    ld b, a
    ld a, [$ca52]
    ld c, a
    ld a, [$ca51]
    ld l, a
    add a, $02
    and a, $1f
    cp a, c
    ret z
    ld [$ca51], a
    ld a, l
    add a, $70
    ld l, a
    ld h, $cb
    ld [hl], d
    inc l
    ld [hl], b
    ret
L_04_442b::
    ld a, [$ca51]
    ld c, a
    ld a, [$ca52]
    cp a, c
    ret z
    add a, $70
    ld l, a
    ld h, $cb
    ld d, [hl]
    ld e, $b1
    ld a, [de]
    or a, a
    jr z, .L_04_444d
    cp a, $ff
    ret nz
    ld e, $b2
    ld a, [de]
    and a, $07
    cp a, $07
    jr z, .L_04_4452
    ret
.L_04_444d:
    inc l
    ld l, [hl]
    call L_04_445d
.L_04_4452:
    ld a, [$ca52]
    add a, $02
    and a, $1f
    ld [$ca52], a
    ret
L_04_445d::
    ld a, $77
    ldh [rNR50], a
    ld a, l
    ld [$ca5f], a
    ld h, $00
    ld d, h
    ld e, l
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, de
    ld de, D_04_7410
    add hl, de
.L_04_4471:
    push hl
    ld a, [hl+]
    ld b, a
    rlca
    jr nc, .L_04_44c5
    ld d, $cc
    ld e, $b1
    ld a, [de]
    or a, a
    jr z, .L_04_4494
    ld a, b
    and a, $07
    ld c, a
    inc e
    ld a, [de]
    and a, $07
    cp a, c
    jr nc, .L_04_44c1
    dec e
    xor a, a
    ldh [rNR30], a
    ldh [rNR34], a
    ld a, $80
    ldh [rNR30], a
.L_04_4494:
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, b
    ld [de], a
    and a, $18
    rlca
    rlca
    or a, a
    ldh [rNR32], a
    ld a, [hl+]
    ld [$ca58], a
    call L_04_402b
    ld a, [hl]
    and a, $03
    inc a
    ld [$ca54], a
    ld a, [hl+]
    rrca
    rrca
    and a, $3f
    inc a
    ld [$ca55], a
    xor a, a
    ld [$ca56], a
    ld [$ca57], a
    ld a, [hl+]
    jr .L_04_452a
.L_04_44c1:
    pop hl
    jp L_04_43f9
.L_04_44c5:
    ld a, [hl+]
    ld c, a
    ld a, [hl]
    and a, $03
    add a, $ca
    ld d, a
    ld e, $b1
    ld a, [de]
    or a, a
    jr z, .L_04_44fd
    ld a, b
    and a, $07
    ld b, a
    ld a, d
    cp a, $cd
    jr z, .L_04_44e7
    xor a, $01
    ld d, a
    ld a, [de]
    or a, a
    jr z, .L_04_44fd
    ld a, d
    xor a, $01
    ld d, a
.L_04_44e7:
    inc e
    ld a, [de]
    and a, $07
    cp a, b
    jr c, .L_04_44fc
    ld a, d
    cp a, $cd
    jr z, .L_04_44c1
    xor a, $01
    ld d, a
    ld a, [de]
    and a, $07
    cp a, b
    jr nc, .L_04_44c1
.L_04_44fc:
    dec e
.L_04_44fd:
    ld a, c
    ld [de], a
    inc e
    pop bc
    push bc
    ld a, [bc]
    ld [de], a
    ld a, d
    cp a, $cd
    jr z, .L_04_451d
    ld a, [bc]
    and a, $18
    rlca
    rlca
    rlca
    push bc
    ld b, a
    ld c, $11
    ld a, d
    sub a, $ca
    jr z, .L_04_451a
    ld c, $16
.L_04_451a:
    ld a, b
    ldh [c], a
    pop bc
.L_04_451d:
    ld c, [hl]
    inc hl
    ld a, [hl+]
    ld e, $9a
    ld [de], a
    ld a, [hl+]
    ld e, $b4
    ld [de], a
    ld a, c
    and a, $fc
.L_04_452a:
    ld e, $a1
    ld [de], a
    ld e, $94
    ld c, $04
.L_04_4531:
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_04_4531
    ld e, $a0
    ld a, $80
    ld [de], a
    ld e, $91
    ld a, $01
    ld [de], a
    ld e, $9c
    ld [de], a
    ld a, [$ca5f]
    ld e, $b3
    ld [de], a
    pop hl
    ld a, [hl]
    bit 6, a
    ret z
    ld a, [$ca5f]
    inc a
    ld [$ca5f], a
    ld a, l
    add a, $09
    ld l, a
    jr nc, .L_04_455d
    inc h
.L_04_455d:
    jp .L_04_4471
L_04_4560::
    ld a, $ff
    ld [$ca50], a
    xor a, a
    ldh [rNR52], a
    ldh [rNR50], a
    ld [$ca51], a
    ld [$ca52], a
    ld [$cf30], a
    ld c, $14
    ldh [c], a
    ld c, $19
    ldh [c], a
    ld c, $1e
    ldh [c], a
    ld c, $23
    ldh [c], a
    ld [$ce02], a
    ld [$ca5a], a
    ld [$ca5c], a
    ld c, $12
    ldh [c], a
    ld c, $17
    ldh [c], a
    ld c, $21
    ldh [c], a
    ld hl, rNR10
    ld [hl+], a
    ld [hl], $40
    ld h, $ca
    ld b, $04
.L_04_459b:
    ld l, $9a
    ld [hl], $83
    ld l, $b4
    ld [hl], $49
    ld l, $9c
    ld [hl], $01
    ld l, $9e
    ld [hl], $02
    inc l
    ld [hl], $48
    ld l, $96
    ld [hl], $5c
    inc l
    ld [hl], $53
    ld l, $b1
    ld [hl], $00
    ld l, $90
    ld [hl], $00
    inc h
    dec b
    jr nz, .L_04_459b
    ld a, $80
    ldh [rNR52], a
    ld a, $77
    ldh [rNR50], a
    ld hl, rNR31
    xor a, a
    ld [hl+], a
    ld [hl+], a
    xor a, a
    ld [$ca50], a
    ld a, $ff
    ldh [rNR51], a
    ret
L_04_45d8::
    push af
    di
    call L_04_4560
    pop af
    ld hl, D_04_4a80
    add a, l
    ld l, a
    jr nc, .L_04_45e6
    inc h
.L_04_45e6:
    ld a, [hl+]
    ld de, $ca64
    ld c, $20
    ld b, a
.L_04_45ed:
    ld [de], a
    inc e
    add a, b
    dec c
    jr nz, .L_04_45ed
    ld bc, $ca61
    ld e, $03
.L_04_45f8:
    ld a, [hl+]
    ld [bc], a
    inc bc
    dec e
    jr nz, .L_04_45f8
    ld e, $08
.L_04_4600:
    ld a, [hl+]
    push af
    dec e
    jr nz, .L_04_4600
    ld e, $04
    ld h, $cd
.L_04_4609:
    pop af
    ld l, $9f
    ld [hl-], a
    pop af
    ld [hl-], a
    ld a, $01
    ld [hl-], a
    ld l, $90
    ld [hl], $00
    ld l, $a3
    ld [hl], $f4
    ld l, $a2
    ld [hl], $a5
    ld l, $98
    ld [hl], $f4
    ld l, $99
    ld [hl], $51
    ld l, $9b
    ld [hl], $77
    ld l, $b5
    ld [hl], $48
    dec h
    dec e
    jr nz, .L_04_4609
    ei
    ret
L_04_4634::
    call L_04_464c
    ret z
    ld a, $05
    ld [$ca5a], a
    ret
L_04_463e::
    xor a, a
    ld [$c256], a
    call L_04_464c
    ret z
    ld a, $01
    ld [$c256], a
    ret
L_04_464c::
    ld d, $ca
    ld e, $9e
    ld b, $04
.L_04_4652:
    ld a, [de]
    cp a, $02
    jr z, .L_04_465a
    cp a, $04
    ret nz
.L_04_465a:
    inc e
    ld a, [de]
    cp a, $48
    jr z, .L_04_4663
    cp a, $48
    ret nz
.L_04_4663:
    dec e
    inc d
    dec b
    jr nz, .L_04_4652
    ret
L_04_4669::
    call L_04_464c
    ret nz
L_04_466d::
    ld b, l
    ld a, l
    cp a, $80
    jr c, .L_04_467d
    sub a, $80
    ld l, a
    add a, a
    add a, l
    add a, a
    add a, a
    jp L_04_45d8
.L_04_467d:
    ld e, a
    ld d, $00
    ld hl, D_04_4807
    add hl, de
    ld l, [hl]
    ld a, b
    cp a, $1c
    jr nz, .L_04_46a0
.L_04_468a:
    ld a, [$ca53]
    rrca
    add a, $fd
    ld [$ca53], a
    swap a
    and a, $07
    cp a, $06
    ret z
    cp a, $07
    jr z, .L_04_468a
    add a, l
    ld l, a
.L_04_46a0:
    cp a, $28
    jr nz, .L_04_46bf
    ld e, $b1
    ld d, $ca
    ld a, [de]
    inc a
    jr nz, .L_04_46b2
    ld e, $b3
    ld a, [de]
    cp a, $5b
    ret z
.L_04_46b2:
    inc d
    ld e, $b1
    ld a, [de]
    inc a
    jr nz, .L_04_46bf
    ld e, $b3
    ld a, [de]
    cp a, $5b
    ret z
.L_04_46bf:
    jp L_04_445d
L_04_46c2::
    ld l, $b1
    ld [hl], $01
    ld l, b
    ret
L_04_46c8::
    ld a, l
    ld l, $b3
    or a, a
    jr nz, L_04_46eb
    ld h, $ca
    ld a, [hl]
    cp a, $4e
    call z, L_04_46e5
    cp a, $4f
    call z, L_04_46e5
    inc h
    ld a, [hl]
    cp a, $4e
    call z, L_04_46e5
    cp a, $4f
    ret nz
L_04_46e5::
    ld l, $b2
    ld [hl], $00
    ld l, b
    ret
L_04_46eb::
    ld c, a
    ld b, l
    rlc c
    jr nc, .L_04_46fb
    ld h, $cd
    ld a, [hl]
    cp a, $4d
    jr nz, .L_04_46fb
    call L_04_46c2
.L_04_46fb:
    rlc c
    jr nc, .L_04_4718
    ld h, $ca
    ld a, [hl]
    cp a, $4e
    call z, L_04_46c2
    cp a, $4f
    call z, L_04_46c2
    inc h
    ld a, [hl]
    cp a, $4e
    call z, L_04_46c2
    cp a, $4f
    call z, L_04_46c2
.L_04_4718:
    rlc c
    jr nc, .L_04_472b
    ld h, $ca
    ld a, [hl]
    cp a, $5b
    call z, L_04_46c2
    inc h
    ld a, [hl]
    cp a, $5b
    call z, L_04_46c2
.L_04_472b:
    rlc c
    jr nc, .L_04_4737
    ld h, $cc
    ld a, [hl]
    cp a, $65
    call z, L_04_46c2
.L_04_4737:
    ret
D_04_4738::
    INCBIN "assets/bank_04/4738.bin"
D_04_4807::
    INCBIN "assets/bank_04/4807.bin"
D_04_4a80::
    INCBIN "assets/bank_04/4a80.bin"
D_04_73e6::
    INCBIN "assets/bank_04/73e6.bin"
D_04_7410::
    INCBIN "assets/bank_04/7410.bin"
