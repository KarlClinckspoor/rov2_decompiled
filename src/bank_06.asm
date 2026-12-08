INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank06", ROMX[$4000], BANK[6]

D_06_4000::
    INCBIN "assets/bank_06/4000.bin"
D_06_4040::
    INCBIN "assets/bank_06/4040.bin"
D_06_4280::
    INCBIN "assets/bank_06/4280.bin"
D_06_4440::
    INCBIN "assets/bank_06/4440.bin"
D_06_5300::
    INCBIN "assets/bank_06/5300.bin"
D_06_59c0::
    INCBIN "assets/bank_06/59c0.bin"
D_06_5a00::
    INCBIN "assets/bank_06/5a00.bin"
D_06_5e00::
    INCBIN "assets/bank_06/5e00.bin"
L_06_6000::
    jp L_06_6307
L_06_6003::
    jp L_06_6255
L_06_6006::
    jp L_06_60a1
L_06_6009::
    call L_06_6012
    call L_06_6012
    call L_06_6012
L_06_6012::
    ld a, [hl]
    or a, a
    jr z, .L_06_601c
    ld a, l
    add a, $08
    ld l, a
    jr L_06_6012
.L_06_601c:
    ld a, [de]
    ld b, a
    inc e
    ld [hl], $50
    inc l
    ld a, c
    ld [hl+], a
    ld [hl], b
    inc l
    inc l
    inc b
    inc b
    ld [hl], $50
    inc l
    add a, $08
    ld [hl+], a
    add a, $08
    ld c, a
    ld [hl], b
    inc l
    inc l
    ret
L_06_6036::
    sub a, $02
    ld e, a
    ld a, [de]
    cp a, $41
    ret c
    cp a, $60
    ret nc
L_06_6040::
    ld c, $08
    xor a, a
.L_06_6043:
    ld [de], a
    inc e
    dec c
    jr nz, .L_06_6043
    ld [hl], a
    ret
L_06_604a::
    ld hl, $c000
    ld bc, $0014
.L_06_6050:
    ld a, [hl]
    or a, a
    jr nz, .L_06_6055
    inc b
.L_06_6055:
    ld a, l
    add a, $08
    ld l, a
    dec c
    jr nz, .L_06_6050
    ld a, b
    ret
L_06_605e::
    call L_00_0174
    call L_00_0231
    cp a, $ff
    jr z, .L_06_606b
    or a, a
    jr nz, L_06_605e
.L_06_606b:
    ld a, [$c217]
    ld c, a
    ld a, $ff
    ld [$c217], a
    call L_00_024d
    cp a, $ff
    jr z, L_06_605e
    or a, a
    jr nz, L_06_605e
    ret
L_06_607f::
    call L_00_0174
    call L_00_0231
    cp a, $ff
    jr z, L_06_607f
    cp a, $04
    ret z
    ld a, [$c217]
    ld c, a
    ld a, $ff
    ld [$c217], a
    call L_00_024d
    cp a, $ff
    jr z, L_06_607f
    cp a, $04
    ret z
    jr L_06_607f
L_06_60a1::
    ldh a, [hLinked]
    or a, a
    jr z, .L_06_60ab
    ld a, [$c252]
    or a, a
    ret nz
.L_06_60ab:
    call WaitVideoIdle
    ld hl, $c6e0
    ld d, $c0
.L_06_60b3:
    ld a, [hl]
    or a, a
    call nz, L_06_6036
    inc l
    jr nz, .L_06_60b3
    ld hl, $d7c6
.L_06_60be:
    ld a, [hl]
    or a, a
    call nz, L_06_6036
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_06_60ca
    inc h
.L_06_60ca:
    cp a, $fc
    jr nz, .L_06_60be
    call L_06_604a
    cp a, $04
    jr nc, .L_06_6109
    ld hl, $d7c6
.L_06_60d8:
    ld a, [hl]
    or a, a
    jr z, .L_06_60e2
    sub a, $02
    ld e, a
    call L_06_6040
.L_06_60e2:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_06_60e9
    inc h
.L_06_60e9:
    cp a, $fc
    jr nz, .L_06_60d8
    call L_06_604a
    cp a, $04
    jr nc, .L_06_6109
    ld hl, $c6e0
    ld d, $c0
.L_06_60f9:
    ld a, [hl]
    or a, a
    jr z, .L_06_6106
    call L_06_6036
    inc b
    ld a, b
    cp a, $04
    jr nc, .L_06_6109
