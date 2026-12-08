INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank01", ROMX[$4000], BANK[1]

D_01_4000::
    INCBIN "assets/bank_01/4000.bin"
L_01_4100::
    jp L_01_6464
L_01_4103::
    jp L_01_6549
L_01_4106::
    jp L_01_65ef
L_01_4109::
    jp L_01_6948
L_01_410c::
    jp L_01_6ba4
L_01_410f::
    jp L_01_7442
L_01_4112::
    jp L_01_726c
L_01_4115::
    jp L_01_751c
L_01_4118::
    jp L_01_75d8
L_01_411b::
    jp L_01_7657
L_01_411e::
    jp L_01_7703
L_01_4121::
    jp L_01_7720
L_01_4124::
    jp L_01_789c
L_01_4127::
    jp L_01_7945
L_01_412a::
    jp L_01_7c79
L_01_412d::
    jp L_01_7d5b
L_01_4130::
    jp L_01_7b44
L_01_4133::
    jp L_01_7d76
L_01_4136::
    jp L_01_6e5f
    INCBIN "assets/bank_01/4139.bin"
L_01_413c::
    jp L_01_7e26
L_01_413f::
    jp L_01_6f64
L_01_4142::
    jp L_01_7535
    INCBIN "assets/bank_01/4145.bin"
NudgeOffsets::  ; (dy, dx) pairs tried by NudgeToFree
    INCBIN "assets/bank_01/414d_NudgeOffsets.bin"
EntrancePositions::  ; a byte count, then (x, y) global half-cells of the 24 overworld entrances (FORMATS 6)
    INCBIN "assets/bank_01/415f_EntrancePositions.bin"
D_01_419b::
    INCBIN "assets/bank_01/419b.bin"
ActorTypes::  ; 12 bytes per actor type; byte 1 = sprite, 13:$4000 + 64 s (FORMATS 8)
    INCBIN "assets/bank_01/41f5_ActorTypes.bin"
L_01_481b::
    ld h, $c5
    ld a, [$c264]
    inc a
    cp a, $03
    jr nz, .L_01_4826
    xor a, a
.L_01_4826:
    ld [$c264], a
    add a, $e2
    ld l, a
L_01_482c::
    ld a, [hl]
    and a, $02
    jr nz, L_01_483d
L_01_4831::
    ld a, l
    add a, $03
    ld l, a
    cp a, $e0
    jr nc, L_01_482c
    ret
L_01_483a::
    pop hl
    jr L_01_4831
L_01_483d::
    push hl
    ld h, $ce
    ld a, [hl]
    and a, $1e
    jr nz, L_01_483a
    ld h, $cd
    ld a, [hl]
    or a, a
    jr z, L_01_483a
    dec a
    rlca
    rlca
    jr c, .L_01_4892
    ld e, a
    ld d, $41
    add a, a
    jr nc, .L_01_4857
    inc d
.L_01_4857:
    add a, e
    jr nc, .L_01_485b
    inc d
.L_01_485b:
    add a, $f5
.L_01_485d:
    ld e, a
    jr nc, .L_01_4861
    inc d
.L_01_4861:
    ldh [$ffac], a
    ld a, d
    ldh [$ffa8], a
    ld a, l
    ldh [hCurObject], a
    ld bc, $483a
    push bc
    ld a, [de]
    rlca
    add a, $fc
    ld c, a
    ld a, $63
    adc a, $00
    ld b, a
    ld a, [bc]
    ld [$c221], a
    inc bc
    ld a, [bc]
    ld [$c222], a
    ld a, [$cf40]
    ld b, a
    ldh a, [hFrameRandom]
    add a, b
    ld [$cf40], a
    call NextRandom
    ldh [hFrameRandom], a
    jp $c220
.L_01_4892:
    and a, $fe
    sub a, $00
    ld e, a
    ld d, $44
    add a, a
    jr nc, .L_01_489d
    inc d
.L_01_489d:
    add a, e
    jr nc, .L_01_48a1
    inc d
.L_01_48a1:
    add a, $f5
    jr .L_01_485d
L_01_48a5::
    ldh a, [hFrameRandom]
    ld c, a
    ld a, b
    and a, $f0
    jr nz, .L_01_48b4
    ld a, c
    and a, $80
    or a, $70
    or a, b
    ret
.L_01_48b4:
    ld a, b
    and a, $0f
    ld a, b
    ret nz
    ld a, c
    and a, $08
    or a, $07
    or a, b
    ret
L_01_48c0::
    ldh a, [hCurObject]
    ld l, a
    ld e, a
    ld h, $cf
    ld l, [hl]
    ld h, $c9
    ld d, h
    call L_01_48cf
    inc d
    inc h
L_01_48cf::
    ld c, [hl]
    ld a, [de]
    ld [hl], a
    ld a, c
    ld [de], a
    ret
L_01_48d5::
    ld c, a
    ldh a, [hCurObject]
    ld l, a
    push hl
    ld a, c
    call L_01_4c92
    pop hl
    jr nz, L_01_48e7
    jr L_01_48f7
L_01_48e3::
    ld c, a
    ldh a, [hCurObject]
    ld l, a
L_01_48e7::
    ld h, $cf
    ld l, [hl]
    ld h, $cd
    ld a, [hl]
    or a, a
    ret nz
    push hl
    ld a, c
    call L_01_4c92
    pop hl
    jr nz, L_01_48e7
L_01_48f7::
    ld d, $cf
    ld e, $cd
    ld b, $c3
    ld c, $00
.L_01_48ff:
    ld h, e
    ld a, [hl]
    or a, a
    jr nz, .L_01_4908
    ld h, d
    ld l, [hl]
    jr .L_01_48ff
.L_01_4908:
    ld h, b
    ld [hl], c
    ld h, d
    ld l, [hl]
    ld h, e
    ld a, [hl]
    or a, a
    jr z, .L_01_4908
    ldh a, [$ffaf]
    ldh [hCurObject], a
    xor a, a
    ret
L_01_4917::
    ldh a, [hCurObject]
    ld l, a
    ld d, $cf
    ld e, $cd
    ld b, $c5
    ld h, b
    ld c, [hl]
.L_01_4922:
    ld h, d
    ld l, [hl]
    ld h, e
    ld a, [hl]
    or a, a
    ret nz
    ld h, b
    ld [hl], c
    jr .L_01_4922
L_01_492c::
    push bc
    call L_01_4917
    pop bc
    push bc
    ld a, c
    call VectorToDirection
    ld a, c
    pop bc
    push bc
    add a, b
    call DirectionToVector
    ld a, c
    pop bc
    ret
L_01_4940::
    ld c, a
    ldh a, [hCurObject]
    ldh [$ffaf], a
    ld a, c
    push bc
    call L_01_48e3
    pop bc
    ret nz
    ld b, $ff
    call L_01_492c
    push bc
    call L_01_48d5
    pop bc
    ret nz
    ld b, $01
    call L_01_492c
    push bc
    call L_01_48d5
    pop bc
    ret nz
    ld b, $fe
    call L_01_492c
    push bc
    call L_01_48d5
    pop bc
    ret nz
    ld b, $02
    call L_01_492c
    jp L_01_48d5
L_01_4975::
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    inc d
    ld hl, rP1
    ld a, c
    or a, a
    jr z, .L_01_499e
    inc l
    dec a
    jr z, .L_01_499e
    inc h
    dec a
    jr z, .L_01_499e
    inc h
    dec a
    jr z, .L_01_499e
    dec l
    dec a
    jr z, .L_01_499e
    dec l
    dec a
    jr z, .L_01_499e
    dec h
    dec a
    jr z, .L_01_499e
    dec h
.L_01_499e:
    push bc
    push hl
    call IsBlockedEntry
    jr nz, .L_01_49b8
    inc e
    call IsBlockedEntry
    jr nz, .L_01_49b8
    dec e
    pop hl
    pop bc
    ld a, d
    add a, h
    ld d, a
    ld a, e
    add a, l
    ld e, a
    dec b
    jr nz, .L_01_499e
    ret
.L_01_49b8:
    pop hl
    pop bc
    ret
L_01_49bb::
    ld b, a
    ld c, a
    ld hl, $00ff
.L_01_49c0:
    push bc
    ld b, $0a
    push hl
    call L_01_4975
    pop hl
    ld a, $0a
    sub a, b
    pop bc
    cp a, h
    jr c, .L_01_49d6
    ld l, c
    cp a, $0a
    jr nz, .L_01_49d6
    ld a, l
    ret
.L_01_49d6:
    ld a, c
    inc a
    and a, $07
    ld c, a
    cp a, b
    jr nz, .L_01_49c0
    ld a, l
    ret
L_01_49e0::
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    push hl
    ld b, $00
    ldh a, [hFrameRandom]
    and a, $80
    or a, $70
    ld c, a
    ld hl, wMissiles
.L_01_49f2:
    ld a, [hl]
    or a, a
    jr z, .L_01_4a52
    ld a, l
    cp a, $ff
    jr z, .L_01_4a52
    push hl
    inc l
    inc l
    inc l
    inc l
    push bc
    ld a, [hl]
    and a, $1f
    ld b, a
    ldh a, [hCurObject]
    and a, $1f
    cp a, b
    pop bc
    pop hl
    jr z, .L_01_4a52
    push hl
    dec l
    dec l
    ld a, [hl-]
    sub a, d
    inc a
    cp a, $03
    jr nc, .L_01_4a31
    ld a, [hl]
    sub a, e
    jr nc, .L_01_4a1e
    cpl
    inc a
.L_01_4a1e:
    cp a, $07
    jr nc, .L_01_4a51
    ld b, c
    inc l
    ld a, [hl-]
    sub a, d
    jr z, .L_01_4a51
    ld b, $f0
    dec a
    jr z, .L_01_4a51
    ld b, $70
    jr .L_01_4a51
.L_01_4a31:
    ld a, [hl+]
    sub a, e
    inc a
    cp a, $03
    jr nc, .L_01_4a51
    ld a, [hl]
    sub a, d
    jr nc, .L_01_4a3e
    cpl
    inc a
.L_01_4a3e:
    cp a, $07
    jr nc, .L_01_4a51
    ld b, c
    swap b
    dec l
    ld a, [hl+]
    sub a, e
    jr z, .L_01_4a51
    ld b, $0f
    dec a
    jr z, .L_01_4a51
    ld b, $07
.L_01_4a51:
    pop hl
.L_01_4a52:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_01_4a59
    inc h
.L_01_4a59:
    cp a, $f9
    jr nz, .L_01_49f2
    pop hl
    ld a, b
    or a, a
    ret
L_01_4a61::
    ld l, a
    ld h, $c2
    ld d, [hl]
    dec h
    ld e, [hl]
    ldh a, [hCurObject]
    ld l, a
    ld a, [hl]
    sub a, e
    jr nc, .L_01_4a70
    cpl
    inc a
.L_01_4a70:
    ld e, a
    inc h
    ld a, [hl]
    sub a, d
    jr nc, .L_01_4a78
    cpl
    inc a
.L_01_4a78:
    ld d, a
    sub a, e
    ret z
    inc a
    ret
L_01_4a7d::
    ld l, a
    ld h, $c2
    ld d, [hl]
    dec h
    ld e, [hl]
    ldh a, [hCurObject]
    ld l, a
    ld a, [hl]
    sub a, e
    jr nc, .L_01_4a8c
    cpl
    inc a
.L_01_4a8c:
    ld e, a
    inc h
    ld a, [hl]
    sub a, d
    jr nc, .L_01_4a94
    cpl
    inc a
.L_01_4a94:
    ld d, a
L_01_4a95::
    ld a, d
    or a, a
    ret z
    dec a
    ret z
    ld a, e
    or a, a
    ret z
    cp a, $ff
    ret z
    cp a, $01
    ret
L_01_4aa3::
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, [hl]
    or a, a
    ret z
    dec a
    ld c, a
    ldh a, [hFrameRandom]
    rrca
    jr nc, .L_01_4ab8
    inc c
    rrca
    jr nc, .L_01_4ab8
    dec c
    dec c
.L_01_4ab8:
    ld a, c
    and a, $07
    inc a
    ld [hl], a
    dec a
    call DirectionToVector
    ld a, c
    jp L_01_4c92
L_01_4ac5::
    ld e, l
    ld hl, $c930
    ld b, $10
.L_01_4acb:
    ld a, [hl+]
    cp a, e
    jr nz, .L_01_4ad3
    ld l, e
    or a, $ff
    ret
.L_01_4ad3:
    inc l
    dec b
    jr nz, .L_01_4acb
    ld l, e
    ld h, $c0
    ld a, [hl]
    rlca
    ret c
    ld h, $ca
    ld a, [hl]
    or a, a
    jr z, .L_01_4ae7
    dec h
    ld a, [hl]
    or a, a
    ret nz
.L_01_4ae7:
    ld a, [$cf40]
    ld b, a
    ld a, [$cf42]
    or a, a
    ret z
    rrca
    jr nc, .L_01_4af6
    bit 3, b
    ret nz
.L_01_4af6:
    rrca
    jr nc, .L_01_4afc
    bit 4, b
    ret nz
.L_01_4afc:
    rrca
    jr nc, .L_01_4b02
    bit 2, b
    ret nz
.L_01_4b02:
    rrca
    jr nc, .L_01_4b08
    bit 5, b
    ret nz
.L_01_4b08:
    rrca
    jr nc, .L_01_4b0e
    bit 1, b
    ret nz
.L_01_4b0e:
    rrca
    jr nc, .L_01_4b14
    bit 6, b
    ret nz
.L_01_4b14:
    rrca
    jr nc, .L_01_4b1a
    bit 0, b
    ret nz
.L_01_4b1a:
    rrca
    jr nc, .L_01_4b20
    bit 7, b
    ret
.L_01_4b20:
    xor a, a
    ret
L_01_4b22::
    ld h, $c5
    ld a, [hl]
    and a, $80
    xor a, $82
    ldh [$ff98], a
    ld h, $c1
    ld c, [hl]
    inc h
    ld b, l
    ld d, $ff
    ld e, [hl]
    ld l, $e0
.L_01_4b35:
    rst $28
    ld a, [hl]
    sub a, e
    inc a
    cp a, $03
    jr nc, .L_01_4b5d
    ld a, l
    cp a, b
    jr z, .L_01_4b5d
    ld h, $c5
    ld a, [hl]
    and a, $82
    ld h, a
    ldh a, [$ff98]
    cp a, h
    ld h, $c2
    jr nz, .L_01_4b5d
    dec h
    ld a, [hl]
    inc h
    sub a, c
    jr nc, .L_01_4b56
    cpl
    inc a
.L_01_4b56:
    cp a, d
    jr nc, .L_01_4b5d
    ld d, a
    ld a, l
    ldh [hScrollStepY], a
.L_01_4b5d:
    rst $28
    inc l
    jr nz, .L_01_4b35
    ld a, d
    ldh [hScrollStepX], a
    ld a, [$c26c]
    cp a, d
    ret nc
    xor a, a
    ldh [hScrollStepY], a
    ret
L_01_4b6d::
    call L_01_4b22
    ldh a, [hCurObject]
    ld l, a
    ld h, $c5
    ld a, [hl]
    and a, $80
    xor a, $82
    ldh [$ff98], a
    ld h, $c2
    ld c, [hl]
    dec h
    ld b, l
    ld d, $ff
    ld e, [hl]
    ld l, $e0
.L_01_4b86:
    rst $28
    ld a, [hl]
    sub a, e
    inc a
    cp a, $03
    jr nc, .L_01_4bae
    ld a, l
    cp a, b
    jr z, .L_01_4bae
    ld h, $c5
    ld a, [hl]
    and a, $82
    ld h, a
    ldh a, [$ff98]
    cp a, h
    ld h, $c1
    jr nz, .L_01_4bae
    inc h
    ld a, [hl]
    dec h
    sub a, c
    jr nc, .L_01_4ba7
    cpl
    inc a
.L_01_4ba7:
    cp a, d
    jr nc, .L_01_4bae
    ld d, a
    ld a, l
    ldh [$ff91], a
.L_01_4bae:
    rst $28
    inc l
    jr nz, .L_01_4b86
    ld a, d
    ldh [$ff96], a
    ld a, [$c26c]
    cp a, d
    ret nc
    xor a, a
    ldh [$ff91], a
    ret
L_01_4bbe::
    ld h, $c5
    ld a, [hl]
    and a, $80
    or a, $02
    jr L_01_4bce
L_01_4bc7::
    ld h, $c5
    ld a, [hl]
    and a, $80
    xor a, $82
L_01_4bce::
    ldh [$ff98], a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld b, l
    ld a, $ff
    ldh [hScrollStepY], a
    ld hl, $c5e0
.L_01_4bdd:
    rst $28
    ld a, [hl]
    and a, $82
    ld h, a
    ldh a, [$ff98]
    cp a, h
    ld h, $c5
    jr nz, .L_01_4c16
    ld a, l
    cp a, b
    jr z, .L_01_4c16
    ld h, $c1
    ld a, [hl]
    sub a, e
    jr nc, .L_01_4bf5
    cpl
    inc a
.L_01_4bf5:
    ld c, a
    rlca
    jr c, .L_01_4c14
    inc h
    ld a, [hl]
    sub a, d
    jr nc, .L_01_4c00
    cpl
    inc a
.L_01_4c00:
    bit 7, a
    jr nz, .L_01_4c14
    cp a, c
    jr nc, .L_01_4c08
    ld a, c
.L_01_4c08:
    ld c, a
    ldh a, [hScrollStepY]
    cp a, c
    jr c, .L_01_4c14
    ld a, c
    ldh [hScrollStepY], a
    ld a, l
    ldh [hScrollStepX], a
.L_01_4c14:
    ld h, $c5
.L_01_4c16:
    rst $28
    inc l
    jr nz, .L_01_4bdd
    ldh a, [hScrollStepY]
    ld c, a
    ldh a, [hScrollStepX]
    ld b, a
    ld a, [$c26c]
    cp a, c
    jr c, .L_01_4c29
    ld a, c
    or a, a
    ret
.L_01_4c29:
    xor a, a
    ret
L_01_4c2b::
    ld h, $c5
    ld a, [hl]
    and a, $80
    or a, $02
    ldh [$ff98], a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld b, l
    ld a, $ff
    ldh [hScrollStepY], a
    ld hl, $c5e0
.L_01_4c41:
    rst $28
    ld a, [hl]
    and a, $82
    ld h, a
    ldh a, [$ff98]
    cp a, h
    ld h, $c5
    jr nz, .L_01_4c7a
    ld a, l
    cp a, b
    jr z, .L_01_4c7a
    ld h, $c1
    ld a, [hl]
    sub a, e
    jr nc, .L_01_4c59
    cpl
    inc a
.L_01_4c59:
    ld c, a
    rlca
    jr c, .L_01_4c78
    inc h
    ld a, [hl]
    sub a, d
    jr nc, .L_01_4c64
    cpl
    inc a
.L_01_4c64:
    bit 7, a
    jr nz, .L_01_4c78
    cp a, c
    jr nc, .L_01_4c6c
    ld a, c
.L_01_4c6c:
    ld c, a
    ldh a, [hScrollStepY]
    cp a, c
    jr c, .L_01_4c78
    ld a, c
    ldh [hScrollStepY], a
    ld a, l
    ldh [hScrollStepX], a
.L_01_4c78:
    ld h, $c5
.L_01_4c7a:
    rst $28
    inc l
    ld a, l
    cp a, $e2
    jr nz, .L_01_4c41
    ldh a, [hScrollStepY]
    ld c, a
    ldh a, [hScrollStepX]
    ld b, a
    ld a, [$c26c]
    cp a, c
    jr c, .L_01_4c90
    ld a, c
    or a, a
    ret
.L_01_4c90:
    xor a, a
    ret
L_01_4c92::
    push bc
    ldh [$ffad], a
    call StartObjectMoveEntry
    pop bc
L_01_4c99::
    ldh a, [hCurObject]
    ld l, a
    ld h, $c3
    ld a, [hl]
    or a, a
    ret
L_01_4ca1::
    ld l, b
    call L_01_4df1
    ld c, a
    jr L_01_4cb4
L_01_4ca8::
    ld l, b
    call L_01_4df5
    ld c, a
    jr L_01_4cb4
L_01_4caf::
    ld l, b
    call L_01_4d9d
    ld c, a
L_01_4cb4::
    ldh a, [hCurObject]
    ld l, a
    ld a, c
    call L_01_4c92
    ret nz
L_01_4cbc::
    ld a, c
    and a, $f0
    jr z, .L_01_4cd0
    ld a, c
    and a, $0f
    jr z, .L_01_4cdd
    call L_01_4c92
    ret nz
    ld a, c
    and a, $f0
    jp L_01_4c92
.L_01_4cd0:
    ld a, c
    or a, $70
    call L_01_4c92
    ret nz
    ld a, c
    or a, $f0
    jp L_01_4c92
.L_01_4cdd:
    ld a, c
    or a, $0f
    call L_01_4c92
    ret nz
    ld a, c
    or a, $07
    jp L_01_4c92
L_01_4cea::
    ld l, b
    call L_01_4d9d
    call VectorToDirection
    ldh a, [hFrameRandom]
    ld b, a
    ld a, c
    xor a, $04
    inc a
    bit 7, b
    jr z, .L_01_4cfe
    sub a, $02
.L_01_4cfe:
    call DirectionToVector
    jr L_01_4cb4
L_01_4d03::
    ld l, b
    call L_01_4d9d
    call VectorToDirection
    ld a, c
    xor a, $04
    call DirectionToVector
    jr L_01_4cb4
L_01_4d12::
    ldh a, [hCurObject]
    ld l, a
    ldh a, [hFrameRandom]
    and a, $07
    ld b, a
.L_01_4d1a:
    ld c, a
    push bc
    call DirectionToVector
    ld a, c
    call L_01_4c92
    pop bc
    ret nz
    ld a, c
    inc a
    and a, $07
    cp a, b
    jr nz, .L_01_4d1a
    ret
L_01_4d2d::
    call L_01_4b6d
    ldh a, [hCurObject]
    ld l, a
    ld h, $c9
    ldh a, [hScrollStepY]
    or a, a
    jr nz, .L_01_4d49
    ldh a, [$ff91]
    or a, a
    ret z
    inc h
    ld a, [hl]
    or a, a
    jr z, .L_01_4d45
.L_01_4d43:
    xor a, a
    ret
.L_01_4d45:
    ldh a, [$ff91]
    or a, a
    ret
.L_01_4d49:
    ldh a, [$ff91]
    or a, a
    jr nz, .L_01_4d56
    ld a, [hl]
    or a, a
    jr nz, .L_01_4d43
.L_01_4d52:
    ldh a, [hScrollStepY]
    or a, a
    ret
.L_01_4d56:
    ld a, [hl]
    or a, a
    jr nz, .L_01_4d45
    inc h
    ld a, [hl]
    or a, a
    jr nz, .L_01_4d43
    ldh a, [hScrollStepX]
    ld b, a
    ldh a, [$ff96]
    cp a, b
    jr z, .L_01_4d6b
    jr c, .L_01_4d52
    jr .L_01_4d45
.L_01_4d6b:
    ldh a, [hFrameRandom]
    rlca
    jr c, .L_01_4d52
    jr .L_01_4d45
L_01_4d72::
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ldh a, [hCurObject]
    ld l, a
    ld bc, $0000
    ld a, [$cf0a]
    cp a, $80
    ret z
    sub a, [hl]
    add a, $07
    cp a, $0e
    ret nc
    ld a, [$cf09]
    dec h
    sub a, [hl]
    inc h
    add a, $07
    cp a, $0e
    ret nc
    ld a, [$cf09]
    ld e, a
    ld a, [$cf0a]
    ld d, a
    ret
L_01_4d9d::
    call L_01_4d72
    ld a, [hl]
    sub a, d
    inc a
    cp a, $03
    jr c, .L_01_4dad
    dec b
    rlca
    jr nc, .L_01_4dad
    ld b, $07
.L_01_4dad:
    dec h
    ld a, [hl]
    sub a, e
    inc a
    cp a, $03
    jr c, .L_01_4dbb
    dec c
    rlca
    jr nc, .L_01_4dbb
    ld c, $07
.L_01_4dbb:
    ld a, c
    and a, $0f
    ld c, a
    ld a, b
    swap a
    and a, $f0
    or a, c
    ret
L_01_4dc6::
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ldh a, [hCurObject]
    ld l, a
    ld bc, $0000
    ld a, [hl]
    sub a, d
    jr z, .L_01_4ddb
    dec b
    rlca
    jr nc, .L_01_4ddb
    ld b, $07
.L_01_4ddb:
    dec h
    ld a, [hl]
    sub a, e
    jr z, .L_01_4de6
    dec c
    rlca
    jr nc, .L_01_4de6
    ld c, $07
.L_01_4de6:
    ld a, c
    and a, $0f
    ld c, a
    ld a, b
    swap a
    and a, $f0
    or a, c
    ret