.L_06_6106:
    inc l
    jr nz, .L_06_60f9
.L_06_6109:
    ld de, wTalkBuffer
    ld hl, wSpriteKeys
    ld c, $2f
.L_06_6111:
    ld a, [hl+]
    inc a
    jr nz, .L_06_611f
    ld a, l
    sub a, $81
    ld [de], a
    inc e
    ld a, e
    cp a, $04
    jr z, .L_06_6150
.L_06_611f:
    dec c
    jr nz, .L_06_6111
    ld hl, $c480
    ld c, $2f
    xor a, a
.L_06_6128:
    ld [hl+], a
    dec c
    jr nz, .L_06_6128
    call L_00_0b82
    ld de, wTalkBuffer
    ld hl, $c480
    ld c, $2f
.L_06_6137:
    ld a, [hl+]
    cp a, $7f
    jr z, .L_06_614d
    ld a, l
    sub a, $81
    ld [de], a
    inc e
    push hl
    add a, $80
    ld l, a
    ld [hl], $ff
    pop hl
    ld a, e
    cp a, $04
    jr z, .L_06_6150
.L_06_614d:
    dec c
    jr nz, .L_06_6137
.L_06_6150:
    ld hl, wTalkBuffer
    ld de, D_06_5300
    ld c, $04
.L_06_6158:
    ld a, [hl]
    push hl
    push af
    add a, $80
    ld l, a
    ld h, $c1
    ld [hl], $ff
    pop af
    pop hl
    rlca
    rlca
    cp a, $80
    jr c, .L_06_616c
    add a, $20
.L_06_616c:
    ld [hl], a
    push bc
    push hl
    push de
    ld l, e
    ld h, d
    swap a
    ld e, a
    and a, $0f
    or a, $80
    ld d, a
    ld a, e
    and a, $f0
    ld e, a
    ld bc, $0c01
    call CopyTilesToVram
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_06_618c
    inc d
.L_06_618c:
    pop hl
    pop bc
    inc l
    dec c
    jr nz, .L_06_6158
    ld hl, $c000
    ld c, $30
    ld de, wTalkBuffer
    call L_06_6009
    call RequestOamDma
    ldh a, [hLinked]
    or a, a
    jr nz, .L_06_61b0
    call WaitForButtonPress
.L_06_61a8:
    call ReadJoypad
    or a, a
    jr nz, .L_06_61a8
    jr .L_06_61b9
.L_06_61b0:
    call L_06_605e
    call L_06_607f
    call L_06_605e
.L_06_61b9:
    ld hl, $c000
    ld c, $14
.L_06_61be:
    ld a, [hl]
    cp a, $50
    jr nz, .L_06_61ce
    push hl
    xor a, a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    pop hl
.L_06_61ce:
    ld a, l
    add a, $08
    ld l, a
    dec c
    jr nz, .L_06_61be
    call RequestOamDma
    call WaitVideoIdle
    farcall L_00_0386, 1
    ret
    INCBIN "assets/bank_06/61e0.bin"
L_06_6223::
    ldh a, [rSCY]
    and a, $f0
    ld b, a
    push de
    ld a, e
    rr d
    rra
    rr d
    rra
    pop de
    and a, $f0
    cp a, b
    ret nz
    ld a, $01
    ldh [hOamDmaPending], a
    jr L_06_6223
L_06_623b::
    ldh a, [rSCY]
    add a, $90
    and a, $f0
    ld b, a
    push de
    ld a, e
    rr d
    rra
    rr d
    rra
    pop de
    and a, $f0
    cp a, b
    ret z
    ld a, $01
    ldh [hOamDmaPending], a
    jr L_06_623b
L_06_6255::
    ld a, $81
    ldh [rLCDC], a
    ld hl, D_06_4280
    ld de, $8800
    ld bc, $0c0e
    call CopyTilesToVram
    call L_06_69c4
    xor a, a
    ldh [hScrollStepY], a
    ld a, $e4
    ldh [rBGP], a
    ld hl, $ff80
    di
    ld [hl], $c3
    inc l
    ld [hl], $e0
    inc l
    ld [hl], $61
    ei
    ld hl, D_06_78e2
    ld de, $9a40
    ld c, $02
.L_06_6284:
    call L_06_6223
    ld a, [hl+]
    ldh [hOamDmaPending], a
    or a, a
    jr nz, .L_06_62a2
    xor a, a
    ldh [rBGP], a
    ldh [rSCY], a
    ld hl, $ff80
    di
    ld [hl], $f3
    inc l
    ld [hl], $3e
    inc l
    ld [hl], $c0
    ei
    jp SoundUpdateIfPending
.L_06_62a2:
    cp a, $20
    jr nz, .L_06_62a9
    inc e
    jr .L_06_6284
.L_06_62a9:
    cp a, $ff
    jr nz, .L_06_62bd
    ld b, $20
.L_06_62af:
    ld a, e
    and a, $e0
    add a, c
    add a, b
    ld e, a
    ld a, d
    adc a, $00
    and a, $fb
    ld d, a
    jr .L_06_6284
.L_06_62bd:
    cp a, $fd
    jr nz, .L_06_62c5
    ld b, $40
    jr .L_06_62af
.L_06_62c5:
    cp a, $fe
    jr nz, .L_06_62ce
    call L_06_623b
    jr .L_06_6284
.L_06_62ce:
    bit 7, a
    jr z, .L_06_62dc
    and a, $0f
    ld c, a
    ld a, e
    and a, $e0
    add a, c
    ld e, a
    jr .L_06_6284
.L_06_62dc:
    ld b, $a5
    cp a, $41
    jr z, .L_06_62ee
    cp a, $42
    jr z, .L_06_62ee
    ld b, $3d
    cp a, $5b
    jr c, .L_06_62ee
    ld b, $3b
.L_06_62ee:
    add a, b
    ld b, a
.L_06_62f0:
    ldh a, [rLY]
    cp a, $91
    jr c, .L_06_62ff
    cp a, $9a
    jr nc, .L_06_62ff
    ld a, b
    ld [de], a
    inc e
    jr .L_06_6284
.L_06_62ff:
    call SoundUpdateIfPending
    call WaitForVBlank
    jr .L_06_62f0
L_06_6307::
    ld a, l
    ld hl, D_06_6a2c
    inc a
    jr z, .L_06_632f
    ld hl, D_06_6ca1
    dec a
    jr z, .L_06_632f
    ld hl, D_06_6f07
    dec a
    jr z, .L_06_632f
    ld hl, D_06_70dd
    dec a
    jr z, .L_06_632f
    ld hl, D_06_72d0
    dec a
    jr z, .L_06_632f
    ld hl, D_06_748a
    dec a
    jr z, .L_06_632f
    ld hl, D_06_760a
.L_06_632f:
    push hl
    ld a, $87
    ldh [rLCDC], a
    farcall SoundResetEntry
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
    ldh [rSCY], a
    ldh [rSCX], a
    ld a, $07
    ldh [rWX], a
    ld a, $60
    ldh [rWY], a
    ldh [$ffb3], a
    call L_06_69bd
    ld hl, $9c00
    call WaitForVBlank
    xor a, a
    ld [hl+], a
    ld c, $12
    ld a, $04
.L_06_635a:
    ld [hl+], a
    dec c
    jr nz, .L_06_635a
    ld [hl], $02
    ld a, $05
    ld [$9c20], a
    ld [$9c40], a
    ld [$9c60], a
    ld [$9c80], a
    ld a, $07
    ld [$9c33], a
    ld [$9c53], a
    ld [$9c73], a
    ld [$9c93], a
    ld hl, $9ca0
    ld [hl], $01
    inc l
    dec a
    ld c, $12