L_01_4df1::
    ld a, $00
    jr L_01_4df7
L_01_4df5::
    ld a, $ff
L_01_4df7::
    ldh [hScrollStepX], a
    call L_01_4d72
    ldh a, [hCurObject]
    ld l, a
    ld bc, $0000
    ld a, [hl]
    sub a, d
    ld d, a
    jr z, .L_01_4e11
    inc a
    jr z, .L_01_4e11
    dec a
    dec b
    rlca
    jr nc, .L_01_4e11
    ld b, $07
.L_01_4e11:
    ld a, d
    jr nc, .L_01_4e17
    cpl
    inc a
    ld d, a
.L_01_4e17:
    dec h
    ld a, [hl]
    sub a, e
    ld e, a
    jr z, .L_01_4e2a
    dec a
    jr z, .L_01_4e2a
    cp a, $fe
    jr z, .L_01_4e2a
    dec c
    rlca
    jr nc, .L_01_4e2a
    ld c, $07
.L_01_4e2a:
    ld a, e
    jr nc, .L_01_4e2f
    cpl
    inc a
.L_01_4e2f:
    ld e, a
    ldh a, [hScrollStepX]
    rlca
    ld a, e
    jr nc, .L_01_4e3b
    cp a, d
    jr nc, .L_01_4e46
    jr .L_01_4e3e
.L_01_4e3b:
    cp a, d
    jr c, .L_01_4e46
.L_01_4e3e:
    ld a, b
    or a, a
    jr z, .L_01_4e4c
    ld c, $00
    jr .L_01_4e4c
.L_01_4e46:
    ld a, c
    or a, a
    jr z, .L_01_4e4c
    ld b, $00
.L_01_4e4c:
    ld a, c
    and a, $0f
    ld c, a
    ld a, b
    swap a
    and a, $f0
    or a, c
    ret
L_01_4e57::
    ld l, a
    ldh a, [$ffac]
    ld e, a
    ldh a, [$ffa8]
    ld d, a
    inc de
    inc de
    inc de
    inc de
    ld a, [de]
    ldh [hScrollStepY], a
    inc de
    ld a, [de]
    ldh [hScrollStepX], a
L_01_4e69::
    call L_01_4d9d
    call VectorToDirection
    ld h, $c9
    ldh a, [hScrollStepY]
    ld b, a
    ld a, c
    or a, a
    jr z, .L_01_4e7c
    cp a, $04
    jr nz, .L_01_4e80
.L_01_4e7c:
    inc h
    ldh a, [hScrollStepX]
    ld b, a
.L_01_4e80:
    ld a, b
    cp a, $30
    jr z, .L_01_4e8d
    cp a, $31
    jr z, .L_01_4e8d
    cp a, $60
    jr nz, .L_01_4e93
.L_01_4e8d:
    bit 0, c
    jr z, .L_01_4e93
    ld c, $04
.L_01_4e93:
    or a, a
    call nz, L_00_0162
L_01_4e97::
    ld de, $c930
    ld c, $10
.L_01_4e9c:
    ld a, [de]
    or a, a
    jr nz, .L_01_4ea7
    ld a, l
    ld [de], a
    inc e
    ld a, $20
    ld [de], a
    ret
.L_01_4ea7:
    inc e
    inc e
    dec c
    jr nz, .L_01_4e9c
    ret
L_01_4ead::
    ld h, $c5
    ld a, [hl]
    and a, $80
    xor a, $82
    ldh [$ff98], a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld b, l
    ld c, $00
    ld l, $e0
.L_01_4ec0:
    rst $28
    ld a, [hl]
    sub a, d
    add a, $02
    cp a, $05
    jr nc, .L_01_4ef2
    dec h
    ld a, [hl]
    inc h
    sub a, e
    add a, $02
    cp a, $05
    jr nc, .L_01_4ef2
    ld a, b
    cp a, l
    jr z, .L_01_4ef2
    ld h, $c5
    ld a, [hl]
    and a, $82
    ld h, a
    ldh a, [$ff98]
    cp a, h
    ld h, $c2
    jr nz, .L_01_4ef2
    ld a, c
    ld c, l
    or a, a
    jr z, .L_01_4ef2
    ld c, a
    ldh a, [hFrameRandom]
    rlca
    ldh [hFrameRandom], a
    jr nc, .L_01_4ef2
    ld c, l
.L_01_4ef2:
    rst $28
    inc l
    jr nz, .L_01_4ec0
    ld a, c
    or a, a
    ret
L_01_4ef9::
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld b, l
    ld c, $00
    ld l, $e0
.L_01_4f03:
    rst $28
    ld a, [hl]
    sub a, d
    jr z, .L_01_4f0b
    inc a
    jr nz, .L_01_4f2e
.L_01_4f0b:
    dec h
    ld a, [hl]
    inc h
    sub a, e
    inc a
    cp a, $03
    jr nc, .L_01_4f2e
    ld a, b
    cp a, l
    jr z, .L_01_4f2e
    ld h, $c5
    bit 1, [hl]
    ld h, $c2
    jr z, .L_01_4f2e
    ld a, c
    ld c, l
    or a, a
    jr z, .L_01_4f2e
    ld c, a
    ldh a, [hFrameRandom]
    rlca
    ldh [hFrameRandom], a
    jr nc, .L_01_4f2e
    ld c, l
.L_01_4f2e:
    rst $28
    inc l
    jr nz, .L_01_4f03
    ld a, c
    or a, a
    ret
L_01_4f35::
    ldh a, [$ffac]
    ld e, a
    ldh a, [$ffa8]
    ld d, a
    inc de
    inc de
    inc de
    inc de
    ld a, [de]
L_01_4f40::
    ld b, a
    ld h, $c2
    ld e, [hl]
    ld l, c
    and a, $f0
    cp a, $80
    ret nz
    ld a, [hl]
    sub a, e
    cp a, $02
    jr nz, .L_01_4f53
    ld d, [hl]
    jr .L_01_4f5a
.L_01_4f53:
    cp a, $fe
    jr nz, .L_01_4f6f
    ld d, [hl]
    inc d
    inc d
.L_01_4f5a:
    dec h
    ld e, [hl]
    push hl
    push bc
    ldh a, [hCurObject]
    ld b, a
    push bc
    ld a, l
    ldh [hCurObject], a
    call IsBlockedEntry
    pop bc
    ld a, b
    ldh [hCurObject], a
    pop bc
    pop hl
    ret nz
.L_01_4f6f:
    ld a, b
    and a, $0f
    inc a
    rlca
    rlca
    ldh [$ffa3], a
    call L_00_0165
    ldh a, [hCurObject]
    ld l, a
    call L_01_4e97
    xor a, a
    ret
L_01_4f82::
    ldh a, [hFrameRandom]
    and a, $c0
    ret nz
L_01_4f87::
    ldh a, [hCurObject]
    ld l, a
    ld c, $00
L_01_4f8c::
    ld h, $c6
    ld a, [hl]
    or a, a
    ret z
    ld e, a
    ld h, $c4
    ld b, [hl]
    inc h
    ld a, [hl]
    xor a, $04
    ld [hl], a
    and a, $04
    ld a, b
    jr z, .L_01_4fa0
    inc a
.L_01_4fa0:
    ld h, $c0
    ld l, e
    call GetSpriteTileSlotEntry
    bit 5, c
    jr z, .L_01_4fac
    add a, $02
.L_01_4fac:
    ld [hl+], a
    ld [hl], c
    inc l
    inc l
    inc l
    add a, $02
    bit 5, c
    jr z, .L_01_4fb9
    sub a, $04
.L_01_4fb9:
    ld [hl+], a
    ld [hl], c
    ldh [hOamDmaPending], a
    ret
L_01_4fbe::
    call L_01_5f63
    ret z
    ldh a, [hFrameRandom]
    and a, $7c
    jr nz, .L_01_4fd7
    call L_01_4ead
    jr z, .L_01_4fd7
    ldh a, [hCurObject]
    ld l, a
    call L_01_4ac5
    ret nz
    jp L_01_4f35
.L_01_4fd7:
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, $ff
    cp a, [hl]
    jr z, .L_01_4fe8
    ld c, [hl]
    ld [hl], a
    ld a, c
    jp StartObjectMoveEntry
.L_01_4fe8:
    ldh a, [hFrameRandom]
    call DirectionToVector
    ld a, c
    ld h, $cf
    ld [hl], a
    push hl
    call StartObjectMoveEntry
    pop hl
    ld h, $c3
    ld a, [hl]
    or a, a
    ret nz
    ld h, $cf
    ld a, [hl]
    xor a, $04
    ld [hl], a
    ret
L_01_5002::
    call L_01_4ac5
    jr nz, .L_01_5012
    ld a, $09
    ld [$c26c], a
    call L_01_4d2d
    jp nz, L_01_4e57
.L_01_5012:
    jp L_01_4f82
L_01_5015::
    and a, $78
    jr nz, .L_01_5027
    call L_01_4ead
    jr z, .L_01_5027
    ldh a, [hCurObject]
    ld l, a
    call L_01_4ac5
    call z, L_01_4f35
.L_01_5027:
    call L_01_4c99
    ret nz
    ldh a, [hFrameRandom]
    and a, $f8
    cp a, $c8
    jr nz, .L_01_503a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $37
.L_01_503a:
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_5052
    bit 7, a
    jr z, .L_01_5046
    inc [hl]
    ret
.L_01_5046:
    dec a
    ld c, $00
    ld [hl], c
    call DirectionToVector
    ld a, c
    call L_01_4c92
    ret nz
.L_01_5052:
    ldh a, [hFrameRandom]
    and a, $10
    jr nz, .L_01_506e
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_506e
    call L_01_4caf
    jr z, .L_01_506e
    ldh a, [$ffad]
    call VectorToDirection
    jr .L_01_5079
.L_01_506e:
    call L_01_4aa3
    ret nz
    call L_01_4d12
    ld a, $f0
    jr z, .L_01_507b
.L_01_5079:
    ld a, c
    inc a
.L_01_507b:
    ld h, $cf
    ld [hl], a
    ret
L_01_507f::
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_50b3
    bit 7, a
    jr z, .L_01_50a9
    bit 6, a
    jr z, .L_01_509a
    ld c, $00
    ld [hl], c
    call DirectionToVector
    jp L_01_4cb4
.L_01_509a:
    call DirectionToVector
    call L_01_4cb4
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, $4f
    ld [hl], a
    ret
.L_01_50a9:
    dec a
    cp a, $40
    jr nz, .L_01_50af
    xor a, a
.L_01_50af:
    ld [hl], a
    jp L_01_4f82
.L_01_50b3:
    call L_01_49e0
    jr z, .L_01_50f2
    ld c, b
    ld b, $80
    push bc
    ld a, $10
    ld [$c26c], a
    call L_01_4bc7
    pop bc
    jr z, .L_01_50cd
    cp a, $07
    jr nc, .L_01_50cd
    ld b, $c0
.L_01_50cd:
    push bc
    call L_01_4cb4
    pop bc
    jr nz, .L_01_50e5
    ld a, c
    call VectorToDirection
    ld a, c
    xor a, $04
    call DirectionToVector
    push bc
    call L_01_4cb4
    pop bc
    jr z, .L_01_50f2
.L_01_50e5:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, c
    call VectorToDirection
    ld a, c
    or a, b
    ld [hl], a
    ret
.L_01_50f2:
    call L_01_4ac5
    ret nz
    ld a, $10
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5125
    cp a, $07
    jr nc, .L_01_510b
    call L_01_4cea
    ret nz
    jp L_01_4d12
.L_01_510b:
    cp a, $09
    jr c, .L_01_5116
.L_01_510f:
    call L_01_4ca1
    ret nz
    jp L_01_4d12
.L_01_5116:
    ld a, b
    call L_01_4a61
    jr z, .L_01_5121
    call L_01_4a95
    jr nz, .L_01_510f
.L_01_5121:
    ld a, b
    call L_01_4e57
.L_01_5125:
    jp L_01_4f82
L_01_5128::
    call L_01_4c99
    ret nz
    ld h, $cc
    ld a, [hl]
    cp a, $7f
    jr nz, .L_01_515c
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_514b
    bit 7, a
    jr z, .L_01_513f
    inc [hl]
    ret
.L_01_513f:
    dec a
    ld c, $00
    ld [hl], c
    call DirectionToVector
    ld a, c
    call L_01_4c92
    ret nz
.L_01_514b:
    call L_01_4aa3
    ret nz
    call L_01_4d12
    ld a, $f0
    jr z, .L_01_5158
    ld a, c
    inc a
.L_01_5158:
    ld h, $cf
    ld [hl], a
    ret
.L_01_515c:
    ld h, $cb
    res 4, [hl]
    ld a, $ff
    ld h, $c8
    ld [hl], a
    ld a, $09
    ld [$c26c], a
    call L_01_4ac5
    jr z, .L_01_517a
    call L_01_4bc7
    jr z, .L_01_514b
    call L_01_4caf
    jr z, .L_01_514b
    ret
.L_01_517a:
    call L_01_4bc7
    jr z, .L_01_514b
    ld a, b
    jp L_01_4e57
L_01_5183::
    and a, $18
    jr nz, .L_01_51ac
    ld h, $cf
    ld a, [hl]
    or a, a
    jr nz, .L_01_51ac
    call L_01_4ead
    jr z, .L_01_51ac
    ldh a, [hCurObject]
    ld l, a
    call L_01_4ac5
    ret nz
    call L_01_4f35
    jr nz, .L_01_51ac
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, $0d
    ld [hl], a
    ld h, $c8
    ld a, $80
    ld [hl], a
    ret
.L_01_51ac:
    call L_01_4c99
    ret nz
    ld h, $c4
    ld a, [hl]
    cp a, $7e
    jr nz, .L_01_51c6
    ldh a, [hFrameRandom]
    and a, $f8
    cp a, $08
    jr nz, .L_01_51c6
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $4d
.L_01_51c6:
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_51e9
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, [hl]
    or a, a
    jr nz, .L_01_51e4
    ld h, $c8
    ld a, $20
    ld [hl], a
    call L_01_4caf
    jr z, .L_01_51e9
    ret
.L_01_51e4:
    dec [hl]
    call L_01_4cea
    ret nz
.L_01_51e9:
    jp L_01_4d12
L_01_51ec::
    ld b, $04
    jr L_01_51f2
L_01_51f0::
    ld b, $02
L_01_51f2::
    call L_01_4c99
    ret nz
    push bc
    call L_01_4ac5
    jr nz, .L_01_5210
    ldh a, [hFrameRandom]
    and a, $18
    jr nz, .L_01_5210
    ld a, $08
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5210
    ld a, b
    call L_01_4e57
.L_01_5210:
    pop bc
    ldh a, [hCurObject]
    ld l, a
    ld c, $02
.L_01_5216:
    push bc
    ld h, $cf
    ld a, [hl]
    xor a, b
    call DirectionToVector
    ld a, c
    call L_01_4c92
    pop bc
    ret nz
    ld h, $cf
    ld a, [hl]
    xor a, $04
    ld [hl], a
    dec c
    jr nz, .L_01_5216
    ret
L_01_522e::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jr nz, .L_01_5248
    call L_01_4ead
    jr z, .L_01_5248
    ldh a, [hCurObject]
    ld l, a
    ldh a, [hFrameRandom]
    and a, $38
    jr nz, .L_01_5248
    call L_01_4f35
.L_01_5248:
    ld a, $08
    ld [$c26c], a
    ldh a, [hCurObject]
    ld l, a
    ldh a, [hFrameRandom]
    and a, $fc
    cp a, $cc
    jr nz, .L_01_525f
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $2d
.L_01_525f:
    call L_01_4bc7
    jr z, .L_01_527a
    ldh a, [hFrameRandom]
    rrca
    jr c, .L_01_5271
    rrca
    jr c, .L_01_5276
    call L_01_4caf
    jr .L_01_5279
.L_01_5271:
    call L_01_4ca1
    jr .L_01_5279
.L_01_5276:
    call L_01_4ca8
.L_01_5279:
    ret nz
.L_01_527a:
    jp L_01_4d12
L_01_527d::
    and a, $30
    jr nz, .L_01_528f
    call L_01_4ead
    jr z, .L_01_528f
    ldh a, [hCurObject]
    ld l, a
    call L_01_4ac5
    call z, L_01_4f35
.L_01_528f:
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_52ab
    bit 7, a
    jr z, .L_01_529f
    inc [hl]
    ret
.L_01_529f:
    dec a
    ld c, $00
    ld [hl], c
    call DirectionToVector
    ld a, c
    call L_01_4c92
    ret nz
.L_01_52ab:
    ldh a, [hFrameRandom]
    and a, $10
    jr nz, .L_01_52c7
    ld a, $0b
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_52c7
    call L_01_4caf
    jr z, .L_01_52c7
    ldh a, [$ffad]
    call VectorToDirection
    jr .L_01_52d2
.L_01_52c7:
    call L_01_4aa3
    ret nz
    call L_01_4d12
    ld a, $f0
    jr z, .L_01_52d4
.L_01_52d2:
    ld a, c
    inc a
.L_01_52d4:
    ld h, $cf
    ld [hl], a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    call HalfCellsToMapAddr
    ldh a, [$ffac]
    add a, $05
    ld e, a
    ldh a, [$ffa8]
    adc a, $00
    ld d, a
    ld a, [de]
    ld b, a
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $5e
    jr nz, .L_01_52f9
    cp a, b
    ret z
    jr .L_01_5309
.L_01_52f9:
    ld b, $5e
    cp a, $1f
    jr z, .L_01_5309
    cp a, $60
    jr z, .L_01_5309
    cp a, $88
    ret c
    cp a, $8e
    ret nc
.L_01_5309:
    ld a, b
    jp ReplaceMapCell
L_01_530d::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jr z, .L_01_531f
    ldh a, [hFrameRandom]
    and a, $60
    jp nz, L_01_4f82
    jr .L_01_533f
.L_01_531f:
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_533f
    cp a, $07
    jr nc, .L_01_533b
    ldh a, [hFrameRandom]
    bit 3, a
    jr nz, .L_01_533b
    bit 4, a
    jr nz, .L_01_533f
    ld a, b
    jp L_01_4e57
.L_01_533b:
    call L_01_4caf
    ret nz
.L_01_533f:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ldh a, [hFrameRandom]
    ld c, a
    and a, $60
    jr z, .L_01_534d
    ld c, [hl]
    dec c
.L_01_534d:
    ld a, c
    and a, $07
    inc a
    ld [hl], a
    dec a
    call DirectionToVector
    ld a, c
    call L_01_4c92
    jp L_01_4aa3
L_01_535d::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jr nz, .L_01_536d
    ld h, $ca
    ld a, [hl]
    dec h
    or a, [hl]
    jr z, .L_01_5370
.L_01_536d:
    jp L_01_4f82
.L_01_5370:
    ld a, $04
    ld [$c26c], a
    call L_01_4d2d
    jp nz, L_01_4e57
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5389
    call L_01_4ca1
    ret nz
.L_01_5389:
    jp L_01_4d12
L_01_538c::
    call L_01_4c99
    ret nz
    ld a, $14
    ld [$c26c], a
    call L_01_4bc7
    push af
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_53ad
    dec [hl]
    pop af
    jr z, .L_01_53aa
    call L_01_4d03
.L_01_53a9:
    ret nz
.L_01_53aa:
    jp L_01_4d12
.L_01_53ad:
    pop af
    jr z, .L_01_53aa
    cp a, $03
    jr c, .L_01_53b9
    call L_01_4caf
    jr .L_01_53a9
.L_01_53b9:
    dec [hl]
    ld a, b
    cp a, $e2
    ret nc
    and a, $01
    rrca
    ld l, a
    ld h, $d6
    ld c, $11
.L_01_53c6:
    ld a, [hl]
    cp a, $20
    jr z, .L_01_53e9
    inc l
    dec c
    jr nz, .L_01_53c6
    ld a, l
    and a, $80
    add a, $32
    ld l, a
    ld c, $04
.L_01_53d7:
    ld a, [hl]
    or a, a
    jr z, .L_01_53e2
    sub a, $01
    daa
    ld [hl], a
    dec c
    jr nz, .L_01_53d7
.L_01_53e2:
    ld a, $01
    call RequestVBlankUpdate
    jr .L_01_53f9
.L_01_53e9:
    set 5, l
    ld a, [hl]
    or a, a
    jr z, .L_01_53f6
    sub a, $01
    daa
    ld [hl], a
    or a, a
    jr nz, .L_01_53f9
.L_01_53f6:
    res 5, l
    ld [hl], a
.L_01_53f9:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $03
    ret
L_01_5404::
    and a, $38
    jr nz, .L_01_5416
    call L_01_4ead
    jr z, .L_01_5416
    ldh a, [hCurObject]
    ld l, a
    call L_01_4ac5
    call z, L_01_4f35
.L_01_5416:
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_5432
    bit 7, a
    jr z, .L_01_5426
    inc [hl]
    ret
.L_01_5426:
    dec a
    ld c, $00
    ld [hl], c
    call DirectionToVector
    ld a, c
    call L_01_4c92
    ret nz
.L_01_5432:
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5448
    call L_01_4caf
    jr z, .L_01_5448
    ldh a, [$ffad]
    call VectorToDirection
    jr .L_01_5453
.L_01_5448:
    call L_01_4aa3
    ret nz
    call L_01_4d12
    ld a, $f0
    jr z, .L_01_5455
.L_01_5453:
    ld a, c
    inc a
.L_01_5455:
    ld h, $cf
    ld [hl], a
    ret
L_01_5459::
    call L_01_4c99
    ret nz
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_546f
    cp a, $03
    jr c, .L_01_5472
    call L_01_4caf
    ret nz
.L_01_546f:
    jp L_01_4d12
.L_01_5472:
    ld c, $00
    ld hl, wMissiles
.L_01_5477:
    ld a, [hl]
    or a, a
    jr nz, .L_01_5481
    ld a, l
    cp a, $ff
    jr z, .L_01_5481
    inc c
.L_01_5481:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_01_5488
    inc h
.L_01_5488:
    cp a, $f9
    jr nz, .L_01_5477
    ld a, c
    cp a, $0c
    ret c
    ldh a, [hCurObject]
    ld l, a
    ld a, $40
    ldh [$ffa3], a
    ld b, $80
    jp L_00_0165
L_01_549c::
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_54d0
    bit 7, a
    jr z, .L_01_54c6
    bit 6, a
    jr z, .L_01_54b7
    ld c, $00
    ld [hl], c
    call DirectionToVector
    jp L_01_4cb4
.L_01_54b7:
    call DirectionToVector
    call L_01_4cb4
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, $4f
    ld [hl], a
    ret
.L_01_54c6:
    dec a
    cp a, $40
    jr nz, .L_01_54cc
    xor a, a
.L_01_54cc:
    ld [hl], a
    jp L_01_4f82
.L_01_54d0:
    call L_01_49e0
    jr z, .L_01_550f
    ld c, b
    ld b, $80
    push bc
    ld a, $10
    ld [$c26c], a
    call L_01_4bc7
    pop bc
    jr z, .L_01_54ea
    cp a, $07
    jr nc, .L_01_54ea
    ld b, $c0
.L_01_54ea:
    push bc
    call L_01_4cb4
    pop bc
    jr nz, .L_01_5502
    ld a, c
    call VectorToDirection
    ld a, c
    xor a, $04
    call DirectionToVector
    push bc
    call L_01_4cb4
    pop bc
    jr z, .L_01_550f
.L_01_5502:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, c
    call VectorToDirection
    ld a, c
    or a, b
    ld [hl], a
    ret
.L_01_550f:
    call L_01_4ac5
    ret nz
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5527
    ld a, b
    call L_01_4a7d
    jr nz, .L_01_552a
    ld a, b
    call L_01_4e57
.L_01_5527:
    jp L_01_4f82
.L_01_552a:
    call L_01_4ca1
    ret nz
    jp L_01_4d12
L_01_5531::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jp nz, L_01_4f82
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5566
    cp a, $07
    jr nc, .L_01_555e
.L_01_5549:
    ld a, b
    call L_01_4a61
    jr z, .L_01_555a
    call L_01_4a95
    jr z, .L_01_555a
    call L_01_4ca1
    ret nz
    jr .L_01_5566
.L_01_555a:
    ld a, b
    jp L_01_4e57
.L_01_555e:
    push bc
    call L_01_4caf
    pop bc
    jr z, .L_01_5549
    ret
.L_01_5566:
    jp L_01_4d12
L_01_5569::
    cp a, $4d
    jr nz, .L_01_5574
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $4e
.L_01_5574:
    call L_01_4ead
    ret z
    ldh a, [hCurObject]
    ld l, a
    ld h, $cd
    ld [hl], $25
    ret
L_01_5580::
    push bc
    call DirectionToVector
    ld a, c
    call L_01_4c92
    pop bc
    ret