.L_06_6385:
    ld [hl+], a
    dec c
    jr nz, .L_06_6385
    ld [hl], $03
    call SoundUpdateIfPending
    call WaitVideoIdle
    call ResetMetatileCache
    call ResetSpritesAndMissiles
    call WaitVideoIdle
    pop de
    ld hl, $c1e0
    ld b, [hl]
    inc h
    ld c, [hl]
    push bc
    ld h, $c4
    ld b, [hl]
    ld hl, $c5e2
    ld c, [hl]
    ld [hl], $00
    push bc
    ld hl, hRandom
    ld b, [hl]
    inc l
    ld c, [hl]
    push bc
    inc l
    ld b, [hl]
    inc l
    ld c, [hl]
    push bc
    ldh a, [hCurObject]
    ld c, a
    ld hl, $c5e1
    ld b, [hl]
    ld [hl], $00
    push bc
    ld h, d
    ld l, e
    sfx $93
    call L_06_6759
    pop bc
    ld a, c
    ldh [hCurObject], a
    ld hl, $c5e1
    ld [hl], b
    ld hl, $ffa2
    pop bc
    ld [hl], c
    dec l
    ld [hl], b
    dec l
    pop bc
    ld [hl], c
    dec l
    ld [hl], b
    pop bc
    ld hl, $c5e2
    ld [hl], c
    ld hl, $c4e0
    ld [hl], b
    ld h, $c1
    pop bc
    ld [hl], b
    inc h
    ld [hl], c
    call L_06_69b2
    call L_06_69c4
    call L_06_69bd
    farcall L_02_4026
    xor a, a
    ldh [rSCY], a
    ldh [rSCX], a
    ldh [rWY], a
    ldh [$ffb3], a
    ld [$cf41], a
    ld a, $97
    ldh [rWX], a
    ld a, $1b
    call RequestVBlankUpdate
    ld a, $e4
    ldh [rBGP], a
    ldh [hOamDmaPending], a
    ld a, $c4
    ldh [rOBP0], a
    xor a, a
    ldh [rOBP1], a
    call EnableLcd
    call ResetMetatileCache
    ld hl, wSpriteKeys
    ld bc, rWAVE
    call FillBytes
    ld a, [$cf46]
    and a, $0c
    cp a, $0c
    jr nz, .L_06_6437
    farcall SoundResetEntry
.L_06_6437:
    ld hl, $de00
    ld bc, rP1
    jp FillBytes
L_06_6440::
    rrca
    rrca
    ld h, a
    and a, $c0
    ld l, a
    ld a, h
    and a, $3f
    add a, $40
    ld h, a
    push hl
    xor a, a
    ldh [rOBP0], a
    call L_06_69c4
    ld a, $07
    call GetMetatileSlotVariantEntry
    ld a, $08
    call GetMetatileSlotVariantEntry
    ld hl, D_06_5a00
    ld de, $9080
    ld bc, $0911
    call CopyTilesToVram
    ld hl, D_06_5e00
    ld de, $8000
    ld bc, $0912
    call CopyTilesToVram
    ld hl, D_06_59c0
    ld de, $8000
    ld bc, $0901
    call CopyTilesToVram
    pop hl
    ld de, $9500
    ld bc, $0c04
    call CopyTilesToVram
    call WaitVideoIdle
    ld de, $9800
    ld hl, D_06_786a
    call L_06_6545
    call WaitVideoIdle
    ld de, $9e80
    call L_06_6545
    call L_06_69b2
    ld l, $00
    ld de, $302c
    ld c, $04
    call L_06_6a0e
    ld de, $303c
    call L_06_6a0e
    ld de, $6027
    call L_06_6a14
    ld de, $6037
    call L_06_6a14
    ld de, $6047
    call L_06_6a14
    ld de, $6057
    call L_06_6a14
    ld de, $6067
    call L_06_6a14
    push hl
    ld de, $3850
    call L_06_6a0e
    ld de, $3870
    call L_06_6a0e
    ld c, $00
    ld de, $3860
    call L_06_6a14
    pop hl
    ld c, $10
.L_06_64e9:
    inc l
    inc l
    inc l
    ld a, $10
    ld [hl+], a
    dec c
    jr nz, .L_06_64e9
    ld a, $e7
    ldh [rLCDC], a
    xor a, a
    ldh [rSCY], a
    ld a, $01
    ldh [hOamDmaPending], a
    call WaitVideoIdle
    ld a, $e4
    ldh [rBGP], a
    ld a, $c4
    ldh [rOBP0], a
    ldh [rOBP1], a
    ld a, $01
    ldh [hScrollStepY], a
    ld a, $24
    ldh [hScrollStepX], a
    ld a, $89
    ldh [$ff91], a
    xor a, a
    ldh [$ff96], a
    ldh [$ffac], a
    ret
L_06_651c::
    ld hl, $2000
.L_06_651f:
    dec hl
    push hl
    pop hl
    ld a, h
    or a, l
    jr nz, .L_06_651f
    call L_06_65a4
    ldh a, [$ff91]
    add a, $fd
    ldh [$ff91], a
    and a, $18
    call z, L_06_65be
    ldh a, [$ff91]
    and a, $20
    call z, L_06_65d0
    ldh a, [$ffac]
    inc a
    ldh [$ffac], a
    rrca
    ret c
    jp L_06_6563
L_06_6545::
    ld c, $06
.L_06_6547:
    ld b, $0a
    push de
.L_06_654a:
    push bc
    ld a, [hl+]
    push hl
    call L_06_69de
    pop hl
    pop bc
    inc e
    inc e
    dec b
    jr nz, .L_06_654a
    pop de
    ld a, e
    add a, $40
    ld e, a
    jr nc, .L_06_655f
    inc d
.L_06_655f:
    dec c
    jr nz, .L_06_6547
    ret
L_06_6563::
    ld hl, D_06_5a00
    ldh a, [hScrollStepY]
    or a, a
    jr z, .L_06_6575
    ld hl, $6280
    cp a, $01
    jr z, .L_06_6575
    ld hl, $6480
.L_06_6575:
    inc a
    cp a, $03
    jr nz, .L_06_657b
    xor a, a
.L_06_657b:
    ldh [hScrollStepY], a
    ld de, $9600
    ldh a, [rSCY]
    or a, a
    jr z, .L_06_6588
    ld de, $9080
.L_06_6588:
    ld bc, $0908
    call CopyTilesToVram
    ldh a, [rSCY]
    or a, a
    jr nz, .L_06_659c
    ld a, $8f
    ldh [rLCDC], a
    ld a, $a0
    ldh [rSCY], a
    ret
.L_06_659c:
    ld a, $e7
    ldh [rLCDC], a
    xor a, a
    ldh [rSCY], a
    ret
L_06_65a4::
    ret
    INCBIN "assets/bank_06/65a5.bin"
L_06_65be::
    ld hl, $c000
    ld e, $0c
.L_06_65c3:
    ld a, [hl]
    xor a, $02
    ld [hl+], a
    inc l
    inc l
    inc l
    dec e
    jr nz, .L_06_65c3
    ldh [hOamDmaPending], a
    ret
L_06_65d0::
    ld d, $ff
    ldh a, [$ff96]
    bit 3, a
    jr z, .L_06_65da
    ld d, $01
.L_06_65da:
    inc a
    and a, $0f
    ldh [$ff96], a
    ld hl, $c031
    ld e, $0a
.L_06_65e4:
    ld a, [hl]
    add a, d
    ld [hl+], a
    inc l
    inc l
    inc l
    dec e
    jr nz, .L_06_65e4
    ldh [hOamDmaPending], a
    ret
L_06_65f0::
    ld a, [wCurArea]
    cp a, $fc
    jr z, .L_06_65ff
    cp a, $fd
    jp z, L_06_651c
    jp L_00_0a58
.L_06_65ff:
    ld hl, $0f00
.L_06_6602:
    dec hl
    ld a, l
    or a, h
    jr nz, .L_06_6602
    ret
L_06_6608::
    ldh a, [hLinked]
    or a, a
    jp z, ReadJoypad
    ld a, [$cf45]
    or a, a
    jp z, ReadJoypad
    call L_00_0231
    ld b, a
    push bc
    ld a, [$c217]
    ld c, a
    ld a, $ff
    ld [$c217], a
    call L_00_024d
    pop bc
    or a, b
    cp a, $ff
    ret nz
    xor a, a
    ret
L_06_662d::
    ld c, a
    ld a, [$cf37]
    ld e, a
    ld d, $9c
    ld a, c
.L_06_6635:
    cp a, $20
    jr z, .L_06_6693
    cp a, $26
    jr nz, .L_06_6644
    ld a, [hl+]
    ld [$cf37], a
    ld e, a
    jr .L_06_6694
.L_06_6644:
    cp a, $24
    jr nz, .L_06_6653
    ld a, [$cf37]
    add a, $20
    ld [$cf37], a
    ld e, a
    jr .L_06_6694
.L_06_6653:
    ld c, $a5
    cp a, $41
    jr z, .L_06_6683
    cp a, $42
    jr z, .L_06_6683
    ld c, $3f
    cp a, $61
    jr nc, .L_06_6683
    ld c, $3d
    cp a, $43
    jr nc, .L_06_6683
    ld c, $7a
    cp a, $21
    jr z, .L_06_6683
    ld c, $94
    cp a, $27
    jr z, .L_06_6683
    ld c, $6e
    cp a, $2c
    jr z, .L_06_6683
    ld c, $6a
    cp a, $2e
    jr z, .L_06_6683
    ld c, $5a