L_01_558a::
    call L_01_4c99
    ret nz
    call L_01_4ef9
    jr z, .L_01_55a0
    ldh a, [hCurObject]
    ld l, a
    ld h, $ce
    set 6, [hl]
    call L_01_4ac5
    call z, L_01_4f35
.L_01_55a0:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_55dd
    dec a
    ld c, a
.L_01_55ab:
    dec c
    ld a, c
    call L_01_5580
    jr z, .L_01_55c3
    ld h, $c3
    ld [hl], $00
    ld a, c
    and a, $07
    ld c, a
    ld h, $cf
    ld a, [hl]
    dec a
    cp a, c
    jr nz, .L_01_55ab
    jr .L_01_55c9
.L_01_55c3:
    inc c
    ld a, c
    ld h, $ce
    res 6, [hl]
.L_01_55c9:
    call L_01_5580
    ld a, c
    jr nz, .L_01_55df
    inc a
    and a, $07
    ld c, a
    ld h, $cf
    ld a, [hl]
    dec a
    cp a, c
    jr z, .L_01_55dd
    ld a, c
    jr .L_01_55c9
.L_01_55dd:
    ld a, $06
.L_01_55df:
    ld h, $cf
    inc a
    ld [hl], a
    jp L_01_4f87
L_01_55e6::
    call L_01_4c99
    ret nz
    call L_01_4ef9
    jr z, .L_01_55fc
    ldh a, [hCurObject]
    ld l, a
    ld h, $ce
    set 6, [hl]
    call L_01_4ac5
    call z, L_01_4f35
.L_01_55fc:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_5639
    dec a
    ld c, a
.L_01_5607:
    inc c
    ld a, c
    call L_01_5580
    jr z, .L_01_561f
    ld h, $c3
    ld [hl], $00
    ld a, c
    and a, $07
    ld c, a
    ld h, $cf
    ld a, [hl]
    dec a
    cp a, c
    jr nz, .L_01_5607
    jr .L_01_5625
.L_01_561f:
    dec c
    ld a, c
    ld h, $ce
    res 6, [hl]
.L_01_5625:
    call L_01_5580
    ld a, c
    jr nz, .L_01_563b
    dec a
    and a, $07
    ld c, a
    ld h, $cf
    ld a, [hl]
    dec a
    cp a, c
    jr z, .L_01_5639
    ld a, c
    jr .L_01_5625
.L_01_5639:
    ld a, $02
.L_01_563b:
    ld h, $cf
    inc a
    ld [hl], a
    jp L_01_4f87
L_01_5642::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jr nz, .L_01_5652
    ld h, $ca
    ld a, [hl]
    dec h
    or a, [hl]
    jr z, .L_01_5655
.L_01_5652:
    jp L_01_4f82
.L_01_5655:
    ld a, $02
    ld [$c26c], a
    call L_01_4d2d
    jr z, .L_01_5669
    ld b, a
    ldh a, [hFrameRandom]
    and a, $10
    ret nz
    ld a, b
    jp L_01_4e57
.L_01_5669:
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5680
    cp a, $05
    jr nc, .L_01_567c
    call L_01_4ca1
    jr .L_01_567f
.L_01_567c:
    call L_01_4caf
.L_01_567f:
    ret nz
.L_01_5680:
    jp L_01_4d12
L_01_5683::
    call L_01_4c99
    ret nz
    ldh a, [hFrameRandom]
    and a, $0f
    jr nz, .L_01_56b3
    ld b, $07
.L_01_568f:
    push bc
    ld h, $c1
    ldh a, [hMapWidthHalf]
    dec a
    ld b, a
    call NextRandom
    and a, b
    ld [hl], a
    ld e, a
    inc h
    ld a, [wMapHeight]
    dec a
    ld b, a
    call NextRandom
    and a, b
    ld [hl], a
    ld d, a
    sfx_near $12
    call L_01_4d12
    pop bc
    ret nz
    dec b
    jr nz, .L_01_568f
    ret
.L_01_56b3:
    call L_01_4ac5
    jr nz, .L_01_56ca
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_56e5
    ld a, b
    push bc
    call L_01_4e57
    pop bc
    jr .L_01_56d4
.L_01_56ca:
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_56e5
.L_01_56d4:
    ldh a, [hFrameRandom]
    rlca
    jr c, .L_01_56e5
    rlca
    jr c, .L_01_56e1
    call L_01_4caf
    jr .L_01_56e4
.L_01_56e1:
    call L_01_4d03
.L_01_56e4:
    ret nz
.L_01_56e5:
    jp L_01_4d12
L_01_56e8::
    call L_01_4c99
    ret nz
    ld h, $cc
    ld b, [hl]
    ld h, $cf
    ld a, [hl]
    or a, a
    jr nz, .L_01_56f8
    ld [hl], b
    jr .L_01_5721
.L_01_56f8:
    cp a, b
    jr z, .L_01_5721
    ld a, b
    cp a, $10
    jr c, .L_01_5719
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5754
    ldh a, [hFrameRandom]
    rlca
    jr c, .L_01_5714
    call L_01_4d03
    jr .L_01_5753
.L_01_5714:
    call L_01_4cea
    jr .L_01_5753
.L_01_5719:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c8
    ld a, $ff
    ld [hl], a
.L_01_5721:
    call L_01_4ac5
    jr nz, .L_01_572d
    ld h, $ca
    ld a, [hl]
    dec h
    or a, [hl]
    jr z, .L_01_5730
.L_01_572d:
    jp L_01_4f82
.L_01_5730:
    ld a, $02
    ld [$c26c], a
    call L_01_4d2d
    jr z, .L_01_573d
    jp L_01_4e57
.L_01_573d:
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5754
    cp a, $05
    jr nc, .L_01_5750
    call L_01_4ca1
    jr .L_01_5753
.L_01_5750:
    call L_01_4caf
.L_01_5753:
    ret nz
.L_01_5754:
    jp L_01_4d12
L_01_5757::
    call L_01_4c99
    ret nz
    ld a, $20
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_576d
    cp a, $03
    jr c, .L_01_576d
    call L_01_4caf
    ret nz
.L_01_576d:
    ldh a, [hFrameRandom]
    and a, $7e
    ret nz
    jp L_01_4f87
L_01_5775::
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, [hl]
    cp a, $80
    jr c, .L_01_57bf
    ld b, a
    ldh a, [hFrameRandom]
    rlca
    jr c, .L_01_579f
    ld a, b
    sub a, $08
    ld [hl], a
    cp a, $80
    jr nc, .L_01_579f
    add a, $08
    and a, $07
    inc a
    ld [hl], a
    ld h, $c8
    ld a, $c0
    ld [hl], a
    ld h, $cb
    set 4, [hl]
    jr .L_01_57dd
.L_01_579f:
    call DirectionToVector
    call L_01_4cb4
    jr nz, .L_01_57ab
    ld h, $cf
    jr .L_01_581c
.L_01_57ab:
    ldh a, [hFrameRandom]
    and a, $03
    ret nz
    ld h, $c9
    ld a, [hl]
    or a, a
    jr z, .L_01_57ba
    inc h
    ld a, [hl]
    or a, a
    ret nz
.L_01_57ba:
    ld b, $62
    jp L_00_0162
.L_01_57bf:
    cp a, $10
    jr c, .L_01_57dd
    dec a
    cp a, $10
    jr nz, .L_01_57c9
    xor a, a
.L_01_57c9:
    ld [hl], a
    ld a, $09
    ld [$c26c], a
    call L_01_4bbe
    ret z
    cp a, $04
    ret nc
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    jr .L_01_57f2
.L_01_57dd:
    ld a, $09
    ld [$c26c], a
    call L_01_4bbe
    jr z, .L_01_5854
    ld d, a
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, d
    cp a, $04
    jr nc, .L_01_5816
.L_01_57f2:
    push hl
    ld l, b
    call L_01_4d9d
    call VectorToDirection
    ld a, c
    xor a, $04
    call L_01_49bb
    ld a, l
    pop hl
    cp a, $ff
    jr z, .L_01_584a
    or a, $f8
    ld [hl], a
    ld b, a
    ld h, $c8
    ld a, $80
    ld [hl], a
    ld h, $cb
    res 4, [hl]
    ld a, b
    jr .L_01_579f
.L_01_5816:
    ldh a, [hFrameRandom]
    and a, $3e
    jr nz, .L_01_583f
.L_01_581c:
    call NextRandom
    and a, $1f
    add a, $10
    ld [hl], a
    ld h, $c4
    ld b, [hl]
    ld h, $c6
    ld a, [hl]
    or a, a
    ret z
    ld l, a
    ld h, $c0
    ld a, [hl]
    and a, $fc
    rrca
    rrca
    add a, $80
    ld l, a
    ld h, $c1
    ld a, [hl]
    cp a, b
    ret z
    jp L_01_4f87
.L_01_583f:
    ld a, [hl]
    or a, a
    jr z, .L_01_5847
    call L_01_4aa3
    ret nz
.L_01_5847:
    call L_01_4d12
.L_01_584a:
    ld a, $7f
    jr z, .L_01_5850
    ld a, c
    inc a
.L_01_5850:
    ld h, $cf
    ld [hl], a
    ret
.L_01_5854:
    jp L_01_4d12
L_01_5857::
    ld h, $cf
    ld a, [hl]
    sub a, $02
    ld [hl], a
    ld b, a
    bit 7, a
    jr nz, .L_01_589c
    cp a, $7e
    jr nz, .L_01_586b
    ld h, $c4
    ld a, $e2
    ld [hl], a
.L_01_586b:
    ld h, $cc
    ld a, [hl]
    add a, $08
    cp a, $96
    jr c, .L_01_5876
    ld a, $96
.L_01_5876:
    ld [hl], a
    call L_01_4c99
    ret nz
    push bc
    ld a, $1e
    ld [$c26c], a
    call L_01_4bc7
    pop de
    jr z, .L_01_5899
    ld a, d
    cp a, $50
    jr nc, .L_01_5895
    cp a, $1e
    jr nc, .L_01_5899
    call L_01_4caf
    jr .L_01_5898
.L_01_5895:
    call L_01_4cea
.L_01_5898:
    ret nz
.L_01_5899:
    jp L_01_4d12
.L_01_589c:
    cp a, $fe
    jr nz, .L_01_58a5
    ld h, $c4
    ld a, $e0
    ld [hl], a
.L_01_58a5:
    ld a, b
    and a, $0c
    jr nz, .L_01_58b7
    push bc
    call L_01_4ead
    jr z, .L_01_58b6
    ldh a, [hCurObject]
    ld l, a
    call L_01_4f35
.L_01_58b6:
    pop bc
.L_01_58b7:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, [hl]
    sub a, $02
    ld [hl], a
    ld a, b
    cp a, $fe
    jr z, .L_01_58c8
    and a, $04
    ret nz
.L_01_58c8:
    jp L_01_4f87
L_01_58cb::
    ld l, b
    push hl
    call L_01_4d9d
    call VectorToDirection
    pop hl
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld hl, $fa00
    inc c
    dec c
    jr z, .L_01_58fe
    ld l, $06
    dec c
    jr z, .L_01_58fe
    ld h, $00
    dec c
    jr z, .L_01_58fe
    ld h, l
    dec c
    jr z, .L_01_58fe
    ld l, $00
    dec c
    jr z, .L_01_58fe
    ld l, $fa
    dec c
    jr z, .L_01_58fe
    ld h, $00
    dec c
    jr z, .L_01_58fe
    ld h, l
.L_01_58fe:
    ld a, [wMapHeight]
    dec a
    ld c, a
    ld a, d
    add a, h
    and a, c
    ld d, a
    ldh a, [hMapWidthHalf]
    dec a
    ld c, a
    ld a, e
    add a, l
    and a, c
    ld e, a
    ld bc, $0405
    jp L_01_7442
L_01_5915::
    ld h, $cf
    ld a, [hl]
    or a, a
    jr nz, .L_01_5975
    ld h, $cc
    ld a, [hl]
    cp a, $ff
    jr nz, .L_01_594d
    ldh a, [hFrameRandom]
    and a, $03
    jp nz, L_01_4f82
    call L_01_4ead
    ldh a, [hCurObject]
    ld l, a
    jr z, .L_01_593a
    call L_01_4ac5
    ret nz
    ld a, $84
    jp L_01_4f40
.L_01_593a:
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr nz, .L_01_5946
    jr .L_01_594a
.L_01_5946:
    call L_01_4caf
    ret nz
.L_01_594a:
    jp L_01_4d12
.L_01_594d:
    ld h, $cf
    ld a, $40
    ld [hl], a
    ld h, $c9
    ld b, $63
    call L_00_0162
    call L_00_0551
    ld a, $f4
    call L_00_016b
    ld b, $01
    ld h, $cb
    res 4, [hl]
.L_01_5967:
    ld h, $c4
    ld [hl], b
    ld h, $c6
    ld a, [hl]
    or a, a
    ret z
    call ClearObjectOam
    xor a, a
    ld [hl], a
    ret
.L_01_5975:
    cp a, $80
    jr nc, .L_01_59a4
    inc a
    ld [hl], a
    ld b, $60
    ld h, $cc
    ld [hl], b
    cp a, $60
    jr nz, .L_01_5995
    ld h, $ce
    ld a, [hl]
    rrca
    ret nc
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    ret z
    jp L_01_58cb
.L_01_5995:
    cp a, $74
    ret c
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_594a
    jr .L_01_5946
.L_01_59a4:
    cp a, $80
    jr nz, .L_01_59ae
    inc a
    ld [hl], a
    ld b, $d2
    jr .L_01_5967
.L_01_59ae:
    jp L_01_5531
L_01_59b1::
    and a, $e0
    ret nz
    ld h, $c5
    ld a, [hl]
    ldh [hScrollStepY], a
    ld h, $ce
    ld a, [hl]
    and a, $20
    ld c, a
.L_01_59bf:
    push hl
    call L_01_4f8c
    pop hl
    ld h, $cf
    ld l, [hl]
    ldh a, [hCurObject]
    cp a, l
    jr z, .L_01_59d3
    ld h, $c5
    ldh a, [hScrollStepY]
    ld [hl], a
    jr .L_01_59bf
.L_01_59d3:
    call L_01_4ac5
    ret nz
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    ret z
    ld a, b
    jp L_01_4e57
L_01_59e4::
    ldh a, [hCurObject]
    ld l, a
.L_01_59e7:
    push hl
    ld h, $ce
    ld a, [hl]
    and a, $20
    ld c, a
    call L_01_4f8c
    pop hl
    ld h, $cf
    ld l, [hl]
    ldh a, [hCurObject]
    cp a, l
    ret z
    jr .L_01_59e7
L_01_59fb::
    call L_01_4c99
    ret nz
    call L_01_4917
    ld a, $0f
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5a5a
    cp a, $07
    jr nc, .L_01_5a54
    push bc
    ldh a, [hCurObject]
    ld l, a
    call L_01_4ac5
    pop bc
    jr nz, .L_01_5a20
    ld a, b
    push bc
    call L_01_4e57
    pop bc
.L_01_5a20:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld l, [hl]
    push bc
    call L_01_4ac5
    pop bc
    jr nz, .L_01_5a4c
    call L_01_48c0
    ld l, e
    ld h, $c1
    inc [hl]
    inc [hl]
    ld a, b
    call L_01_4e57
    cp a, $20
    jr nz, .L_01_5a45
    dec e
    push hl
    ld h, $cf
    ld l, [hl]
    ld a, l
    ld [de], a
    pop hl
.L_01_5a45:
    ld h, $c1
    dec [hl]
    dec [hl]
    call L_01_48c0
.L_01_5a4c:
    ldh a, [hFrameRandom]
    and a, $c0
    jp z, L_01_59e4
    ret
.L_01_5a54:
    call L_01_4caf
    jr nz, .L_01_5a5e
    ret nz
.L_01_5a5a:
    call L_01_4d12
    ret z
.L_01_5a5e:
    ldh a, [$ffad]
    call L_01_4940
    ret z
    jp L_01_59e4
L_01_5a67::
    push bc
    push hl
    call L_01_4975
    ld a, b
    pop hl
    pop bc
    ret
L_01_5a70::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jr nz, .L_01_5ade
    ld h, $ca
    ld a, [hl]
    or a, a
    jr nz, .L_01_5ae1
    ld a, $0c
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5adb
    cp a, $04
    jr nc, .L_01_5a93
    call L_01_4d03
.L_01_5a90:
    ret nz
    jr .L_01_5adb
.L_01_5a93:
    cp a, $08
    jr c, .L_01_5aa6
.L_01_5a97:
    call L_01_4caf
    jr .L_01_5a90
.L_01_5a9c:
    ld l, b
    ld h, $ce
    ld a, [hl]
    and a, $1e
    jr nz, .L_01_5af8
    jr .L_01_5a97
.L_01_5aa6:
    ld a, b
    call L_01_4a61
    jr z, .L_01_5ac5
    call L_01_4a95
    jr nz, .L_01_5a9c
    ld a, e
    inc a
    cp a, $03
    jr nc, .L_01_5ac5
    ld l, b
    ld h, $ce
    ld a, [hl]
    and a, $1e
    jr nz, .L_01_5af8
    ldh a, [hFrameRandom]
    and a, $c7
    ldh [hFrameRandom], a
.L_01_5ac5:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    xor a, a
    ld [hl], a
    ld h, $ce
    bit 0, [hl]
    jr z, .L_01_5ad7
    ldh a, [hFrameRandom]
    and a, $38
    ret nz
.L_01_5ad7:
    ld a, b
    jp L_01_4e57
.L_01_5adb:
    jp L_01_4d12
.L_01_5ade:
    jp L_01_4f82
.L_01_5ae1:
    ld a, $10
    ld [$c26c], a
    call L_01_4bc7
    ret z
    ld a, b
    call L_01_4a61
    jr z, .L_01_5ac5
    ld a, d
    or a, a
    jr z, .L_01_5ac5
    dec a
    jr z, .L_01_5ac5
    ret
.L_01_5af8:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_5b1c
.L_01_5b01:
    dec a
    call DirectionToVector
    ldh a, [hCurObject]
    ld l, a
    ld a, c
    call L_01_4c92
    ret nz
    call L_01_4aa3
    ret nz
.L_01_5b11:
    call L_01_4bc7
    jr z, .L_01_5adb
    call L_01_4ca1
    ret nz
    jr .L_01_5adb
.L_01_5b1c:
    ld b, d
    inc b
    ld c, $02
    call L_01_5a67
    or a, a
    jr nz, .L_01_5b3c
    ld c, $06
    call L_01_5a67
    ld c, $02
    or a, a
    jr nz, .L_01_5b37
    ldh a, [hFrameRandom]
    rlca
    jr c, .L_01_5b37
    ld c, $06
.L_01_5b37:
    ld a, c
    inc a
    ld [hl], a
    jr .L_01_5b01
.L_01_5b3c:
    ld c, $06
    call L_01_5a67
    or a, a
    jr nz, .L_01_5b11
    jr .L_01_5b37
L_01_5b46::
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $2e
    call L_01_5b56
    ld h, $cf
    ld l, [hl]
L_01_5b56::
    ld h, $c5
    res 2, [hl]
    bit 7, b
    jr z, .L_01_5b60
    set 2, [hl]
.L_01_5b60:
    push hl
    push bc
    call L_01_4f8c
    pop bc
    pop hl
    ret
L_01_5b68::
    call L_01_4c99
    ret nz
    ld h, $cb
    ld a, [hl]
    and a, $0f
    ret nz
    ld a, l
    ldh [$ffaf], a
    ld e, l
    ld h, $c4
    ld d, h
    ld a, [hl]
    cp a, $9c
    jr z, .L_01_5b9b
    ld h, $cf
    ld l, [hl]
    ld h, d
    ld a, [hl]
    cp a, $9c
    jr z, .L_01_5b9b
    ld l, e
    ld h, $c8
    ld a, [hl]
    or a, a
    jr z, .L_01_5bac
    ld b, $00
    ld [hl], b
    dec h
    ld [hl], b
    dec a
    call DirectionToVector
    ld a, c
    jp L_01_48d5
.L_01_5b9b:
    ld b, l
    ld l, e
    ld h, $c9
    ld a, [hl]
    or a, a
    ret nz
    ld l, b
    ld h, d
    ld a, $9a
    ld [hl], a
    ld l, e
    ld h, $ce
    jr .L_01_5bb4
.L_01_5bac:
    ld h, $ce
    bit 0, [hl]
    jr z, .L_01_5bc7
    res 0, [hl]
.L_01_5bb4:
    ld a, [hl]
    and a, $20
    ld c, a
    ld h, $cb
    ld a, [hl]
    or a, $05
    ld [hl], a
    ld h, $c0
    set 3, [hl]
    ld b, $80
    jp L_01_5b46
.L_01_5bc7:
    call L_01_4ac5
    jp nz, .L_01_5c60
    ld a, $04
    ld [$c26c], a
    call L_01_4bc7
    ldh a, [hCurObject]
    ld l, a
    jp z, .L_01_5c60
    ld a, b
    call L_01_4a7d
    jr nz, .L_01_5c60
    ld a, d
    or a, a
    jr z, .L_01_5be9
    dec a
    jp nz, .L_01_5c75
.L_01_5be9:
    ld a, l
    ld l, b
    ld h, $c1
    ld e, [hl]
    ld l, a
    ld a, [hl]
    sub a, e
    cp a, $04
    jr c, .L_01_5c35
    cp a, $fb
    jr c, .L_01_5c75
    ld h, $ce
    push hl
    ld e, h
    res 5, [hl]
    ld h, $c4
    ld a, $98
    ld [hl], a
    ld d, h
    ld h, $cf
    ld l, [hl]
    ld h, d
    ld a, $9c
    ld [hl], a
    ld h, e
    res 5, [hl]
    ld bc, $8000
    call L_01_5b46
    pop hl
    ld h, $c1
    inc [hl]
    inc [hl]
    push hl
    ld h, $c9
    ld b, $66
    ld c, $02
    call L_00_0162
    call L_01_4e97
    pop hl
    dec [hl]
    dec [hl]
.L_01_5c2a:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $2c
    ret
.L_01_5c35:
    ld h, $ce
    ld e, h
    set 5, [hl]
    ld h, $c4
    ld a, $9c
    ld [hl], a
    push hl
    ld d, h
    ld h, $cf
    ld l, [hl]
    ld h, d
    ld a, $98
    ld [hl], a
    ld h, e
    set 5, [hl]
    ld bc, $8020
    call L_01_5b46
    pop hl
    ld h, $c9
    ld b, $66
    ld c, $06
    call L_00_0162
    call L_01_4e97
    jr .L_01_5c2a
.L_01_5c60:
    ldh a, [hFrameRandom]
    and a, $3c
    jr nz, .L_01_5c75
    ld h, $cb
    ld a, [hl]
    or a, $0f
    ld [hl], a
    ld h, $ce
    set 1, [hl]
    ld h, $c0
    set 3, [hl]
    ret
.L_01_5c75:
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    ret z
    ld l, b
    call L_01_4d9d
    ld b, a
    call L_01_48a5
    ld c, a
    push bc
    call L_01_48d5
    ldh a, [$ffaf]
    ldh [hCurObject], a
    pop bc
    jr z, .L_01_5cd8
.L_01_5c92:
    ldh a, [$ffaf]
    ld l, a
    ld a, c
    call VectorToDirection
    ld h, $c8
    inc c
    ld [hl], c
    ld bc, $0000
    ld h, $c3
    ld d, [hl]
    ld h, $ce
    set 0, [hl]
    bit 3, d
    jr z, .L_01_5cd0
    ld c, $20
    bit 5, [hl]
    jr nz, .L_01_5cc4
    set 5, [hl]
.L_01_5cb3:
    ld d, $cf
    ld h, $c4
    ld e, h
    ld a, [hl]
    ld h, d
    ld l, [hl]
    ld h, e
    ld b, [hl]
    ld [hl], a
    ld h, d
    ld l, [hl]
    ld h, e
    ld [hl], b
    ld b, $00
.L_01_5cc4:
    ld h, $ce
    ld d, h
    ld a, [hl]
    ld h, $cf
    ld l, [hl]
    ld h, d
    ld [hl], a
    jp L_01_5b46
.L_01_5cd0:
    bit 5, [hl]
    jr z, .L_01_5cc4
    res 5, [hl]
    jr .L_01_5cb3
.L_01_5cd8:
    ldh a, [hFrameRandom]
    rrca
    jr c, .L_01_5d05
    ld a, c
    xor a, $80
    ld b, $08
.L_01_5ce2:
    push bc
    call L_01_48d5
    ldh a, [$ffaf]
    ldh [hCurObject], a
    pop bc
    jr nz, .L_01_5c92
    ld a, c
    xor a, b
    push bc
    call L_01_48d5
    pop bc
    jr nz, .L_01_5c92
    ldh a, [$ffaf]
    ldh [hCurObject], a
    ld a, c
    xor a, $88
    push bc
    call L_01_48d5
    pop bc
    jr nz, .L_01_5c92
    ret