.L_06_6683:
    add a, c
    ld c, a
    ldh a, [rLY]
    cp a, $91
    jr nc, .L_06_6691
    call SoundUpdateIfPending
    call WaitForVBlank
.L_06_6691:
    ld a, c
    ld [de], a
.L_06_6693:
    inc e
.L_06_6694:
    ld a, [hl+]
    or a, a
    jr nz, .L_06_6635
    ld a, $e7
    ldh [rLCDC], a
    ld a, $e4
    ldh [rBGP], a
    call SoundUpdateIfPending
    push hl
    ld c, $a0
    ld a, [wCurArea]
    cp a, $fd
    jr nz, .L_06_66af
    ld c, $32
.L_06_66af:
    ld a, e
    and a, $f0
    cp a, $80
    jr nz, .L_06_66ba
    ld a, c
    add a, $19
    ld c, a
.L_06_66ba:
    ld a, [$cf36]
    or a, a
    jr z, .L_06_66c5
    ld c, a
    xor a, a
    ld [$cf36], a
.L_06_66c5:
    push bc
    call L_06_65f0
    call L_06_6608
    pop bc
    and a, $0c
    cp a, $0c
    jr z, .L_06_66d6
    dec c
    jr nz, .L_06_66c5
.L_06_66d6:
    pop hl
    ret
L_06_66d8::
    call ResetMetatileCache
    call ResetSpritesAndMissiles
    call L_06_69b2
    ld a, $01
    ldh [hOamDmaPending], a
    call WaitVideoIdle
    ld hl, wSpriteKeys
    ld bc, rWAVE
    call FillBytes
    ld hl, $de00
    ld bc, rP1
    jp FillBytes
L_06_66fa::
    push af
    call L_06_66d8
    pop af
    push af
    call EnterAreaKeepBank
    pop af
    cp a, $ae
    jr z, .L_06_6718
    cp a, $ab
    jr z, .L_06_6718
    cp a, $8b
    jr z, .L_06_6718
    cp a, $8c
    jr z, .L_06_6718
    cp a, $6c
    jr nz, .L_06_671e
.L_06_6718:
    ldh a, [$ffb4]
    or a, $10
    ldh [$ffb4], a
.L_06_671e:
    ld a, $07
    call GetMetatileSlotVariantEntry
    ld a, $08
    call GetMetatileSlotVariantEntry
    ldh a, [rSCX]
    ldh [hScrollX], a
    ldh a, [rSCY]
    ldh [hScrollY], a
    farcall RedrawScreenEntry, 1
    ld hl, $c4e0
    ld [hl], $66
    ld h, $c6
    ld a, [hl]
    ld [hl], $00
    jp ClearObjectOam
L_06_6741::
    ld hl, D_06_4280
    ld de, $8800
    ld bc, $0c07
    call CopyTilesToVram
    ld hl, D_06_4440
    ld de, $8a00
    ld bc, $0c07
    jp CopyTilesToVram
L_06_6759::
    push hl
    call L_06_69f6
    call L_06_6741
    call L_06_69c4
    xor a, a
    ldh [rOBP0], a
    ldh [rBGP], a
    ld a, $26
    ld [$cf37], a
    ld a, $fc
    ld [wCurArea], a
    ldh a, [hAreaFlags]
    and a, $7f
    ldh [hAreaFlags], a
    pop hl
.L_06_6779:
    ld a, [hl+]
    or a, a
    ret z
    cp a, $20
    jr c, .L_06_6785
    call L_06_662d
    jr .L_06_6779
.L_06_6785:
    cp a, $01
    jr nz, .L_06_67a9
    ld a, $87
    ldh [rLCDC], a
    ld a, [hl+]
    push hl
.L_06_678f:
    push af
    call L_00_0a58
    call L_06_6608
    ld [$cf46], a
    and a, $0c
    cp a, $0c
    jr nz, .L_06_67a2
    pop af
    pop hl
    ret
.L_06_67a2:
    pop af
    dec a
    jr nz, .L_06_678f
    pop hl
    jr .L_06_6779
.L_06_67a9:
    cp a, $02
    jr nz, .L_06_67fe
    ld c, [hl]
    inc hl
    push hl
    call WaitVideoIdle
    ld a, $01
    ld [$c226], a
    push bc
    ld b, $04
.L_06_67bb:
    push bc
    ld a, c
    call GetMetatileSlotVariantEntry
    pop bc
    inc c
    dec b
    jr nz, .L_06_67bb
    pop bc
    ld a, c
    push af
    call GetMetatileSlotVariantEntry
    ld de, $9c21
    call L_06_69de
    pop af
    inc a
    push af
    call GetMetatileSlotVariantEntry
    ld de, $9c23
    call L_06_69de
    pop af
    inc a
    push af
    call GetMetatileSlotVariantEntry
    ld de, $9c61
    call L_06_69de
    pop af
    inc a
    call GetMetatileSlotVariantEntry
    ld de, $9c63
    call L_06_69de
    call WaitVideoIdle
    xor a, a
    ld [$c226], a
    pop hl
    jr .L_06_6825
.L_06_67fe:
    cp a, $03
    jr nz, .L_06_6828
    push hl
    ld hl, $9c25
    ld b, $04
    call WaitForVBlank
.L_06_680b:
    ld c, $0e
    push hl
    ld a, $ef
.L_06_6810:
    ld [hl+], a
    dec c
    jr nz, .L_06_6810
    pop hl
    ld a, l
    add a, $20
    ld l, a
    dec b
    jr nz, .L_06_680b
    call SoundUpdateIfPending
    pop hl
    ld a, $26
    ld [$cf37], a
.L_06_6825:
    jp .L_06_6779
.L_06_6828:
    cp a, $04
    jr nz, .L_06_6851
    push hl
    ld hl, $9c21
    call WaitForVBlank
    ld a, $ef
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    ld l, $41
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    ld l, $61
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    ld l, $81
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    call SoundUpdateIfPending
    pop hl
    jr .L_06_6825
.L_06_6851:
    cp a, $05
    jr nz, .L_06_6874
    push hl
    ld l, [hl]
    ld h, $ce
    set 0, [hl]
    ld h, $cf
    ld [hl], $00
    ld h, $cd
    ld a, [hl]
    dec a
    ld c, $03
    call GetActorRecordAddr
    ld h, $06
    call L_00_09f0
    ld h, $c8
    ld [hl], d
    pop hl
    inc hl
    jr .L_06_6825
.L_06_6874:
    cp a, $06
    jr nz, .L_06_689d
    ld a, $87
    ldh [rLCDC], a
    ld a, [hl+]
    ld e, a
    ld d, $c8
.L_06_6880:
    ld a, [de]
    cp a, $ff
    jr z, .L_06_6825
    cp a, $fe
    jr z, .L_06_6825
    push hl
    push de
    call L_00_0a58
    call L_06_6608
    pop de
    pop hl
    ld [$cf46], a
    and a, $0c
    cp a, $0c
    jr nz, .L_06_6880
    ret
.L_06_689d:
    cp a, $07
    jr nz, .L_06_68b1
    push hl
    ld l, [hl]
    ld h, $cc
    ld a, [hl]
    or a, a
    jr z, .L_06_68ad
    farcall RemoveObject, 1
.L_06_68ad:
    pop hl
    inc hl
    jr .L_06_68ec
.L_06_68b1:
    cp a, $08
    jr nz, .L_06_68e0
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
    ld a, $87
    ldh [rLCDC], a
    ld a, [hl+]
    ldh [rSCX], a
    ldh [hScrollX], a
    ld [$cf41], a
    ld a, [hl+]
    ld e, a
    ld a, [hl+]
    ld d, a
    ld a, [hl+]
    push hl
    ld hl, $c1e0
    ld [hl], e
    inc h
    ld [hl], d
    call L_06_66fa
    pop hl
    ld a, $e4
    ldh [rBGP], a
    ld a, $c4
    ldh [rOBP0], a
    jr .L_06_68ec
.L_06_68e0:
    cp a, $09
    jr nz, .L_06_68ef
    ld a, [hl+]
    push hl
    ld l, a
    farcall RunGameEventL, 1
    pop hl
.L_06_68ec:
    jp .L_06_6779
.L_06_68ef:
    cp a, $0a
    jr nz, .L_06_6900
    ld a, [hl+]
    push hl
    call L_06_6440
    ld a, $fd
    ld [wCurArea], a
    pop hl
    jr .L_06_68ec
.L_06_6900:
    cp a, $0b
    jr nz, .L_06_690e
    push hl
    call L_06_69c4
    xor a, a
    ldh [rOBP0], a
    pop hl
    jr .L_06_68ec