.L_01_5d05:
    ld a, c
    xor a, $08
    ld b, $80
    jr .L_01_5ce2
L_01_5d0c::
    ld h, $c0
    ld d, h
    ld c, $10
.L_01_5d11:
    ld a, [de]
    ld [hl], a
    inc h
    inc d
    dec c
    jr nz, .L_01_5d11
    ret
L_01_5d19::
    call L_01_4c99
    ret nz
    ldh a, [hFrameRandom]
    and a, $7e
    cp a, $18
    jr nz, .L_01_5d29
    farcall L_02_4029
.L_01_5d29:
    call L_01_4917
    ld a, $0c
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5d4f
    cp a, $04
    jr nc, .L_01_5d4a
    push bc
    ldh a, [hCurObject]
    ld l, a
    call L_01_4ac5
    pop bc
    jr nz, .L_01_5d4a
    ld c, b
    push bc
    call L_01_4f35
    pop bc
.L_01_5d4a:
    call L_01_4caf
    jr nz, .L_01_5d53
.L_01_5d4f:
    call L_01_4d12
    ret z
.L_01_5d53:
    ldh a, [$ffad]
    call L_01_4940
    ret z
    ldh a, [$ffaf]
    ldh [hCurObject], a
    ld l, a
    ld h, $c3
    ld b, [hl]
    ld h, $c4
    ld c, $80
    ld a, b
    and a, $f0
    jr z, .L_01_5d86
    ld e, h
    ld a, [hl]
    cp a, $90
    jr z, .L_01_5dce
.L_01_5d70:
    ld d, $04
    bit 7, b
    ld b, $cf
    jr z, .L_01_5d7a
    ld c, $88
.L_01_5d7a:
    ld [hl], c
    inc c
    inc c
    ld h, b
    ld l, [hl]
    ld h, e
    dec d
    jr nz, .L_01_5d7a
.L_01_5d83:
    jp L_01_59e4
.L_01_5d86:
    push hl
    ld h, $ce
    ld c, h
    bit 3, b
    jr nz, .L_01_5d98
    set 5, [hl]
    ld h, $cf
    ld l, [hl]
    ld h, c
    set 5, [hl]
    jr .L_01_5da0
.L_01_5d98:
    res 5, [hl]
    ld h, $cf
    ld l, [hl]
    ld h, c
    res 5, [hl]
.L_01_5da0:
    pop hl
    ld a, [hl]
    cp a, $90
    jr z, .L_01_5d83
    ld b, $cf
    ld h, b
    ld c, l
    ld l, [hl]
    push hl
    ld l, [hl]
    ld e, l
    ld l, [hl]
    call RemoveObject
    pop hl
    call RemoveObject
    ld l, c
    ld [hl], e
    ld l, e
    ld [hl], c
    ld e, c
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    xor a, a
    ld [hl], a
    ld l, e
    ld c, $90
    ld d, $02
    ld e, $c4
    ld h, e
    jr .L_01_5d7a
.L_01_5dce:
    call L_01_5e68
    cp a, $03
    jp c, .L_01_5d83
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld b, $04
    inc e
    inc e
.L_01_5ddf:
    push bc
    inc d
    call IsBlockedEntry
    jr nz, .L_01_5e64
    inc e
    call IsBlockedEntry
    jr nz, .L_01_5e64
    dec e
    pop bc
    dec b
    jr nz, .L_01_5ddf
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld b, l
    ld l, [hl]
    push hl
    call FindFreeObjectSlot
    jr nz, .L_01_5e64
    pop de
    call L_01_5d0c
    ld d, $cf
    ld a, l
    ld [de], a
    push hl
    call FindFreeObjectSlot
    jr z, .L_01_5e13
    pop hl
    call ClearObjectSlot
    jp .L_01_5d83
.L_01_5e13:
    pop de
    call L_01_5d0c
    ld d, $cf
    ld a, l
    ld [de], a
    ld h, d
    ld [hl], b
    ld l, b
    ld h, $cf
    ld c, h
    ld l, [hl]
    ld h, $c1
    ld d, h
    inc [hl]
    inc [hl]
    inc h
    dec [hl]
    dec [hl]
    ld h, $c6
    push bc
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    xor a, a
    ld [hl], a
    pop bc
    ld h, c
    ld l, [hl]
    ld h, $c6
    xor a, a
    ld [hl], a
    ld e, h
    ld h, c
    ld l, [hl]
    ld h, e
    ld [hl], a
    ld h, d
    inc [hl]
    inc [hl]
    ld l, b
    ld h, $ce
    ld d, h
    res 5, [hl]
    ld h, c
    ld l, [hl]
    ld h, d
    res 5, [hl]
    ld h, c
    ld l, [hl]
    ld h, d
    res 5, [hl]
    ld h, c
    ld l, [hl]
    ld h, d
    res 5, [hl]
    ld l, b
    ld h, $c3
    ld b, [hl]
    ld h, $c4
    ld e, h
    ld c, $80
    jp .L_01_5d70
.L_01_5e64:
    pop hl
    jp .L_01_5d83
L_01_5e68::
    push hl
    push bc
    ld b, $00
    ld hl, $c5e3
.L_01_5e6f:
    bit 1, [hl]
    jr nz, .L_01_5e78
    ld a, l
    inc a
    jr z, .L_01_5e7b
    inc b
.L_01_5e78:
    inc l
    jr nz, .L_01_5e6f
.L_01_5e7b:
    ld a, b
    pop bc
    pop hl
    ret
L_01_5e7f::
    call L_01_4c99
    ret nz
    ld h, $cc
    ld a, [hl]
    cp a, $30
    jr nz, .L_01_5e97
    ld a, $03
    ld [$c26c], a
    call L_01_4bc7
    ldh a, [hCurObject]
    ld l, a
    jr z, .L_01_5e9c
.L_01_5e97:
    ld h, $cd
    ld [hl], $26
    ret
.L_01_5e9c:
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_5ea4
    dec [hl]
    ret
.L_01_5ea4:
    ldh a, [hFrameRandom]
    and a, $18
    ret nz
    ld [hl], $10
    ld a, $70
    jp L_01_4c92
L_01_5eb0::
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_5ed2
    cp a, $03
    jr nc, .L_01_5ed2
    ld a, b
    cp a, $e2
    jr nc, .L_01_5ed2
    ld hl, $c92f
    bit 0, [hl]
    jr nz, .L_01_5ef1
    set 0, [hl]
    ldh a, [hCurObject]
    ld [$cf4f], a
    ret
.L_01_5ed2:
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jp nz, L_01_4f82
    call L_01_4bc7
    jr z, .L_01_5ef1
    ldh a, [hFrameRandom]
    bit 2, a
    jr z, .L_01_5eee
    and a, $38
    ret nz
    ld a, b
    jp L_01_4e57
.L_01_5eee:
    jp L_01_4caf
.L_01_5ef1:
    jp L_01_4d12
L_01_5ef4::
    call L_01_4c99
    jr nz, .L_01_5f3a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $30
    ldh a, [hFrameRandom]
    and a, $38
    jr z, .L_01_5f0f
    ld h, $cf
    ld a, [hl]
    and a, $0f
    ldh [hFrameRandom], a
    jr .L_01_5f11
.L_01_5f0f:
    ldh a, [hFrameRandom]
.L_01_5f11:
    ld b, $fd
.L_01_5f13:
    push bc
    ld e, a
    call DirectionToVector
    ld h, $cf
    ld a, [hl]
    and a, $c0
    or a, e
    ld [hl], a
    ld a, c
    push hl
    call StartObjectMoveEntry
    pop hl
    pop bc
    ld h, $c3
    ld a, [hl]
    or a, a
    jr nz, .L_01_5f3a
    inc b
    jr z, .L_01_5f3a
    ldh a, [hFrameRandom]
    inc a
    bit 0, b
    jr z, .L_01_5f13
    dec a
    dec a
    jr .L_01_5f13
.L_01_5f3a:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c6
    ld a, [hl]
    or a, a
    ret z
    ld e, a
    ld h, $c4
    ld b, [hl]
    ld h, $cf
    ld a, [hl]
    add a, $c0
    ld [hl], a
    swap a
    rrca
    rrca
    and a, $03
    add a, b
    ld h, $c0
    ld l, e
    call GetSpriteTileSlotEntry
    ld [hl+], a
    inc l
    inc l
    inc l
    add a, $02
    ld [hl+], a
    ldh [hOamDmaPending], a
    ret
L_01_5f63::
    ld de, wTalkSpeaker
    ld h, $cd
    ld c, [hl]
    ld a, [de]
    cp a, c
    ret z
    inc e
    ld a, [de]
    cp a, c
    ret
L_01_5f70::
    call L_01_4c99
    ret nz
    call L_01_5f63
    ret z
    push hl
    farcall L_03_5c7c
    pop hl
    ld d, $d4
    ld h, $cf
    ld e, [hl]
    ld a, [de]
    or a, a
    jr nz, .L_01_5f8c
    ld h, $cd
    ld [hl], $58
    ret
.L_01_5f8c:
    rlca
    ld c, a
    inc e
    ld a, [de]
    ld h, a
    and a, $3f
    rlca
    ld b, a
    ld a, h
    rlca
    rlca
    and a, $03
    jr z, .L_01_6007
    dec a
    jr nz, .L_01_5fa8
    ldh a, [hFrameRandom]
    and a, $18
    jp nz, L_01_4d12
    jr .L_01_6007
.L_01_5fa8:
    dec a
    jr nz, .L_01_5fc8
    ld h, $c8
    ld a, [hl]
    dec a
    ld [hl], a
    or a, a
    jr z, .L_01_5fb9
    ld a, [de]
    rrca
    ret c
    jp nz, L_01_4f82
.L_01_5fb9:
    push de
    ldh a, [$ffac]
    ld e, a
    ldh a, [$ffa8]
    ld d, a
    inc de
    inc de
    inc de
    ld a, [de]
    ld [hl], a
    pop de
    jr .L_01_6036
.L_01_5fc8:
    dec e
    ld a, [de]
    inc e
    ld h, a
    ld a, [de]
    and a, $3f
    dec a
    jr nz, .L_01_5fd9
    ldh a, [hFrameRandom]
    and a, h
    jr nz, .L_01_603b
    jr .L_01_6036
.L_01_5fd9:
    dec a
    jr nz, .L_01_5fe6
    push de
    push hl
    ld b, h
    call RunEventRecordsEntry
    pop hl
    pop de
    jr .L_01_6036
.L_01_5fe6:
    dec a
    jr nz, .L_01_5fec
    ld e, h
    jr .L_01_603d
.L_01_5fec:
    dec a
    jp nz, .L_01_604d
    ld a, h
    ld h, $c4
    ld [hl], a
    ld h, $c5
    res 5, [hl]
    cp a, $ac
    jr nz, .L_01_5ffe
    set 5, [hl]
.L_01_5ffe:
    push hl
    push de
    call L_01_4f82
    pop de
    pop hl
    jr .L_01_6036
.L_01_6007:
    ld h, $c2
    ld a, [hl]
    sub a, b
    jr nz, .L_01_6012
    dec h
    ld a, [hl]
    sub a, c
    jr z, .L_01_6036
.L_01_6012:
    ld hl, $c2ff
    res 7, b
    ld [hl], b
    dec h
    ld [hl], c
    call L_01_4dc6
    ld c, a
    ldh a, [hCurObject]
    ld l, a
    ld a, c
    call L_01_4c92
    jr nz, .L_01_6033
    ret nz
    ld h, $ce
    set 6, [hl]
    call L_01_4cbc
    ld h, $ce
    res 6, [hl]
.L_01_6033:
    jp .L_01_606a
.L_01_6036:
    inc e
    ld a, [de]
    or a, a
    jr nz, .L_01_603d
.L_01_603b:
    ld e, $00
.L_01_603d:
    ld h, $cf
    ld [hl], e
    inc e
    ld a, [de]
    and a, $c0
    cp a, $80
    ret nz
    dec e
    ld a, [de]
    ld h, $c8
    ld [hl], a
    ret
.L_01_604d:
    dec a
    jr nz, .L_01_6067
    push de
    push hl
    ld a, h
    and a, $0f
    ld c, a
    ld a, h
    swap a
    and a, $0f
    add a, $2f
    ld b, a
    ld h, $c9
    call L_00_0162
    pop hl
    pop de
    jr .L_01_6036
.L_01_6067:
    jp L_00_0538
.L_01_606a:
    ld h, $cd
    ld a, [hl]
    cp a, $67
    jr z, .L_01_6074
    cp a, $68
    ret nz
.L_01_6074:
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $a1
    ret nz
    ldh a, [hFrameRandom]
    ld b, a
    and a, $03
    cp a, $03
    jr nz, .L_01_608e
    ld a, b
    rrca
    rrca
    and a, $01
.L_01_608e:
    add a, $d6
    jp ReplaceMapCell
L_01_6093::
    ld c, l
    ld h, $c1
    ld a, [hl]
    inc h
    ld d, [hl]
    ld h, $cf
    ld l, [hl]
    ld h, $c5
    bit 1, [hl]
    jr z, .L_01_60b3
    ld h, $c1
    sub a, [hl]
    add a, $03
    cp a, $07
    jr nc, .L_01_60b3
    ld a, d
    inc h
    sub a, [hl]
    add a, $03
    cp a, $07
    ret c
.L_01_60b3:
    ld l, c
    jp RemoveObject
L_01_60b7::
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, [hl]
    and a, $0f
    jr nz, .L_01_60f9
    ldh a, [hFrameRandom]
    rlca
    jr c, .L_01_60d5
    ld a, $14
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_60d5
    call L_01_4caf
    ret nz
.L_01_60d5:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ldh a, [hFrameRandom]
    ld c, a
    and a, $0c
    jr nz, .L_01_60ea
    bit 0, c
    jr z, .L_01_60f1
    ld a, [hl]
    xor a, $40
    jr .L_01_60f2
.L_01_60ea:
    ld a, [hl]
    swap a
    and a, $0f
    jr nz, .L_01_60f9
.L_01_60f1:
    ld a, c
.L_01_60f2:
    and a, $70
    or a, $80
    ld [hl], a
    swap a
.L_01_60f9:
    call DirectionToVector
    ld a, c
    call L_01_4c92
    ret nz
    ld h, $cf
    ld a, [hl]
    and a, $0f
    jr z, .L_01_611f
    ldh a, [hFrameRandom]
    and a, $3c
    jr nz, .L_01_6113
    ld [hl], a
    ld h, $c8
    ld [hl], a
    ret
.L_01_6113:
    ld a, [hl]
    xor a, $04
    ld [hl], a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $2f
    ret
.L_01_611f:
    ldh a, [hFrameRandom]
    rrca
    jr c, .L_01_6131
    ld a, [hl]
    swap a
    dec a
    call L_01_613c
    ret nz
    swap a
    inc a
    jr L_01_613c
.L_01_6131:
    ld a, [hl]
    swap a
    inc a
    call L_01_613c
    ret nz
    swap a
    dec a
L_01_613c::
    call DirectionToVector
    ld a, c
    call L_01_4c92
    ld h, $cf
    ld a, [hl]
    ret
L_01_6147::
    ld h, $c3
    ld a, [hl]
    ld h, $cf
    or a, a
    jr nz, .L_01_6157
    inc [hl]
    ld a, [hl]
    cp a, $80
    jr z, .L_01_6179
    jr .L_01_6159
.L_01_6157:
    ld [hl], $00
.L_01_6159:
    ld h, $c1
    ld a, [hl]
    inc h
    ld b, [hl]
    ld c, l
    ld hl, $cf07
    sub a, [hl]
    inc a
    cp a, $03
    ret nc
    ld a, b
    inc l
    sub a, [hl]
    inc a
    cp a, $03
    ret nc
    ld l, c
    ld h, $c4
    ld b, $0c
    ld a, [hl]
    cp a, $23
    call z, RunGameEvent
.L_01_6179:
    jp RemoveObject
L_01_617c::
    call L_01_4c99
    ret nz
    ld h, $cf
    ld a, [hl]
    or a, a
    jr z, .L_01_618b
    dec a
    ld [hl], a
    jp L_01_4f82
.L_01_618b:
    call L_01_49e0
    jr z, .L_01_61ab
    ld c, b
    ld a, $10
    ld [$c26c], a
    call L_01_4bc7
    ld l, b
    ld a, $2d
    ldh [hScrollStepY], a
    ldh [hScrollStepX], a
    call L_01_4e69
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ld [hl], $1f
    ret
.L_01_61ab:
    call L_01_4ac5
    ret nz
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_61c3
    ld a, b
    call L_01_4a7d
    jr nz, .L_01_61c6
    ld a, b
    call L_01_4e57
.L_01_61c3:
    jp L_01_4f82
.L_01_61c6:
    call L_01_4ca1
    ret nz
    jp L_01_4d12
L_01_61cd::
    ld a, l
    cp a, $e2
    jp nz, L_01_5f70
    call L_01_4c99
    ret nz
    call L_01_5f63
    ret z
    ld a, $14
    ld [$c26c], a
    call L_01_4c2b
    jr z, .L_01_61e9
    cp a, $05
    jr nc, .L_01_6219
.L_01_61e9:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cb
    set 4, [hl]
    call L_01_4ac5
    jr nz, .L_01_6232
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_6232
    ld d, a
    ld l, b
    ld h, $cd
    ld a, [hl]
    cp a, $32
    jr z, .L_01_6232
    cp a, $02
    jr z, .L_01_6232
    cp a, $30
    jr z, .L_01_6232
    ld a, d
    cp a, $04
    jr nc, .L_01_6220
    ld a, b
    jp L_01_4e57
.L_01_6219:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cb
    res 4, [hl]
.L_01_6220:
    call L_01_4caf
    jr z, .L_01_6232
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ldh a, [$ffad]
    call VectorToDirection
    inc c
    ld [hl], c
    ret
.L_01_6232:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ldh a, [hFrameRandom]
    ld c, a
    and a, $f0
    jr z, .L_01_6240
    ld c, [hl]
    dec c
.L_01_6240:
    ld a, c
    and a, $07
    inc a
    ld [hl], a
    dec a
    call DirectionToVector
    ld a, c
    call L_01_4c92
    jp L_01_4aa3
L_01_6250::
    ld a, l
    cp a, $e2
    jp nz, L_01_5f70
    call L_01_4c99
    ret nz
    call L_01_5f63
    ret z
    ld a, $14
    ld [$c26c], a
    call L_01_4c2b
    jr z, .L_01_626c
    cp a, $04
    jr nc, .L_01_627f
.L_01_626c:
    ldh a, [hCurObject]
    ld l, a
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_6286
    call L_01_4cea
    ret nz
    jr .L_01_6286
.L_01_627f:
    ldh a, [hCurObject]
    ld l, a
    call L_01_4caf
    ret nz
.L_01_6286:
    jp L_01_4f82
L_01_6289::
    ld h, $cf
    ld a, [hl]
    inc a
    and a, $03
    ld [hl], a
    jp z, L_01_4f87
    ld a, [$d639]
    and a, $02
    ret z
    ld [hl], $00
    ld h, $cd
    ld [hl], $28
    ret
L_01_62a0::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jr z, .L_01_62b2
    ldh a, [hFrameRandom]
    and a, $60
    jp nz, L_01_4f82
    jr .L_01_62d5
.L_01_62b2:
    ld a, $14
    ld [$c26c], a
    call L_01_4bbe
    jr z, .L_01_62c4
    cp a, $04
    jr c, .L_01_62c4
    call L_01_4caf
    ret nz
.L_01_62c4:
    ldh a, [hCurObject]
    ld l, a
    ld a, $09
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_62d5
    ld a, b
    jp L_01_4e57
.L_01_62d5:
    ldh a, [hCurObject]
    ld l, a
    ld h, $cf
    ldh a, [hFrameRandom]
    ld c, a
    and a, $60
    jr z, .L_01_62e3
    ld c, [hl]
    dec c
.L_01_62e3:
    ld a, c
    and a, $07
    inc a
    ld [hl], a
    dec a
    call DirectionToVector
    ld a, c
    call L_01_4c92
    jp L_01_4aa3
L_01_62f3::
    call L_01_4c99
    ret nz
    call L_01_4ac5
    jr nz, .L_01_6303
    ld h, $ca
    ld a, [hl]
    dec h
    or a, [hl]
    jr z, .L_01_6306
.L_01_6303:
    jp L_01_4f82
.L_01_6306:
    ld a, $02
    ld [$c26c], a
    call L_01_4d2d
    jr z, .L_01_631a
    ld b, a
    ldh a, [hFrameRandom]
    and a, $10
    ret nz
    ld a, b
    jp L_01_4e57
.L_01_631a:
    ld a, $0a
    ld [$c26c], a
    call L_01_4bc7
    jr z, .L_01_6331
    cp a, $05
    jr nc, .L_01_632d
    call L_01_4ca1
    jr .L_01_6330
.L_01_632d:
    call L_01_4caf
.L_01_6330:
    ret nz
.L_01_6331:
    ld a, $14
    ld [$c26c], a
    ldh a, [hCurObject]
    ld l, a
    call L_01_4bbe
    jr z, .L_01_6342
    call L_01_4caf
    ret nz
.L_01_6342:
    jp L_01_4d12
L_01_6345::
    call L_01_4c99
    ret nz
    ldh a, [hFrameRandom]
    and a, $38
    ret z
    ld h, $cc
    ld a, [hl]
    cp a, $60
    jr nz, .L_01_639c
    call L_01_4ead
    ldh a, [hCurObject]
    ld l, a
    jr nz, .L_01_639c
    ldh a, [hFrameRandom]
    and a, $07
    jr nz, .L_01_637b
    call L_01_4ac5
    jr nz, .L_01_637b
    ld bc, $4204
    ld h, $ce
    bit 0, [hl]
    jr z, .L_01_6373
    ld c, $00
.L_01_6373:
    ld h, $c9
    call L_00_0162
    call L_01_4e97
.L_01_637b:
    ld h, $ce
    bit 0, [hl]
    jr z, .L_01_638b
    ld h, $c2
    bit 0, [hl]
    jr nz, .L_01_638b
    ld a, $f0
    jr .L_01_63c2
.L_01_638b:
    ld h, $c1
    ld a, [hl]
    bit 0, a
    jr z, .L_01_63a8
    ld h, $c0
    ld a, [hl]
    and a, $07
    call DirectionToVector
    jr .L_01_63b2
.L_01_639c:
    ld h, $c4
    ld [hl], $32
    inc h
    res 5, [hl]
    ld h, $cd
    ld [hl], $39
    ret
.L_01_63a8:
    ld c, $0f
    and a, $02
    xor a, $02
    jr z, .L_01_63b2
    ld c, $07
.L_01_63b2:
    push bc
    ld h, $c0
    ld a, [hl]
    and a, $f8
    ld b, a
    ld a, c
    call VectorToDirection
    ld a, c
    or a, b
    ld [hl], a
    pop bc
    ld a, c
.L_01_63c2:
    jp L_01_4c92
L_01_63c5::
    ld h, $c6
    ld a, [hl]
    or a, a
    ret z
    ld e, a
    ld h, $cf
    ld a, [hl]
    bit 7, a
    jr z, .L_01_63d6
    res 7, a
    ld [hl], a
    ret
.L_01_63d6:
    inc a
    and a, $03
    or a, $80
    ld [hl], a
    and a, $7f
    cp a, $03
    jr nz, .L_01_63e4
    ld a, $01
.L_01_63e4:
    add a, $24
    cp a, $26
    jr nz, .L_01_63ec
    ld a, $fe
.L_01_63ec:
    ld h, $c0
    ld l, e
    call GetSpriteTileSlotEntry
    ld [hl+], a
    inc l
    inc l
    inc l
    add a, $02
    ld [hl+], a
    ldh [hOamDmaPending], a
    ret
    INCBIN "assets/bank_01/63fc.bin"
    dw L_01_4fbe
    dw L_01_5002
    dw L_01_5015
    dw L_01_507f
    dw L_01_5128
    dw L_01_5183
    dw L_01_51f0
    dw L_01_51ec
    dw L_01_522e
    dw L_01_527d
    dw L_01_530d
    dw L_01_535d
    dw L_01_538c
    dw L_01_5404
    dw L_01_5459
    dw L_01_549c
    dw L_01_5531
    dw L_01_5569
    dw L_01_558a
    dw L_01_55e6
    dw L_01_5642
    dw L_01_5683
    dw L_01_56e8
    dw L_01_5757
    dw L_01_5775
    dw L_01_5857
    dw L_01_5915
    dw L_01_59b1
    dw L_01_59fb
    dw L_01_5a70
    dw L_01_5b68
    dw L_01_5d19
    dw L_01_4f82
    dw L_01_5e7f
    dw L_01_5eb0
    dw L_01_5ef4
    dw L_01_5f70
    dw L_01_6093
    dw L_01_60b7
    dw L_01_6147
    dw L_01_617c
    dw L_01_61cd
    dw L_01_6250
    dw L_01_61cd
    dw L_01_61cd
    dw L_01_6289
    dw L_01_62a0
    dw L_01_62f3
    dw L_01_6345
    dw L_01_61cd
    dw L_01_63c5
L_01_6464::
    xor a, a
    ld [wMetatileVariant], a
    ldh a, [hAreaFlags]
    and a, $20
    jr z, .L_01_648d
    ld a, [de]
    cp a, $d5
    ret c
    cp a, $ef
    jr nc, .L_01_647e
    cp a, $dd
    jp nc, ResolveEventCell
.L_01_647b:
    jp ResolveEventCell8
.L_01_647e:
    sub a, $ef
    add a, $b0
    push hl
    ld l, a
    ld h, $c4
    ld a, [hl]
    pop hl
    ld [wMetatileVariant], a
    ld a, [de]
    ret
.L_01_648d:
    push de
    push bc
    ld a, [de]
    cp a, $d5
    jr c, .L_01_64a0
    cp a, $dd
    jr nc, .L_01_649d
    call ResolveEventCell8
    jr .L_01_64a0
.L_01_649d:
    call nc, ResolveEventCell
.L_01_64a0:
    ld c, a
    ld a, e
    and a, $07
    ld b, a
    ld a, e
    rrc d
    rra
    rrc d
    rra
    rra
    and a, $7f
    ld e, a
    ld d, $d7
    ld a, $80
    inc b
.L_01_64b5:
    dec b
    jr z, .L_01_64bb
    rrca
    jr .L_01_64b5
.L_01_64bb:
    ld b, a
    ld a, c
    cp a, $42
    jr c, .L_01_64d1
    cp a, $46
    jr c, .L_01_64e8
    cp a, $81
    jr z, .L_01_64e8
    cp a, $83
    jr z, .L_01_64e8
    cp a, $85
    jr z, .L_01_64e8
.L_01_64d1:
    ld a, [de]
    and a, b
    ld a, c
    pop bc
    pop de
    jr z, .L_01_64dc
    ld a, [wOutsideCell]
    ret
.L_01_64dc:
    cp a, $d5
    ret c
    cp a, $dd
    jr c, .L_01_647b
    cp a, $ef
    ret c
    jr .L_01_647e
.L_01_64e8:
    ld c, $00
    push hl
    ld h, $01
    ldh a, [hMapWidthHalf]
    cp a, $20
    jr z, .L_01_64f5
    ld h, $03
.L_01_64f5:
    ld l, e
    rlc b
    jr nc, .L_01_64ff
    ld a, e
    and a, h
    jr z, .L_01_6504
    dec e
.L_01_64ff:
    ld a, [de]
    and a, b
    jr z, .L_01_6504
    inc c
.L_01_6504:
    rrc b
    ld e, l
    rrc b
    jr nc, .L_01_6511
    ld a, e
    and a, h
    cp a, h
    jr z, .L_01_6516
    inc e
.L_01_6511:
    ld a, [de]
    and a, b
    jr z, .L_01_6516
    inc c
.L_01_6516:
    inc h
    rlc b
    ld a, h
    cpl
    inc a
    add a, l
    ld e, a
    bit 7, a
    jr nz, .L_01_6527
    ld a, [de]
    and a, b
    jr z, .L_01_6527
    inc c
.L_01_6527:
    ld a, h
    add a, l
    ld e, a
    bit 7, a
    jr nz, .L_01_6533
    ld a, [de]
    and a, b
    jr z, .L_01_6533
    inc c
.L_01_6533:
    ld a, c
    or a, a
    jr z, .L_01_653a
    dec a
    jr z, .L_01_653a
.L_01_653a:
    pop hl
    pop bc
    pop de
    ld a, [wOutsideCell]
    ret nz
    ld a, [de]
    cp a, $d5
    call nc, ResolveEventCell
    jr .L_01_64dc
L_01_6549::
    ld c, $01
.L_01_654b:
    ld a, c
    cpl
    inc a
    ld d, a
    ld b, a
    inc c
.L_01_6551:
    ld e, b
    push bc
    ld b, d
    sla b
    sla b
    sla b
    sla b
    ldh a, [hMapWidthHalf]
    cp a, $40
    jr nz, .L_01_6564
    sla b
.L_01_6564:
    push hl
    ld a, b
    add a, l
    ld l, a
    push af
    xor a, a
    bit 7, b
    jr z, .L_01_656f
    dec a
.L_01_656f:
    ld b, a
    pop af
    ld a, h
    adc a, b
    ld h, a
    cp a, $cf
    jr z, .L_01_65b9
    ld a, [wMapLastPage]
    cp a, h
    jr c, .L_01_65b9
.L_01_657e:
    push hl
    ld a, e
    add a, l
    ld l, a
    push af
    xor a, a
    bit 7, e
    jr z, .L_01_6589
    dec a
.L_01_6589:
    ld b, a
    pop af
    ld a, h
    adc a, b
    ld h, a
    cp a, $cf
    jr z, .L_01_65b3
    ld a, [wMapLastPage]
    cp a, h
    jr c, .L_01_65b3
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $1f
    jr z, .L_01_65ae
    cp a, $60
    jr z, .L_01_65ae
    cp a, $88
    jr c, .L_01_65b3
    cp a, $8e
    jr nc, .L_01_65b3
.L_01_65ae:
    pop hl
    pop hl
    pop bc
    jr .L_01_65c7
.L_01_65b3:
    pop hl
    inc e
    ld a, e
    cp a, c
    jr nz, .L_01_657e
.L_01_65b9:
    pop hl
    pop bc
    inc d
    ld a, d
    cp a, c
    jr nz, .L_01_6551
    ld a, c
    cp a, $04
    jr nz, .L_01_654b
    ld a, $60
.L_01_65c7:
    ld [$c256], a
    ret
L_01_65cb::
    push de
    push hl
    push bc
    push af
    ld a, e
    rlca
    and a, $01
    add a, $e0
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    pop af
    call PlaySoundNearA
    pop bc
    pop hl
    pop de
    ret
L_01_65e3::
    ld b, $c6
    ld a, [bc]
    or a, a
    ld a, $0d
    jr z, .L_01_65ec
    inc a
.L_01_65ec:
    jp L_01_65cb
L_01_65ef::
    xor a, a
    ld [wMetatileVariant], a
    ld a, [hl]
    cp a, $ef
    ret c
    ld d, $00
    ld a, [$c20a]
    cp a, $e2
    ret nc
    and a, $01
    rrca
    ld e, a
    ld a, [hl]
    sub a, $ef
    add a, $b0
    ld c, a
    ld b, $c7
    ld a, [bc]
    or a, a
    ret nz
    ld b, $c4
    ld a, [bc]
    cp a, $5e
    ret z
    ld b, a
    cp a, $29
    jr c, .L_01_662a
    cp a, $2d
    jr nc, .L_01_662a
    ld d, $d6
    ld a, e
    and a, $80
    add a, $16
    ld e, a
    ld a, [de]
    cp a, b
    ret nc
    jr .L_01_6653
.L_01_662a:
    ld d, $d6
    ld c, $11
.L_01_662e:
    ld a, [de]
    cp a, b
    jr z, .L_01_664a
.L_01_6632:
    inc e
    dec c
    jr nz, .L_01_662e
    ld a, e
    and a, $80
    ld e, a
    ld c, $11
.L_01_663c:
    ld a, [de]
    or a, a
    jr z, .L_01_6653
    inc e
    dec c
    jr nz, .L_01_663c
    ld a, e
    or a, $7f
    ld e, a
    jr .L_01_6653
.L_01_664a:
    set 5, e
    ld a, [de]
    res 5, e
    cp a, $99
    jr z, .L_01_6632
.L_01_6653:
    ld a, [hl]
    sub a, $ef
    add a, $b0
    ld c, a
    ld b, $c6
    ld a, [bc]
    or a, a
    jr z, .L_01_667d
    dec a
    add a, $a0
    ld c, a
    ld b, $40
    ld a, [bc]
    ld c, a
    push de
    ld a, e
    and a, $80
    add a, $32
    ld e, a
    ld a, [de]
    cp a, c
    jr nc, .L_01_6674
    pop de
    ret
.L_01_6674:
    sub a, c
    daa
    ld [de], a
    ld a, $01
    call RequestVBlankUpdate
    pop de
.L_01_667d:
    ld a, [hl]
    sub a, $ef
    add a, $b0
    ld c, a
    ld b, $c4
    ld a, d
    or a, a
    jp z, .L_01_6718
    ld a, [bc]
    cp a, $22
    jr c, .L_01_66f4
    cp a, $26
    jr nc, .L_01_66f4
    push de
    push bc
    ld a, e
    and a, $80
    add a, $32
    ld e, a
    ld a, [bc]
    cp a, $22
    jr nz, .L_01_66bd
    ld a, $10
    call L_01_65cb
    inc e
    inc e
    ld a, [de]
    ld c, a
    ld a, e
    rlca
    and a, $01
    add a, $e0
    ld e, a
    ld d, $cc
    ld a, [de]
    add a, $08
    ld b, a
    ld a, c
    cp a, b
    jr c, .L_01_66ea
    ld a, b
    jr .L_01_66ea
.L_01_66bd:
    cp a, $23
    jr nz, .L_01_66d6
    ld a, $16
    call L_01_65cb
    inc e
    inc e
    inc e
    ld a, [de]
    add a, $08
    ld b, a
    inc e
    ld a, [de]
    dec e
    cp a, b
    jr c, .L_01_66ea
    ld a, b
    jr .L_01_66ea
.L_01_66d6:
    ld b, $01
    cp a, $24
    jr z, .L_01_66de
    ld b, $05
.L_01_66de:
    ld a, $0f
    call L_01_65cb
    ld a, [de]
    add a, b
    daa
    jr nc, .L_01_66ea
    ld a, $99
.L_01_66ea:
    ld [de], a
    ld a, $03
    call RequestVBlankUpdate
    pop bc
    pop de
    jr .L_01_6718
.L_01_66f4:
    cp a, $29
    jr c, .L_01_6704
    cp a, $2d
    jr nc, .L_01_6704
    ld [de], a
    call L_01_65e3
    ld b, $c4
    jr .L_01_6718
.L_01_6704:
    call L_01_65e3
    ld a, e
    and a, $7f
    cp a, $7f
    ret z
    ld b, $c4
    ld a, [bc]
    ld [de], a
    set 5, e
    ld a, [de]
    add a, $01
    daa
    ld [de], a
.L_01_6718:
    push hl
    push de
    push bc
    ld a, [bc]
    sub a, $20
    add a, $f5
    ld l, a
    ld a, $47
    adc a, $00
    ld h, a
    ld a, [hl]
    cp a, $0a
    jr nc, .L_01_6735
    ld e, a
    ld a, [$c20a]
    and a, $01
    rrca
    call AddBcdByteToCounter
.L_01_6735:
    pop bc
    pop de
    pop hl
    ld a, $ff
    ld [bc], a
    inc b
    ld a, [bc]
    cp a, $ef
    jr c, .L_01_674f
    sub a, $ef
    add a, $b0
    push hl
    ld l, a
    ld h, $c4
    ld a, [hl]
    pop hl
    ld [wMetatileVariant], a
    ld a, [bc]
.L_01_674f:
    push hl
    call ReplaceMapCell
    ld hl, $c4b0
    ld c, $10
.L_01_6758:
    ld a, [hl+]
    inc a
    jr nz, .L_01_6764
    dec c
    jr nz, .L_01_6758
    ld b, $09
    call RunGameEvent
.L_01_6764:
    pop hl
    ret
L_01_6766::
    push bc
    push hl
    push de
    ld bc, $1616
    ld hl, $c1e0
    ld a, [hl]
    cp a, $0a
    jr nc, .L_01_677f
    ld e, a
    ld a, $0a
    sub a, e
    ld e, a
    ld a, c
    sub a, e
    ld c, a
    xor a, a
    jr .L_01_6781
.L_01_677f:
    sub a, $0a
.L_01_6781:
    ld e, a
    ldh a, [hMapWidthHalf]
    sub a, $0a
    ld d, a
    ld a, [hl]
    cp a, d
    jr c, .L_01_6796
    ldh a, [hMapWidthHalf]
    sub a, [hl]
    ld d, a
    ld a, $0a
    sub a, d
    ld d, a
    ld a, c
    sub a, d
    ld c, a
.L_01_6796:
    inc h
    ld a, [hl]
    cp a, $0a
    jr nc, .L_01_67a7
    ld d, a
    ld a, $0a
    sub a, d
    ld d, a
    ld a, b
    sub a, d
    ld b, a
    xor a, a
    jr .L_01_67a9
.L_01_67a7:
    sub a, $0a
.L_01_67a9:
    ld d, a
    ld l, [hl]
    ld a, [wMapHeight]
    sub a, $0a
    ld h, a
    ld a, l
    cp a, h
    jr c, .L_01_67c1
    ld a, [wMapHeight]
    sub a, l
    ld h, a
    ld a, $0a
    sub a, h
    ld h, a
    ld a, b
    sub a, h
    ld b, a
.L_01_67c1:
    push bc
    call HalfCellsToMapAddr
    pop bc
    srl b
    srl c
    pop de
    push de
.L_01_67cc:
    push bc
    push hl
    ld e, c
.L_01_67cf:
    ld a, [hl+]
    cp a, d
    jr nz, .L_01_67f0
    dec hl
    ld a, [wMapLastPage]
    cp a, h
    jr nc, .L_01_67df
    pop hl
    pop bc
    pop de
    jr .L_01_67ed
.L_01_67df:
    pop hl
    pop bc
    pop de
    ld l, e
    res 7, e
    bit 7, l
    jr nz, .L_01_67ed
    farcall SoundPlayIfIdleEntry
.L_01_67ed:
    pop hl
    pop bc
    ret
.L_01_67f0:
    dec e
    jr nz, .L_01_67cf
    pop hl
    ldh a, [hMapWidthHalf]
    srl a
    add a, l
    ld l, a
    jr nc, .L_01_67fd
    inc h
.L_01_67fd:
    pop bc
    dec b
    jr nz, .L_01_67cc
    pop de
    jr .L_01_67ed
L_01_6804::
    ld a, [hl]
    cp a, d
    jr z, L_01_680b
    cp a, e
    ret nz
    ld e, d
L_01_680b::
    ldh a, [hScrollStepY]
    or a, a
    jr nz, .L_01_6816
    ld a, e
    ld e, l
    call L_00_0630
    ld l, e
.L_01_6816:
    xor a, a
    ret
L_01_6818::
    ldh a, [hFrameCount]
    and a, $10
    jr z, .L_01_6821
    ld a, d
    ld d, e
    ld e, a
.L_01_6821:
    ld a, [hl]
    cp a, d
    ret nz
    push de
    call L_01_680b
    pop de
    ld a, d
    cp a, $c9
    jr c, .L_01_6832
    cp a, $d5
    jr c, .L_01_6833
.L_01_6832:
    ld d, e
.L_01_6833:
    ld b, $20
    jr L_01_6844
L_01_6837::
    ld a, [hl]
    cp a, d
    jr z, .L_01_6842
    cp a, e
    ld e, b
    jr z, .L_01_6842
    cp a, b
    ret nz
    ld e, d
.L_01_6842:
    jr L_01_680b
L_01_6844::
    ld a, [$cf31]
    ld e, a
    and a, b
    jr z, .L_01_6850
    ld a, [$cf30]
    and a, b
    ret nz
.L_01_6850:
    ld a, e
    or a, b
    ld [$cf31], a
    push bc
    ld e, $80
    call L_01_6766
    pop bc
    ld a, [$cf30]
    bit 7, e
    jr nz, .L_01_688c
    or a, b
    ld [$cf30], a
    ld a, [$cf32]
    or a, b
    ld [$cf32], a
    push hl
    push bc
    ld l, $1d
    ld a, b
    rlca
    jr c, .L_01_6885
    inc l
    rlca
    jr c, .L_01_6885
    rlca
    jr nc, .L_01_6885
    ld l, $28
    xor a, a
    ld [$cf33], a
    jr .L_01_6885
.L_01_6885:
    farcall SoundPlayIfIdleEntry
    pop bc
    pop hl
    ret
.L_01_688c:
    ld e, a
    ld a, b
    cp a, $20
    ret z
    cpl
    and a, e
    ld [$cf30], a
    ret
L_01_6897::
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_01_68b6
    ldh a, [hFrameCount]
    and a, $0e
    jr nz, .L_01_68b6
    ldh a, [hFrameRandom]
    and a, $fc
    cp a, $38
    jr nz, .L_01_68b6
    ldh a, [hFrameRandom]
    and a, $03
    add a, $49
    ld l, a
    farcall SoundPlayIfIdleEntry
.L_01_68b6:
    ldh a, [hFrameCount]
    and a, $02
    jr z, .L_01_68cb
    ld a, [$c9b9]
    or a, a
    jr nz, .L_01_68cb
    ld a, [$cee0]
    and a, $1e
    jr z, .L_01_68cb
    sfx $32
.L_01_68cb:
    ldh a, [hFrameCount]
    and a, $0e
    ret nz
    ld a, [$c252]
    and a, $a1
    ret nz
    ld hl, $c1e0
    ld e, [hl]
    ld b, h
    inc h
    ld d, [hl]
    ld h, $c4
    ld c, h
.L_01_68e0:
    ld a, [hl]
    cp a, $26
    jr nz, .L_01_68f8
    ld h, b
    ld a, [hl]
    sub a, e
    add a, $0a
    cp a, $14
    jr nc, .L_01_68f7
    inc h
    ld a, [hl]
    sub a, d
    add a, $0a
    cp a, $14
    jr c, .L_01_6939
.L_01_68f7:
    ld h, c
.L_01_68f8:
    inc l
    jr nz, .L_01_68e0
    ld hl, wMissiles
.L_01_68fe:
    ld a, [hl]
    cp a, $27
    jr z, .L_01_6907
    cp a, $26
    jr nz, .L_01_691c
.L_01_6907:
    ld b, l
    dec l
    dec l
    dec l
    ld a, [hl+]
    sub a, e
    add a, $0a
    cp a, $14
    jr nc, .L_01_691b
    ld a, [hl]
    sub a, d
    add a, $0a
    cp a, $14
    jr c, .L_01_6939
.L_01_691b:
    ld l, b
.L_01_691c:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_01_6923
    inc h
.L_01_6923:
    cp a, $f9
    jr nz, .L_01_68fe
    ld a, [$cf30]
    bit 4, a
    ret z
    res 4, a
    ld [$cf30], a
    ld l, $10
    farcall SoundStopSfxByMaskEntry
    ret
.L_01_6939:
    ld a, [$cf30]
    set 4, a
    ld [$cf30], a
    ld l, $2a
    farcall SoundPlayIfIdleEntry
    ret
L_01_6948::
    call L_01_6897
    xor a, a
    ld [$cf31], a
    ld a, [$cf30]
    ld [$cf32], a
    ld a, [$cf33]
    inc a
    ld [$cf33], a
    ld a, [wMetatileCount]
    or a, a
    jr nz, .L_01_6973
    ld a, [wSpriteLoadCount]
    or a, a
    jr nz, .L_01_6973
    ldh a, [hBgQueueRead]
    ld b, a
    ldh a, [hBgQueueWrite]
    cp a, b
    ld a, $01
    jr nz, .L_01_6973
    xor a, a
.L_01_6973:
    ldh [hScrollStepY], a
    ldh a, [hAreaFlags]
    rla
    jr nc, .L_01_6994
    ldh a, [hFrameCount]
    and a, $0e
    jr nz, .L_01_6994
    ld hl, $c14f
    ld a, [hl]
    inc a
    cp a, $01
    jr nz, .L_01_698b
    add a, $df
.L_01_698b:
    cp a, $e3
    jr nz, .L_01_6990
    xor a, a
.L_01_6990:
    ld e, a
    call L_01_680b
.L_01_6994:
    ldh a, [hFrameCount]
    ld c, a
    ld hl, wMetatileKeys
.L_01_699a:
    inc h
    ld a, [hl]
    dec h
    or a, a
    jp nz, .L_01_6af2
    ld a, c
    and a, $0e
    jr nz, .L_01_69b5
    bit 4, c
    jr nz, .L_01_69b2
    ld de, $66e6
    ld b, $e7
    call L_01_6837
.L_01_69b2:
    jp .L_01_6af2
.L_01_69b5:
    cp a, $02
    jr nz, .L_01_69e4
    bit 4, c
    jr nz, .L_01_69c3
    ld de, $68e8
    call L_01_6804
.L_01_69c3:
    ld de, $09d5
    ld b, $d6
    call L_01_6837
    jr nz, .L_01_69d2
    ld b, $80
    call L_01_6844
.L_01_69d2:
    ld de, $0ad7
    ld b, $d8
    call L_01_6837
    jr nz, .L_01_69e1
    ld b, $80
    call L_01_6844
.L_01_69e1:
    jp .L_01_6af2
.L_01_69e4:
    cp a, $04
    jr nz, .L_01_6a07
    bit 4, c
    jr z, .L_01_69f2
    ld de, $69e9
    call L_01_6804
.L_01_69f2:
    ld de, $cdf1
    call L_01_6818
    ld de, $cef2
    call L_01_6818
    ld de, $cff3
    call L_01_6818
    jp .L_01_6af2
.L_01_6a07:
    cp a, $06
    jr nz, .L_01_6a2a
    bit 4, c
    jr nz, .L_01_6a15
    ld de, $6aea
    call L_01_6804
.L_01_6a15:
    ld de, $d0f4
    call L_01_6818
    ld de, $d1f5
    call L_01_6818
    ld de, $d2f6
    call L_01_6818
    jp .L_01_6af2
.L_01_6a2a:
    cp a, $08
    jr nz, .L_01_6a4d
    bit 4, c
    jr z, .L_01_6a38
    ld de, $6beb
    call L_01_6804
.L_01_6a38:
    ld de, $d3f7
    call L_01_6818
    ld de, $d4f8
    call L_01_6818
    ld de, $c9de
    call L_01_6818
    jp .L_01_6af2
.L_01_6a4d:
    cp a, $0a
    jr nz, .L_01_6a8c
    ld a, [hl]
    cp a, $b5
    ld a, $ee
    jr z, .L_01_6a67
    cp a, [hl]
    ld a, $ef
    jr z, .L_01_6a67
    cp a, [hl]
    ld a, $fd
    jr z, .L_01_6a67
    cp a, [hl]
    ld a, $b5
    jr nz, .L_01_6a6b
.L_01_6a67:
    ld e, a
    call L_01_680b
.L_01_6a6b:
    ld de, $75fa
    call L_01_6804
    jr nz, .L_01_6a78
    ld e, $1c
    call L_01_6766
.L_01_6a78:
    ld de, $cadf
    call L_01_6818
    ld de, $cbf9
    call L_01_6818
    ld de, $ccb8
    call L_01_6818
    jr .L_01_6af2
.L_01_6a8c:
    cp a, $0c
    jr nz, .L_01_6add
    bit 4, c
    jr nz, .L_01_6ac1
    ld de, $c3ec
    call L_01_6804
    jr nz, .L_01_6aa5
    bit 5, c
    jr z, .L_01_6aa5
    ld e, $25
    call L_01_6766
.L_01_6aa5:
    bit 5, c
    jr z, .L_01_6abf
    ld de, $b7fc
    bit 6, c
    jr z, .L_01_6ab3
    ld de, $fcb7
.L_01_6ab3:
    call L_01_6804
    jr nz, .L_01_6abf
    ld d, $b7
    ld e, $24
    call L_01_6766
.L_01_6abf:
    jr .L_01_6af2
.L_01_6ac1:
    ld a, [hl]
    cp a, $b0
    ld a, $e3
    jr z, .L_01_6ad7
    cp a, [hl]
    ld a, $e4
    jr z, .L_01_6ad7
    cp a, [hl]
    ld a, $e5
    jr z, .L_01_6ad7
    cp a, [hl]
    ld a, $b0
    jr nz, .L_01_6aa5
.L_01_6ad7:
    ld e, a
    call L_01_680b
    jr .L_01_6af2
.L_01_6add:
    ld de, $2bed
    ld b, $f0
    call L_01_6837
    jr nz, .L_01_6aec
    ld b, $40
    call L_01_6844
.L_01_6aec:
    ld de, $3bfe
    call L_01_6804
.L_01_6af2:
    inc l
    ld a, l
    cp a, $50
    jp nz, .L_01_699a
    ld a, [$cf33]
    cp a, $20
    jr c, .L_01_6b16
    xor a, a
    ld [$cf33], a
    ld a, [$cf30]
    bit 5, a
    jr z, .L_01_6b16
    and a, $df
    ld [$cf30], a
    ld l, $20
    farcall SoundStopSfxByMaskEntry