.L_06_690e:
    cp a, $0c
    jr nz, .L_06_691c
    ld a, $fd
    ld [wCurArea], a
    ld [wPrevArea], a
    jr .L_06_68ec
.L_06_691c:
    cp a, $0d
    jr nz, .L_06_6938
    ld a, [hl+]
    ld e, a
    ld a, [hl+]
    ld b, a
    and a, $fe
    ld d, $c8
    ld [de], a
    ld a, b
    swap a
    and a, $10
    ld b, a
    ld d, $cb
    ld a, [de]
    and a, $ef
    or a, b
    ld [de], a
    jr .L_06_68ec
.L_06_6938:
    cp a, $0e
    jr nz, .L_06_6953
    push hl
    ld c, $25
    ld hl, $c22b
.L_06_6942:
    ld a, [hl]
    or a, a
    jr z, .L_06_694c
    xor a, a
    ld [hl], a
    dec a
    dec h
    ld [hl], a
    inc h
.L_06_694c:
    inc l
    dec c
    jr nz, .L_06_6942
    pop hl
    jr .L_06_68ec
.L_06_6953:
    cp a, $0f
    jr nz, .L_06_6970
    push hl
    call L_06_66d8
    ld a, $07
    call GetMetatileSlotVariantEntry
    ld a, $08
    call GetMetatileSlotVariantEntry
    call L_06_69b2
    ld a, $01
    ldh [hOamDmaPending], a
    pop hl
.L_06_696d:
    jp .L_06_6779
.L_06_6970:
    cp a, $10
    jr nz, .L_06_697c
    push hl
    farcall SoundFadeOutIfPlayingEntry
    pop hl
    jr .L_06_696d
.L_06_697c:
    cp a, $11
    jr nz, .L_06_6986
    ld a, [hl+]
    ld [$cf36], a
    jr .L_06_696d
.L_06_6986:
    cp a, $12
    jr nz, .L_06_6991
    push hl
    call L_06_6741
    pop hl
    jr .L_06_696d
.L_06_6991:
    cp a, $13
    jr nz, .L_06_69ac
    ld a, [hl+]
    ld e, a
    ld d, $c4
    ld a, [$d619]
    cp a, $0b
    jr nz, .L_06_69a2
    ld a, $01
.L_06_69a2:
    ld c, a
    rlca
    rlca
    rlca
    add a, c
    add a, $40
    ld [de], a
    jr .L_06_696d
.L_06_69ac:
    call WaitForButtonPress
    jp L_00_0538
L_06_69b2::
    ld hl, $c000
    ld c, $a0
    xor a, a
.L_06_69b8:
    ld [hl+], a
    dec c
    jr nz, .L_06_69b8
    ret
L_06_69bd::
    ld d, $ef
    ld hl, $9c00
    jr L_06_69c9
L_06_69c4::
    ld d, $ef
    ld hl, $9800
L_06_69c9::
    ld c, $04
.L_06_69cb:
    call WaitForVBlank
    ld a, d
.L_06_69cf:
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    inc l
    jr nz, .L_06_69cf
    call SoundUpdateIfPending
    inc h
    dec c
    jr nz, .L_06_69cb
    ret
L_06_69de::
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
    jr z, .L_06_69f2
    dec a
.L_06_69f2:
    ldh [hBgQueueWrite], a
    ei
    ret
L_06_69f6::
    ld hl, D_06_4000
    ld de, $8dc0
    ld bc, $0c01
    call CopyTilesToVram
    ld hl, D_06_4040
    ld de, $8e00
    ld bc, $0c06
    jp CopyTilesToVram
L_06_6a0e::
    call L_06_6a14
    call L_06_6a14
L_06_6a14::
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
D_06_6a2c::
    INCBIN "assets/bank_06/6a2c.bin"
D_06_6ca1::
    INCBIN "assets/bank_06/6ca1.bin"
D_06_6f07::
    INCBIN "assets/bank_06/6f07.bin"
D_06_70dd::
    INCBIN "assets/bank_06/70dd.bin"
D_06_72d0::
    INCBIN "assets/bank_06/72d0.bin"
D_06_748a::
    INCBIN "assets/bank_06/748a.bin"
D_06_760a::
    INCBIN "assets/bank_06/760a.bin"
D_06_786a::
    INCBIN "assets/bank_06/786a.bin"
D_06_78e2::
    INCBIN "assets/bank_06/78e2.bin"