.L_01_6b16:
    ld a, [$cf31]
    and a, $df
    ld b, a
    ld a, [$cf32]
    and a, b
    ret z
    ld c, a
    ld a, [$cf30]
    and a, b
    xor a, c
    ret z
    ld l, a
    farcall SoundStopSfxByMaskEntry
    ret
L_01_6b2e::
    ld a, [hl]
    and a, $e0
    cp a, $80
    ret nz
    inc l
    ld a, [hl-]
    cp a, $3a
    jr c, .L_01_6b3e
    cp a, $3f
    jr c, .L_01_6b41
.L_01_6b3e:
    or a, $ff
    ret
.L_01_6b41:
    push de
    push bc
    push hl
    inc l
    ld c, [hl]
    dec l
    dec l
    ld a, [hl]
    swap a
    and a, $0e
    ld b, a
    call L_01_6f91
    pop hl
    pop bc
    pop de
    push af
    ldh a, [hAreaFlags]
    and a, $04
    jr z, .L_01_6b5f
    pop af
    jr z, .L_01_6b62
    ret
.L_01_6b5f:
    pop af
    jr z, .L_01_6b3e
.L_01_6b62:
    ld a, c
    dec a
    ret z
    inc l
    inc l
    inc l
    dec c
    xor a, a
    ret
L_01_6b6b::
    call L_01_6b6f
    inc l
L_01_6b6f::
    ld a, [hl]
    cp a, $3d
    jr z, .L_01_6b7e
    cp a, $41
    jr z, .L_01_6b7e
    cp a, $26
    ret c
    cp a, $29
    ret nc
.L_01_6b7e:
    ld [hl], $00
    ld a, $18
    jp RequestVBlankUpdate
L_01_6b85::
    ld c, $11
.L_01_6b87:
    ld a, [hl+]
    cp a, $3d
    jr z, .L_01_6b98
    cp a, $41
    jr z, .L_01_6b98
    cp a, $26
    jr c, .L_01_6ba0
    cp a, $29
    jr nc, .L_01_6ba0
.L_01_6b98:
    dec l
    xor a, a
    ld [hl], a
    set 5, l
    ld [hl+], a
    res 5, l
.L_01_6ba0:
    dec c
    jr nz, .L_01_6b87
    ret
L_01_6ba4::
    ld a, $c4
    ldh [rOBP0], a
    ld hl, $0480
.L_01_6bab:
    push hl
    farcall SoundStopSfxByMaskEntry
    pop hl
    rrc l
    dec h
    jr nz, .L_01_6bab
    xor a, a
    ld [$cf30], a
    ldh a, [$ffb3]
    or a, a
    jr nz, .L_01_6bc9
    ld a, [$c5e2]
    and a, $02
    jr nz, .L_01_6bc9
    ld [$d638], a
.L_01_6bc9:
    ld a, [$d639]
    and a, $fd
    ld [$d639], a
    ld hl, wInventory
    call L_01_6b85
    ld l, $80
    call L_01_6b85
    ld l, $17
    call L_01_6b6b
    ld l, $97
    call L_01_6b6b
    ld hl, $cbe0
    res 5, [hl]
    inc l
    res 5, [hl]
    ld hl, $c9e0
    xor a, a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    ld hl, $cae0
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    ld hl, $cf07
    ld a, $80
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    ld hl, $cf0b
    ld de, $c8e0
    ld a, [hl]
    or a, a
    jr z, .L_01_6c11
    ld [de], a
    ld [hl], $00
.L_01_6c11:
    inc e
    inc l
    ld a, [hl]
    or a, a
    jr z, .L_01_6c1a
    ld [hl], $00
    ld [de], a
.L_01_6c1a:
    ld hl, $c500
    ld bc, rLCDC
    call FillBytes
    ld hl, $c1b0
    ld bc, rNR10
    call FillBytes
    ld hl, $cf10
    ld bc, $0020
    call FillBytes
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_01_6c7b
    ld hl, D_01_7f91
    ld de, $cf10
    ld a, $10
    call CopyBytesA
    call L_01_75b1
    ld hl, EntrancePositions
    ld a, [hl+]
    ld de, $c500
    call CopyBytesA
    ld c, $1a
    ld hl, $c950
    ld de, $cde3
.L_01_6c5b:
    push bc
    push de
    ld e, [hl]
    inc l
    ld d, [hl]
    inc l
    ld c, [hl]
    inc l
    push hl
    call L_01_751c
    pop hl
    dec l
    pop de
    ld a, [de]
    dec a
    cp a, [hl]
    jr nz, .L_01_6c76
    inc l
    inc e
    pop bc
    dec c
    jr nz, .L_01_6c5b
    ret
.L_01_6c76:
    ld b, $77
    jp L_00_0538
.L_01_6c7b:
    ld a, [wEntryCount]
    ld c, a
    ld de, $c500
    ld hl, $c301
.L_01_6c85:
    ld a, [hl]
    and a, $c0
    cp a, $c0
    jr nz, .L_01_6c97
    dec l
    ld a, [hl+]
    and a, $1f
    ld [de], a
    inc e
    ld a, [hl]
    and a, $1f
    ld [de], a
    inc e
.L_01_6c97:
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_01_6c85
    ld a, [$c209]
    or a, a
    jp nz, .L_01_6d59
    ld a, [wEntryCount]
    ld c, a
    ld e, $b0
    ld hl, $c301
.L_01_6cad:
    call L_01_6b2e
    jr z, .L_01_6cf6
    ld a, [hl]
    and a, $c0
    jr nz, .L_01_6cf6
    inc l
    ld a, [hl-]
    rlca
    jr c, .L_01_6cf6
    push bc
    ld a, [hl-]
    push hl
    push de
    and a, $1f
    rlca
    ld d, a
    ld a, [hl]
    and a, $1f
    rlca
    ld e, a
    call L_01_754c
    call HalfCellsToMapAddr
    ld a, [hl]
    pop de
    ld d, $c5
    ld [de], a
    ld a, e
    sub a, $b0
    add a, $ef
    ld [hl], a
    pop hl
    pop bc
    ld a, [hl+]
    and a, $e0
    ld b, a
    ld a, [hl+]
    and a, $20
    rrca
    or a, b
    swap a
    ld d, $c6
    ld [de], a
    ld d, $c7
    ld a, $14
    ld [de], a
    ld a, [hl-]
    ld d, $c4
    add a, $20
    ld [de], a
    inc e
.L_01_6cf6:
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_01_6cad
    call L_01_75b1
    ld a, [wEntryCount]
    ld c, a
    ld hl, $c301
.L_01_6d06:
    call L_01_6b2e
    jr z, .L_01_6d53
    ld a, [hl]
    and a, $c0
    cp a, $40
    jr nz, .L_01_6d53
    push bc
    push hl
    dec l
    ld a, [hl]
    and a, $1f
    rlca
    ld e, a
    ld a, [hl+]
    and a, $e0
    ld b, a
    ld a, [hl]
    and a, $1f
    rlca
    ld d, a
    call L_01_754c
    ld a, [hl+]
    and a, $20
    rrca
    or a, b
    swap a
    ld b, a
    ld a, [hl-]
    ld c, a
    and a, $80
    jr nz, .L_01_6d51
    ld hl, $c5e0
    ld a, [hl]
    push af
    ld [hl], $00
    inc l
    ld a, [hl]
    push af
    ld [hl], $00
    inc l
    ld a, [hl]
    push af
    ld [hl], $00
    call L_01_7442
    ld hl, $c5e2
    pop af
    ld [hl-], a
    pop af
    ld [hl-], a
    pop af
    ld [hl], a
.L_01_6d51:
    pop hl
    pop bc
.L_01_6d53:
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_01_6d06
.L_01_6d59:
    ld a, [wEntryCount]
    ld c, a
    ld de, $c1b0
    ld hl, $c301
.L_01_6d63:
    call L_01_6b2e
    jr z, .L_01_6dc6
    ld a, [hl+]
    and a, $c0
    cp a, $80
    jr nz, .L_01_6dc7
    ld a, [hl]
    cp a, $0f
    jr nc, .L_01_6d92
    ld [de], a
    inc e
    push bc
    push hl
    push de
    dec l
    ld a, [hl-]
    and a, $1f
    rlca
    ld d, a
    ld a, [hl]
    and a, $1f
    rlca
    ld e, a
    call HalfCellsToMapAddr
    pop de
    ld a, l
    ld [de], a
    inc e
    ld a, h
    ld [de], a
    inc e
    pop hl
    pop bc
    jr .L_01_6dc7
.L_01_6d92:
    cp a, $0f
    jr z, .L_01_6dc7
    cp a, $20
    jr nc, .L_01_6dac
    dec l
    ld a, [hl+]
    and a, $20
    jr nz, .L_01_6dc7
    push hl
    push bc
    push de
    ld c, [hl]
.L_01_6da4:
    call L_01_6f91
.L_01_6da7:
    pop de
    pop bc
    pop hl
    jr .L_01_6dc7
.L_01_6dac:
    cp a, $30
    jr c, .L_01_6dc7
    cp a, $3a
    jr nc, .L_01_6dc7
    push hl
    push bc
    push de
    ld c, [hl]
    dec l
    ld a, [hl-]
    and a, $20
    jr nz, .L_01_6da7
    ld a, [hl]
    swap a
    and a, $0e
    ld b, a
    jr .L_01_6da4
.L_01_6dc6:
    inc l
.L_01_6dc7:
    inc l
    inc l
    dec c
    jr nz, .L_01_6d63
    ld hl, wMap
    ld de, $cf10
.L_01_6dd2:
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $72
    jr nz, .L_01_6de9
    push hl
    push de
    call MapAddrToHalfCells
    pop hl
    ld [hl], e
    inc l
    ld [hl], d
    inc l
    ld d, h
    ld e, l
    pop hl
.L_01_6de9:
    inc l
    jr nz, .L_01_6dd2
    inc h
    ld a, [wMapLastPage]
    cp a, h
    jr nc, .L_01_6dd2
    ret
L_01_6df4::
    push bc
    ld h, a
    ld b, $01
    cp a, $01
    jr z, .L_01_6e0c
    cp a, $04
    jr z, .L_01_6e0c
    ld b, $02
    cp a, $02
    jr z, .L_01_6e0c
    cp a, $05
    jr z, .L_01_6e0c
    ld b, $ff
.L_01_6e0c:
    ld a, c
    ld c, $00
    and a, $38
    jr z, .L_01_6e17
    cp a, $20
    jr nz, .L_01_6e18
.L_01_6e17:
    inc c
.L_01_6e18:
    push af
    ld a, h
    cp a, $03
    jr c, .L_01_6e2d
    cp a, $06
    jr z, .L_01_6e2d
    ld a, c
    xor a, $01
    ld c, a
    or a, a
    jr z, .L_01_6e2d
    pop af
    xor a, $20
    push af
.L_01_6e2d:
    pop af
    or a, a
    jr z, .L_01_6e4b
    cp a, $20
    jr z, .L_01_6e45
    cp a, $10
    jr z, .L_01_6e4b
    cp a, $30
    jr z, .L_01_6e45
    cp a, $08
    jr z, .L_01_6e4b
    cp a, $18
    jr z, .L_01_6e4b
.L_01_6e45:
    ld a, c
    or a, a
    jr z, .L_01_6e53
    jr .L_01_6e4f
.L_01_6e4b:
    ld a, c
    or a, a
    jr nz, .L_01_6e53
.L_01_6e4f:
    ld a, b
    cpl
    inc a
    ld b, a
.L_01_6e53:
    ld a, c
    or a, a
    ld a, b
    pop bc
    jr nz, .L_01_6e5c
    add a, e
    ld e, a
    ret
.L_01_6e5c:
    add a, d
    ld d, a
    ret
L_01_6e5f::
    push bc
    ld hl, wMetatileKeys
    ld c, $28
.L_01_6e65:
    inc h
    ld a, [hl]
    dec h
    or a, a
    jr nz, .L_01_6e75
    ld a, [hl]
    cp a, d
    jr nz, .L_01_6e75
    push hl
    ld a, e
    call L_00_0630
    pop hl
.L_01_6e75:
    inc l
    dec c
    jr nz, .L_01_6e65
    pop bc
    ret
L_01_6e7b::
    ldh a, [hCurObject]
    ld l, a
    ldh a, [$ff9d]
    ld h, a
    push hl
    ldh a, [hScrollStepY]
    ld l, a
    ldh a, [hScrollStepX]
    ld h, a
    push hl
    ld hl, wMap
.L_01_6e8c:
    ld a, [hl]
    cp a, d
    jr nz, .L_01_6ed2
    push hl
    push de
    call MapAddrToHalfCells
    pop bc
    push bc
    ld hl, $c1ff
    ld [hl], e
    inc h
    ld [hl], d
    ld a, l
    ldh [hCurObject], a
    xor a, a
    ldh [hScrollStepY], a
    ld a, $02
    bit 2, b
    jr z, .L_01_6eab
    ld a, $ff
.L_01_6eab:
    ldh [hScrollStepX], a
    inc e
    inc e
    ld c, $00
    ld a, b
    cp a, $c2
    jr z, .L_01_6ebb
    inc c
    dec e
    dec e
    dec e
    dec e
.L_01_6ebb:
    push bc
    push de
    call HalfCellsToMapAddr
    ld a, [hl]
    ld [$cf4d], a
    call L_01_7e26
    ld hl, $c1ff
    xor a, a
    ld [hl], a
    inc h
    ld [hl], a
    pop de
    pop bc
    pop de
    pop hl
.L_01_6ed2:
    inc l
    jr nz, .L_01_6e8c
    inc h
    ld a, [wMapLastPage]
    cp a, h
    jp nc, .L_01_6e8c
    pop hl
    ld a, h
    ldh [hScrollStepX], a
    ld a, l
    ldh [hScrollStepY], a
    pop hl
    ld a, h
    ldh [$ff9d], a
    ld a, l
    ldh [hCurObject], a
    ret
L_01_6eec::
    sub a, $22
    ld c, a
    ld hl, $c9b4
    jr nz, .L_01_6efe
    bit 1, [hl]
    ret nz
    set 1, [hl]
    ld de, $c2fb
    jr .L_01_6f06
.L_01_6efe:
    bit 0, [hl]
    ret nz
    set 0, [hl]
    ld de, $c4dd
.L_01_6f06:
    call L_01_6e5f
    call L_01_6e7b
    ld hl, wMap
    ld b, $00
.L_01_6f11:
    ld a, [hl]
    cp a, d
    jr nz, .L_01_6f43
    push bc
    push hl
    push de
    call MapAddrToHalfCells
    sfx_near $27
    pop bc
    push bc
    inc e
    inc e
    ld c, $00
    ld a, b
    cp a, $c2
    jr z, .L_01_6f2d
    inc c
    dec e
    dec e
    dec e
    dec e
.L_01_6f2d:
    ld b, $1e
    ld hl, $3f10
    xor a, a
    ld [$c26b], a
    call SpawnMissile
    pop de
    pop hl
    pop bc
    jr z, .L_01_6f3f
    inc b
.L_01_6f3f:
    xor a, a
    ld [$c268], a
.L_01_6f43:
    inc l
    jr nz, .L_01_6f11
    inc h
    ld a, [wMapLastPage]
    cp a, h
    jr nc, .L_01_6f11
    ld a, b
    or a, a
    ret nz
    ld hl, $c9b4
    ld a, d
    cp a, $c2
    jr nz, .L_01_6f5c
    res 1, [hl]
    jr .L_01_6f5e
.L_01_6f5c:
    res 0, [hl]
.L_01_6f5e:
    ld a, d
    ld d, e
    ld e, a
    jp L_01_6e5f
L_01_6f64::
    ld a, [$c9b9]
    or a, a
    ret z
    ld b, a
    dec a
    add a, $a4
    ld l, a
    ld a, $41
    adc a, $00
    ld h, a
    ld a, [hl+]
    or a, a
    jr z, .L_01_6f89
    ld c, a
    ldh a, [rSCX]
    add a, c
    ldh [rSCX], a
    ldh a, [rSCY]
    add a, [hl]
    ldh [rSCY], a
    ld a, b
    add a, $02
    ld [$c9b9], a
    ret
.L_01_6f89:
    ld [$c9b9], a
    inc a
    ld [$c20e], a
    ret
L_01_6f91::
    ld a, c
    cp a, $30
    jr c, .L_01_6fe4
    cp a, $3f
    jr nc, .L_01_6fe4
    ld a, b
    rrca
    and a, $07
    ld b, a
    ld a, c
    and a, $0f
    ld c, $01
    cp a, $05
    jr c, .L_01_6fb2
    sub a, $05
    inc c
    cp a, $05
    jr c, .L_01_6fb2
    sub a, $05
    inc c
.L_01_6fb2:
    add a, $38
    ld l, a
    ld h, $d6
    ld a, $80
    inc b
.L_01_6fba:
    dec b
    jr z, .L_01_6fc0
    rrca
    jr .L_01_6fba
.L_01_6fc0:
    dec c
    jr nz, .L_01_6fc6
    or a, [hl]
    ld [hl], a
    ret
.L_01_6fc6:
    dec c
    jr nz, .L_01_6fcd
    cpl
    and a, [hl]
    ld [hl], a
    ret
.L_01_6fcd:
    ld b, a
    ld a, l
    and a, $7f
    cp a, $38
    ld a, [hl]
    jr nz, .L_01_6fe2
    inc l
    inc l
    inc l
    inc l
    ld a, [hl-]
    dec l
    dec l
    dec l
    or a, [hl]
    inc l
    inc l
    or a, [hl]
.L_01_6fe2:
    and a, b
    ret
.L_01_6fe4:
    cp a, $20
    jr nz, .L_01_6ffc
    ld hl, $c5e3
.L_01_6feb:
    bit 1, [hl]
    jr z, .L_01_6ff8
    bit 7, [hl]
    jr z, .L_01_6ff8
    push hl
    call RemoveObject
    pop hl
.L_01_6ff8:
    inc l
    jr nz, .L_01_6feb
    ret
.L_01_6ffc:
    cp a, $22
    jr z, .L_01_7004
    cp a, $23
    jr nz, .L_01_7007
.L_01_7004:
    jp L_01_6eec
.L_01_7007:
    cp a, $24
    jr nz, .L_01_7010
    farcall L_02_4029
    ret
.L_01_7010:
    cp a, $25
    jr z, .L_01_7018
    cp a, $26
    jr nz, .L_01_7056
.L_01_7018:
    and a, $01
    ld b, a
    ldh a, [hCurObject]
    cp a, $e3
    ret nc
    ld a, [$c92b]
    ld c, a
    add a, a
    add a, c
    inc a
    ld l, a
    ld h, $c3
    ld c, $40
.L_01_702c:
    ld a, [hl+]
    and a, $c0
    cp a, $40
    jr z, .L_01_7039
    inc l
    inc l
    dec c
    jr nz, .L_01_702c
    ret
.L_01_7039:
    ld a, [hl]
    and a, $7f
    inc a
    ld hl, $cde3
.L_01_7040:
    cp a, [hl]
    jr z, .L_01_7047
    inc l
    jr nz, .L_01_7040
    ret
.L_01_7047:
    ld h, $ce
    ld a, [hl]
    and a, $01
    cp a, b
    ret z
    ld a, [hl]
    and a, $fe
    or a, b
    ld [hl], a
    jp L_00_09f8
.L_01_7056:
    cp a, $2a
    jr nz, .L_01_7061
    ld hl, $cf07
    ld [hl], e
    inc l
    ld [hl], d
    ret
.L_01_7061:
    cp a, $29
    jr nz, .L_01_7070
    ld hl, wTriggerFired
    xor a, a
    ld c, $40
.L_01_706b:
    ld [hl+], a
    dec c
    jr nz, .L_01_706b
    ret
.L_01_7070:
    cp a, $40
    jr c, .L_01_7089
    cp a, $50
    jr nc, .L_01_7089
    sub a, $3e
    ld c, a
    ldh a, [hCurObject]
    cp a, $e2
    ret nc
    and a, $01
    add a, $ba
    ld l, a
    ld h, $c9
    ld [hl], c
    ret
.L_01_7089:
    cp a, $50
    jr c, .L_01_70a8
    cp a, $60
    jr nc, .L_01_70a8
    sub a, $50
    swap a
    or a, b
    ld l, a
    cp a, $82
    jr z, .L_01_70a3
    rlca
    jr nc, .L_01_70a3
    ldh a, [hCurObject]
    cp a, $e3
    ret nc
.L_01_70a3:
    farcall SoundPlayIfIdleEntry
    ret
.L_01_70a8:
    cp a, $2e
    jr nz, .L_01_70bf
    call HalfCellsToMapAddr
    farcall L_02_4008
    ld a, [$c26e]
    or a, a
    ret z
    ld [$cf4c], a
    ld [$c9b1], a
    ret
.L_01_70bf:
    cp a, $2b
    jr nz, .L_01_70d3
    call NextRandom
    and a, $18
    ret nz
.L_01_70c9:
    ld a, [$c92b]
.L_01_70cc:
    inc a
    ld c, a
    push bc
    push hl
    jp L_01_7279
.L_01_70d3:
    cp a, $2c
    jr nz, .L_01_70de
    call NextRandom
    rlca
    ret c
    jr .L_01_70c9
.L_01_70de:
    cp a, $2d
    jr nz, .L_01_70ee
    call NextRandom
    and a, $01
    ld b, a
    ld a, [$c92b]
    add a, b
    jr .L_01_70cc
.L_01_70ee:
    and a, $f0
    cp a, $10
    jr nz, .L_01_7115
    ld a, c
    rrca
    and a, $07
    ld b, a
    inc b
    ld a, $80
.L_01_70fc:
    dec b
    jr z, .L_01_7102
    rrca
    jr .L_01_70fc
.L_01_7102:
    ld b, a
    ld a, [$c748]
    bit 0, c
    jr z, .L_01_710d
    or a, b
    jr .L_01_7111
.L_01_710d:
    ld c, a
    ld a, b
    cpl
    and a, c
.L_01_7111:
    ld [$c748], a
    ret
.L_01_7115:
    ld a, c
    and a, $0f
    rlca
    rlca
    add a, $c0
    ld l, a
    ld a, $40
    adc a, $00
    ld h, a
    push hl
    ld a, c
    and a, $f0
    swap a
    sub a, $06
    add a, $ac
    ld l, a
    ld a, $40
    adc a, $00
    ld h, a
    bit 0, b
    jr z, .L_01_714b
    push hl
    ld a, [$c25a]
    ld h, a
    ld a, [$c25b]
    ld l, a
    call AddCellOffsetBiased
    jr z, .L_01_7147
    pop hl
    pop hl
    ret
.L_01_7147:
    call MapAddrToHalfCells
    pop hl
.L_01_714b:
    ld a, b
    ld b, [hl]
    inc b
    jr nz, .L_01_7155
    ld h, $ff
    jp SpawnMissileRing
.L_01_7155:
    dec b
    sra a
    bit 7, b
    jr z, .L_01_7166
    res 7, b
    rlca
    rlca
    rlca
    or a, $04
    ld c, a
    jr .L_01_716e
.L_01_7166:
    cp a, $02
    jr nz, .L_01_716b
    inc e
.L_01_716b:
    call L_00_06bd
.L_01_716e:
    push de
    ld a, $80
    ldh [$ffa3], a
    ld a, [hl]
    and a, $7f
    cp a, $1a
    jr nz, .L_01_7187
    ld b, a
    ld a, $07
    call L_01_722f
    ld a, c
    and a, $fc
    or a, $80
    ld c, a
    ld a, b
.L_01_7187:
    cp a, $08
    jr z, .L_01_718f
    cp a, $0e
    jr nz, .L_01_7191
.L_01_718f:
    set 6, c
.L_01_7191:
    cp a, $01
    jr nz, .L_01_71a5
    ld b, a
    ld a, $23
    call L_01_722f
    call NextRandom
    and a, $38
    add a, $18
    ldh [$ffa3], a
    ld a, b
.L_01_71a5:
    cp a, $07
    jr nz, .L_01_71b6
    ld b, a
    ld a, $18
    ldh [$ffa3], a
    ld a, $80
    ld [$c26b], a
    res 2, c
    ld a, b
.L_01_71b6:
    cp a, $26
    jr nz, .L_01_71c8
    ld b, a
    xor a, a
    ldh [$ffa3], a
    ld a, $80
    ld [$c26b], a
    res 2, c
    set 7, c
    ld a, b
.L_01_71c8:
    cp a, $04
    jr nz, .L_01_71d5
    set 6, c
    ld a, $f0
    ldh [$ffa3], a
    ld a, $04
    ld b, a
.L_01_71d5:
    cp a, $08
    jr z, .L_01_71dd
    cp a, $0b
    jr nz, .L_01_71e4
.L_01_71dd:
    ld a, $05
    call L_01_722f
    jr .L_01_71f7
.L_01_71e4:
    cp a, $0e
    jr nz, .L_01_71ef
    ld a, $09
    call L_01_722f
    jr .L_01_71f7
.L_01_71ef:
    cp a, $13
    jr nz, .L_01_71f7
    xor a, a
    call L_01_722f
.L_01_71f7:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_01_71fe
    inc h
.L_01_71fe:
    ld a, [hl]
    ld h, a
    ldh [$ff9e], a
.L_01_7202:
    ldh a, [$ffa3]
    ld l, a
    push bc
    xor a, a
    call SpawnMissile
    xor a, a
    ld [$c268], a
    pop bc
    pop de
    pop hl
    ld a, [hl+]
    or a, a
    jr nz, .L_01_721a
    xor a, a
    ld [$c26b], a
    ret
.L_01_721a:
    push hl
    push de
    ld l, a
    swap a
    and a, $0f
    call nz, L_01_6df4
    ld a, l
    and a, $0f
    call L_01_6df4
    ldh a, [$ff9e]
    ld h, a
    jr .L_01_7202
L_01_722f::
    push af
    ldh a, [hAreaFlags]
    and a, $20
    jr nz, .L_01_7268
    push hl
    push bc
    ld a, e
    rrca
    and a, $07
    ld b, a
    ld a, e
    swap a
    and a, $0f
    ld c, a
    ld a, d
    inc a
    and a, $fe
    ld h, a
    ldh a, [hMapWidthHalf]
    cp a, $40
    jr nz, .L_01_7250
    rlc h
.L_01_7250:
    ld a, h
    add a, c
    ld c, a
    ld a, $80
    inc b
.L_01_7256:
    dec b
    jr z, .L_01_725c
    rrca
    jr .L_01_7256
.L_01_725c:
    ld b, $d7
    ld h, a
    ld a, [bc]
    cpl
    and a, h
    pop bc
    pop hl
    jr nz, .L_01_7268
    pop af
    ret
.L_01_7268:
    pop af
    jp PlaySoundNearA
L_01_726c::
    ld c, $01
    push bc
    ld a, [hl+]
    ld b, a
    ld a, [hl+]
    ld c, a
    push hl
    ld a, b
    cp a, $fe
    jr nz, L_01_72b8
L_01_7279::
    ld a, c
    ld [$c92b], a
    rlca
    add a, c
    ld l, a
    ld h, $c3
    ld a, [hl]
    and a, $1f
    rlca
    ld e, a
    ld a, [hl+]
    and a, $e0
    ld b, a
    ld a, [hl]
    and a, $1f
    rlca
    ld d, a
    ld a, [hl+]
    and a, $20
    rrca
    or a, b
    swap a
    ld b, a
    ld a, [hl-]
    ld c, a
    call L_01_754c
    ld a, [hl]
    and a, $c0
    jr nz, .L_01_72a7
    call L_01_75d8
    jr L_01_72b5
.L_01_72a7:
    cp a, $40
    jr nz, .L_01_72b0
    call L_01_7442
    jr L_01_72b5
.L_01_72b0:
    cp a, $80
    call z, L_01_6f91
L_01_72b5::
    pop hl
    pop bc
    ret
L_01_72b8::
    cp a, $ef
    jr nz, .L_01_72f5
    ld a, c
    rlca
    add a, $50
    ld l, a
    ld h, $c7
    ld a, [hl+]
    ld b, [hl]
    ld c, a
    swap a
    and a, $0f
    sub a, $08
    ld d, a
    ld a, c
    and a, $0f
    sub a, $08
    ld e, a
    ld a, [$c25a]
    ld h, a
    ld a, [$c25b]
    ld l, a
    or a, h
    jr z, L_01_72b5
    call AddCellOffset
    jr nz, L_01_72b5
    ld a, b
    call ReplaceMapCell
    ld a, [$c225]
    ld l, a
    ld h, $c7
    xor a, a
    ld [hl], a
    res 4, l
    dec a
    ld [hl], a
    jr L_01_72b5
.L_01_72f5:
    ld a, b
    cp a, c
    jr nz, .L_01_731d
    ld hl, wMap
.L_01_72fc:
    ld a, [hl]
    cp a, b
    jr nz, .L_01_730a
    ld a, l
    ld [$c25b], a
    ld a, h
    ld [$c25a], a
    jr .L_01_7336
.L_01_730a:
    inc l
    jr nz, .L_01_72fc
    inc h
    ld a, [wMapLastPage]
    cp a, h
    jr nc, .L_01_72fc
    xor a, a
    ld [$c25b], a
    ld [$c25a], a
    jr .L_01_7336
.L_01_731d:
    ld hl, wMap
.L_01_7320:
    ld a, [hl]
    cp a, b
    jr nz, .L_01_732c
    push hl
    push bc
    ld a, c
    call ReplaceMapCell
    pop bc
    pop hl
.L_01_732c:
    inc l
    jr nz, .L_01_7320
    inc h
    ld a, [wMapLastPage]
    cp a, h
    jr nc, .L_01_7320
.L_01_7336:
    pop hl
    pop bc
    ret
InitActor::  ; copy an actor type record into object slot L: from DE = record + 1, byte 1 (+ A) = sprite to $c4xx, then $c5xx, $c8xx, $cbxx, $ccxx (FORMATS 8)
    push de
    ld h, $c1
    ld [hl], c
    inc h
    ld [hl], b
    ld b, a
    ld h, $c4
    ldh a, [$ffa8]
    inc a
    ld c, a
    ld a, [de]
    add a, b
    ld [hl], a
    inc h
    inc de
    ld a, [de]
    ld [hl], a
    ld h, $c8
    inc de
    ld a, [de]
    ld [hl], a
    ld h, $cb
    inc de
    inc de
    inc de
    ld a, [de]
    and a, $f0
    ld [hl], a
    inc h
    inc de
    ld a, [de]
    ld [hl], a
    inc h
    ld [hl], c
    inc h
    inc de
    inc de
    inc de
    inc de
    ld a, [de]
    ld [hl], a
    pop de
    ld a, $01
    ld [$cf4c], a
    ret
L_01_736f::
    push af
    ld a, l
    ldh [$ffad], a
    ld h, $c1
    ld c, [hl]
    inc h
    ld b, [hl]
    call FindFreeObjectSlot
    jr z, .L_01_737f
    pop af
    ret
.L_01_737f:
    inc c
    inc c
    pop af
    call InitActor
    ld h, $cd
    xor a, a
    ld [hl], a
    ld b, l
    ldh a, [$ffad]
    ld l, a
    ld h, $cf
    ld [hl], b
    ret
L_01_7391::
    ld a, c
    cp a, $15
    jr nz, L_01_73cc
L_01_7396::
    push hl
    ld a, $02
    call L_01_736f
    ld l, b
    ld a, $04
    call L_01_736f
    ld l, b
    ld h, $c1
    ld a, [hl]
    sub a, $06
    ld [hl], a
    inc h
    inc [hl]
    inc [hl]
    push hl
    ld a, $06
    call L_01_736f
    pop hl
    dec [hl]
    dec [hl]
    dec h
    ld a, [hl]
    add a, $06
    ld [hl], a
    ld l, b
    ld a, $08
    call L_01_736f
    ld l, b
    ld a, $0a
    call L_01_736f
    ld l, b
    pop bc
    ld h, $cf
    ld [hl], c
    ret
L_01_73cc::
    cp a, $2c
    jr nz, .L_01_7406
    call L_01_7396
    push de
    ld l, c
    ld h, $cd
    ld b, [hl]
    xor a, a
    ld [hl], a
    ld h, $c4
    ld d, h
    ld a, [hl]
    add a, $04
    ld [hl], a
    ld h, $cf
    ld e, h
    ld l, [hl]
    ld h, d
    sub a, $02
    ld [hl], a
    ld h, e
    ld l, [hl]
    ld h, d
    sub a, $02
    ld [hl], a
    ld h, $cd
    ld [hl], b
    ld h, e
    ld l, [hl]
    ld h, d
    add a, $0a
    ld [hl], a
    ld h, e
    ld l, [hl]
    ld h, d
    sub a, $02
    ld [hl], a
    ld h, e
    ld l, [hl]
    ld h, d
    sub a, $02
    ld [hl], a
    pop de
    ret
.L_01_7406:
    cp a, $19
    jr nz, .L_01_7434
.L_01_740a:
    push hl
    ld a, $02
    call L_01_736f
    ld l, b
    ld h, $c1
    ld a, [hl]
    sub a, $04
    ld [hl], a
    inc h
    inc [hl]
    inc [hl]
    push hl
    ld a, $04
    call L_01_736f
    pop hl
    dec [hl]
    dec [hl]
    dec h
    ld a, [hl]
    add a, $04
    ld [hl], a
    ld l, b
    ld a, $06
.L_01_742b:
    call L_01_736f
    ld l, b
    pop bc
    ld h, $cf
    ld [hl], c
    ret
.L_01_7434:
    cp a, $1f
    jr nz, .L_01_743d
    push hl
    ld a, $02
    jr .L_01_742b
.L_01_743d:
    cp a, $18
    jr z, .L_01_740a
    ret
L_01_7442::
    srl b
    jr nc, .L_01_7457
    push bc
    ld a, [$c25a]
    ld h, a
    ld a, [$c25b]
    ld l, a
    call AddCellOffsetBiased
    pop bc
    ret nz
    call MapAddrToHalfCells
.L_01_7457:
    ld a, d
    ldh [$ff9e], a
    ld a, e
    ldh [$ffa3], a
    ld a, c
    and a, $7f
    ldh [$ffa8], a
    ld c, $01
    call GetActorRecordAddr
    push de
    inc de
    inc de
    inc de
    inc de
    inc de
    ld a, [de]
    ldh [$ffac], a
    pop de
    ld hl, D_01_419b
    ld c, $09
    inc b
.L_01_7477:
    ld a, [hl+]
    push bc
    push hl
    push de
    ld b, a
    and a, $0f
    cp a, $0f
    jr nz, .L_01_7484
    ld a, $ff
.L_01_7484:
    ld e, a
    ld a, b
    swap a
    and a, $0f
    cp a, $0f
    jr nz, .L_01_7490
    ld a, $ff
.L_01_7490:
    ld d, a
    sla e
    sla d
    ldh a, [hMapWidthHalf]
    ld c, a
    ld a, [wMapHeight]
    ld b, a
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_01_74a5
    ld bc, $8a8a
.L_01_74a5:
    ldh a, [$ff9e]
    add a, d
    ld d, a
    cp a, b
    jr nc, .L_01_7510
    ldh a, [$ffa3]
    add a, e
    ld e, a
    cp a, c
    ldh a, [hMapWidthHalf]
    ld c, a
    jr nc, .L_01_7510
    inc d
    ldh a, [$ffac]
    bit 5, a
    jr nz, .L_01_74f4
    bit 6, a
    jr z, .L_01_74cc
    call L_01_7657
    jr nz, .L_01_7510
    inc e
    call L_01_7657
    jr .L_01_74da
.L_01_74cc:
    ld a, $01
    ld [$c268], a
    call IsBlockedEntry
    jr nz, .L_01_7510
    inc e
    call IsBlockedEntry
.L_01_74da:
    jr nz, .L_01_7510
    xor a, a
    ld [$c268], a
    push de
    ld hl, hCurObject
    ld c, [hl]
    push bc
    ld [hl], $ff
    call L_01_7703
    ld hl, hCurObject
    pop bc
    ld [hl], c
    pop de
    jr nz, .L_01_7510
    dec e
.L_01_74f4:
    dec d
    ld b, d
    ld c, e
    pop de
    call FindFreeObjectSlot
    jr z, .L_01_7500
    pop hl
    pop bc
    ret
.L_01_7500:
    xor a, a
    call InitActor
    call L_01_7391
    pop hl
    pop bc
    dec c
    ret z
    dec b
    jp nz, .L_01_7477
    ret
.L_01_7510:
    pop de
    pop hl
    pop bc
    xor a, a
    ld [$c268], a
    dec c
    jp nz, .L_01_7477
    ret
L_01_751c::
    ld a, c
    and a, $7f
    ldh [$ffa8], a
    push de
    ld c, $01
    call GetActorRecordAddr
    pop bc
    call FindFreeObjectSlot
    ret nz
    xor a, a
    call InitActor
    call L_01_7391
    xor a, a
    ret
L_01_7535::
    ld a, c
    and a, $7f
    ldh [$ffa8], a
    push de
    ld c, $01
    call GetActorRecordAddr
    pop bc
    ld l, $e2
    xor a, a
    call InitActor
    call L_01_7391
    xor a, a
    ret
L_01_754c::
    ld a, $3e
    cp a, e
    ret nz
    cp a, d
    ret nz
    push hl
    push bc
    ldh a, [hMapWidthHalf]
    rrca
    dec a
    ld e, a
    ld a, [wMapHeight]
    rrca
    dec a
    ld d, a
    call NextRandom
    and a, d
    rlca
    ld d, a
    call NextRandom
    and a, e
    rlca
    ld e, a
.L_01_756b:
    push de
    call HalfCellsToMapAddr
    pop de
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $1f
    jr z, .L_01_7586
    cp a, $60
    jr z, .L_01_7586
    cp a, $88
    jr c, .L_01_759c
    cp a, $8e
    jr nc, .L_01_759c
.L_01_7586:
    push de
    ldh a, [hCurObject]
    ld b, a
    push bc
    ld a, $ff
    ldh [hCurObject], a
    call L_01_7720
    pop bc
    ld a, b
    ldh [hCurObject], a
    pop de
    jr nz, .L_01_759c
    pop bc
    pop hl
    ret
.L_01_759c:
    inc e
    inc e
    ldh a, [hMapWidthHalf]
    cp a, e
    jr nz, .L_01_756b
    ld e, $00
    inc d
    inc d
    ld a, [wMapHeight]
    cp a, d
    jr nz, .L_01_756b
    ld d, $00
    jr .L_01_756b
L_01_75b1::
    ld hl, $c5e3
.L_01_75b4:
    bit 1, [hl]
    jr z, .L_01_75c4
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    call L_00_0551
    ld h, $c5
.L_01_75c4:
    inc l
    jr nz, .L_01_75b4
    ld hl, $c0e3
    ld c, $10
    xor a, a
.L_01_75cd:
    ld [hl], a
    inc l
    jr nz, .L_01_75cd
    inc h
    ld l, $e3
    dec c
    jr nz, .L_01_75cd
    ret
L_01_75d8::
    push bc
    ld hl, $c4b0
    ld c, $10
.L_01_75de:
    ld a, [hl+]
    inc a
    jr z, .L_01_75e7
    dec c
    jr nz, .L_01_75de
    pop bc
    ret
.L_01_75e7:
    pop bc
    dec l
    ld a, c
    and a, $3f
    add a, $20
    ld [hl], a
    ld [wMetatileVariant], a
    ld h, $c7
    ld [hl], $0c
    ld h, $c6
    ld [hl], b
    dec h
    push hl
    bit 6, c
    jr z, .L_01_760d
    ld a, [$c25a]
    ld h, a
    ld a, [$c25b]
    ld l, a
    call AddCellOffsetBiased
    ret nz
    jr .L_01_7610
.L_01_760d:
    call HalfCellsToMapAddr
.L_01_7610:
    ld a, [hl]
    ld [$c256], a
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $46
    jr z, .L_01_762d
    cp a, $47
    jr z, .L_01_762d
    cp a, $4f
    jr z, .L_01_762d
    cp a, $67
    jr z, .L_01_762d
    cp a, $a9
    jr nz, .L_01_7644
.L_01_762d:
    push af
    push hl
    call L_01_6549
    pop hl
    push hl
    call MapAddrToHalfCells
    pop hl
    pop af
    cp a, $67
    ld a, $35
    jr z, .L_01_7641
    ld a, $34
.L_01_7641:
    call PlaySoundNearA
.L_01_7644:
    ld a, [$c256]
    ld d, h
    ld e, l
    pop hl
    ld h, $c5
    ld [hl], a
    ld a, l
    sub a, $b0
    add a, $ef
    ld l, e
    ld h, d
    jp ReplaceMapCell
L_01_7657::
    push de
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_01_76bc
    ld a, e
    ld c, $89
    cp a, $ff
    jr z, .L_01_7671
    ld c, $00
    cp a, $8a
    jr z, .L_01_7671
    cp a, $8b
    jr nz, .L_01_7672
    ld c, $01
.L_01_7671:
    ld e, c
.L_01_7672:
    ld a, d
    ld c, $89
    cp a, $ff
    jr z, .L_01_7685
    ld c, $00
    cp a, $8a
    jr z, .L_01_7685
    cp a, $8b
    jr nz, .L_01_7686
    ld c, $01
.L_01_7685:
    ld d, c
.L_01_7686:
    ld l, $00
    ld a, d
    srl a
    rr l
    ld h, a
    swap d
    ld a, d
    and a, $0f
    add a, h
    ld h, a
    ld a, d
    and a, $f0
    add a, l
    jr nc, .L_01_769c
    inc h
.L_01_769c:
    add a, e
    ld e, a
    jr nc, .L_01_76a1
    inc h
.L_01_76a1:
    srl h
    rr a
    srl h
    rr a
    srl h
    rr a
    call L_00_079b
    ld a, e
    and a, $07
    add a, $45
    ld l, a
    ld h, $41
    ld a, [hl]
    and a, b
    pop de
    ret
.L_01_76bc:
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    pop de
    ld c, $0f
    cp a, $09
    jr nc, .L_01_76f4
    ld c, $00
    or a, a
    jr z, .L_01_76f4
    ld c, $07
    dec a
    jr z, .L_01_76f4
    ld c, $0d
    dec a
    jr z, .L_01_76f4
    inc c
    dec a
    jr z, .L_01_76f4
    ld c, $0b
    dec a
    jr z, .L_01_76f4
    inc c
    dec a
    jr z, .L_01_76f4
    ld c, $03
    dec a
    jr z, .L_01_76f4
    ld c, $05
    dec a
    jr z, .L_01_76f4
    ld c, $0a
.L_01_76f4:
    ld a, $08
    bit 0, d
    jr z, .L_01_76fc
    ld a, $02
.L_01_76fc:
    bit 0, e
    jr z, .L_01_7701
    rrca
.L_01_7701:
    and a, c
    ret
L_01_7703::
    dec e
    dec d
    ldh a, [hCurObject]
    ld l, a
    ld h, $c4
    ld a, [hl]
    cp a, $23
    ret z
    cp a, $fd
    ret z
    cp a, $96
    ret z
    cp a, $66
    jr c, L_01_7720
    cp a, $6f
    jp c, L_01_77d6
    cp a, $e2
    ret z
L_01_7720::
    ldh a, [hCurObject]
    ld b, a
    ld hl, $c5e0
L_01_7726::
    rst $28
    ld a, [hl]
    and a, $02
    jr z, .L_01_7742
    ld a, l
    cp a, b
    jr z, .L_01_7742
    ld h, $ce
    bit 7, [hl]
    jr z, .L_01_7745
    ld c, l
    ld h, $cf
.L_01_7739:
    ld l, [hl]
    ld a, l
    cp a, c
    jr z, .L_01_7745
    cp a, b
    jr nz, .L_01_7739
    ld l, c
.L_01_7742:
    jp L_01_77d1
.L_01_7745:
    ld h, $c4
    ld a, [hl]
    cp a, $01
    ret z
    cp a, $6c
    jr z, .L_01_775b
    cp a, $66
    jr c, .L_01_775b
    cp a, $71
    jr c, L_01_77cf
    cp a, $e2
    jr z, L_01_77cf
.L_01_775b:
    ld h, $c2
    ld a, b
    and a, $fe
    cp a, $e0
    ld a, [hl]
    jr z, .L_01_776b
    sub a, d
    inc a
    cp a, $03
    jr .L_01_776e
.L_01_776b:
    sub a, d
    cp a, $02
.L_01_776e:
    jr nc, .L_01_7791
    dec h
    ld a, [hl]
    sub a, e
    inc a
    cp a, $03
    jr nc, .L_01_7791
.L_01_7778:
    ld h, $c4
    ld a, [hl]
    cp a, $26
    jr z, L_01_77d8
    cp a, $30
    jr z, L_01_77d8
    ld c, l
    ld l, b
    ld a, [hl]
    ld l, c
    cp a, $30
    jr z, L_01_77cf
    cp a, $26
    jr z, L_01_77cf
    jr L_01_77d8
.L_01_7791:
    ld h, $c3
    ld a, [hl]
    or a, a
    jr z, L_01_77cf
    ld c, a
    dec h
    and a, $f0
    jr z, .L_01_77a5
    ld a, $ff
    bit 7, c
    jr nz, .L_01_77a5
    ld a, $01
.L_01_77a5:
    add a, [hl]
    sub a, d
    ld h, a
    ld a, b
    and a, $fe
    cp a, $e0
    ld a, h
    jr z, .L_01_77b5
    inc a
    cp a, $03
    jr .L_01_77b7
.L_01_77b5:
    cp a, $02
.L_01_77b7:
    jr nc, L_01_77cf
    ld h, $c1
    ld a, c
    and a, $0f
    jr z, .L_01_77c8
    ld a, $ff
    bit 3, c
    jr nz, .L_01_77c8
    ld a, $01
.L_01_77c8:
    add a, [hl]
    sub a, e
    inc a
    cp a, $03
    jr c, .L_01_7778
L_01_77cf::
    ld h, $c5
L_01_77d1::
    rst $28
    inc l
    jp nz, L_01_7726
L_01_77d6::
    xor a, a
    ret
L_01_77d8::
    ldh a, [$ffb3]
    or a, a
    jr nz, .L_01_77e7
    ld h, $cd
    push hl
    ld l, b
    ld a, [hl]
    pop hl
    cp a, $52
    jr nc, L_01_77cf
.L_01_77e7:
    ld a, $ff
    ldh [$ffb2], a
    ld a, b
    cp a, $e2
    jr nc, .L_01_780e
    ld a, l
    cp a, $e2
    jp z, .L_01_7899
    jr c, L_01_77cf
    ld h, $cd
    ld a, [hl]
    cp a, $53
    jr c, .L_01_7822
    ld c, a
    push hl
    ld hl, wTalkSpeaker
    ld a, b
    cp a, $e0
    jr z, .L_01_780a
    inc l
.L_01_780a:
    ld [hl], c
    pop hl
    jr .L_01_7822
.L_01_780e:
    ldh a, [$ffb3]
    or a, a
    jr nz, .L_01_7822
    ld h, $cd
    ld a, [hl]
    cp a, $53
    jr c, .L_01_7822
    push hl
    ld l, b
    ld a, [hl]
    pop hl
    cp a, $53
    jr nc, .L_01_7899
.L_01_7822:
    ld h, $c4
    ld a, [hl]
    cp a, $6c
    jr nz, .L_01_783a
    ld a, b
    cp a, $e3
    jr nc, .L_01_7842
    ld l, b
    ld a, [hl]
    cp a, $6c
    jr z, .L_01_7838
    ld h, $c0
    set 6, [hl]
.L_01_7838:
    xor a, a
    ret
.L_01_783a:
    cp a, $dc
    jr nz, .L_01_7845
    ld a, b
    ld [$ce0f], a
.L_01_7842:
    or a, $ff
    ret
.L_01_7845:
    cp a, $b0
    jr nz, .L_01_788c
    ld a, b
    cp a, $e2
    jr nc, .L_01_786f
    and a, $01
    push hl
    add a, $66
    ld l, a
    ld h, $c2
    ld a, [hl]
    call VectorToDirection
    pop hl
    ld h, $cf
    ld a, c
.L_01_785e:
    or a, $08
    ld [hl], a
    ld h, $c8
    ld [hl], $ff
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $2f
    or a, $ff
    ret
.L_01_786f:
    push hl
    ld l, b
    ld h, $c4
    ld a, [hl]
    cp a, $b0
    jr nz, .L_01_788b
    ld h, $cf
    ld a, [hl]
    pop hl
    ld h, $cf
    ld c, a
    and a, $0f
    jr nz, .L_01_785e
    ld a, c
    swap a
    and a, $0f
    jr nz, .L_01_785e
    push hl
.L_01_788b:
    pop hl
.L_01_788c:
    ld c, l
    ld l, b
    ld a, [hl]
    cp a, $dc
    ret nz
    ld a, c
    ld [$ce0f], a
    or a, $ff
    ret
.L_01_7899:
    ld l, b
    xor a, a
    ret
L_01_789c::
    ld a, [$c74b]
    or a, a
    jr z, .L_01_78e6
    dec a
    ld [$c74b], a
    ld b, $da
    cp a, $60
    jr z, .L_01_78c2
    inc b
    cp a, $40
    jr z, .L_01_78c2
    inc b
    cp a, $20
    jr z, .L_01_78c2
    ld b, $5b
    or a, a
    jr nz, .L_01_78e6
    push bc
    ld b, $0a
    call RunGameEvent
    pop bc
.L_01_78c2:
    ld hl, wMetatileKeys
.L_01_78c5:
    inc h
    ld a, [hl]
    dec h
    or a, a
    jr nz, .L_01_78e0
    ld a, [hl]
    cp a, $5b
    jr z, .L_01_78d8
    cp a, $d9
    jr c, .L_01_78e0
    cp a, $dd
    jr nc, .L_01_78e0
.L_01_78d8:
    ld a, b
    ld e, l
    call L_00_0630
    ld l, e
    jr .L_01_78e6
.L_01_78e0:
    inc l
    ld a, l
    cp a, $50
    jr nz, .L_01_78c5
.L_01_78e6:
    ld a, [$c26f]
    inc a
    and a, $07
    ld [$c26f], a
    ld b, a
    ld c, a
    ld a, $80
    inc c
.L_01_78f4:
    dec c
    jr z, .L_01_78fa
    rrca
    jr .L_01_78f4
.L_01_78fa:
    ld c, a
    ld a, [$c748]
    and a, c
    ret nz
    ld a, b
    add a, $40
    ld l, a
    ld h, $c7
    ld c, $ff
    ld a, b
    or a, a
    jr z, .L_01_792b
    ld c, $80
    dec a
    jr z, .L_01_792b
    rrc c
    dec a
    jr z, .L_01_792b
    rrc c
    dec a
    jr z, .L_01_792b
    rrc c
    dec a
    jr z, .L_01_792b
    rrc c
    dec a
    jr z, .L_01_792b
    ld c, $01
    ld l, $46
    ld b, $06
.L_01_792b:
    ld a, [hl]
    add a, c
    ld [hl], a
    ret nc
    call RunGameEvent
    ld a, b
    cp a, $06
    ret nz
    inc l
    inc b
    ld a, [hl]
    add a, $55
    ld [hl], a
    ret nc
    ld a, [$c748]
    rrca
    ret c
    jp RunGameEvent
L_01_7945::
    ld a, [$c2e0]
    ld d, a
    ld a, [$c1e0]
    ld e, a
    ld hl, $c3e0
    ld a, [hl+]
    ld b, a
    and a, $70
    jr z, .L_01_7964
    swap a
    ld c, a
    ld a, $04
    sub a, c
    jr z, .L_01_7964
    bit 7, b
    jr nz, .L_01_7964
    cpl
    inc a
.L_01_7964:
    sla a
    ldh [$ff91], a
    ld a, b
    and a, $07
    jr z, .L_01_7979
    ld c, a
    ld a, $04
    sub a, c
    jr z, .L_01_7979
    bit 3, b
    jr nz, .L_01_7979
    cpl
    inc a
.L_01_7979:
    sla a
    ldh [$ff96], a
.L_01_797d:
    ld h, $c5
    ld a, [hl]
    and a, $02
    jr nz, .L_01_7988
.L_01_7984:
    inc l
    jr nz, .L_01_797d
    ret
.L_01_7988:
    ld h, $c0
    ld a, [hl]
    rlca
    jr c, .L_01_7984
    ld h, $c2
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_01_79d5
    ld a, [hl]
    sub a, d
    jr nc, .L_01_79a6
    cp a, $77
    jr c, .L_01_79a2
    cp a, $7f
    jr c, .L_01_79b4
.L_01_79a2:
    add a, $09
    jr .L_01_79b0
.L_01_79a6:
    add a, $09
    cp a, $8a
    jr c, .L_01_79b0
    cp a, $93
    jr c, .L_01_79b4
.L_01_79b0:
    cp a, $13
    jr nc, .L_01_7a15
.L_01_79b4:
    dec h
    ld a, [hl]
    sub a, e
    jr nc, .L_01_79c5
    cp a, $77
    jr c, .L_01_79c1
    cp a, $7f
    jr c, .L_01_79f6
.L_01_79c1:
    add a, $09
    jr .L_01_79cf
.L_01_79c5:
    add a, $09
    cp a, $8a
    jr c, .L_01_79cf
    cp a, $93
    jr c, .L_01_79f6
.L_01_79cf:
    cp a, $12
    jr nc, .L_01_7a15
    jr .L_01_79f6
.L_01_79d5:
    ld a, [hl]
    sub a, d
    add a, $09
    bit 7, a
    jr nz, .L_01_7a15
    cp a, $13
    jr nc, .L_01_7a15
    dec h
    ld b, $12
    ldh a, [$ffb3]
    or a, a
    jr z, .L_01_79eb
    ld b, $14
.L_01_79eb:
    ld a, [hl]
    sub a, e
    add a, $09
    bit 7, a
    jr nz, .L_01_7a15
    cp a, b
    jr nc, .L_01_7a15
.L_01_79f6:
    ldh a, [hAreaFlags]
    and a, $20
    jr nz, .L_01_7a02
    ld h, $c0
    bit 7, [hl]
    jr nz, .L_01_7a51
.L_01_7a02:
    ld h, $c6
    ld a, [hl]
    or a, a
    jr nz, .L_01_7a51
    call L_01_7d5b
    or a, a
    jr z, .L_01_7a51
    ld [hl], a
    call L_01_7a54
    jp .L_01_7984
.L_01_7a15:
    ld a, l
    cp a, $e1
    jr nz, .L_01_7a46
    ld a, [$c21d]
    cp a, $e0
    jr nz, .L_01_7a46
    ld h, $c1
    ld a, [hl-]
    ld e, a
    ld [hl+], a
    inc h
    ld a, [hl-]
    ld d, a
    ld [hl+], a
    push hl
    push de
    call L_01_7b44
    ld a, $01
    ld [$c20e], a
    call ResetSpritesAndMissiles
    xor a, a
    ldh [hScrollStepY], a
    ldh [hScrollStepX], a
    call SwitchOverworldSection
    call RedrawScreenEntry
    pop de
    pop hl
    jr .L_01_79f6
.L_01_7a46:
    ld h, $c6
    ld a, [hl]
    or a, a
    jr z, .L_01_7a51
    call ClearObjectOam
    xor a, a
    ld [hl], a
.L_01_7a51:
    jp .L_01_7984
L_01_7a54::
    push de
    push hl
    ld h, $c3
    ld a, [hl]
    ld bc, $0000
    or a, a
    jr z, .L_01_7a8b
    push de
    ld d, a
    and a, $70
    jr z, .L_01_7a73
    swap a
    ld e, a
    ld a, $04
    sub a, e
    jr z, .L_01_7a73
    bit 7, d
    jr z, .L_01_7a73
    cpl
    inc a
.L_01_7a73:
    sla a
    ld b, a
    ld a, d
    and a, $07
    jr z, .L_01_7a87
    ld e, a
    ld a, $04
    sub a, e
    jr z, .L_01_7a87
    bit 3, d
    jr z, .L_01_7a87
    cpl
    inc a
.L_01_7a87:
    sla a
    ld c, a
    pop de
.L_01_7a8b:
    ldh a, [$ff91]
    add a, b
    ldh [$ff9d], a
    ldh a, [$ff96]
    add a, c
    ldh [$ff9e], a
    ld h, $c1
    ld a, [hl]
    sub a, e
    cp a, $f0
    jr nc, .L_01_7aaf
    cp a, $10
    jr c, .L_01_7aaf
    bit 7, a
    jr z, .L_01_7aad
    ld e, a
    ld a, $8a
    sub a, e
    cpl
    inc a
    jr .L_01_7aaf
.L_01_7aad:
    add a, $8a
.L_01_7aaf:
    sla a
    sla a
    sla a
    add a, $48
    ld e, a
    ldh a, [$ff9e]
    add a, e
    ld e, a
    inc h
    ld a, [hl]
    sub a, d
    cp a, $f0
    jr nc, .L_01_7ad5
    cp a, $10
    jr c, .L_01_7ad5
    bit 7, a
    jr z, .L_01_7ad3
    ld d, a
    ld a, $8a
    sub a, d
    cpl
    inc a
    jr .L_01_7ad5
.L_01_7ad3:
    add a, $8a
.L_01_7ad5:
    sla a
    sla a
    sla a
    add a, $50
    ld d, a
    ldh a, [$ff9d]
    add a, d
    ld d, a
    ld a, [$cf41]
    ld c, a
    ld a, e
    sub a, c
    ld e, a
    ld c, $00
    ld h, $ce
    bit 5, [hl]
    jr nz, .L_01_7b1e
    ld h, $c4
    ld a, [hl]
    cp a, $01
    jr nz, .L_01_7afa
    set 4, c
.L_01_7afa:
    call GetSpriteTileSlotEntry
    ld b, a
    ld h, $c6
    ld a, [hl]
    sub a, $02
    ld l, a
    ld h, $c0
    ld a, d
    ld [hl+], a
    ld a, e
    ld [hl+], a
    ld a, b
    ld [hl+], a
    ld [hl], c
    inc l
    ld a, d
    ld [hl+], a
    ld a, e
    add a, $08
    ld [hl+], a
    ld a, b
    add a, $02
.L_01_7b17:
    ld [hl+], a
    ld [hl], c
    pop hl
    pop de
    jp RequestOamDma
.L_01_7b1e:
    set 5, c
    ld h, $c4
    ld a, [hl]
    call GetSpriteTileSlotEntry
    add a, $02
    ld b, a
    ld h, $c6
    ld a, [hl]
    sub a, $02
    ld l, a
    ld h, $c0
    ld a, d
    ld [hl+], a
    ld a, e
    ld [hl+], a
    ld a, b
    ld [hl+], a
    ld [hl], c
    inc l
    ld a, d
    ld [hl+], a
    ld a, e
    add a, $08
    ld [hl+], a
    ld a, b
    sub a, $02
    jr .L_01_7b17
L_01_7b44::
    ldh a, [hAreaFlags]
    and a, $10
    swap a
    ld c, a
    ld de, hScrollY
    call L_01_7b53
    dec h
    inc e
L_01_7b53::
    ld a, [hl]
    and a, $01
    xor a, c
    rlca
    rlca
    rlca
    ld b, a
    ld a, [de]
    and a, $f0
    or a, b
    ld [de], a
    ret
L_01_7b61::
    push de
    push hl
    dec l
    dec l
    dec l
    dec l
    ld a, [hl-]
    dec l
    ld bc, $0000
    or a, a
    jr z, .L_01_7b9b
    push de
    ld d, a
    and a, $70
    jr z, .L_01_7b83
    swap a
    ld e, a
    ld a, $04
    sub a, e
    jr z, .L_01_7b83
    bit 7, d
    jr nz, .L_01_7b83
    cpl
    inc a
.L_01_7b83:
    sla a
    ld b, a
    ld a, d
    and a, $07
    jr z, .L_01_7b97
    ld e, a
    ld a, $04
    sub a, e
    jr z, .L_01_7b97
    bit 3, d
    jr nz, .L_01_7b97
    cpl
    inc a
.L_01_7b97:
    sla a
    ld c, a
    pop de
.L_01_7b9b:
    ldh a, [$ff98]
    add a, b
    ldh [$ff9d], a
    ldh a, [$ff99]
    add a, c
    ldh [$ff9e], a
    ld a, [hl+]
    sub a, e
    cp a, $f0
    jr nc, .L_01_7bbd
    cp a, $10
    jr c, .L_01_7bbd
    bit 7, a
    jr z, .L_01_7bbb
    ld e, a
    ld a, $8a
    sub a, e
    cpl
    inc a
    jr .L_01_7bbd
.L_01_7bbb:
    add a, $8a
.L_01_7bbd:
    sla a
    sla a
    sla a
    add a, $48
    ld e, a
    ldh a, [$ff9e]
    add a, e
    ld e, a
    ld a, [hl+]
    sub a, d
    cp a, $f0
    jr nc, .L_01_7be2
    cp a, $10
    jr c, .L_01_7be2
    bit 7, a
    jr z, .L_01_7be0
    ld d, a
    ld a, $8a
    sub a, d
    cpl
    inc a
    jr .L_01_7be2
.L_01_7be0:
    add a, $8a
.L_01_7be2:
    sla a
    sla a
    sla a
    add a, $50
    ld d, a
    ldh a, [$ff9d]
    add a, d
    ld d, a
    inc l
    ld a, [hl+]
    call GetSpriteTileSlotEntry
    ld b, a
    ld a, [$cf41]
    ld c, a
    ld a, e
    sub a, c
    ld e, a
    ld a, [hl+]
    and a, $03
    swap a
    rlca
    ldh [$ff96], a
    ld c, $00
    and a, $20
    jr z, .L_01_7c0c
    ld c, $02
.L_01_7c0c:
    inc l
    ld a, [hl]
    sub a, $02
    ld l, a
    ld h, $c0
    ld a, d
    ld [hl+], a
    ld a, e
    ld [hl+], a
    ld a, b
    add a, c
    ld [hl+], a
    ldh a, [$ff96]
    ld [hl+], a
    ld a, d
    ld [hl+], a
    ld a, e
    add a, $08
    ld [hl+], a
    ld a, b
    add a, $02
    sub a, c
    ld [hl+], a
    ldh a, [$ff96]
    ld [hl], a
    pop hl
    pop de
    ld a, $01
    ldh [hOamDmaPending], a
    ret
L_01_7c32::
    ldh a, [hAreaFlags]
    and a, $20
    ret nz
    push hl
    inc l
    inc l
    inc l
    bit 6, [hl]
    jr nz, .L_01_7c76
    ld a, l
    sub a, $09
    ld l, a
    ld a, [hl+]
    ld c, a
    rrca
    and a, $07
    ld b, a
    ld a, c
    swap a
    and a, $0f
    ld c, a
    ld a, [hl]
    inc a
    and a, $fe
    ld h, a
    ldh a, [hMapWidthHalf]
    cp a, $40
    jr nz, .L_01_7c5c
    rlc h
.L_01_7c5c:
    ld a, h
    add a, c
    ld c, a
    ld a, $80
    inc b
.L_01_7c62:
    dec b
    jr z, .L_01_7c68
    rrca
    jr .L_01_7c62
.L_01_7c68:
    ld b, $d7
    ld h, a
    ld a, [bc]
    cpl
    and a, h
    pop hl
    ret nz
    push hl
    inc l
    inc l
    inc l
    set 6, [hl]
.L_01_7c76:
    pop hl
    xor a, a
    ret
L_01_7c79::
    ld a, [$c2e0]
    ld d, a
    ld a, [$c1e0]
    ld e, a
    ld a, [$c3e0]
    ld b, a
    and a, $70
    jr z, .L_01_7c97
    swap a
    ld c, a
    ld a, $04
    sub a, c
    jr z, .L_01_7c97
    bit 7, b
    jr nz, .L_01_7c97
    cpl
    inc a
.L_01_7c97:
    sla a
    ldh [$ff98], a
    ld a, b
    and a, $07
    jr z, .L_01_7cac
    ld c, a
    ld a, $04
    sub a, c
    jr z, .L_01_7cac
    bit 3, b
    jr nz, .L_01_7cac
    cpl
    inc a
.L_01_7cac:
    sla a
    ldh [$ff99], a
    ld hl, wMissiles
.L_01_7cb3:
    ld a, [hl]
    or a, a
    jr nz, .L_01_7cc6
.L_01_7cb7:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_01_7cbe
    inc h
.L_01_7cbe:
    cp a, $f9
    jr nz, .L_01_7cb3
    ret
.L_01_7cc3:
    pop hl
    jr .L_01_7cb7
.L_01_7cc6:
    push hl
    dec l
    dec l
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_01_7d0e
    ld a, [hl]
    sub a, d
    jr nc, .L_01_7cdf
    cp a, $77
    jr c, .L_01_7cdb
    cp a, $7f
    jr c, .L_01_7ced
.L_01_7cdb:
    add a, $09
    jr .L_01_7ce9
.L_01_7cdf:
    add a, $09
    cp a, $8a
    jr c, .L_01_7ce9
    cp a, $93
    jr c, .L_01_7ced
.L_01_7ce9:
    cp a, $13
    jr nc, .L_01_7d4a
.L_01_7ced:
    dec l
    ld a, [hl]
    sub a, e
    jr nc, .L_01_7cfe
    cp a, $77
    jr c, .L_01_7cfa
    cp a, $7f
    jr c, .L_01_7d2f
.L_01_7cfa:
    add a, $09
    jr .L_01_7d08
.L_01_7cfe:
    add a, $09
    cp a, $8a
    jr c, .L_01_7d08
    cp a, $93
    jr c, .L_01_7d2f
.L_01_7d08:
    cp a, $12
    jr nc, .L_01_7d4a
    jr .L_01_7d2f
.L_01_7d0e:
    ld a, [hl]
    sub a, d
    add a, $09
    bit 7, a
    jr nz, .L_01_7d4a
    cp a, $13
    jr nc, .L_01_7d4a
    dec l
    ld b, $12
    ldh a, [$ffb3]
    or a, a
    jr z, .L_01_7d24
    ld b, $14
.L_01_7d24:
    ld a, [hl]
    sub a, e
    add a, $09
    bit 7, a
    jr nz, .L_01_7d4a
    cp a, b
    jr nc, .L_01_7d4a
.L_01_7d2f:
    pop hl
    push hl
    inc l
    inc l
    inc l
    call L_01_7c32
    jr z, .L_01_7cc3
    ld a, [hl]
    or a, a
    jr nz, .L_01_7cc3
    call L_01_7d5b
    or a, a
    jr z, .L_01_7cc3
    ld [hl], a
    call L_01_7b61
    jp .L_01_7cc3
.L_01_7d4a:
    pop hl
    push hl
    inc l
    inc l
    inc l
    ld a, [hl]
    or a, a
    jr z, .L_01_7d58
    call ClearObjectOam
    xor a, a
    ld [hl], a
.L_01_7d58:
    jp .L_01_7cc3
L_01_7d5b::
    push hl
    ld hl, $c000
.L_01_7d5f:
    ld a, [hl+]
    or a, a
    jr nz, .L_01_7d6b
    ld a, [hl]
    or a, a
    jr nz, .L_01_7d6b
    ld a, l
    inc a
    pop hl
    ret
.L_01_7d6b:
    ld a, l
    add a, $07
    ld l, a
    cp a, $a0
    jr nz, .L_01_7d5f
    xor a, a
    pop hl
    ret
L_01_7d76::
    push hl
    farcall SoundFadeOutIfPlayingEntry
    pop hl
    ld a, l
    cp a, $e0
    jr nz, .L_01_7d8a
    ld a, [$c258]
    or a, $03
    ld [$c258], a
    ld a, l
.L_01_7d8a:
    and a, $01
    rrca
    add a, $19
    ld e, a
    ld d, $d6
    ld a, [de]
    ld h, $c4
    call L_00_04f4
    ldh [$ffb2], a
    push de
    push hl
    ld de, $0002
    ld c, $00
    call L_00_08b4
    pop hl
    pop de
    ld a, e
    and a, $80
    add a, $17
    ld e, a
    ld d, $d6
    ld bc, $c9b5
    bit 7, e
    jr z, .L_01_7db7
    inc c
    inc c
.L_01_7db7:
    ld a, [bc]
    ld [de], a
    inc e
    inc c
    ld a, [bc]
    ld [de], a
    ld a, $18
    call RequestVBlankUpdate
    ld h, $cb
    res 6, [hl]
    ld h, $c5
    ld a, [hl]
    and a, $9f
    ld [hl], a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld bc, $002f
    ld h, $c5
    res 1, [hl]
    push hl
    call L_01_7442
    pop hl
    set 1, [hl]
    ld a, [$cf57]
    or a, a
    jr z, .L_01_7e23
    ld e, l
    ld l, a
    ld h, $c5
    set 1, [hl]
    xor a, a
    ld [$cf57], a
    ld [$c21d], a
    ld h, $c1
    ld d, h
    ld a, [de]
    ld [hl], a
    inc d
    inc h
    ld a, [de]
    ld [hl], a
    inc d
    inc h
    ld a, [de]
    ld [hl], a
    ld a, l
    cp a, $e0
    jr nz, .L_01_7e23
    call WaitVideoIdle
    ld hl, $c2e0
    call L_01_7b44
    ld a, $01
    ld [$c20e], a
    call ResetSpritesAndMissiles
    xor a, a
    ldh [hScrollStepY], a
    ldh [hScrollStepX], a
    call SwitchOverworldSection
    call RedrawScreenEntry
    call L_00_0386
.L_01_7e23:
    jp L_00_0b6a
L_01_7e26::
    ldh a, [hAreaFlags]
    and a, $10
    ret nz
    ldh a, [hScrollStepY]
    or a, a
    jr z, .L_01_7e34
    ldh a, [hScrollStepX]
    or a, a
    ret nz
.L_01_7e34:
    ld a, $ff
    ld [$c92c], a
    ld a, [$cf4d]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $35
    jr z, .L_01_7e50
    cp a, $36
    jr z, .L_01_7e50
    cp a, $46
    jr z, .L_01_7e50
    cp a, $4d
    ret nz
.L_01_7e50:
    ldh a, [hScrollStepY]
    or a, a
    jr nz, L_01_7e73
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    bit 0, [hl]
    ret nz
    ld e, [hl]
    inc h
    ld d, [hl]
    bit 0, [hl]
    ret nz
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $35
    ret z
    cp a, $36
    ret z
    cp a, $46
    ret z
    cp a, $4d
    ret z
L_01_7e73::
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    bit 0, [hl]
    jp nz, .L_01_7eff
    ldh a, [hScrollStepX]
    sra a
    add a, a
    add a, a
    add a, [hl]
    ld e, a
    ldh a, [hScrollStepY]
    sra a
    inc h
    bit 0, [hl]
    jr z, .L_01_7e91
    or a, a
    jr z, .L_01_7eff
.L_01_7e91:
    ld d, a
    add a, a
    add a, d
    add a, [hl]
    inc a
    ld d, a
    ldh a, [hMapWidthHalf]
    dec a
    cp a, e
    jr c, .L_01_7eff
    ld a, [wMapHeight]
    dec a
    cp a, d
    jr c, .L_01_7eff
    push de
    call HalfCellsToMapAddr
    pop de
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    ldh [$ff91], a
    cp a, $35
    jr nz, .L_01_7f02
    ld a, [$cf4d]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $35
    ret nz
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ldh a, [hScrollStepX]
    sra a
    add a, a
    add a, [hl]
    ld e, a
    ldh a, [hScrollStepY]
    sra a
    inc h
    add a, a
    add a, [hl]
    ld d, a
    dec h
    ld a, [hl]
    ld [hl], e
    inc h
    ld b, [hl]
    ld [hl], d
    ld d, b
    ld e, a
    ld a, [$c92c]
    inc a
    jr nz, .L_01_7eea
    ld a, d
    ld [$c92c], a
    ld a, e
    ld [$c92d], a
.L_01_7eea:
    push de
    call L_01_7e73
    pop de
    push af
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld [hl], e
    inc h
    ld [hl], d
    pop af
    jr nz, .L_01_7eff
    jp L_01_7e73
.L_01_7efe:
    pop hl
.L_01_7eff:
    or a, $ff
    ret
.L_01_7f02:
    cp a, $1f
    jr z, .L_01_7f12
    cp a, $60
    jr z, .L_01_7f12
    cp a, $88
    jr c, .L_01_7eff
    cp a, $8e
    jr nc, .L_01_7eff
.L_01_7f12:
    push hl
    dec d
    push de
    call L_01_7720
    pop de
    jr nz, .L_01_7efe
    dec d
    call L_01_7720
    jr nz, .L_01_7efe
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ldh a, [hScrollStepX]
    sra a
    add a, a
    add a, [hl]
    ld e, a
    ldh a, [hScrollStepY]
    sra a
    inc h
    add a, [hl]
    inc a
    ld d, a
    sfx_near $11
    call HalfCellsToMapAddr
    ld a, [$c92c]
    inc a
    jr z, .L_01_7f4f
    dec a
    ld b, a
    push hl
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld a, [$c92d]
    ld [hl], a
    inc h
    ld [hl], b
    pop hl
.L_01_7f4f:
    ld a, [hl]
    cp a, $d5
    jr c, .L_01_7f83
    cp a, $ef
    jr nc, .L_01_7f83
    ld [$cf4d], a
    pop bc
    push bc
    ld a, [bc]
    cp a, $d5
    jr c, .L_01_7f83
    cp a, $ef
    jr nc, .L_01_7f83
    ldh a, [$ff91]
    call ReplaceMapCell
    ld a, [$cf4d]
    pop hl
    push hl
    call ReplaceMapCell
    pop hl
    ld a, l
    ld [$c25b], a
    ld a, h
    ld [$c25a], a
    ld b, $0b
    call RunGameEvent
    xor a, a
    ret
.L_01_7f83:
    ldh a, [$ff91]
    call ReplaceMapCell
    ld a, [$cf4d]
    pop hl
    call ReplaceMapCell
    xor a, a
    ret
D_01_7f91::
    INCBIN "assets/bank_01/7f91.bin"
