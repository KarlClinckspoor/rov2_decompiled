INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank00", ROM0[$0000]

RstReset::  ; rst $00: clear hFF93 and restart at $0150 (soft reset)
    xor a, a
    ldh [hLinked], a
    jp EntryTable
    INCBIN "assets/bank_00/0006.bin"
RstBankSwitch::  ; rst $08: map bank A (kept in hCurBank)
    ldh [hCurBank], a
    ld [rROMB], a
    ret
    INCBIN "assets/bank_00/000e.bin"
RstFarCall::  ; rst $10: far call; jp FarCall
    jp FarCall
    INCBIN "assets/bank_00/0013.bin"
RstSound::  ; rst $18: jr PlaySound
    jr PlaySound
    INCBIN "assets/bank_00/001a.bin"
RstSoundNear::  ; rst $20: jp PlaySoundNear
    jp PlaySoundNear
    INCBIN "assets/bank_00/0023.bin"
Rst28::  ; rst $28: jp L_00_00a5 (L xor 1 when wFlagC213 bit 0 is clear and L < $e2)
    jp SwapPlayerSlot
    INCBIN "assets/bank_00/002b.bin"
VBlankVector::  ; jp VBlankHandler
    jp VBlankHandler
    INCBIN "assets/bank_00/0043.bin"
StatVector::  ; jp StatHandler
    jp StatHandler
    INCBIN "assets/bank_00/004b.bin"
TimerVector::  ; reti: the timer interrupt is not used
    reti
    INCBIN "assets/bank_00/0051.bin"
SerialVector::  ; jp to code in WRAM ($c210)
    jp $c210
    INCBIN "assets/bank_00/005b.bin"
JoypadVector::  ; reti: the joypad interrupt is not used
    reti
PlaySound::  ; rst $18 body: L = the inline byte; call bank 4's entry 1 (4:$4003); keeps HL DE BC and the bank
    push hl
    push de
    push bc
    di
    add sp, 6
    pop hl
    ld a, [hl+]
    push hl
    add sp, -6
    ei
    ld l, a
CallSoundDriver::  ; common tail of PlaySound/PlaySoundNear: map bank 4 and call its entry 1 (4:$4003) with L = sound id
    ldh a, [hCurBank]
    push af
    ld a, $04
    rst $08
    call SoundPlayIfIdleEntry
    pop af
    rst $08
PopRegsReturn::  ; pop BC DE HL and return (shared exit of the sound helpers)
    pop bc
    pop de
    pop hl
    ret
PlaySoundNearA::  ; as PlaySoundNear but the sound id is in A (no inline byte); used by event code
    push hl
    push de
    push bc
    jr PlaySoundNear.checkNear
PlaySoundNear::  ; rst $20 body: L = the inline byte; as PlaySound but only when DE's position is near the player
    push hl
    push de
    push bc
    di
    add sp, 6
    pop hl
    ld a, [hl+]
    push hl
    add sp, -6
    ei
.checkNear:  ; within PlaySoundNear: range check of DE against the player; also entered from PlaySoundNearA
    ld l, a
    ld a, [$c1e0]
    sub a, e
    add a, $0b
    cp a, $16
    jr nc, PopRegsReturn
    ld a, [$c2e0]
    sub a, d
    add a, $0b
    cp a, $16
    jr nc, PopRegsReturn
    jr CallSoundDriver
SwapPlayerSlot::  ; body of rst $28: L xor 1 (player slot $e0 <-> $e1) when wFlagC213 bit 0 is clear and L < $e2; used to visit the two players in either order
    ld a, [$c213]
    rrca
    ret c
    ld a, l
    cp a, $e2
    ret nc
    xor a, $01
    ld l, a
    ret
    INCBIN "assets/bank_00/00b2.bin"
Entry::  ; nop; jp $0150 (then Start)
    nop
    jp EntryTable
    INCBIN "assets/bank_00/0104.bin"
EntryTable::  ; 13 jumps: entry points of bank 0
    jp Start
GetMetatileSlotVariantEntry::  ; entry-table stub: jp GetMetatileSlotVariant
    jp GetMetatileSlotVariant
GetSpriteTileSlotEntry::  ; entry-table stub: jp GetSpriteTileSlot
    jp GetSpriteTileSlot
RedrawScreenEntry::  ; entry-table stub: jp RedrawScreen
    jp RedrawScreen
GetMetatileSlotEntry::  ; entry-table stub: jp GetMetatileSlot
    jp GetMetatileSlot
StartObjectMoveEntry::  ; entry-table stub: jp StartObjectMove
    jp StartObjectMove
FireWeaponIfStillEntry::  ; entry-table stub: jp FireWeaponIfStill (bank 1 actors fire a missile; B = weapon kind
    jp FireWeaponIfStill
DamageObjectEntry::  ; entry-table stub: jp DamageObject
    jp DamageObject
IsBlockedEntry::  ; entry-table stub: jp IsBlocked
    jp IsBlocked
RollLootDropEntry::  ; entry-table stub: jp RollLootDrop
    jp RollLootDrop
DestroyObjectEntry::  ; entry-table stub: jp DestroyObject
    jp DestroyObject
RunEventRecordsEntry::  ; entry-table stub: jp RunEventRecords
    jp RunEventRecords
WaitFrameAndLinkExchangeEntry::  ; entry-table stub: jp WaitFrameAndLinkExchange
    jp WaitFrameAndLinkExchange
ReadJoypad::  ; buttons held to hHeld ($ff8c) and new presses to hPressed ($ff8d) (as RoV1's); skipped when $c260 is set
    ld a, [$c260]
    or a, a
    ld a, $00
    jr nz, .L_00_01a1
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
.L_00_01a1:
    ld c, a
    ldh a, [hHeld]
    xor a, c
    and a, c
    ldh [hPressed], a
    ld a, $30
    ldh [rP1], a
    ld a, [$c258]
    cpl
    and a, c
    ldh [hHeld], a
    ld a, [$c258]
    and a, c
    jr nz, .L_00_01bc
    ld [$c258], a
.L_00_01bc:
    ldh a, [hHeld]
    ld c, a
    and a, $07
    cp a, $07
    ldh a, [hLinked]
    or a, a
    ld a, c
    ret z
    ld a, [$cf45]
    or a, a
    ld a, c
    ret z
    ld a, [$c25f]
    or a, a
    ld a, $85
    jr nz, .storePad
    ld a, [$c27f]
    or a, a
    jr z, .L_00_01eb
    xor a, a
    ld [$c27f], a
    ld a, [$c27e]
    and a, $03
    or a, $38
    or a, $80
    jr .storePad
.L_00_01eb:
    ld a, c
    ld b, $01
    rlca
    jr c, .L_00_01ff
    inc b
    rlca
    jr c, .L_00_01ff
    inc b
    rlca
    jr c, .L_00_01ff
    inc b
    rlca
    jr c, .L_00_01ff
    ld b, $00
.L_00_01ff:
    ld a, c
    and a, $03
    bit 3, c
    jr z, .horizontalBits
    ld a, $04
.horizontalBits::  ; in ReadJoypad: second half of the direction combining
    bit 2, c
    jr z, .L_00_0213
    cp a, $04
    ld a, $05
    jr nz, .L_00_0213
    inc a
.L_00_0213:
    rlca
    rlca
    rlca
    or a, b
    or a, $80
    ld b, a
    ld a, [$c218]
    cp a, $86
    ret z
    ld a, b
    and a, $38
    cp a, $20
    jr nz, .L_00_022c
    ld a, b
    and a, $f8
    jr .storePad
.L_00_022c:
    ld a, b
.storePad:  ; exit of ReadJoypad: store the pad byte at $c218
    ld [$c218], a
    ret
LinkDecodeReceivedInput::  ; link play: takes the byte received by serial ($c216)
    ld a, [$c216]
    ld c, a
    ld a, $ff
    ld [$c216], a
    ld a, c
    and a, $ef
    cp a, $06
    jr nz, .L_00_0243
    xor a, a
    ret
.L_00_0243:
    cp a, $05
    jr nz, LinkDecodePadByte
    ld a, $ff
    ld [$c25f], a
    ret
LinkDecodePadByte::  ; C = received link input byte: A = pad code (bits 0-1 direction
    ld a, c
    and a, $3f
    cp a, $3f
    jr nz, .L_00_0257
    ld a, $ff
    ret
.L_00_0257:
    ld b, $00
    and a, $07
    or a, a
    jr z, .L_00_026b
    cp a, $06
    jr nz, .L_00_0264
    xor a, a
    ret
.L_00_0264:
    ld b, $01
.L_00_0266:
    rrc b
    dec a
    jr nz, .L_00_0266
.L_00_026b:
    ld a, c
    rrca
    rrca
    rrca
    bit 5, c
    jr nz, .L_00_0277
    and a, $03
    jr .L_00_028b
.L_00_0277:
    and a, $07
    cp a, $06
    jr nz, .L_00_0281
    ld a, $0c
    jr .L_00_028b
.L_00_0281:
    cp a, $04
    jr nz, .L_00_0289
    ld a, $08
    jr .L_00_028b
.L_00_0289:
    ld a, $04
.L_00_028b:
    or a, b
    ret
WaitForVBlank::  ; wait for the start of VBlank (LY $91-$93) running the sound update meanwhile; returns at once when the LCD is off
    ldh a, [rLCDC]
    or a, a
    ret z
.L_00_0291:
    ld a, [wSoundExtraTicks]
    or a, a
    jr nz, .L_00_0291
    push bc
    call WaitVideoIdle
    pop bc
    ld a, [wSoundExtraTicks]
    or a, $80
    ld [wSoundExtraTicks], a
.L_00_02a4:
    ldh a, [rLY]
    sub a, $91
    cp a, $03
    jr c, .L_00_02bc
    ldh a, [rLY]
    cp a, $87
    jr nc, .L_00_02a4
    ld a, [wSoundExtraTicks]
    and a, $7f
    call nz, CallSoundUpdate
    jr .L_00_02a4
.L_00_02bc:
    ld a, [wSoundExtraTicks]
    and a, $7f
    ld [wSoundExtraTicks], a
    ret
WaitForButtonPress::  ; wait until no button is held
    call ReadJoypad
    or a, a
    jr nz, WaitForButtonPress
.L_00_02cb:
    call ReadJoypad
    or a, a
    jr z, .L_00_02cb
    ret
EnableLcd::  ; LCDC = $e7: LCD
    ld a, $e7
    ldh [rLCDC], a
    ret
ClearPages::  ; zero B whole pages (256 bytes each) from HL (L must be 0)
    ld c, $00
FillPages::  ; fill B whole pages from HL with C (L must be 0)
    ld a, c
.L_00_02da:
    ld [hl], a
    inc l
    jr nz, .L_00_02da
    inc h
    dec b
    jr nz, .L_00_02da
    ret
FarCall::  ; rst $10 body: (target, bank) from the 3 bytes after the rst; patches the jp at $c220 and calls it
    ld a, h
    ldh [$ff94], a
    ld a, l
    ldh [$ff95], a
    pop hl
    ldh a, [hCurBank]
    ld b, a
    ld a, [hl+]
    ld [$c221], a
    ld a, [hl+]
    ld [$c222], a
    ld a, [hl+]
    push hl
    ld hl, FarCallReturn
    push bc
    push hl
    rst $08
    ldh a, [$ff94]
    ld h, a
    ldh a, [$ff95]
    ld l, a
    jp $c220
FarCallReturn::  ; map the caller's bank again (pushed by FarCall) and return
    pop bc
    ld a, b
    rst $08
    ret
CopyBytesA::  ; copy A bytes from HL to DE
    ld b, $00
    ld c, a
CopyBytes::  ; copy BC bytes from HL to DE
    ld a, [hl+]
    ld [de], a
    inc de
    dec bc
    ld a, b
    or a, c
    jr nz, CopyBytes
    ret
FillBytes::  ; fill C bytes at HL with B
    ld a, b
.L_00_0317:
    ld [hl+], a
    dec c
    jr nz, .L_00_0317
    ret
FarCopyBytes::  ; copy BC bytes from HL to DE with bank A mapped
    push af
    ldh a, [hCurBank]
    ldh [hScrollStepY], a
    pop af
    rst $08
    call CopyBytes
    ldh a, [hScrollStepY]
    rst $08
    ret
ResolveEventCell::  ; A = cell value: event cells $d5-$ee are replaced by their disguise (list 4 at $c540
    cp a, $ef
    ret nc
    push de
    sub a, $95
    ld e, a
    ld d, $c5
    ld a, [de]
    pop de
    ret
WaitVideoIdle::  ; spin until no metatile load ($c200)
    ld a, [wMetatileCount]
    or a, a
    jr nz, WaitVideoIdle
    ldh a, [hBgQueueRead]
    ld b, a
    ldh a, [hBgQueueWrite]
    cp a, b
    jr nz, WaitVideoIdle
    ldh a, [hOamDmaPending]
    or a, a
    jr nz, WaitVideoIdle
    ld a, [$c20e]
    or a, a
    jr nz, WaitVideoIdle
    ret
ResetMetatileCache::  ; empty the metatile cache: keys $c128 (40 slots) = $ff
    ld hl, wMetatileKeys
    ld bc, $ff28
    call FillBytes
    ld hl, $c228
    ld bc, $0028
    jp FillBytes
ResetSpritesAndMissiles::  ; clear the sprite-index page $c6xx
    xor a, a
    ld hl, $c6e0
.L_00_0366:
    ld [hl], a
    inc l
    jr nz, .L_00_0366
    ld hl, $d7c6
.L_00_036d:
    xor a, a
    ld [hl], a
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_00_0376
    inc h
.L_00_0376:
    cp a, $fc
    jr nz, .L_00_036d
    ld hl, $c000
    ld bc, $00a0
    call FillBytes
    jp RequestOamDma
EnsurePlayerSprite::  ; if player 1 has no OAM pair ($c6e0 = 0) and $c21d is not $e0: allocate one and write it at the fixed screen position (y $50
    ld hl, $c6e0
    ld a, [hl]
    or a, a
    ret nz
    ld a, [$c21d]
    cp a, $e0
    ret z
    call FindFreeOamPairEntry
    ld [hl], a
    sub a, $02
    ld l, a
    ld h, $c0
    ld a, [$c4e0]
    call GetSpriteTileSlot
    ld b, a
    ld a, $50
    ld [hl+], a
    ld a, $48
    ld [hl+], a
    ld a, b
    ld [hl+], a
    inc l
    ld a, $50
    ld [hl+], a
    ld [hl+], a
    ld a, b
    add a, $02
    ld [hl+], a
    ldh [hOamDmaPending], a
    ret
RequestVBlankUpdate::  ; OR A into hFF9A
    ld b, a
    di
    ldh a, [hVBlankWork]
    or a, b
    ldh [hVBlankWork], a
    ei
    ret
ChecksumBlock::  ; B = rotate-and-xor checksum of the $bf bytes at HL (link transfer buffer)
    ld bc, $00bf
.L_00_03c2:
    ld a, [hl+]
    rlc b
    xor a, b
    ld b, a
    dec c
    jr nz, .L_00_03c2
    ld a, b
    ret
NextBgCellInRow::  ; L + 1 within a 16-cell BG row (wraps from column 15 to column 0 of the same row)
    ld a, l
    and a, $0f
    cp a, $0f
    jr nz, .L_00_03d7
    ld a, l
    sub a, $10
    ld l, a
.L_00_03d7:
    inc l
    ret
GetBgCellIndexHere::  ; as GetBgCellIndex with the scroll position itself (BC = 0)
    ld bc, $0000
GetBgCellIndex::  ; L = BG metatile index (row in the high nibble
    ldh a, [hScrollY]
    add a, b
    and a, $f0
    ld l, a
    ldh a, [hScrollX]
    add a, c
    swap a
    and a, $0f
    add a, l
    ld l, a
    ret
HalfCellsToMapAddrAligned::  ; as HalfCellsToMapAddr and set wC257 = 1 when E and D are both even (standing exactly on a cell)
    ld a, e
    or a, d
    and a, $01
    xor a, $01
    ld [$c257], a
    jr HalfCellsToMapAddr
GetPlayerMapAddr::  ; HL = wMap address of the cell under the player (slot $e0); overworld positions made section-local first
    ld hl, $c1e0
    ld e, [hl]
    inc h
    ld d, [hl]
    call GlobalToSectionHalfCells
HalfCellsToMapAddr::  ; HL = wMap address of the cell holding half-cell (E = x
    srl e
    ldh a, [hMapWidthHalf]
    ld c, a
    ld a, d
    srl a
    swap a
    bit 6, c
    jr z, .L_00_040f
    rlca
.L_00_040f:
    ld d, a
    and a, $03
    add a, $d0
    ld h, a
    ld a, d
    and a, $f0
    add a, e
    ld l, a
    ret
ResolveEventCell8::  ; A = event cell $d5-$dc: the disguise from the 8-byte copy at $cf38 (FORMATS 3)
    push de
    sub a, $9d
    ld e, a
    ld d, $cf
    ld a, [de]
    pop de
    ret
ReplaceMapCell::  ; store cell A at wMap address HL and
    ld [hl], a
    ldh [$ffb2], a
    ld [$cf44], a
    cp a, $d5
    jr c, .L_00_043a
    cp a, $dd
    jr nc, .L_00_0437
    call ResolveEventCell8
    jr .L_00_043a
.L_00_0437:
    call ResolveEventCell
.L_00_043a:
    ld d, a
    ld a, [wPanelFlags]
    and a, $a1
    ret nz
    ldh a, [hAreaFlags]
    and a, $20
    jr nz, .L_00_0466
    ld a, l
    and a, $07
    ld e, a
    ld a, l
    ld b, h
    rrc b
    rra
    rrc b
    rra
    rra
    and a, $7f
    ld c, a
    ld b, $d7
    ld a, $80
    inc e
.L_00_045c:
    dec e
    jr z, .L_00_0462
    rrca
    jr .L_00_045c
.L_00_0462:
    ld e, a
    ld a, [bc]
    and a, e
    ret nz
.L_00_0466:
    ldh a, [hMapWidthHalf]
    ld b, a
    rrca
    dec a
    and a, l
    rlca
    ld c, a
    ld a, [$c1e0]
    and a, $fe
    sub a, c
    ld e, a
    add a, $0a
    bit 7, a
    ret nz
    cp a, $14
    ret nc
    ld a, l
    and a, $f0
    swap a
    ld l, a
    ld a, h
    swap a
    and a, $30
    or a, l
    bit 6, b
    jr z, .L_00_048f
    srl a
.L_00_048f:
    rlca
    ld b, a
    ld a, [$c2e0]
    and a, $fe
    sub a, b
    ld h, a
    add a, $0a
    bit 7, a
    ret nz
    cp a, $14
    ret nc
    ld a, h
    sra a
    cpl
    inc a
    swap a
    and a, $f0
    add a, $40
    ld b, a
    ld a, e
    sra a
    cpl
    inc a
    swap a
    and a, $f0
    add a, $40
    ld c, a
    ld a, [$c3e0]
    ld h, a
    and a, $f0
    jr z, .L_00_04cf
    and a, $70
    swap a
    rlca
    ld l, a
    ld a, $08
    sub a, l
    bit 7, h
    jr nz, .L_00_04cf
    cpl
    inc a
.L_00_04cf:
    add a, b
    ld b, a
    ld a, h
    and a, $0f
    jr z, .L_00_04e3
    and a, $07
    rlca
    ld l, a
    ld a, $08
    sub a, l
    bit 3, h
    jr nz, .L_00_04e3
    cpl
    inc a
.L_00_04e3:
    add a, c
    ld c, a
    call GetBgCellIndex
    ld h, $de
    ld a, d
    call GetMetatileSlot
    cp a, [hl]
    ret z
    ld [hl], a
    jp QueueBgCellDraw
SetChampionSprite::  ; A = champion id ($d619): store sprite 9 * A + $40 in [HL] (the player's object sprite
    ld c, a
    rlca
    rlca
    rlca
    add a, c
    add a, $40
    ld [hl], a
    ret
NextRandom::  ; advance the 32-bit shift-register generator at $ff9f-$ffa2 (xor $0db48bb4 when a 1 is shifted out); A = low byte before the step
    push hl
    push bc
    ld c, $9f
    ldh a, [c]
    push af
    ld l, a
    inc c
    ldh a, [c]
    ld h, a
    inc c
    ldh a, [c]
    ld b, a
    inc c
    ldh a, [c]
    ld c, a
    srl c
    rr b
    rr h
    rr l
    jr nc, .L_00_0527
    ld a, l
    add a, $b4
    ld l, a
    ld a, h
    adc a, $8b
    ld h, a
    ld a, c
    add a, $d4
    ld c, a
    ld a, b
    adc a, $0d
    ld b, a
.L_00_0527:
    ld a, c
    ld c, $a2
    ldh [c], a
    dec c
    ld a, b
    ldh [c], a
    dec c
    ld a, h
    ldh [c], a
    dec c
    ld a, l
    ldh [c], a
    pop af
    pop bc
    pop hl
    ret
CallDebugMonitor::  ; trampoline: map bank 2 and jp DebugMonitor (the impossible-state trap)
    push af
    ld a, $02
    rst $08
    pop af
    jp DebugMonitorEntry
ClearObjectOam::  ; A = an object's OAM index + 2 ($c6xx): zero its two OAM entries and request OAM DMA
    push hl
    sub a, $02
    ld l, a
    ld h, $c0
    xor a, a
    ld c, $08
.L_00_0549:
    ld [hl+], a
    dec c
    jr nz, .L_00_0549
    pop hl
    jp RequestOamDma
ClearObjectFlash::  ; L = object slot: remove it from the hit-flash list at $c900 (16 x (slot
    push hl
    ld b, l
    ld hl, wHitFlashList
    ld c, $10
.L_00_0558:
    ld a, [hl+]
    cp a, b
    jr nz, .L_00_0560
    xor a, a
    dec l
    ld [hl+], a
    ld [hl], a
.L_00_0560:
    inc l
    dec c
    jr nz, .L_00_0558
    pop hl
    ret
RemoveObject::  ; remove object slot L: clear its OAM sprites
    push de
    push bc
    push hl
    push hl
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    pop hl
    call ClearObjectFlash
    call ClearObjectSlot
    pop hl
    pop bc
    pop de
    ret
FindFreeObjectSlot::  ; first slot from $e3 whose $c5xx bit 1 (in use) is clear: Z set and L = slot; NZ when none
    ld hl, $c5e3
.L_00_057f:
    bit 1, [hl]
    jr nz, .L_00_0589
    ld a, l
    inc a
    jr z, .L_00_058c
    xor a, a
    ret
.L_00_0589:
    inc l
    jr nz, .L_00_057f
.L_00_058c:
    or a, $ff
    ld l, a
    ret
ClearObjectSlot::  ; zero byte L of pages $c0-$cf; when the object had $c5xx bit 7 (counted monster) and none is left
    ld h, $c5
    ld b, [hl]
    ld h, $c0
    ld c, $10
    xor a, a
.L_00_0598:
    ld [hl], a
    inc h
    dec c
    jr nz, .L_00_0598
    bit 7, b
    ret z
    push hl
    ld hl, $c5e3
.L_00_05a4:
    bit 1, [hl]
    jr z, .L_00_05ac
    bit 7, [hl]
    jr nz, .L_00_05b4
.L_00_05ac:
    inc l
    jr nz, .L_00_05a4
    ld b, $08
    call RunGameEvent
.L_00_05b4:
    pop hl
    ret
SoundUpdateIfPending::  ; when $ce02 is non-zero and its bit 7 clear
    ld a, [wSoundExtraTicks]
    or a, a
    ret z
    rlca
    ret c
CallSoundUpdate::  ; map bank 4
    ldh a, [hCurBank]
    push af
    ld a, $04
    rst $08
    di
    ld a, [wSoundExtraTicks]
    or a, a
    jr z, .L_00_05d8
    dec a
    ld [wSoundExtraTicks], a
    ei
    push bc
    push de
    push hl
    call SoundUpdateEntry
    pop hl
    pop de
    pop bc
.L_00_05d8:
    pop af
    rst $08
    ret
CopyTilesToVram::  ; copy from bank B
    ldh a, [hCurBank]
    push af
    ld a, b
    rst $08
    call WaitVideoIdle
.L_00_05e3:
    ld b, $20
    ld a, c
    dec a
    jr nz, .L_00_05eb
    ld b, $10
.L_00_05eb:
    call WaitForVBlank
.L_00_05ee:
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
    dec b
    jr nz, .L_00_05ee
    dec e
    inc e
    jr nz, .L_00_0609
    inc d
    ld a, d
    cp a, $98
    jr nz, .L_00_0609
    ld d, $88
.L_00_0609:
    call SoundUpdateIfPending
    dec c
    jr z, .restoreBank
    dec c
    jr nz, .L_00_05e3
.restoreBank::  ; exit of CopyTilesToVram: restore the bank
    pop af
    rst $08
    ret
RunGameEventL::  ; B = L
    ld b, l
RunGameEvent::  ; run the event records whose trigger is $f0 + B (game events
    push hl
    push bc
    ld a, b
    add a, $f0
    ld b, a
    ld hl, wTalkBuffer
    ld [hl], a
    call RunEventRecords
    pop bc
    pop hl
    ret
RunEventRecordsFar::  ; B = trigger: map bank 1
    ld a, $01
    rst $08
    call RunEventRecords
    ld a, $05
    rst $08
    ret
SetMetatileSlotAndQueue::  ; HL = metatile slot key byte (wMetatileKeys area)
    ld [hl], a
QueueMetatileLoad::  ; queue VRAM metatile slot (L - $28) for LoadMetatiles at $c100 + wC200
    ld a, l
    sub a, $28
    ld b, a
    di
    ld a, [wMetatileCount]
    ld l, a
    inc a
    ld [wMetatileCount], a
    ld a, b
    ld [hl], a
    ei
    ret
SpawnMissile::  ; create a missile record in a free slot (FindFreeMissile) from DE
    ldh [$ff9d], a
    ld a, h
    ldh [$ff98], a
    ld a, l
    ldh [$ff99], a
    call FindFreeMissile
    ld a, $00
    ret z
    ld [hl], b
    ld b, l
    dec l
    dec l
    ld [hl], d
    dec l
    ld [hl], e
    ld l, b
    inc l
    ld [hl], c
    inc l
    ldh a, [$ff9d]
    ld [hl+], a
    inc l
    ldh a, [$ff98]
    ld [hl+], a
    ldh a, [$ff99]
    ld [hl+], a
    ld a, [$c26b]
    ld [hl], a
    rlca
    jr c, .L_00_06a1
    ld l, b
    dec l
    ld a, $01
    ld [$c268], a
    xor a, a
    call TestMissileStep
    jr nz, .L_00_0695
    ld l, b
    inc l
    ld a, [hl-]
    and a, $34
    cp a, $10
    ld a, b
    jr nz, .L_00_06a0
    dec l
    dec l
    dec l
    inc [hl]
    inc l
    inc l
    xor a, a
    call TestMissileStep
    jr nz, .L_00_0695
    dec l
    dec l
    dec [hl]
    ld a, b
    jr .L_00_06a0
.L_00_0695:
    ld l, b
    dec l
    dec l
    dec l
    ld c, $0a
    xor a, a
.L_00_069c:
    ld [hl+], a
    dec c
    jr nz, .L_00_069c
.L_00_06a0:
    ld b, a
.L_00_06a1:
    ld a, b
    or a, a
    ret z
    sub a, $03
    call MissileSlotFromRecord
    ld l, a
    ld h, $d7
    ldh a, [$ff98]
    and a, $1f
    add a, $e0
    ld e, a
    ld d, $c1
    ld a, [de]
    ld [hl+], a
    inc d
    ld a, [de]
    ld [hl+], a
    ld a, b
    ret
SetMissileStartByDirectionC::  ; A = C
    ld a, c
SetMissileStartByDirection8::  ; A = direction 0-7 (clockwise from up): C = direction * 8 + 4 and the start position DE / B nudged one step in that direction; the 8-direction twin of L_00_283a
    push af
    rlca
    rlca
    rlca
    or a, $04
    ld c, a
    pop af
    or a, a
    jr nz, .L_00_06ca
    dec d
    ret
.L_00_06ca:
    dec a
    jr nz, .L_00_06d2
    inc b
    inc b
    inc c
    inc e
    ret
.L_00_06d2:
    dec a
    jr nz, .L_00_06d8
    inc b
    inc e
    ret
.L_00_06d8:
    dec a
    jr nz, .L_00_06e2
    inc c
    inc c
    inc c
    inc e
.L_00_06df:
    inc b
    inc b
    ret
.L_00_06e2:
    inc c
    inc c
    dec a
    jr nz, .L_00_06e9
    inc d
    ret
.L_00_06e9:
    dec a
    jr nz, .L_00_06ef
    dec e
    jr .L_00_06df
.L_00_06ef:
    dec a
    jr z, .L_00_06f4
    dec c
    inc b
.L_00_06f4:
    dec c
    inc b
    dec e
    ret
MapAddrToHalfCells::  ; HL = wMap address of a cell: E = 2 * x
    push bc
    ldh a, [hMapWidthHalf]
    rrca
    dec a
    ld c, a
    and a, l
    rlca
    ld e, a
    ld a, h
    rl l
    rla
    rl l
    rla
    rl l
    rla
    bit 4, c
    jr nz, .L_00_0712
    rl l
    rla
.L_00_0712:
    and a, $1f
    rlca
    ld d, a
    pop bc
    ret
AddCellOffsetBiased::  ; as AddCellOffset after D and E are halved and reduced by 16 (random-square entries
    ld a, d
    rrca
    sub a, $10
    ld d, a
    ld a, e
    rrca
    sub a, $10
    ld e, a
AddCellOffset::  ; HL = wMap address of the cell offset by (E
    push bc
    ldh a, [hMapWidthHalf]
    rrca
    ld c, a
    dec a
    ld b, a
    ld a, l
    and a, b
    add a, e
    cp a, c
    jr nc, .L_00_076a
    ld e, a
    ld a, [wMapHeight]
    ld b, a
    ld a, h
    and a, $03
    rl l
    rla
    rl l
    rla
    rl l
    rla
    bit 5, c
    jr nz, .L_00_0747
    rl l
    rla
.L_00_0747:
    add a, d
    cp a, b
    jr nc, .L_00_076a
    ld l, $00
    srl a
    rr l
    srl a
    rr l
    srl a
    rr l
    bit 5, c
    jr nz, .L_00_0761
    srl a
    rr l
.L_00_0761:
    add a, $d0
    ld h, a
    ld a, l
    or a, e
    ld l, a
    xor a, a
    pop bc
    ret
.L_00_076a:
    or a, $ff
    pop bc
    ret
GetActorRecordAddr::  ; A = actor type
    rlca
    rlca
    jr c, .L_00_0788
    ld e, a
    ld d, $41
    add a, a
    jr nc, .L_00_0779
    inc d
.L_00_0779:
    add a, e
    jr nc, .L_00_077d
    inc d
.L_00_077d:
    add a, $f5
.L_00_077f:
    jr nc, .L_00_0782
    inc d
.L_00_0782:
    add a, c
    ld e, a
    jr nc, .L_00_0787
    inc d
.L_00_0787:
    ret
.L_00_0788:
    and a, $fe
    sub a, $00
    ld e, a
    ld d, $44
    add a, a
    jr nc, .L_00_0793
    inc d
.L_00_0793:
    add a, e
    jr nc, .L_00_0797
    inc d
.L_00_0797:
    add a, $f5
    jr .L_00_077f
ReadBank3Byte::  ; A + HL + $49c9: read that byte of bank 3 into B (bank restored); used by IsTerrainBlocked (bank 1)
    add a, $c9
    ld l, a
    ld a, h
    adc a, $49
    ld h, a
    ldh a, [hCurBank]
    ld c, a
    ld a, $03
    rst $08
    ld a, [hl]
    ld b, a
    ld a, c
    rst $08
    ret
SwitchOverworldSection::  ; overworld: from the player's global position plus the scroll step (hFF8F
    ldh a, [hAreaFlags]
    and a, $10
    ret z
    push hl
    ld hl, $c1e0
    ldh a, [hScrollStepX]
    sra a
    add a, [hl]
    call WrapOverworldCoord
    ld de, RstReset
.L_00_07c1:
    cp a, $2e
    jr c, .L_00_07ca
    sub a, $2e
    inc e
    jr .L_00_07c1
.L_00_07ca:
    inc h
    ldh a, [hScrollStepY]
    sra a
    add a, [hl]
    call WrapOverworldCoord
.L_00_07d3:
    cp a, $2e
    jr c, .L_00_07dc
    sub a, $2e
    inc d
    jr .L_00_07d3
.L_00_07dc:
    ld a, [wCurArea]
    ld b, a
    ld a, d
    rlca
    add a, d
    add a, e
    cp a, b
    pop hl
    ret z
    call EnterArea
    ld hl, $c1e0
    ldh a, [hScrollStepX]
    add a, [hl]
    call WrapOverworldCoord
    ld e, a
    inc h
    ldh a, [hScrollStepY]
    add a, [hl]
    call WrapOverworldCoord
    ld d, a
    call GlobalToSectionHalfCells
    jp HalfCellsToMapAddr
VectorToDirection::  ; A = movement vector (high nibble dy
    ld c, $00
    cp a, $f0
    ret z
    inc c
    cp a, $f7
    ret z
    inc c
    cp a, $07
    ret z
    inc c
    cp a, $77
    ret z
    inc c
    cp a, $70
    ret z
    inc c
    cp a, $7f
    ret z
    inc c
    cp a, $0f
    ret z
    inc c
    ret
DirectionToVector::  ; A = direction 0-7 clockwise from up: C = movement vector ($f0 $f7 $07 $77 $70 $7f $0f $ff)
    and a, $07
    ld c, $f0
    ret z
    ld c, $f7
    dec a
    ret z
    ld c, $07
    dec a
    ret z
    ld c, $77
    dec a
    ret z
    ld c, $70
    dec a
    ret z
    ld c, $7f
    dec a
    ret z
    ld c, $0f
    dec a
    ret z
    ld c, $ff
    ret
SetObjectSpriteChecked::  ; as SetObjectSprite but returns at once when $ce.. bit 6 of the object is set
    ld h, $ce
    bit 6, [hl]
    ret nz
SetObjectSprite::  ; object L
    ld c, $00
    ld b, a
    ld h, $c5
    bit 5, [hl]
    jr z, .L_00_0898
    bit 6, [hl]
    jr z, .L_00_0883
    and a, $0f
    jr nz, .L_00_088d
    ld h, $c6
    ld a, [hl+]
    or a, a
    ret z
    ld l, a
    ld h, $c0
    ld a, [hl+]
    and a, $fc
    srl a
    srl a
    cp a, $20
    jr c, .L_00_086c
    sub a, $08
.L_00_086c:
    add a, $80
    ld e, a
    ld d, $c1
    ld a, [de]
    xor a, $01
    ld b, a
    ld de, $0002
    ld c, [hl]
    dec l
    bit 5, c
    jr z, WriteObjectOamPair
    ld de, $0200
    jr WriteObjectOamPair
.L_00_0883:
    ld d, h
    ld h, $ce
    bit 5, [hl]
    ld h, d
    jr z, .L_00_08a2
    jr .L_00_0891
.L_00_088d:
    bit 3, b
    jr z, .L_00_08a2
.L_00_0891:
    ld de, $0200
    ld c, $20
    jr .L_00_08b3
.L_00_0898:
    ld de, VectorToDirection
    and a, $f0
    jr z, .L_00_08a7
    rlca
    jr c, .L_00_08b3
.L_00_08a2:
    ld de, $0002
    jr .L_00_08b3
.L_00_08a7:
    ld de, $1002
    bit 3, b
    jr z, .L_00_08b3
    ld c, $20
    ld de, HandleInput.sceneInput
.L_00_08b3:
    dec h
FlipObjectFrameAndDraw::  ; object L (not sprite 1): toggle the animation-frame bit 2 of $c5xx and write the OAM pair tiles; tail of SetObjectSprite
    ld a, [hl]
    ld b, a
    dec a
    ret z
    inc h
    ld a, [hl]
    xor a, $04
    ld [hl], a
    and a, $04
    xor a, d
    ld d, a
    inc h
    ld a, [hl]
    or a, a
    ret z
    ld l, a
WriteObjectOamPair::  ; B = sprite number
    ld a, d
    and a, $fc
    rrca
    rrca
    add a, b
    call GetSpriteTileSlot
    ld b, a
    ld h, $c0
    ld a, d
    and a, $03
    add a, b
    ld [hl+], a
    ld a, c
    ld [hl+], a
    inc l
    inc l
    ld a, e
    add a, b
    ld [hl+], a
    ld [hl], c
RequestOamDma::  ; hFF92 = 1: the VBlank handler runs the OAM DMA routine at $ff80
    ld a, $01
    ldh [hOamDmaPending], a
    ret
Copy64Bytes::  ; copy 64 bytes from DE to HL (unrolled): one metatile of 4 tiles
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    inc e
    ld a, [de]
    ld [hl+], a
    ret
ReloadFlaggedMetatileSlot::  ; when hAreaFlags bit 7 is set and the key byte at $c14f is non-zero: clear it and QueueMetatileLoad (called by LoadArea and bank 2 screen exits); purpose of slot $27 unverified
    ldh a, [hAreaFlags]
    rla
    ret nc
    xor a, a
    ld hl, $c14f
    cp a, [hl]
    ret z
    ld [hl], a
    jp QueueMetatileLoad
SpawnMissileRing::  ; play sound $02 near the player and spawn 8 missiles from the object
    sfx_near $02
    ld c, $00
.L_00_09b6:
    push hl
    push de
    push bc
    call SetMissileStartByDirectionC
    ld a, c
    and a, $fc
    or a, $80
    ld c, a
    ld b, $1a
    call NextRandom
    and a, $38
    jr nz, .L_00_09cd
    ld a, $10
.L_00_09cd:
    ld l, a
    xor a, a
    call SpawnMissile
    pop bc
    pop de
    pop hl
    inc c
    ld a, c
    cp a, $08
    jr nz, .L_00_09b6
    ret
IncItemCount::  ; HL = inventory slot ($d6xx): add 1 (BCD) to the count 32 bytes further on (+$20)
    set 5, l
    ld a, [hl]
    add a, $01
    daa
    ld [hl], a
    res 5, l
    ret
ReadBank5Byte::  ; map bank 5
    ld a, $05
    rst $08
    ld a, [hl+]
    push af
    ld a, $02
    rst $08
    pop af
    ret
ReadBank1ByteToD::  ; map bank 1
    ld a, $01
    rst $08
    ld a, [de]
    ld d, a
    ld a, h
    rst $08
    ret
ReloadObjectFromType::  ; object L: clear its AI byte ($cf) and load its timer byte $c8 from byte 3 of its actor type record (bank 1); used by RunEntryAction and the talk's object refresh
    ld h, $cf
    ld [hl], $00
    ld h, $cd
    ld a, [hl]
    dec a
    push de
    push bc
    ld c, $03
    call GetActorRecordAddr
    ld h, $01
    call ReadBank1ByteToD
    ld h, $c8
    ld [hl], d
    pop bc
    pop de
    ret
AddBcdByteToCounter::  ; AddBcdToCounter with D = 0
    ld d, $00
AddBcdToCounter::  ; A = counter number: add the BCD amount D:E to the 3-byte counter whose low byte is at $d61c + A (higher bytes below it); saturates at 999999
    add a, $1c
    ld l, a
    ld h, $d6
    xor a, a
    call BcdAddByte
    ld e, d
    call BcdAddByte
    ld e, $00
    call BcdAddByte
    ret nc
    inc l
    ld a, $99
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    ret
BcdAddByte::  ; [HL] += E + carry (BCD)
    ld a, [hl]
    adc a, e
    daa
    ld [hl-], a
    ret
CallSaveGame::  ; far call 2:SaveGame (4:$4023 stub); called after area changes and warps
    farcall SaveGameEntry
SavePlayerPositions::  ; copy both players' x and y (c1e0
    ld hl, $cf00
    ld bc, $c1e0
    ld a, [bc]
    ld [hl+], a
    inc b
    ld a, [bc]
    ld [hl+], a
    dec b
    inc c
    ld a, [bc]
    ld [hl+], a
    inc b
    ld a, [bc]
    ld [hl+], a
    ret
EnterAreaKeepBank::  ; A = area: EnterArea with the caller's ROM bank restored afterwards
    ld d, a
    ldh a, [hCurBank]
    push af
    ld a, $01
    rst $08
    ld a, d
    call EnterArea
    pop af
    rst $08
    ret
RunOneFrame::  ; map bank 1
    ld a, $01
    rst $08
    call UpdateGameFrame
    call EndFrame
    ld a, [$cf45]
    or a, a
    call nz, LinkExchangeInput
    ld a, $06
    rst $08
    ret
RestorePlayerHealthAndMagic::  ; L = player slot: set its hit points ($cce0/$cce1) to the maximum ($d634) and its magic ($d635) to the maximum ($d636); asks for a bar redraw for player 1 (probe-checked)
    push hl
    ld h, $cc
    ld a, l
    rrca
    and a, $80
    add a, $34
    ld e, a
    ld d, $d6
    ld a, [de]
    ld [hl], a
    ld a, e
    and a, $80
    add a, $36
    ld e, a
    ld a, [de]
    dec e
    ld [de], a
    ld a, $02
    bit 7, e
    call z, RequestVBlankUpdate
    pop hl
    ret
NextChainBank::  ; HL passed $7fff: back to $4000 and map the next bank of the area chain (14 -> 10; else bank - 1)
    res 7, h
    set 6, h
    push af
    ldh a, [hCurBank]
    cp a, $0e
    jr nz, .L_00_0a9b
    ld a, $0a
    jr .L_00_0a9c
.L_00_0a9b:
    dec a
.L_00_0a9c:
    rst $08
    pop af
    ret
CopyChainBytes::  ; copy BC bytes from HL (across chain banks) to DE
    ld a, c
    rr b
    rra
    rr b
    rra
    inc a
    ld b, a
.L_00_0aa8:
    ld a, [hl+]
    ld [de], a
    inc de
    bit 7, h
    call nz, NextChainBank
    ld a, [hl+]
    ld [de], a
    inc de
    bit 7, h
    call nz, NextChainBank
    ld a, [hl+]
    ld [de], a
    inc de
    bit 7, h
    call nz, NextChainBank
    ld a, [hl+]
    ld [de], a
    inc de
    bit 7, h
    call nz, NextChainBank
    dec b
    jr nz, .L_00_0aa8
    ret
FindAreaRecord::  ; find area D's record (FORMATS 1); copy it to RAM ending at $d5c0, start in $cf0e/$cf0f
    ld a, d
    cp a, $59
    jr c, .L_00_0ad9
    sub a, $59
    ld d, a
    ld a, $08
    rst $08
    jr .L_00_0adc
.L_00_0ad9:
    ld a, $0e
    rst $08
.L_00_0adc:
    ld b, d
    ld hl, AreaRecordsB
.L_00_0ae0:
    ld a, b
    or a, a
    jr z, .L_00_0afe
    ld a, [hl+]
    ld c, a
    bit 7, h
    call nz, NextChainBank
    ld a, [hl+]
    bit 7, h
    call nz, NextChainBank
    add a, l
    ld l, a
    ld a, c
    adc a, h
    ld h, a
    bit 7, h
    call nz, NextChainBank
    dec b
    jr .L_00_0ae0
.L_00_0afe:
    ld b, [hl]
    inc hl
    bit 7, h
    call nz, NextChainBank
    ld c, [hl]
    inc hl
    bit 7, h
    call nz, NextChainBank
    ld a, $c0
    sub a, c
    ld e, a
    ld [$cf0e], a
    ld a, $d5
    sbc a, b
    ld d, a
    ld [$cf0f], a
    ld a, [$c209]
    or a, a
    jr z, .L_00_0b61
    ld a, [hl+]
    bit 7, h
    call nz, NextChainBank
    ld e, [hl]
    dec hl
    bit 7, h
    call nz, NextChainBank
    ld d, a
    push de
    ld a, [$c74a]
    ld e, a
    ld a, [$c749]
    ld d, a
    push de
    push de
    push hl
    ld a, [$cf0e]
    ld l, a
    ld a, [$cf0f]
    ld h, a
    ld a, e
    sub a, l
    ld e, a
    ld a, d
    sbc a, h
    ld d, a
    pop hl
    add hl, de
    ld a, c
    sub a, e
    ld c, a
    ld a, b
    sbc a, d
    ld b, a
    pop de
    bit 7, h
    call nz, NextChainBank
    call CopyChainBytes
    pop hl
    pop bc
    ld a, $03
    rst $08
    xor a, a
    ld a, b
    ret
.L_00_0b61:
    call CopyChainBytes
    ld a, $03
    rst $08
    or a, $ff
    ret
SpawnFollowerAtPlayer::  ; after a revive: from the first set bit of quest flags $d638 (D_00_3fd9 list of 8 actor types) spawn that follower at slot $e2 at player 1's square
    ld a, [$d638]
    or a, a
    ret z
    ld hl, FollowerActorTypes
.L_00_0b72:
    rlca
    jr c, .L_00_0b78
    inc hl
    jr .L_00_0b72
.L_00_0b78:
    ld c, [hl]
    ld hl, $c1e0
    ld e, [hl]
    inc h
    ld d, [hl]
    jp SpawnActorAtSlotE2Entry
ProtectVisibleSpriteTiles::  ; OBJ tile cache is full: mark the tiles of every OAM pair currently used ($c002 + 8n
    ld d, $c4
    ld hl, $c002
    ld c, $14
.L_00_0b89:
    ld a, [hl]
    srl a
    srl a
    cp a, $20
    jr c, .L_00_0b94
    sub a, $08
.L_00_0b94:
    add a, $80
    ld e, a
    ld a, $7f
    ld [de], a
    ld a, l
    add a, $08
    ld l, a
    dec c
    jr nz, .L_00_0b89
    ret
SnapScrollToCell::  ; round the scroll position (hFF9B
    ld hl, hScrollY
    ld a, [hl]
    and a, $f0
    ld [hl+], a
    ld a, [hl]
    and a, $f0
    ld [hl], a
    ld a, $01
    ld [$c20e], a
    ret
FreeNonPlayerSprites::  ; clear the OAM sprites and sprite indexes of objects $e1-$ff and every missile record
    ld hl, $c6e1
.L_00_0bb6:
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    xor a, a
    ld [hl], a
    inc l
    jr nz, .L_00_0bb6
    ld hl, $d7c6
.L_00_0bc3:
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    xor a, a
    ld [hl], a
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_00_0bd1
    inc h
.L_00_0bd1:
    cp a, $fc
    jr nz, .L_00_0bc3
    ret
StartObjectMoveFromBank3::  ; map bank 1
    push af
    ld a, $01
    rst $08
    pop af
    call StartObjectMove
    ld a, $03
    rst $08
    ret
ApplyArrivalEffects::  ; called from bank 2: for the object in hCurObject kill the monsters on its square (DestroyObjectsAtObject)
    ld a, $01
    rst $08
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    call DestroyObjectsAtObject
    call HalfCellsToMapAddrAligned
    push hl
    call ApplyCellEffects
    pop hl
    ld a, [hl]
    call FireTrigger
    ld a, $02
    rst $08
    ret
LinkBootSerialHandler::  ; serial interrupt body (bank 2 patches jp $0bfd at $c210): SB -> wC216
    push af
    ldh a, [rSB]
    ld [$c216], a
    ld a, $01
    ld [$c214], a
    ld a, [$c215]
    or a, a
    jr nz, .L_00_0c14
    ldh [rSB], a
    ld a, $80
    ldh [rSC], a
.L_00_0c14:
    pop af
    reti
LinkPhase2Handler::  ; link serial phase 2 (c219 = 2): accept the packet in B/c215 into c223/c224 and flag c21f; unverified (never runs in single play)
    ld a, b
    cp a, $c0
    jr nz, .L_00_0c4e
    ld a, [$c214]
    cp a, $c0
    jr nz, .L_00_0c4e
    ld a, [$c215]
    cp a, $3f
    jr z, .L_00_0c4e
    ld [$c224], a
    ld a, [$c21b]
    ld [$c223], a
    and a, $3f
    cp a, $05
    jr nz, .L_00_0c4c
    ld a, [$c224]
    and a, $3f
    cp a, $05
    jr nz, .L_00_0c4c
    ld a, [$c25f]
    inc a
    jr nz, .L_00_0c4c
    ld a, $01
    ld [$c25f], a
.L_00_0c4c:
    ld a, $c0
.L_00_0c4e:
    ld [$c21f], a
    ret
LinkPhase1HandlerLyc::  ; link serial phase 1 of LinkSerialHandlerLyc: needs B high bits = $80 else LinkResetHandshake; shares the check below; unverified
    ld a, b
    and a, $c0
    cp a, $80
    jr nz, LinkResetHandshake
    jr LinkPhase1HandlerLcdSync.acceptStatus
LinkPhase1HandlerLcdSync::  ; link serial phase 1 of LinkSerialHandlerLcdSync: needs B high bits = $40 else LinkResetHandshake; unverified
    ld a, b
    and a, $c0
    cp a, $40
    jr nz, LinkResetHandshake
.acceptStatus:  ; in LinkPhase1HandlerLcdSync: shared check of phase 1 (also jumped from LinkPhase1HandlerLyc)
    ld a, [$c215]
    cp a, $3e
    jr z, LinkResetHandshake
    cp a, $3f
    jr z, LinkResetHandshake
    ld a, [$c223]
    inc a
    jr nz, LinkResetHandshake
    ld a, b
    and a, $3f
    ld b, a
    ld a, [$c21b]
    and a, $3f
    cp a, b
    jr nz, LinkResetHandshake
    ld a, $c0
    ld [$c214], a
    ret
LinkResetHandshake::  ; link play: $c21b = $c215 = $ff and $c214 = $cc (restart the handshake state); unverified
    ld a, $ff
    ld [$c21b], a
    ld [$c215], a
    ld a, $cc
    ld [$c214], a
    ret
LinkSerialHandlerLyc::  ; serial interrupt body installed when $c213 is not $80 (3-phase exchange counted in $c219
    push af
    push bc
    ldh a, [rSB]
    ld b, a
    ld a, [$c25f]
    or a, a
    jr z, .L_00_0ce9
    cp a, $ff
    jr z, .L_00_0ce9
    dec a
    ld c, a
    ld a, b
    ld b, $d4
    ld [bc], a
    ld a, c
    cp a, $bf
    jr z, .L_00_0cc0
    inc a
    inc a
    ld [$c25f], a
    ldh a, [rLY]
    add a, $06
    cp a, $8c
    jr c, .L_00_0cbc
    sub a, $8c
.L_00_0cbc:
    ldh [rLYC], a
    jr LinkEndOfPhase.wrap
.L_00_0cc0:
    ld hl, wTalkBuffer
    call ChecksumBlock
    ld a, [hl]
    cp a, b
    ld a, $00
    jr z, .L_00_0ccd
    dec a
.L_00_0ccd:
    ld [$c260], a
    or a, a
    inc a
    ld [$c263], a
    xor a, a
    ld [$c25f], a
    dec a
    ld [$c223], a
    ld [$c224], a
    ld a, $80
    ld [$c218], a
    ld a, $20
    jr .L_00_0cbc
.L_00_0ce9:
    ld a, [$c219]
    or a, a
    jr nz, .L_00_0cfe
    ld a, b
    and a, $c0
    cp a, $80
    jr z, .L_00_0cf8
    ld b, $3e
.L_00_0cf8:
    ld a, b
    ld [$c215], a
    jr LinkEndOfPhase
.L_00_0cfe:
    dec a
    jr nz, .L_00_0d08
    call LinkPhase1HandlerLyc
    ld a, $60
    jr .L_00_0d0d
.L_00_0d08:
    call LinkPhase2Handler
    ld a, $20
.L_00_0d0d:
    ldh [rLYC], a
LinkEndOfPhase::  ; link serial handler exit: advance the phase counter c219 modulo 3
    ld a, [$c219]
    inc a
    cp a, $03
    jr nz, .store
.wrap:  ; in LinkEndOfPhase: phase counter back to 0
    xor a, a
.store:  ; in LinkEndOfPhase: store c219 and return
    ld [$c219], a
    pop bc
    pop af
    reti
LinkSerialHandlerLcdSync::  ; serial interrupt body installed when $c213 = $80; 3-phase exchange that also blanks the LCD to resynchronise (checks LY $69-$79); unverified
    push af
    push bc
    ldh a, [rSB]
    ld b, a
    ld a, [$c25f]
    or a, a
    jr z, .L_00_0d6b
    cp a, $ff
    jr z, .L_00_0d6b
    dec a
    ld c, a
    ld a, b
    ld b, $d4
    ld [bc], a
    ld a, c
    cp a, $bf
    jr z, .L_00_0d44
    inc a
    ld c, a
    inc a
    ld [$c25f], a
    ld b, $d6
    ld a, [bc]
    jp .L_00_0dfa
.L_00_0d44:
    ld hl, wTalkBuffer
    call ChecksumBlock
    ld a, [hl]
    cp a, b
    ld a, $00
    jr z, .L_00_0d51
    dec a
.L_00_0d51:
    ld [$c260], a
    inc a
    ld [$c263], a
    xor a, a
    ld [$c25f], a
    dec a
    ld [$c223], a
    ld [$c224], a
    ld a, $80
    ld [$c218], a
    jp .L_00_0ded
.L_00_0d6b:
    ld a, b
    cp a, $c0
    jr z, .L_00_0d74
    cp a, $cc
    jr nz, .L_00_0db6
.L_00_0d74:
    ldh a, [rLY]
    cp a, $69
    jr c, .L_00_0d7e
    cp a, $79
    jr c, .L_00_0db6
.L_00_0d7e:
    ld c, a
    ldh a, [rLCDC]
    rlca
    jr nc, .L_00_0db6
    ld a, [$c260]
    or a, a
    jr nz, .L_00_0d9a
    ld a, c
    cp a, $69
    jr c, .L_00_0d96
    ld a, $86
    ld [$c218], a
    jr .L_00_0db6
.L_00_0d96:
    ldh [$ffa4], a
    jr .L_00_0db6
.L_00_0d9a:
    ldh a, [rLCDC]
    push af
    ld a, $80
    ldh [$ffa5], a
    ldh [rSB], a
    ldh [rSC], a
.L_00_0da5:
    ldh a, [rLY]
    cp a, $98
    jr nz, .L_00_0da5
    xor a, a
    ldh [rLCDC], a
    ldh [rLY], a
    pop af
    ldh [rLCDC], a
    jp LinkEndOfPhase
.L_00_0db6:
    ld a, [$c219]
    or a, a
    jr nz, .L_00_0dd1
    ldh [hFrameTick], a
    ld a, b
    and a, $c0
    cp a, $40
    jr z, .L_00_0dc7
    ld b, $3e
.L_00_0dc7:
    ld a, b
    ld [$c215], a
    and a, $3f
    or a, $80
    jr .L_00_0dfa
.L_00_0dd1:
    dec a
    jr nz, .L_00_0dd9
    call LinkPhase1HandlerLcdSync
    jr .L_00_0dfa
.L_00_0dd9:
    call LinkPhase2Handler
    ld a, [$c25f]
    or a, a
    jr z, .L_00_0ded
    cp a, $ff
    jr z, .L_00_0ded
    ld b, $d6
    dec a
    ld c, a
    ld a, [bc]
    jr .L_00_0df0
.L_00_0ded:
    ld a, [$c218]
.L_00_0df0:
    ld c, a
    ld a, $ff
    ld [$c218], a
    ld a, c
    ld [$c21b], a
.L_00_0dfa:
    ldh [rSB], a
    ld a, $80
    ldh [rSC], a
    xor a, a
    ld [$c21a], a
    jp LinkEndOfPhase
StatHandler::
    push af
    ld a, [$c25f]
    or a, a
    jr z, .L_00_0e19
    cp a, $ff
    jr z, .L_00_0e19
    dec a
    ld c, a
    ld b, $d6
    ld a, [bc]
    jr .L_00_0e41
.L_00_0e19:
    ld a, [$c219]
    or a, a
    jr nz, .L_00_0e32
    ld a, [$c218]
    push af
    ld a, $ff
    ld [$c218], a
    pop af
    ld [$c21b], a
    and a, $3f
    or a, $40
    jr .L_00_0e41
.L_00_0e32:
    dec a
    jr nz, .L_00_0e3e
    ld a, [$c215]
    and a, $3f
    or a, $40
    jr .L_00_0e41
.L_00_0e3e:
    ld a, [$c214]
.L_00_0e41:
    ldh [rSB], a
    ld a, $81
    ldh [rSC], a
    pop af
    reti
VBlankLinkLcdResync::  ; VBlank when $ffa4 is set (link): LCD off and on again with LY cleared
    ldh a, [rLCDC]
    ld c, a
    xor a, a
    ldh [$ffa4], a
    ldh [rLCDC], a
    ldh [rLY], a
    ld a, c
    ldh [rLCDC], a
    jr VBlankFinish
VBlankHandler::
    push af
    push bc
    ldh a, [$ffa4]
    or a, a
    jr nz, VBlankLinkLcdResync
    ldh a, [$ffa5]
    or a, a
    jr nz, VBlankClearLinkFlag
    ld a, [$c25f]
    or a, a
    jr nz, VBlankFinish
    ld a, [$c20e]
    or a, a
    jr nz, VBlankScrollAndOam
    ld a, [wMetatileCount]
    or a, a
    jr nz, VBlankLoadMetatiles
    ldh a, [hBgQueueRead]
    ld b, a
    ldh a, [hBgQueueWrite]
    cp a, b
    jr nz, VBlankFlushBgQueue
    ld a, [wSpriteLoadCount]
    or a, a
    jr z, .L_00_0e89
    call LoadSpriteTiles
    jr VBlankFinish
.L_00_0e89:
    ldh a, [hOamDmaPending]
    or a, a
    jr z, .L_00_0e94
    xor a, a
    ldh [hOamDmaPending], a
    call $ff80
.L_00_0e94:
    ldh a, [hVBlankWork]
    or a, a
    call nz, ApplyVBlankUpdates
VBlankFinish::  ; end of the VBlank handler: count frames (hFFA6
    ldh a, [hFrameCount]
    inc a
    ldh [hFrameCount], a
    ldh a, [hFrameTick]
    inc a
    ldh [hFrameTick], a
    push hl
    push de
    ldh a, [hCurBank]
    push af
    ld a, $04
    rst $08
    ld a, [wSoundExtraTicks]
    or a, a
    jr z, .L_00_0ec9
    bit 7, a
    jr nz, .L_00_0ed3
    push af
    call SoundUpdateEntry
    pop af
    dec a
    jr z, .L_00_0ec4
    push af
    call SoundUpdateEntry
    pop af
    dec a
.L_00_0ec4:
    ld [wSoundExtraTicks], a
    jr .L_00_0ecc
.L_00_0ec9:
    call SoundUpdateEntry
.L_00_0ecc:
    pop af
    rst $08
    pop de
    pop hl
    pop bc
    pop af
    reti
.L_00_0ed3:
    inc a
    jr nz, .L_00_0ec4
    jr .L_00_0ecc
VBlankClearLinkFlag::  ; VBlank when $ffa5 is set (link): clear it and return without doing the frame's work; unverified
    xor a, a
    ldh [$ffa5], a
    pop bc
    pop af
    reti
VBlankLoadMetatiles::  ; VBlank case: call LoadMetatiles (pending metatile loads at $c200)
    call LoadMetatiles
    jr VBlankFinish
VBlankFlushBgQueue::  ; VBlank case: call FlushBgQueue (BG cell writes at $dd00)
    call FlushBgQueue
    jr VBlankFinish
VBlankScrollAndOam::  ; VBlank case: clear hFF92 and wC20E
    xor a, a
    ldh [hOamDmaPending], a
    ld [$c20e], a
    ld a, [wPanelFlags]
    and a, $a1
    jr nz, .vblankExit
    call $ff80
    ldh a, [hScrollX]
    ldh [rSCX], a
    ldh a, [hScrollY]
    ldh [rSCY], a
.vblankExit::  ; exit of VBlankScrollAndOam to VBlankFinish
    jr VBlankFinish
Start::  ; di; SP=$dfff; bank 2 init (2:$4000)
    di
    ld sp, $dfff
    ld a, $02
    rst $08
    call BootGameEntry
    ld a, $01
    rst $08
    ld hl, wSpriteKeys
    ld bc, rWAVE
    call FillBytes
    ld hl, $de00
    ld bc, rP1
    call FillBytes
    ldh a, [hLinked]
    or a, a
    jr nz, .L_00_0f5e
    call ResetMetatileCache
    ld a, $80
    ldh [rLCDC], a
    ld a, [wSaveArea]
    call EnterArea
    call DestroyObjectsAtPlayers
    ld a, $1b
    ld [wScenesEnabled], a
    call RequestVBlankUpdate
    ldh a, [rSCX]
    ldh [hScrollX], a
    ldh a, [rSCY]
    ldh [hScrollY], a
    call GetPlayerMapAddr
    call ClearRoomForPlayer
    call CheckStoryEvents
    ldh a, [rLCDC]
    cp a, $80
    jr nz, .L_00_0f5e
    call EnableLcd
    call RedrawScreen
    call PreloadPlayerSpriteTiles
.L_00_0f5e:
    call IdleLoop
    jp .L_00_0f96
.mainLoop:  ; top of the main loop: input
    ld a, [$c260]
    or a, a
    jr nz, .L_00_0f93
    ld hl, $c5e0
    bit 1, [hl]
    jr nz, .L_00_0f7b
    inc l
    bit 1, [hl]
    jr nz, .L_00_0f7b
    call ReenterAreaOnFlag
    jr .L_00_0f7e
.L_00_0f7b:
    call UpdateGameFrame
.L_00_0f7e:
    ld a, [$c213]
    cp a, $81
    jr nz, .L_00_0f8d
    call HandlePlayer2Input
    call HandleInput
    jr .L_00_0f93
.L_00_0f8d:
    call HandleInput
    call HandlePlayer2Input
.L_00_0f93:
    call EndFrameUnlessLinkBlocked
.L_00_0f96:
    call LinkExchangeInput
    call LinkCheckSync
    ldh a, [hFrameRandom]
    ld [$c273], a
    ld a, a
    jr .mainLoop
LinkExchangeInput::  ; link play (hLinked set): publish the received pad bytes ($c223/$c224 -> $c216/$c217)
    ldh a, [hLinked]
    or a, a
    ret z
    ld a, [$c213]
    cp a, $80
    jr nz, .L_00_0fc5
    ld a, [$c21a]
    inc a
    cp a, $10
    jr nz, .L_00_0fc2
    di
    ld a, $ff
    ldh [rSB], a
    ld a, $80
    ldh [rSC], a
    ei
    xor a, a
.L_00_0fc2:
    ld [$c21a], a
.L_00_0fc5:
    ld hl, $c223
    ld a, $ff
    di
    ld b, [hl]
    inc l
    ld c, [hl]
    ld [hl], a
    dec l
    ld [hl], a
    ei
    ld a, b
    and a, $3f
    cp a, $3f
    jr z, .L_00_0fe0
    ld a, c
    and a, $3f
    cp a, $3f
    jr nz, .L_00_0fe3
.L_00_0fe0:
    ld bc, rIE
.L_00_0fe3:
    ld a, b
    ld [$c216], a
    ld [$c270], a
    ld a, c
    ld [$c217], a
    ld [$c271], a
    call ReadJoypad
    ld a, [$c21f]
    cp a, $c0
    jr nz, .L_00_1011
    ld a, [$c260]
    or a, a
    jr z, .L_00_1011
    ld a, [$c25f]
    or a, a
    ret nz
    ld a, $85
    ld [$c218], a
    ld a, $ff
    ld [$c25f], a
    ret
.L_00_1011:
    ld a, [$c216]
    and a, $3f
    cp a, $3f
    ret nz
WaitFrameAndLinkExchange::  ; IdleLoop (wait for the next frame) then LinkExchangeInput
    call IdleLoop
    jp LinkExchangeInput
EndFrameUnlessLinkBlocked::  ; main loop: while $c260 is set only IdleLoop
    ld a, [$c260]
    or a, a
    jr nz, IdleLoop
EndFrame::  ; end of a frame of play: 3:$400f hook
    farcall PushObjectsOnArrowCellsEntry
    call NextRandom
    ldh [hFrameRandom], a
    ld a, [wPanelFlags]
    and a, $a1
    call z, UpdateAreaAnimationEntry
IdleLoop::  ; halt until VBlankHandler sets hFFA7 (the main loop waits here once a frame)
    ldh a, [hFrameTick]
    or a, a
    jr z, .L_00_103e
    dec a
    jr nz, .L_00_1041
.L_00_103e:
    halt
    jr IdleLoop
.L_00_1041:
    xor a, a
    ldh [hFrameTick], a
    ldh a, [hBgQueueRead]
    ld b, a
    ldh a, [hBgQueueWrite]
    cp a, b
    jr nz, IdleLoop
    ldh a, [hVBlankWork]
    and a, $04
    jr nz, IdleLoop
    ret
LinkCheckSync::  ; link play (never reached in single play): desync check on the received byte; soft-resets (RstReset) when its low 2 bits differ from $c27e; every 16th call it derives $c27e from hFrameRandom and the object list; unverified
    ld a, [$c260]
    or a, a
    ret nz
    ld a, [$cf45]
    or a, a
    ret z
    ld a, [$c25f]
    or a, a
    ret nz
    ld a, [$c216]
    ld b, a
    ld a, [$c217]
    ld c, a
    ld a, b
    and a, $3f
    cp a, $3f
    jr z, .L_00_107c
    and a, $38
    cp a, $38
    jr nz, .L_00_107c
    ld a, $ff
    ld [$c216], a
.L_00_107c:
    ld a, c
    and a, $3f
    cp a, $3f
    jr z, .L_00_109d
    and a, $38
    cp a, $38
    jr nz, .L_00_109d
    ld a, c
    and a, $03
    ld h, a
    ld a, [$c27e]
    and a, $03
    cp a, h
    jr z, .L_00_1098
    jp RstReset
.L_00_1098:
    ld a, $ff
    ld [$c217], a
.L_00_109d:
    ld a, [$c27d]
    inc a
    ld [$c27d], a
    and a, $0f
    ret nz
    ldh a, [hFrameRandom]
    ld bc, $0008
.L_00_10ac:
    rlca
    jr nc, .L_00_10b0
    inc b
.L_00_10b0:
    dec c
    jr nz, .L_00_10ac
    ld hl, $c3e0
    ld c, $00
.L_00_10b8:
    ld a, [hl]
    or a, a
    jr z, .L_00_10c5
.L_00_10bc:
    bit 0, a
    jr nz, .L_00_10c3
    rrca
    jr .L_00_10bc
.L_00_10c3:
    add a, c
    ld c, a
.L_00_10c5:
    inc l
    jr nz, .L_00_10b8
    ld a, c
    ld de, RstBankSwitch
.countBits:  ; in LinkCheckSync: bit-counting loop
    rlca
    jr nc, .countNext
    inc d
.countNext::  ; in LinkCheckSync: loop step
    dec e
    jr nz, .countBits
    ld a, b
    and a, $01
    ld b, a
    ld a, d
    and a, $01
    rlca
    or a, b
    ld [$c27e], a
    ld a, $01
    ld [$c27f], a
    ret
UpdateGameFrame::  ; per-frame game update
    ld a, [$c272]
    inc a
    ld [$c272], a
    ld a, [$c263]
    or a, a
    jr z, .L_00_10f6
    farcall LinkStartTwoPlayerGameEntry
.L_00_10f6:
    call MoveAllObjects
    ld a, [$c9b1]
    or a, a
    jr z, .L_00_1111
    ld a, [$c3e0]
    or a, a
    jr nz, .L_00_1111
    xor a, a
    ld [$c9b1], a
    ld a, [wPanelFlags]
    and a, $a1
    call z, RedrawScreen
.L_00_1111:
    call UpdateMissiles
    call TickItemCooldowns
    call CheckMissileHits
    call TickTriggerTimers
    call UpdateEventTimersEntry
    farcall TickEffectTimersEntry
    call UpdateActors
    call TickHitFlashes
    call HandleWhirlpool
    call UpdateScreenShakeEntry
    call CheckStoryEvents
    call ReenterAreaOnFlag
    farcall UpdateEmittersEntry
    ld a, [$c262]
    or a, a
    call nz, ReturnToCastle
    ld a, [$cf4c]
    or a, a
    jr z, .L_00_114b
    farcall HideObjectsInOtherRoomsEntry
.L_00_114b:
    ld a, [wPanelFlags]
    and a, $a1
    ret nz
    call UpdateObjectSpritesEntry
    jp UpdateMissileSpritesEntry
StartObjectMoveSliding::  ; object L
    ld h, $c3
    ld b, a
    ld a, [hl]
    or a, a
    ret nz
    push bc
    push hl
    push bc
    xor a, a
    ldh [$ffb2], a
    ld a, b
    call StartObjectMove
    pop bc
    pop hl
    ld a, [hl]
    or a, a
    jr nz, .L_00_11b2
    ldh a, [$ffb2]
    or a, a
    jr nz, .L_00_11ad
    ld a, b
    call VectorToDirection
    ld b, c
    inc b
    dec c
    call NextRandom
    rlca
    jr c, .L_00_1183
    dec b
    dec b
    inc c
    inc c
.L_00_1183:
    push bc
    ld a, c
    call DirectionToVector
    ld a, c
    push hl
    call StartObjectMove
    pop hl
    pop bc
    ld a, [hl]
    or a, a
    jr nz, .L_00_11b2
    ld a, b
    call DirectionToVector
    ld a, c
    push hl
    call StartObjectMove
    pop hl
    ld a, [hl]
    or a, a
    jr nz, .L_00_11b2
    ld a, [$cf34]
    or a, a
    jr nz, .L_00_11ad
    inc a
    ld [$cf34], a
    sfx $04
.L_00_11ad:
    pop bc
    push bc
    ld a, b
    jr .L_00_11b8
.L_00_11b2:
    push af
    xor a, a
    ld [$cf34], a
    pop af
.L_00_11b8:
    pop bc
    jp SetObjectSprite
CallPauseGame::  ; far call 6:PauseGame (Select bit of HandlePlayerInput)
    farcall PauseGameEntry
    ret
HandleInput::  ; read the pad (or the link partner's)
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_11db
    call LinkDecodeReceivedInput
    ld b, a
    ld a, [$c21d]
    cp a, $e0
    ret z
    ld a, [$c25f]
    or a, a
    ret nz
    ld a, b
    cp a, $ff
    ret z
    jr .L_00_11de
.L_00_11db:
    call ReadJoypad
.L_00_11de:
    ld b, a
    ld [$c259], a
    ld a, [wPanelFlags]
    bit 7, a
    jr nz, .L_00_11f8
    bit 5, a
    jr nz, .sceneInput
    rrca
    jr nc, HandlePlayerInput
    ld h, b
    ld l, $50
    farcall InventoryHandleInputEntry
    ret
.L_00_11f8:
    ld h, b
    ld l, $00
    farcall TalkHandleInputEntry
    ret
.sceneInput:  ; in HandleInput: pass the pad to the scene handler (bank 6)
    ld h, b
    ld l, $00
    farcall SceneHandleInputEntry
    ret
HandlePlayerInput::  ; player 1 (slot $e0): turn the pad into a move (StartObjectMoveSliding)
    ld de, wAttackPose
    ld hl, wLiveMissile
    call MaskPadWhileShotLive
    ld a, [$c259]
    or a, a
    jr nz, .L_00_1220
    ld a, [wInvCursor1]
    and a, $7f
    ld [wInvCursor1], a
    ret
.L_00_1220:
    ld a, [wInvCursor1]
    rlca
    ret c
    ld a, b
    rla
    jr nc, .L_00_122d
    ld a, $70
    jr .L_00_1240
.L_00_122d:
    rla
    jr nc, .L_00_1234
    ld a, $f0
    jr .L_00_1240
.L_00_1234:
    rla
    jr nc, .L_00_123b
    ld a, $0f
    jr .L_00_1240
.L_00_123b:
    rla
    jr nc, .L_00_1265
    ld a, $07
.L_00_1240:
    ld [wPlayerFacing], a
    ld c, a
    ld a, b
    and a, $03
    jr z, .L_00_1256
    ld hl, $c5e0
    ld a, [hl]
    xor a, $04
    ld [hl], a
    ld a, c
    call SetObjectSprite
    jr .L_00_125c
.L_00_1256:
    ld a, c
    ld l, $e0
    call StartObjectMoveSliding
.L_00_125c:
    ld a, [$c259]
    swap a
    rla
    rla
    jr .useItems
.L_00_1265:
    rla
    jr nc, .pausePressed
    farcall OpenInventoryEntry
    ret
.pausePressed::  ; in HandlePlayerInput: pause check
    rla
    jp c, CallPauseGame
.useItems:  ; in HandlePlayerInput: use the equipped items
    ld de, wBItem
    ld hl, wLiveMissile
    rla
    push af
    call c, UseEquippedItem
    pop af
    ld de, $d618
    ld hl, $cae0
    rla
    ret nc
    jp UseEquippedItem
ProtectVisibleMetatiles::  ; BG metatile cache is full: mark the slots of the 10 x 10 visible BG cells as freshly used (age $7f at $c150 + slot
    ld a, [wPanelFlags]
    bit 0, a
    jr z, .L_00_1294
    farcall FreeUnownedItemIconSlotsEntry
    ret
.L_00_1294:
    ld d, h
    ld a, $01
    ld [$c208], a
    ldh a, [hAreaFlags]
    rla
    jr nc, .L_00_12a4
    ld a, $7f
    ld [$c177], a
.L_00_12a4:
    call GetBgCellIndexHere
    ld b, $0a
    ld h, $de
.L_00_12ab:
    ld c, $0a
    push hl
.L_00_12ae:
    ld a, [hl]
    cp a, $28
    jr nc, .L_00_12b9
    add a, $50
    ld e, a
    ld a, $7f
    ld [de], a
.L_00_12b9:
    call NextBgCellInRow
    dec c
    jr nz, .L_00_12ae
    pop hl
    ld a, l
    add a, $10
    ld l, a
    dec b
    jr nz, .L_00_12ab
    ret
GetMetatileSlotVariant::  ; as GetMetatileSlot with the variant (wC202) taken from A
    ld [wMetatileVariant], a
GetMetatileSlot::  ; A = cell value: find it (with variant wC202) in the metatile cache ($c128 keys
    push hl
    push bc
    ld hl, wMetatileKeys
    ld b, a
    or a, a
    jr nz, .L_00_12d9
    ld l, $50
    jp .L_00_1362
.L_00_12d9:
    ld c, $28
.L_00_12db:
    inc h
    ld a, [hl]
    dec h
    or a, a
    jr z, .L_00_12e4
    ld a, [hl+]
    jr .L_00_1300
.L_00_12e4:
    ld a, [hl+]
    cp a, $ff
    jr z, .L_00_130f
    cp a, $b8
    jr nz, .L_00_12ef
    ld a, $cc
.L_00_12ef:
    cp a, $d5
    jr c, .L_00_1300
    push hl
    sub a, $d5
    add a, $af
    ld l, a
    ld a, $3f
    adc a, $00
    ld h, a
    ld a, [hl]
    pop hl
.L_00_1300:
    cp a, b
    jr nz, .L_00_130f
    inc h
    dec l
    ld a, [wMetatileVariant]
    cp a, [hl]
    push af
    inc l
    dec h
    pop af
    jr z, .L_00_1362
.L_00_130f:
    dec c
    jr nz, .L_00_12db
    ld a, [$c9b4]
    or a, a
    jr z, .L_00_132e
    ld c, a
    ld a, b
    bit 0, c
    jr z, .L_00_1324
    cp a, $c4
    jr nz, .L_00_1324
    ld b, $dd
.L_00_1324:
    bit 1, c
    jr z, .L_00_132e
    cp a, $c2
    jr nz, .L_00_132e
    ld b, $fb
.L_00_132e:
    ld l, $28
    ld c, $28
.L_00_1332:
    ld a, [hl+]
    inc a
    jr z, .L_00_1374
    dec c
    jr nz, .L_00_1332
    push de
    ld a, [$c208]
    or a, a
    jr nz, .L_00_1345
    push bc
    call ProtectVisibleMetatiles
    pop bc
.L_00_1345:
    ld hl, wMetatileKeep
    ld c, $28
.L_00_134a:
    ld a, [hl+]
    or a, a
    jr z, .L_00_1354
    dec c
    jr nz, .L_00_134a
    jp CallDebugMonitor
.L_00_1354:
    dec l
    ld a, $7f
    ld [hl+], a
    ld a, l
    sub a, $28
    ld l, a
    call ClearEvictedSlotRefs
    pop de
    jr .L_00_1374
.L_00_1362:
    ld a, l
    sub a, $29
    ld b, a
    add a, $50
    ld l, a
    ld a, $7f
    ld [hl], a
    xor a, a
    ld [wMetatileVariant], a
    ld a, b
    pop bc
    pop hl
    ret
.L_00_1374:
    dec l
    ld [hl], b
    ld a, [wMetatileVariant]
    inc h
    ld [hl], a
    dec h
    call QueueMetatileLoad
    ld b, a
    xor a, a
    ld [wMetatileVariant], a
    ld a, b
    pop bc
    pop hl
    ret
GetSpriteTileSlot::  ; A = sprite number: find it in the OBJ tile cache ($c180
    push de
    push hl
    push bc
    ld hl, wSpriteKeys
    ld b, a
    ld c, $2f
.L_00_1391:
    ld a, [hl+]
    cp a, b
    jr z, .L_00_13c7
    dec c
    jr nz, .L_00_1391
    ld l, $80
    ld c, $2f
.L_00_139c:
    ld a, [hl+]
    inc a
    jr z, .L_00_13db
    dec c
    jr nz, .L_00_139c
    push de
    push bc
    call ProtectVisibleSpriteTiles
    ld b, $08
.L_00_13aa:
    ld hl, $c480
    ld de, $ff2f
.L_00_13b0:
    ld a, [hl]
    cp a, d
    jr nc, .L_00_13b6
    ld d, a
    ld c, l
.L_00_13b6:
    inc l
    dec e
    jr nz, .L_00_13b0
    ld l, c
    ld h, $c1
    ld a, $ff
    ld [hl+], a
    dec b
    jr nz, .L_00_13aa
    pop bc
    pop de
    jr .L_00_13db
.L_00_13c7:
    ld h, $c4
    dec l
    ld a, $7f
    ld [hl], a
    ld a, l
    sub a, $80
.L_00_13d0:
    pop bc
    pop hl
    pop de
    rlca
    rlca
    cp a, $80
    ret c
    add a, $20
    ret
.L_00_13db:
    dec l
    ld [hl], b
    push hl
    ld hl, $c480
    ld c, $2f
.L_00_13e3:
    ld a, [hl]
    or a, a
    jr z, .L_00_13e8
    dec [hl]
.L_00_13e8:
    inc l
    dec c
    jr nz, .L_00_13e3
    pop hl
    call QueueSpriteTileLoad
    jr .L_00_13d0
QueueSpriteTileLoad::  ; queue sprite tile slot (L - $80) for LoadSpriteTiles at $c27f + wC227
    ld a, l
    sub a, $80
    ld b, a
    ld h, $c2
    di
    ld a, [wSpriteLoadCount]
    inc a
    ld [wSpriteLoadCount], a
    add a, $7f
    ld l, a
    ld a, b
    ld [hl], a
    ei
    ret
QueueBgCellDraw::  ; A = metatile slot
    push hl
    push de
    push bc
    ld e, a
    rlca
    rlca
    ld b, a
    ld a, e
    add a, $28
    ld e, a
    ld d, $c1
    ld a, [de]
    ld d, $98
    bit 7, a
    jr nz, .L_00_1428
    cp a, $09
    jr nc, .L_00_1428
    or a, a
    jr z, .L_00_1428
    dec a
    swap a
    or a, $08
    ld d, a
.L_00_1428:
    ld a, l
    and a, $f0
    rlca
    rlca
    ld h, a
    and a, $03
    add a, d
    ld d, a
    ld a, h
    and a, $c0
    ld h, a
    ld a, l
    and a, $0f
    rlca
    add a, h
    ld e, a
    ld h, $dd
.L_00_143e:
    ldh a, [hBgQueueRead]
    ld c, a
    ldh a, [hBgQueueWrite]
    add a, $03
    inc a
    jr z, .L_00_1449
    dec a
.L_00_1449:
    cp a, c
    jr z, .L_00_143e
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
    jr z, .L_00_145b
    dec a
.L_00_145b:
    ldh [hBgQueueWrite], a
    ei
    pop bc
    pop de
    pop hl
    ret
RedrawScreenBlank::  ; blank BGP and OBP0
    ldh a, [rOBP0]
    push af
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
    call RedrawScreen
    ld a, $e4
    ldh [rBGP], a
    pop af
    ldh [rOBP0], a
    ret
RedrawScreen::  ; redraw the whole visible map: every metatile row from the scroll position (DrawRowAt
    ld hl, wMetatileKeep
    ld bc, $0028
    call FillBytes
    xor a, a
    ld [$c208], a
    call GetPlayerMapAddr
    ldh a, [hMapWidthHalf]
    srl a
    ld c, a
    ld b, $00
.L_00_148c:
    push bc
    push hl
    call DrawRowAt
.L_00_1491:
    ld a, [wMetatileCount]
    or a, a
    jr nz, .L_00_1491
    pop hl
    pop bc
    ld a, c
    add a, l
    ld l, a
    jr nc, .L_00_149f
    inc h
.L_00_149f:
    ld a, b
    add a, $10
    ld b, a
    cp a, $a0
    jr nz, .L_00_148c
.L_00_14a7:
    ld a, [wMetatileCount]
    or a, a
    jr nz, .L_00_14a7
    ldh a, [hBgQueueRead]
    ld b, a
    ldh a, [hBgQueueWrite]
    cp a, b
    jr nz, .L_00_14a7
    ret
LoadMetatiles::  ; copy metatile graphics to VRAM; cells $11-$3c from bank 11 when hAreaFlags & $18 (outdoor, FORMATS 4)
    push hl
    push de
    ld b, $02
.L_00_14ba:
    push bc
    dec a
    ld [wMetatileCount], a
    ld l, a
    ld h, $c1
    ld a, [hl]
    ld c, a
    add a, $28
    ld l, a
    ld b, $0f
    inc h
    ld a, [hl]
    dec h
    or a, a
    jr z, .L_00_14d4
    ld b, $0c
    inc h
    jr .L_00_1517
.L_00_14d4:
    ldh a, [$ffb4]
    and a, $18
    jr z, .L_00_1517
    ld a, [hl]
    cp a, $3d
    jr nc, .L_00_1517
    ld d, $11
    cp a, d
    jr c, .L_00_1517
    cp a, $1f
    jr c, .L_00_1502
    ld d, $1e
    cp a, $2c
    jr c, .L_00_1517
    cp a, $31
    jr c, .L_00_1502
    ld d, $21
    cp a, $34
    jr z, .L_00_1502
    cp a, $35
    jr z, .L_00_1502
    cp a, $3c
    jr nz, .L_00_1517
    ld d, $27
.L_00_1502:
    ld a, $0b
    ld [rROMB], a
    ldh a, [$ffb4]
    and a, $10
    jr nz, .L_00_1513
    ld a, [hl]
    sub a, d
    add a, $16
    jr .L_00_151c
.L_00_1513:
    ld a, [hl]
    sub a, d
    jr .L_00_151c
.L_00_1517:
    ld a, b
    ld [rROMB], a
    ld a, [hl]
.L_00_151c:
    rrca
    rrca
    ld b, a
    and a, $c0
    ld e, a
    ld a, b
    and a, $3f
    add a, $40
    ld d, a
    rrc c
    rrc c
    ld a, c
    and a, $3f
    add a, $90
    cp a, $98
    jr c, .L_00_1537
    sub a, $10
.L_00_1537:
    ld h, a
    ld a, c
    and a, $c0
    ld l, a
    call Copy64Bytes
    pop bc
    dec b
    jr z, .L_00_154a
    ld a, [wMetatileCount]
    or a, a
    jp nz, .L_00_14ba
.L_00_154a:
    pop de
    pop hl
    ldh a, [hCurBank]
    ld [rROMB], a
    ret
LoadSpriteTiles::  ; VBlank: copy queued sprite metatiles (bank 13
    push hl
    push de
    ld b, $02
.L_00_1556:
    push bc
    dec a
    ld [wSpriteLoadCount], a
    add a, $80
    ld l, a
    ld h, $c2
    ld a, [hl]
    cp a, $20
    jr c, .L_00_1567
    add a, $08
.L_00_1567:
    rrca
    rrca
    ld c, a
    ld a, [hl]
    add a, $80
    ld l, a
    ld h, $c1
    ld a, $0d
    ld [rROMB], a
    ld a, [hl]
    rrca
    rrca
    ld b, a
    and a, $c0
    ld e, a
    ld a, b
    and a, $3f
    add a, $40
    ld d, a
    ld a, c
    and a, $3f
    add a, $80
    ld h, a
    ld a, c
    and a, $c0
    ld l, a
    call Copy64Bytes
    pop bc
    dec b
    jr z, .L_00_159a
    ld a, [wSpriteLoadCount]
    or a, a
    jp nz, .L_00_1556
.L_00_159a:
    pop de
    pop hl
    ldh a, [hCurBank]
    ld [rROMB], a
    ret
FlushBgQueue::  ; VBlank: write the queued BG cells ($dd00
    push hl
    push de
    ld c, $10
    ld d, $dd
    ldh a, [hBgQueueWrite]
    ld b, a
    ldh a, [hBgQueueRead]
    ld e, a
    ld a, [$c226]
    or a, a
    jr z, .L_00_15da
.L_00_15b4:
    ld a, [de]
    ld l, a
    inc e
    ld a, [de]
    ld h, a
    inc e
    ld a, [de]
    ld [hl+], a
    add a, $02
    ld [hl-], a
    ld a, l
    add a, $20
    ld l, a
    jr nc, .L_00_15c6
    inc h
.L_00_15c6:
    ld a, [de]
    inc e
    inc a
    ld [hl+], a
    add a, $02
    ld [hl], a
    inc e
    jr z, .L_00_15d1
    dec e
.L_00_15d1:
    ld a, e
    cp a, b
    jr z, .L_00_15fb
    dec c
    jr nz, .L_00_15b4
    jr .L_00_15fb
.L_00_15da:
    ld a, [de]
    ld l, a
    inc e
    ld a, [de]
    ld h, a
    inc e
    rla
    jr nc, .L_00_1601
    ld a, [de]
    inc e
    ld [hl+], a
    add a, $02
    ld [hl-], a
    set 5, l
    dec a
    ld [hl+], a
    add a, $02
    ld [hl], a
    inc e
    jr z, .L_00_15f4
    dec e
.L_00_15f4:
    ld a, e
    cp a, b
    jr z, .L_00_15fb
    dec c
    jr nz, .L_00_15da
.L_00_15fb:
    ld a, e
    ldh [hBgQueueRead], a
    pop de
    pop hl
    ret
.L_00_1601:
    ld d, a
    ld a, h
    and a, $0f
    or a, $90
    ld h, a
    ld a, d
    ld d, $dd
    rla
    jr c, .L_00_1661
    rla
    jr c, .L_00_1641
    rla
    jr c, .L_00_1633
    ld a, [de]
    ld [hl], $9c
    inc l
    add a, $02
    ld [hl-], a
    set 5, l
    dec a
    ld [hl+], a
    add a, $02
    ld [hl], a
.L_00_1622:
    inc e
    inc e
    jr z, .L_00_1627
    dec e
.L_00_1627:
    ld a, e
    cp a, b
    jr z, .L_00_15fb
    dec c
    jr z, .L_00_15fb
    dec c
    jr nz, .L_00_15da
    jr .L_00_15fb
.L_00_1633:
    ld a, [de]
    ld [hl+], a
    add a, $02
    ld [hl-], a
    set 5, l
    ld [hl], $9d
    inc l
    inc a
    ld [hl], a
    jr .L_00_1622
.L_00_1641:
    rla
    jr c, .L_00_1651
    ld a, [de]
    ld [hl+], a
    add a, $02
    ld [hl-], a
    dec a
    set 5, l
    ld [hl+], a
    ld [hl], $9f
    jr .L_00_1622
.L_00_1651:
    ld a, [de]
    ld [hl+], a
    add a, $02
    ld [hl], $9e
    dec a
    dec l
    set 5, l
    ld [hl+], a
    add a, $02
    ld [hl], a
    jr .L_00_1622
.L_00_1661:
    rla
    jr c, .L_00_1686
    rla
    jr c, .L_00_1675
    ld a, [de]
    ld [hl+], a
    add a, $02
    ld [hl-], a
    set 5, l
    ld [hl], $9d
    inc l
    ld [hl], $9f
    jr .L_00_1622
.L_00_1675:
    ld a, [de]
    ld [hl], $9c
    inc l
    ld [hl], $9e
    dec l
    set 5, l
    inc a
    ld [hl+], a
    add a, $02
    ld [hl], a
    jp .L_00_1622
.L_00_1686:
    rla
    jr c, .L_00_169a
    ld a, [de]
    ld [hl], $9c
    add a, $02
    inc l
    ld [hl-], a
    set 5, l
    ld [hl], $9d
    inc l
    inc a
    ld [hl], a
    jp .L_00_1622
.L_00_169a:
    ld a, [de]
    ld [hl+], a
    ld [hl], $9e
    dec l
    set 5, l
    inc a
    ld [hl+], a
    ld [hl], $9f
    jp .L_00_1622
QueuePriceTagTiles::  ; cell $70 at BG address DE: when it is in the price-tag list ($c1b0)
    ld a, [$c1b2]
    inc a
    ld a, $70
    ret z
    push bc
    push hl
    ld c, $05
    ld hl, $c1b1
.L_00_16b6:
    ld a, [hl+]
    cp a, e
    jr nz, .L_00_16be
    ld a, [hl]
    cp a, d
    jr z, .draw
.L_00_16be:
    inc l
    inc l
    dec c
    jr nz, .L_00_16b6
.exit:  ; exit of QueuePriceTagTiles
    pop hl
    pop bc
    ld a, $70
    ret
.draw:  ; in QueuePriceTagTiles: build the tile write
    pop bc
    push bc
    push de
    ld a, c
    and a, $f0
    rlca
    rlca
    ld b, a
    and a, $03
    add a, $98
    ld d, a
    ld a, b
    and a, $c0
    ld b, a
    ld a, c
    and a, $0f
    rlca
    add a, b
    add a, $20
    ld e, a
    dec l
    dec l
    ld a, [hl]
    rlca
    add a, $8f
    ld c, a
    ld a, $3f
    adc a, $00
    ld b, a
    ld hl, $c2bc
.L_00_16f1:
    ld a, [hl]
    inc a
    jr nz, .L_00_16f1
.L_00_16f5:
    ld l, $b0
    ld a, [hl]
    inc a
    jr z, .writeTile
    inc l
    inc l
    inc l
    inc l
    jr .L_00_16f5
.writeTile::  ; in QueuePriceTagTiles: write one queued tile
    ld a, [bc]
    inc bc
    di
    ld [hl], d
    inc l
    ld [hl], e
    inc l
    ld [hl+], a
    ld a, [bc]
    ld [hl], a
    ei
    ld a, $04
    call RequestVBlankUpdate
    pop de
    jr .exit
DrawColumnRight::  ; scrolling right: draw the metatile column that comes into view at the right edge; HL = map cell of the screen
    ldh a, [hMapWidthHalf]
    ld b, a
    rrca
    dec a
    ld c, a
    and a, l
    add a, $04
    inc c
    cp a, c
    jr c, .L_00_1735
    push af
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_1732
    ld a, c
    dec a
    cpl
    and a, l
    add a, $05
    ld l, a
    pop af
    jr .L_00_1735
.L_00_1732:
    pop af
    ld h, $f0
.L_00_1735:
    ld a, l
    add a, $04
    ld l, a
    jr nc, .L_00_173c
    inc h
.L_00_173c:
    ld a, b
    rlca
    cpl
    inc a
    add a, l
    ld l, a
    jr c, .L_00_1745
    dec h
.L_00_1745:
    ld bc, $0090
DrawColumnAt::  ; draw 10 metatiles down from map cell HL at pixel offset BC from the scroll position (cache
    ld d, h
    ld e, l
    call GetBgCellIndex
    ld h, $de
    ld c, $0a
    ldh a, [hMapWidthHalf]
    rrca
    ld b, a
.L_00_1755:
    ld a, $cf
    cp a, d
    jr nc, .L_00_1760
    ld a, [wMapLastPage]
    cp a, d
    jr nc, .L_00_1769
.L_00_1760:
    xor a, a
    ld [wMetatileVariant], a
    ld a, [wOutsideCell]
    jr .L_00_1771
.L_00_1769:
    call ResolveCellForDrawEntry
    cp a, $70
    call z, QueuePriceTagTiles
.L_00_1771:
    call GetMetatileSlot
    cp a, [hl]
    jr z, .L_00_177b
    ld [hl], a
    call QueueBgCellDraw
.L_00_177b:
    ld a, b
    add a, e
    ld e, a
    jr nc, .L_00_1781
    inc d
.L_00_1781:
    ld a, l
    add a, $10
    ld l, a
    dec c
    jr nz, .L_00_1755
    ret
DrawColumnLeft::  ; scrolling left: draw the metatile column that comes into view at the left edge
    ldh a, [hMapWidthHalf]
    ld b, a
    rrca
    dec a
    ld c, a
    and a, l
    sub a, $04
    rla
    jr nc, .L_00_1797
    ld h, $f0
.L_00_1797:
    ld a, b
    rlca
    add a, $04
    cpl
    inc a
    add a, l
    ld l, a
    jr c, .L_00_17a2
    dec h
.L_00_17a2:
    ld bc, $00f0
    jp DrawColumnAt
DrawRowTop::  ; scrolling up: draw the metatile row that comes into view at the top (B = $f0)
    ld b, $f0
DrawRowAt::  ; draw 10 (11 in area $5a) metatiles along a row from map cell HL
    ldh a, [hMapWidthHalf]
    ld c, a
    rrca
    dec a
    and a, l
    sub a, $04
    rla
    jr nc, .L_00_17b9
    ld a, h
    add a, $10
    ld h, a
.L_00_17b9:
    ld a, c
    rlca
    add a, $04
    cpl
    inc a
    add a, l
    ld l, a
    jr c, DrawRowCells
    dec h
DrawRowCells::  ; HL = map address of a row start: queue the BG draw of one row of cells (10 or 11 cells wide)
    ld c, $00
    ld d, h
    ld e, l
    call GetBgCellIndex
    ld h, $de
    ld c, $0a
    ld a, [wCurArea]
    cp a, $5a
    jr nz, .L_00_17d7
    inc c
.L_00_17d7:
    ldh a, [hMapWidthHalf]
    rrca
    dec a
    ld b, a
.cell:  ; in DrawRowCells: per-cell loop
    ld a, $cf
    cp a, d
    jr nc, .L_00_17e7
    ld a, [wMapLastPage]
    cp a, d
    jr nc, .L_00_17f0
.L_00_17e7:
    xor a, a
    ld [wMetatileVariant], a
    ld a, [wOutsideCell]
    jr .L_00_17f8
.L_00_17f0:
    call ResolveCellForDrawEntry
    cp a, $70
    call z, QueuePriceTagTiles
.L_00_17f8:
    call GetMetatileSlot
    cp a, [hl]
    jr z, .nextCell
    ld [hl], a
    call QueueBgCellDraw
.nextCell:  ; in DrawRowCells: advance to the next cell
    ld a, e
    and a, b
    cp a, b
    jr nz, .L_00_1813
    ld a, d
    cp a, $d8
    jr c, .L_00_1811
    sub a, $10
    ld d, a
    jr .L_00_1813
.L_00_1811:
    ld d, $f0
.L_00_1813:
    inc de
    call NextBgCellInRow
    dec c
    jr nz, .cell
    ret
DrawRowBottom::  ; scrolling down: draw the metatile row that comes into view at the bottom (B = $90)
    ldh a, [hMapWidthHalf]
    ld b, a
    rrca
    dec a
    and a, l
    sub a, $04
    rla
    jr nc, .L_00_182a
    ld a, h
    add a, $10
    ld h, a
.L_00_182a:
    ld a, b
    rlca
    add a, l
    jr nc, .L_00_1830
    inc h
.L_00_1830:
    add a, $fc
    ld l, a
    jr c, .L_00_1836
    dec h
.L_00_1836:
    ld b, $90
    jp DrawRowCells
GlobalToSectionHalfCells::  ; overworld: turn global half-cells (E
    ldh a, [hAreaFlags]
    and a, $10
    ret z
    ld a, e
    cp a, $2e
    jr c, .L_00_184d
    sub a, $2e
    cp a, $2e
    jr c, .L_00_184d
    sub a, $2e
.L_00_184d:
    add a, $09
    ld e, a
    ld a, d
    cp a, $2e
    jr c, .L_00_185d
    sub a, $2e
    cp a, $2e
    jr c, .L_00_185d
    sub a, $2e
.L_00_185d:
    add a, $09
    ld d, a
    ret
IsBlocked::  ; is the half-cell (E, D) blocked? overworld: the bitmap OverworldWalk; elsewhere the wMap cell
    push de
    ldh a, [hAreaFlags]
    and a, $10
    jp z, .L_00_18fe
    ld a, $ff
    ld [wBlockedCell], a
    ld a, e
    ld c, $89
    cp a, $ff
    jr z, .L_00_1881
    ld c, $00
    cp a, $8a
    jr z, .L_00_1881
    cp a, $8b
    jr nz, .L_00_1882
    ld c, $01
.L_00_1881:
    ld e, c
.L_00_1882:
    ld a, d
    ld c, $89
    cp a, $ff
    jr z, .L_00_1895
    ld c, $00
    cp a, $8a
    jr z, .L_00_1895
    cp a, $8b
    jr nz, .L_00_1896
    ld c, $01
.L_00_1895:
    ld d, c
.L_00_1896:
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
    jr nc, .L_00_18ac
    inc h
.L_00_18ac:
    add a, e
    ld e, a
    jr nc, .L_00_18b1
    inc h
.L_00_18b1:
    srl h
    rr a
    srl h
    rr a
    srl h
    rr a
    add a, $15
    ld l, a
    ld a, h
    adc a, $40
    ld h, a
    di
    ldh a, [hCurBank]
    ld c, a
    ld a, $03
    rst $08
    ld a, [hl]
    ld b, a
    ld a, c
    rst $08
    ei
    ld a, e
    and a, $07
    add a, $45
    ld l, a
    ld h, $41
    ld a, [hl]
    and a, b
    jr nz, .L_00_18de
    pop de
    ret
.L_00_18de:
    ld a, [$d639]
    and a, $40
    jr nz, .L_00_18e9
    pop de
    or a, $ff
    ret
.L_00_18e9:
    pop de
    ld a, d
    cp a, $23
    jr nz, .L_00_18f5
    ld a, e
    sub a, $23
    ret z
    dec a
    ret
.L_00_18f5:
    cp a, $2b
    ret nz
    ld a, e
    sub a, $27
    ret z
    dec a
    ret
.L_00_18fe:
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    ld [wBlockedCell], a
    ld b, a
    pop de
    ld a, b
    cp a, $5e
    jr z, .L_00_1915
    cp a, $5f
    jr nz, .L_00_191d
.L_00_1915:
    ld a, [$c204]
    or a, a
    jr z, .L_00_1965
    xor a, a
    ret
.L_00_191d:
    cp a, $41
    jr nz, .L_00_193c
    ld a, [$c268]
    or a, a
    ld a, $41
    jr nz, .L_00_193c
    ldh a, [hCurObject]
    ld l, a
    ld h, $c4
    ld a, [hl]
    cp a, $26
    jr z, .L_00_1939
    cp a, $30
    ld a, $41
    jr nz, .L_00_193c
.L_00_1939:
    or a, $ff
    ret
.L_00_193c:
    cp a, $81
    jr z, .L_00_1948
    cp a, $83
    jr z, .L_00_1948
    cp a, $85
    jr nz, .L_00_195a
.L_00_1948:
    ld a, [$c268]
    or a, a
    jr nz, .L_00_1958
.L_00_194e:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c5
    ld a, [hl]
    cpl
    and a, $08
    ret
.L_00_1958:
    xor a, a
    ret
.L_00_195a:
    cp a, $42
    jr nz, .L_00_1965
    ld a, [$c268]
    or a, a
    ret nz
    jr .L_00_194e
.L_00_1965:
    ldh a, [hAreaFlags]
    and a, $08
    ld a, b
    jr z, .L_00_199d
    ld l, $11
    cp a, l
    jr c, .L_00_199d
    cp a, $1f
    jr c, .L_00_198f
    ld l, $1e
    cp a, $2c
    jr c, .L_00_199d
    cp a, $31
    jr c, .L_00_198f
    ld l, $21
    cp a, $34
    jr z, .L_00_198f
    cp a, $35
    jr z, .L_00_198f
    ld l, $27
    cp a, $3c
    jr nz, .L_00_199d
.L_00_198f:
    sub a, l
    ld b, a
    srl a
    add a, $90
    ld l, a
    ld a, $41
    adc a, $00
    ld h, a
    jr .L_00_19a2
.L_00_199d:
    srl a
    ld h, $40
    ld l, a
.L_00_19a2:
    ld a, [hl]
    bit 0, b
    jr nz, .L_00_19a9
    swap a
.L_00_19a9:
    ld b, a
    ld a, $08
    bit 0, d
    jr z, .L_00_19b2
    ld a, $02
.L_00_19b2:
    bit 0, e
    jr z, .L_00_19b7
    rrca
.L_00_19b7:
    and a, b
    ret z
    ld a, [$c268]
    or a, a
    ret nz
    ldh a, [hCurObject]
    ld l, a
    ld h, $c5
    ld a, [hl]
    and a, $08
    jr z, .L_00_19e5
    push de
    call HalfCellsToMapAddr
    ld a, [hl]
    push hl
    call FireTrigger
    pop hl
    push af
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    ld [wBlockedCell], a
    pop af
    jr z, .L_00_19e4
    call BumpCell
    pop de
    ret
.L_00_19e4:
    pop de
.L_00_19e5:
    or a, $ff
    ret
WrapToEdge::  ; arrival 15: wrap the player's position to the opposite edge of the area
    ld h, $c1
    ldh a, [hMapWidthHalf]
    sub a, $02
    ld c, a
    ld a, [hl]
    or a, a
    jr nz, .L_00_19f6
    ld a, c
    jr .L_00_19fa
.L_00_19f6:
    cp a, c
    jr nz, .L_00_19fb
    xor a, a
.L_00_19fa:
    ld [hl], a
.L_00_19fb:
    inc h
    ld a, [wMapHeight]
    sub a, $02
    ld c, a
    ld a, [hl]
    or a, a
    jr nz, .L_00_1a09
    ld a, c
    jr .L_00_1a0c
.L_00_1a09:
    cp a, c
    ret nz
    xor a, a
.L_00_1a0c:
    ld [hl], a
    ret
RemoveObjectFromArea::  ; A = object slot: remember it in $c21d
    ld [$c21d], a
    ldh [hOamDmaPending], a
    push hl
    ld l, a
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    xor a, a
    ld [hl], a
    dec h
    res 1, [hl]
    pop hl
    ret
FindEntranceTo::  ; find the overworld entrance (kind-3 entry) whose destination is A; DE = it, unchanged if none
    ld b, a
    ld hl, $c301
    ld a, [wEntryCount]
    ld c, a
.L_00_1a2b:
    ld a, [hl+]
    and a, $c0
    cp a, $c0
    jr nz, .L_00_1a36
    ld a, [hl]
    cp a, b
    jr z, .L_00_1a3c
.L_00_1a36:
    inc l
    inc l
    dec c
    jr nz, .L_00_1a2b
    ret
.L_00_1a3c:
    dec l
    dec l
    ld d, h
    ld e, l
    ret
DrawScrollEdges::  ; after a scroll step (hFF8F dy
    ld a, [wPanelFlags]
    and a, $a1
    ret nz
    call SwitchOverworldSection
    ld de, wMetatileKeep
    ld c, $28
    xor a, a
.L_00_1a50:
    ld [de], a
    inc e
    dec c
    jr nz, .L_00_1a50
    ld [$c208], a
    ldh a, [hScrollStepX]
    or a, a
    jr z, .L_00_1a6b
    ld b, a
    ldh a, [hScrollStepY]
    or a, a
    jr nz, .L_00_1a75
    bit 7, b
    jp z, DrawColumnRight
    jp DrawColumnLeft
.L_00_1a6b:
    ldh a, [hScrollStepY]
    bit 7, a
    jp nz, DrawRowTop
    jp DrawRowBottom
.L_00_1a75:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_1ad2
    ld e, [hl]
    inc h
    ld d, [hl]
    call GlobalToSectionHalfCells
    ldh a, [hScrollStepX]
    push af
    add a, e
    ld e, a
    call HalfCellsToMapAddr
    ldh a, [hScrollStepY]
    push af
    xor a, a
    ldh [hScrollStepY], a
    call SwitchOverworldSection
    ldh a, [hScrollStepX]
    bit 7, a
    jr nz, .L_00_1aa2
    call DrawColumnRight
    jr .L_00_1aa5
.L_00_1aa2:
    call DrawColumnLeft
.L_00_1aa5:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    call GlobalToSectionHalfCells
    pop af
    ldh [hScrollStepY], a
    add a, d
    ld d, a
    call HalfCellsToMapAddr
    xor a, a
    ldh [hScrollStepX], a
    call SwitchOverworldSection
    ldh a, [hScrollStepY]
    bit 7, a
    jr z, .L_00_1ac9
    call DrawRowTop
    jr .L_00_1acc
.L_00_1ac9:
    call DrawRowBottom
.L_00_1acc:
    pop af
    ldh [hScrollStepX], a
    jp SwitchOverworldSection
.L_00_1ad2:
    ldh a, [hScrollStepX]
    add a, [hl]
    ld e, a
    inc h
    ld d, [hl]
    call HalfCellsToMapAddr
    ldh a, [hScrollStepX]
    bit 7, a
    jr nz, .L_00_1ae6
    call DrawColumnRight
    jr .L_00_1ae9
.L_00_1ae6:
    call DrawColumnLeft
.L_00_1ae9:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    ldh a, [hScrollStepY]
    inc h
    add a, [hl]
    ld d, a
    call HalfCellsToMapAddr
    ldh a, [hScrollStepY]
    bit 7, a
    jr z, .L_00_1b02
    call DrawRowTop
    jr .L_00_1b05
.L_00_1b02:
    call DrawRowBottom
.L_00_1b05:
    ldh a, [hScrollStepY]
    inc a
    ret nz
    ldh a, [hScrollStepX]
    inc a
    ret nz
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ldh a, [hScrollStepX]
    add a, [hl]
    ld e, a
    ldh a, [hScrollStepY]
    inc h
    add a, [hl]
    ld d, a
    call HalfCellsToMapAddr
    ld b, $f0
    ldh a, [hMapWidthHalf]
    ld c, a
    rrca
    dec a
    and a, l
    sub a, $04
    rla
    jr nc, .L_00_1b2f
    ld a, h
    add a, $10
    ld h, a
.L_00_1b2f:
    ld a, c
    rlca
    add a, $04
    cpl
    inc a
    add a, l
    ld l, a
    jr c, .L_00_1b3a
    dec h
.L_00_1b3a:
    ld c, $ff
    ld d, h
    ld e, l
    call GetBgCellIndex
    ld h, $de
    ld c, $0a
    ldh a, [hMapWidthHalf]
    rrca
    dec a
    ld b, a
    ld a, $cf
    cp a, d
    jr nc, .L_00_1b55
    ld a, [wMapLastPage]
    cp a, d
    jr nc, .L_00_1b5e
.L_00_1b55:
    xor a, a
    ld [wMetatileVariant], a
    ld a, [wOutsideCell]
    jr .L_00_1b66
.L_00_1b5e:
    call ResolveCellForDrawEntry
    cp a, $70
    call z, QueuePriceTagTiles
.L_00_1b66:
    call GetMetatileSlot
    cp a, [hl]
    ret z
    ld [hl], a
    jp QueueBgCellDraw
CheckGhostContact::  ; StartObjectMove
    ld l, a
    ld h, $cb
    bit 6, [hl]
    jr nz, .L_00_1bb8
    ld h, $c1
    ldh a, [hScrollStepX]
    sra a
    add a, [hl]
    ld e, a
    ldh a, [hScrollStepY]
    sra a
    inc h
    add a, [hl]
    inc a
    ld d, a
    ld hl, $cde3
    ld b, h
    ld c, $c5
.L_00_1b8c:
    ld a, [hl]
    cp a, $32
    jr z, .L_00_1b95
    cp a, $30
    jr nz, .L_00_1bb5
.L_00_1b95:
    ld h, c
    bit 1, [hl]
    jr z, .L_00_1bb4
    ld h, $c1
    ld a, [hl]
    sub a, e
    jr nz, .L_00_1ba9
    inc h
    ld a, [hl]
    dec h
    sub a, d
    inc a
    jr z, .L_00_1bbb
    ld a, [hl]
    sub a, e
.L_00_1ba9:
    inc a
    cp a, $03
    jr nc, .L_00_1bb4
    inc h
    ld a, [hl]
    sub a, d
    ret z
    inc a
    ret z
.L_00_1bb4:
    ld h, b
.L_00_1bb5:
    inc l
    jr nz, .L_00_1b8c
.L_00_1bb8:
    or a, $ff
    ret
.L_00_1bbb:
    ld h, b
    ld a, [hl]
    cp a, $32
    ret z
    push hl
    ldh a, [hCurObject]
    ld l, a
    cp a, $e2
    jr nz, .L_00_1bca
    pop hl
    ret
.L_00_1bca:
    ld a, l
    and a, $01
    rrca
    add a, $17
    ld e, a
    ld d, $d6
    ld bc, $c9b5
    bit 7, e
    jr z, .L_00_1bdc
    inc c
    inc c
.L_00_1bdc:
    ld a, [de]
    ld [bc], a
    ld a, $5c
    ld [de], a
    inc e
    inc c
    ld a, [de]
    ld [bc], a
    ld a, $5d
    ld [de], a
    ld a, $18
    call RequestVBlankUpdate
    sfx $88
    ld h, $cb
    set 6, [hl]
    ld h, $c5
    ld a, [hl]
    or a, $60
    ld [hl], a
    ld h, $c4
    ld [hl], $1c
    ld de, $0002
    ld c, $00
    push hl
    call FlipObjectFrameAndDraw
    pop hl
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_1c3f
    ld a, l
    xor a, $01
    ld l, a
    ld h, $c5
    bit 1, [hl]
    jr z, .L_00_1c3f
    ld [$cf57], a
    ld [$c21d], a
    res 1, [hl]
    cp a, $e0
    jr nz, .L_00_1c2f
    ld a, [wPanelFlags]
    and a, $a1
    jr z, .L_00_1c2f
    push hl
    farcall LeaveModalScreenClearEntry
    pop hl
.L_00_1c2f:
    xor a, a
    ld [wPanelFlags], a
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    ld [hl], $00
    call ClearObjectFlash
.L_00_1c3f:
    pop hl
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    call ClearObjectFlash
    call ClearObjectSlot
    ld hl, $c5e2
    bit 1, [hl]
    call nz, RemoveObject
    ld a, $ff
    ldh [$ffb2], a
    xor a, a
    ret
StartObjectMove::  ; object L tries to start a move by vector A: busy checks
    ld h, $c3
    ld b, a
    and a, [hl]
    ret nz
    ld h, $c0
    bit 4, [hl]
    jr z, .L_00_1c72
    call NextRandom
    and a, $10
    jr z, .L_00_1c70
    ldh [$ffb2], a
    ret
.L_00_1c70:
    res 4, [hl]
.L_00_1c72:
    ld h, $cb
    ld a, [hl]
    ldh [$ffaa], a
    and a, $0f
    ret nz
    ld h, $c3
    ld a, l
    ldh [hCurObject], a
    cp a, $e2
    jr nc, .L_00_1c86
    ld a, [hl]
    or a, a
    ret nz
.L_00_1c86:
    ld de, RstReset
    ld a, b
    and a, $70
    jr z, .L_00_1c95
    dec d
    bit 7, b
    jr nz, .L_00_1c95
    ld d, $02
.L_00_1c95:
    ld a, b
    and a, $07
    jr z, .L_00_1ca1
    dec e
    bit 3, b
    jr nz, .L_00_1ca1
    ld e, $02
.L_00_1ca1:
    ld a, d
    ldh [hScrollStepY], a
    ld a, e
    ldh [hScrollStepX], a
    ld h, $c1
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_1cc1
    push bc
    push de
    ld e, [hl]
    inc h
    ld d, [hl]
    call GlobalToSectionHalfCells
    pop bc
    ld a, b
    add a, d
    ld d, a
    ld a, c
    add a, e
    ld e, a
    pop bc
    jr .L_00_1cde
.L_00_1cc1:
    ldh a, [hMapWidthHalf]
    ld c, a
    ld a, [hl]
    add a, e
    cp a, $ff
.L_00_1cc8:
    jp z, .L_00_1dbc
    cp a, c
    jr z, .L_00_1cc8
    ld e, a
    ld a, [wMapHeight]
    ld c, a
    inc h
    ld a, [hl]
    add a, d
    cp a, $ff
    jr z, .L_00_1cc8
    cp a, c
    jr z, .L_00_1cc8
    ld d, a
.L_00_1cde:
    call HalfCellsToMapAddr
    push bc
    push hl
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ldh a, [hScrollStepX]
    sra a
    add a, [hl]
    ld e, a
    ldh a, [hScrollStepY]
    sra a
    inc h
    add a, [hl]
    inc a
    ld d, a
    ldh a, [$ffaa]
    bit 5, a
    jr z, .L_00_1d16
    bit 6, a
    jr z, .L_00_1d60
    ld [$c204], a
    call IsBlocked
    jr nz, .L_00_1d0c
    inc e
    call IsBlocked
.L_00_1d0c:
    push af
    xor a, a
    ld [$c204], a
    pop af
    jr nz, .L_00_1d89
    jr .L_00_1d5b
.L_00_1d16:
    bit 6, a
    jr z, .L_00_1d25
    call IsTerrainBlockedEntry
    jr nz, .L_00_1d89
    inc e
    call IsTerrainBlockedEntry
    jr .L_00_1d45
.L_00_1d25:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c5
    bit 4, [hl]
    jr z, .L_00_1d3c
    dec d
    call IsBlocked
    jr nz, .L_00_1d89
    inc e
    call IsBlocked
    jr nz, .L_00_1d89
    dec e
    inc d
.L_00_1d3c:
    call IsBlocked
    jr nz, .L_00_1d89
    inc e
    call IsBlocked
.L_00_1d45:
    jr nz, .L_00_1d89
    ld a, [wBlockedCell]
    cp a, $41
    jr z, .L_00_1d52
    cp a, $42
    jr nz, .L_00_1d5b
.L_00_1d52:
    ldh a, [hScrollStepY]
    or a, a
    jr nz, .L_00_1d5b
    bit 0, d
    jr z, .L_00_1d89
.L_00_1d5b:
    call IsMoverBlockedByObjectEntry
    jr nz, .L_00_1d9a
.L_00_1d60:
    pop hl
    ldh a, [hCurObject]
    cp a, $e0
    call z, DrawScrollEdges
    pop bc
    ldh a, [hCurObject]
    ld l, a
    ld a, b
    and a, $cc
    ld h, $c3
    or a, [hl]
    ld [hl], a
    ld a, l
    cp a, $e2
    jr nc, .L_00_1d85
    and a, $01
    add a, $b2
    ld e, a
    ld d, $c9
    ld a, [de]
    or a, a
    jr z, .L_00_1d85
    dec a
    ld [de], a
.L_00_1d85:
    ld a, [hl]
    jp SetObjectSpriteChecked
.L_00_1d89:
    ldh a, [$ffaa]
    rlca
    jr nc, .L_00_1d9a
    ld a, [wBlockedCell]
    cp a, $40
    jr z, .L_00_1d9a
    call CanPassBlockedCell
    jr z, .L_00_1d60
.L_00_1d9a:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c5
    bit 0, [hl]
    jr z, .L_00_1db3
    call TryPushBlockEntry
    jr z, .L_00_1d60
    ldh a, [hCurObject]
    cp a, $e3
    jr nc, .L_00_1db3
    call CheckGhostContact
    jr z, .L_00_1d60
.L_00_1db3:
    pop hl
    pop bc
    ldh a, [hCurObject]
    ld l, a
    ld a, b
    jp SetObjectSpriteChecked
.L_00_1dbc:
    ldh a, [hAreaFlags]
    and a, $40
    ret z
    ldh a, [hCurObject]
    cp a, $e2
    ret nc
    ld l, a
    call IsWarpSuppressed
    ret nz
    ld a, [wCurArea]
    push af
    ld hl, $c301
    ld a, [wEntryCount]
    ld c, a
.L_00_1dd6:
    ld a, [hl+]
    and a, $c0
    cp a, $c0
    jr z, .L_00_1de4
    inc l
    inc l
    dec c
    jr nz, .L_00_1dd6
    pop af
    ret
.L_00_1de4:
    ldh a, [hLinked]
    or a, a
    jr z, LinkEdgeCheckPartnerArea.enterTarget
    ld a, [$c21d]
    or a, a
    jr nz, LinkEdgeCheckPartnerArea
    ldh a, [hCurObject]
    ldh [$ffb2], a
    call RemoveObjectFromArea
    ld a, [hl]
    ld [$c21c], a
    ld a, $01
    ld [$c926], a
    pop af
    ld [$cf4e], a
    ret
.edgeAbort:  ; in StartObjectMove: abort an edge area change
    pop af
    ret
LinkRespawnViaAreaChange::  ; link play: after a player died with c926 = 1
    ld a, [$c21d]
    ldh [hCurObject], a
    ld a, [$cf4e]
    push af
    ld a, [$c21c]
    jr ChangeAreaAtEdge
LinkEdgeCheckPartnerArea::  ; link play
    ld a, [$c21c]
    cp a, $ff
    jr z, .enterTarget
    cp a, [hl]
    jr nz, StartObjectMove.edgeAbort
.enterTarget:  ; in LinkEdgeCheckPartnerArea: load the target area byte
    ld a, [hl]
ChangeAreaAtEdge::  ; A = target area
    call EnterArea
    call SnapScrollToCell
    pop af
    call FindEntranceTo
    ldh a, [hCurObject]
    ld l, a
    call PlaceOnArrival
    call PlaceCompanionsNearObject
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_1e40
    xor a, a
    ldh [hScrollStepY], a
    ldh [hScrollStepX], a
    call SwitchOverworldSection
.L_00_1e40:
    call CallSaveGame
    call DestroyObjectsAtPlayers
    jp RedrawScreenBlank
WrapOverworldCoord::  ; A = overworld half-cell coordinate: $ff becomes $89 and $8a becomes 0 (the 69-cell torus
    cp a, $ff
    jr nz, .L_00_1e50
    ld a, $89
    ret
.L_00_1e50:
    cp a, $8a
    ret nz
    xor a, a
    ret
WrapObjectToOverworld::  ; overworld only: apply WrapOverworldCoord to x and y of object L
    ldh a, [hAreaFlags]
    and a, $10
    ret z
    push hl
    ld h, $c1
    ld a, [hl]
    call WrapOverworldCoord
    ld [hl], a
    inc h
    ld a, [hl]
    call WrapOverworldCoord
    ld [hl], a
    pop hl
    ret
ShiftObjectSprites::  ; add (-D
    push hl
    ld a, d
    cpl
    inc a
    ld d, a
    ld a, e
    cpl
    inc a
    ld e, a
    ld hl, $c008
    ld a, [$c6e0]
    sub a, $02
    ld b, a
    ld a, l
.L_00_1e7d:
    cp a, b
    jr z, .L_00_1e9e
    ld a, [hl]
    or a, a
    jr nz, .L_00_1e89
    inc l
    ld a, [hl-]
    or a, a
    jr z, .L_00_1e9e
.L_00_1e89:
    ld a, [hl]
    add a, d
    ld [hl+], a
    ld a, [hl]
    add a, e
    ld [hl+], a
    inc l
    inc l
    ld a, [hl]
    add a, d
    ld [hl+], a
    ld a, [hl]
    add a, e
    ld [hl+], a
    ld a, $02
    ldh [hOamDmaPending], a
    add a, l
    jr .L_00_1ea1
.L_00_1e9e:
    ld a, l
    add a, $08
.L_00_1ea1:
    ld l, a
    cp a, $a0
    jr nz, .L_00_1e7d
    pop hl
    ret
TickTriggerTimers::  ; count down the two 16-entry trigger lists $c710 and $c730; an entry that reaches 0 frees its slot in $c700/$c720 (set to $ff)
    ld hl, $c710
    call TickTimerRow
    ld l, $30
TickTimerRow::  ; HL = 16 timers: decrement every non-zero one and when it reaches 0 clear the paired entry 16 bytes before it (writes $ff); body of TickTriggerTimers
    ld c, $10
.L_00_1eb2:
    ld a, [hl]
    or a, a
    jr z, .L_00_1ec1
    dec a
    ld [hl], a
    or a, a
    jr nz, .L_00_1ec1
    res 4, l
    dec a
    ld [hl], a
    set 4, l
.L_00_1ec1:
    inc l
    dec c
    jr nz, .L_00_1eb2
    ret
CheckTriggerFiredRecently::  ; B = trigger
    ldh a, [hCurObject]
    cp a, $ff
    jr z, .L_00_1ed5
    cp a, $e0
    jr z, .L_00_1edf
    cp a, $e1
    jr z, .L_00_1edf
    ret
.L_00_1ed5:
    ld a, [$c213]
    cp a, $81
    ld a, $ff
    jr z, .L_00_1edf
    xor a, a
.L_00_1edf:
    and a, $01
    swap a
    rlca
    push hl
    ld l, a
    ld h, $c7
    ld c, $10
.L_00_1eea:
    ld a, [hl+]
    cp a, b
    jr nz, .L_00_1ef0
    pop hl
    ret
.L_00_1ef0:
    dec c
    jr nz, .L_00_1eea
    res 4, l
    ld c, $10
.L_00_1ef7:
    ld a, [hl+]
    inc a
    jr z, .L_00_1f02
    dec c
    jr nz, .L_00_1ef7
    pop hl
    or a, $ff
    ret
.L_00_1f02:
    dec l
    ld [hl], b
    set 4, l
    ld a, $10
    ld [hl], a
    ld a, l
    ld [$c225], a
    or a, $ff
    pop hl
    ret
FireTrigger::  ; A = trigger value
    ld b, a
    call CheckTriggerFiredRecently
    ret z
    ld a, l
    ld [$c25b], a
    ld a, h
    ld [wTriggerCell], a
RunEventRecords::  ; B = trigger: run every event record of lists 5a ($c400) and 5b ($c42e) with that trigger (1:$4112); afterwards a chest
    push hl
    ld hl, $c400
    ld c, $00
.L_00_1f24:
    ld a, [hl+]
    cp a, $ff
    jr z, .L_00_1f35
    cp a, b
    jr nz, .L_00_1f31
    call RunEventRecordEntry
    jr .L_00_1f24
.L_00_1f31:
    inc l
    inc l
    jr .L_00_1f24
.L_00_1f35:
    ld l, $2e
.L_00_1f37:
    ld a, [hl+]
    cp a, $ff
    jr z, .L_00_1f4d
    cp a, b
    jr nz, .L_00_1f47
    call RunEventRecordEntry
    call RunEventRecordEntry
    jr .L_00_1f37
.L_00_1f47:
    inc l
    inc l
    inc l
    inc l
    jr .L_00_1f37
.L_00_1f4d:
    pop hl
    rr c
    jr nc, .L_00_1f8d
    ld a, b
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $46
    jr z, .L_00_1f6b
    cp a, $47
    jr z, .L_00_1f6b
    cp a, $4f
    jr z, .L_00_1f6b
    cp a, $67
    jr z, .L_00_1f6b
    cp a, $a9
    ret nz
.L_00_1f6b:
    ld c, a
    ld a, b
    cp a, [hl]
    ret nz
    push hl
    push bc
    call MapAddrToHalfCells
    pop bc
    ld a, c
    cp a, $67
    ld a, $35
    jr z, .L_00_1f7e
    ld a, $34
.L_00_1f7e:
    call PlaySoundNearA
    pop hl
    push hl
    call FindFloorCellNearEntry
    pop hl
    ld a, [wFoundFloorCell]
    call ReplaceMapCell
.L_00_1f8d:
    or a, $ff
    ret
ClearRoomForPlayer::  ; if the area has rooms (hAreaFlags bit 5 clear) and hCurObject is a player: falls into ClearRoomAndRequestRedraw
    ldh a, [hAreaFlags]
    and a, $20
    ret nz
    ldh a, [hCurObject]
    cp a, $e2
    ret nc
ClearRoomAndRequestRedraw::  ; far call 2:ClearRoomAround; when it changed something ($c26e) set $cf4c and $c9b1 so the screen is redrawn
    push hl
    farcall ClearRoomAroundEntry
    ld a, [wRoomChanged]
    or a, a
    jr z, .L_00_1fab
    ld [$cf4c], a
    ld [$c9b1], a
.L_00_1fab:
    pop hl
    ret
DecrementItemCountDE::  ; DE = inventory slot ($d6xx): subtract 1 (BCD) from its count (+$20); clear the slot when the count reaches 0; BumpCell uses it
    set 5, e
    ld a, [de]
    or a, a
    jr z, .L_00_1fb9
    sub a, $01
    daa
    ld [de], a
    or a, a
    ret nz
.L_00_1fb9:
    res 5, e
    ld [de], a
    ret
BumpCell::  ; called from IsBlocked for the cell HL an object runs into: doors $61-$64
    ldh a, [hAreaFlags]
    and a, $18
    ret nz
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $4e
    jr nz, .L_00_1fdf
    ldh a, [hCurObject]
    cp a, $e2
    jr nc, .L_00_1fdd
    ld a, [wMapRequest]
    or a, a
    jr nz, .L_00_1fdd
    ldh a, [hCurObject]
    ld [wMapRequest], a
.L_00_1fdd:
    ld a, $4e
.L_00_1fdf:
    ld b, $ff
    cp a, $62
    jr z, .L_00_2003
    cp a, $64
    jr z, .L_00_2003
    cp a, $19
    jr z, .L_00_2003
    cp a, $38
    jr z, .L_00_2003
    ld b, $01
    cp a, $61
    jr z, .L_00_2003
    cp a, $63
    jr z, .L_00_2003
    cp a, $18
    jr z, .L_00_2003
    cp a, $37
    jr nz, .L_00_201c
.L_00_2003:
    ld a, b
    add a, [hl]
    ld b, a
    push hl
    call CheckTriggerFiredRecently
    ld a, b
    call ReplaceMapCell
    pop hl
    push hl
    call MapAddrToHalfCells
    sfx_near $20
    pop hl
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
.L_00_201c:
    cp a, $5b
    jr nz, .L_00_2052
    ld a, [wCellCountdown]
    or a, a
    ret nz
    sfx $8e
    ld a, $80
    ld [wCellCountdown], a
    ld hl, wMetatileKeys
.L_00_202f:
    inc h
    ld a, [hl]
    dec h
    or a, a
    jr nz, .L_00_2049
    ld a, [hl]
    cp a, $5b
    jr z, .L_00_2042
    cp a, $da
    jr c, .L_00_2049
    cp a, $dd
    jr nc, .L_00_2049
.L_00_2042:
    ld a, $d9
    ld e, l
    call SetMetatileSlotAndQueue
    ld l, e
.L_00_2049:
    inc l
    ld a, l
    cp a, $50
    jr nz, .L_00_202f
    or a, $ff
    ret
.L_00_2052:
    cp a, $43
    jr z, .L_00_205d
    cp a, $44
    jr z, .L_00_205d
    cp a, $45
    ret nz
.L_00_205d:
    sub a, $1d
    ld b, a
    ldh a, [hCurObject]
    cp a, $e0
    jr z, .L_00_2069
    cp a, $e1
    ret nz
.L_00_2069:
    and a, $01
    rrca
    ld e, a
    ld d, $d6
    ld c, $11
.L_00_2071:
    ld a, [de]
    cp a, b
    jr z, .L_00_207c
    inc e
    dec c
    jr nz, .L_00_2071
    or a, $ff
    ret
.L_00_207c:
    call DecrementItemCountDE
    ld a, $41
    push hl
    call ReplaceMapCell
    pop hl
    push hl
    call ClearRoomForPlayer
    pop hl
    call MapAddrToHalfCells
    sfx_near $18
    xor a, a
    ret
FireCellTrigger::  ; HL = map cell: when $c201 bit 3 is set (not on the overworld)
    ldh a, [hAreaFlags]
    bit 4, a
    ret nz
    ld a, [$c201]
    and a, $08
    ret z
    ld a, [hl]
    cp a, $ef
    jr c, .L_00_20aa
    sub a, $ef
    add a, $b0
    ld e, a
    ld d, $c5
    ld a, [de]
.L_00_20aa:
    push hl
    call FireTrigger
    pop hl
    ret
ApplyCellEffects::  ; HL = map cell an object (hFFAB) has entered: special cells: $b5
    ldh a, [hAreaFlags]
    bit 4, a
    ret nz
    ld a, [$c257]
    or a, a
    call nz, UseTeleportCells
    call UseArrowCells
    ld a, [$c257]
    ld c, a
    xor a, a
    ld [$c257], a
    push bc
    call PickUpItemEntry
    pop bc
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $b5
    jr nz, .L_00_20e3
    ldh a, [hCurObject]
    ld e, a
    cp a, $e3
    ret nc
    ld d, $c0
    ld a, [de]
    or a, $40
    ld [de], a
    ret
.L_00_20e3:
    cp a, $c9
    jr c, .L_00_20fd
    cp a, $d5
    jr nc, .L_00_20fd
    ld a, c
    or a, a
    jr nz, .L_00_20fd
    push hl
    ldh a, [hCurObject]
    ld l, a
    ld h, $c0
    set 4, [hl]
    ld h, $c7
    ld [hl], $00
    pop hl
    ret
.L_00_20fd:
    cp a, $11
    jr z, .L_00_2109
    cp a, $76
    jr c, .L_00_2111
    cp a, $79
    jr nc, .L_00_2111
.L_00_2109:
    push hl
    ld b, $07
    call RunGameEvent
    pop hl
    ret
.L_00_2111:
    cp a, $b0
    jr nz, PressCell42
    push hl
    ldh a, [hCurObject]
    ld l, a
    cp a, $e2
    jr nc, .L_00_2146
    ld e, a
    and a, $01
    rrca
    ld l, a
    ld h, $d6
    ld c, $11
.L_00_2126:
    ld a, [hl+]
    cp a, $45
    jr z, .L_00_2141
    dec c
    jr nz, .L_00_2126
    ld a, l
    and a, $80
    add a, $17
    ld l, a
    ld a, [hl+]
    cp a, $45
    jr z, .L_00_2141
    ld a, [hl]
    cp a, $45
    jr z, .L_00_2141
    ld l, e
    jr .L_00_2146
.L_00_2141:
    ld l, e
    ld a, $01
    jr .L_00_2148
.L_00_2146:
    ld a, $08
.L_00_2148:
    ldh [hDamage], a
    ld h, $c5
    bit 1, [hl]
    jr z, .L_00_2155
    ld b, $81
    call DamageObject
.L_00_2155:
    pop hl
    ret
PressCell42::  ; ApplyCellEffects (and TestMissileStep) on cell $42: replace it with $41 (cell - 1)
    cp a, $42
    ret nz
    ld a, h
    ld [$c25c], a
    ld a, l
    ld [$c25d], a
    push hl
    call MapAddrToHalfCells
    sfx_near $19
    pop hl
    push hl
    ld a, [hl]
    dec a
    call ReplaceMapCell
    pop hl
    ret
RunCellEffectsUnderObject::  ; after object L moves: ApplyCellEffects and FireCellTrigger for each cell its 1x2 or 2x2 half-cells cover
    xor a, a
    ld [$c25c], a
    push hl
    ld h, $c5
    ld a, l
    ld [$c20a], a
    ld a, [hl]
    ld [$c201], a
    rrca
    jr nc, .L_00_21c8
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    push de
    call HalfCellsToMapAddrAligned
    call ApplyCellEffects
    pop de
    bit 0, e
    jr z, .L_00_219d
    push de
    inc e
    call HalfCellsToMapAddr
    call ApplyCellEffects
    pop de
.L_00_219d:
    inc d
    push de
    call HalfCellsToMapAddr
    call FireCellTrigger
    call ApplyCellEffects
    call ClearRoomForPlayer
    pop de
    bit 0, e
    jr z, .L_00_21ba
    inc e
    call HalfCellsToMapAddr
    call FireCellTrigger
    call ApplyCellEffects
.L_00_21ba:
    ld a, [$c25c]
    or a, a
    jr z, .L_00_21c8
    ld h, a
    ld a, [$c25d]
    ld l, a
    call ClearRoomForPlayer
.L_00_21c8:
    pop hl
    ret
MoveAllObjects::  ; step every object slot that has a movement vector (StepObject)
    ld hl, $c3e0
    ld a, [$c213]
    cp a, $81
    jr z, .L_00_21e0
    inc l
    call StepObjectIfMoving
    dec l
    ld h, $c3
    call StepObjectIfMoving
    inc l
    inc l
.L_00_21e0:
    ld h, $c3
    ld a, [hl]
    or a, a
    call nz, StepObject
    inc l
    jp nz, .L_00_21e0
    ret
ApplyObjectSubStep::  ; B = sub-step counters of the object move (high nibble y
    ld de, RstReset
.withDelta:  ; in ApplyObjectSubStep: entry with D/E already set
    and a, $f0
    jr z, .L_00_2211
    swap b
    dec b
    bit 3, b
    jr nz, .L_00_21fc
    inc d
    inc d
.L_00_21fc:
    dec d
    and a, $70
    cp a, $10
    jr nz, .L_00_220a
    res 3, b
    dec h
    ld a, d
    add a, [hl]
    ld [hl], a
    inc h
.L_00_220a:
    swap b
    ld a, b
    and a, $0f
    jr z, .L_00_2227
.L_00_2211:
    dec b
    bit 3, b
    jr nz, .L_00_2218
    inc e
    inc e
.L_00_2218:
    dec e
    ld a, b
    and a, $07
    jr nz, .L_00_2227
    res 3, b
    ld a, e
    ld h, $c1
    add a, [hl]
    ld [hl], a
    ld h, $c3
.L_00_2227:
    ld [hl], b
    ret
StepObjectIfMoving::  ; L = object: do nothing when its move state $c3xx is 0
    ld a, [hl]
    or a, a
    ret z
StepObject::  ; object L: advance its move by one tick (sub-step counters $c7xx)
    ld h, $c5
    bit 1, [hl]
    ret z
    ld h, $c0
    bit 6, [hl]
    jr z, .L_00_2240
    bit 5, [hl]
    jr nz, .L_00_223e
    set 5, [hl]
    ret
.L_00_223e:
    res 5, [hl]
.L_00_2240:
    bit 4, [hl]
    jr z, .L_00_2257
    ld b, a
    ld de, RstReset
    ld h, $c3
    call ApplyObjectSubStep.withDelta
    ld a, b
    or a, a
    jr z, .L_00_227e
    ld a, $20
    ld h, $c7
    jr .L_00_226c
.L_00_2257:
    ld h, $cb
    bit 4, [hl]
    ld h, $c3
    ld b, a
    ld de, RstReset
    call z, ApplyObjectSubStep.withDelta
    ld a, b
    or a, a
    jr z, .L_00_227e
    ld h, $c8
    ld a, [hl]
    dec h
.L_00_226c:
    add a, [hl]
    ld [hl], a
    ld h, $c3
    jr nc, .L_00_227e
    ld a, b
    push de
    call ApplyObjectSubStep
    pop bc
    ld a, d
    add a, b
    ld d, a
    ld a, e
    add a, c
    ld e, a
.L_00_227e:
    sla d
    sla e
    ld a, l
    cp a, $e0
    jr nz, .L_00_22a2
    ldh a, [hScrollY]
    add a, d
    ldh [hScrollY], a
    ldh a, [hScrollX]
    add a, e
    ldh [hScrollX], a
    ld a, [wPanelFlags]
    and a, $a1
    jr nz, .L_00_22c8
    call ShiftObjectSprites
    ld a, $01
    ld [$c20e], a
    jr .L_00_22c8
.L_00_22a2:
    ld a, [wPanelFlags]
    and a, $a1
    jr nz, .L_00_22c8
    ld b, h
    ld c, l
    ld h, $c6
    ld a, [hl]
    or a, a
    jr z, .L_00_22c6
    sub a, $02
    ld l, a
    ld h, $c0
    ld a, [hl]
    add a, d
    ld [hl+], a
    ldh [hOamDmaPending], a
    ld a, [hl]
    add a, e
    ld [hl+], a
    inc l
    inc l
    ld a, [hl]
    add a, d
    ld [hl+], a
    ld a, [hl]
    add a, e
    ld [hl+], a
.L_00_22c6:
    ld h, b
    ld l, c
.L_00_22c8:
    ld a, [hl]
    or a, a
    ret nz
    call WrapObjectToOverworld
    ld a, l
    ldh [hCurObject], a
    cp a, $e2
    call c, CheckWarpUnderPlayer
    ld h, $c0
    bit 6, [hl]
    jr z, .L_00_22e0
    res 6, [hl]
    res 5, [hl]
.L_00_22e0:
    ld h, $c3
    jp RunCellEffectsUnderObject
PlaceOnArrival::  ; put object L on the entry at DE: its cell doubled, or on the overworld the entrance position at $c500
    ld h, $c1
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_22ff
    push de
    ld a, [de]
    and a, $1f
    rlca
    add a, $00
    ld e, a
    ld d, $c5
    ld a, [de]
    ld [hl], a
    inc e
    inc h
    ld a, [de]
    ld [hl], a
    pop de
    ret
.L_00_22ff:
    ld a, [de]
    inc e
    and a, $1f
    rlca
    ld [hl], a
    ld a, [de]
    and a, $1f
    rlca
    inc h
    ld [hl], a
    ret
PlaceCompanionsNearObject::  ; after a warp: partner player (link) and the follower at slot $e2 are put on the nearest free square to the object in hCurObject (NudgeToFree)
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld a, l
    xor a, $01
    ld l, a
    ldh a, [hLinked]
    or a, a
    jr z, PlaceFollowerNearPlayer
    push de
    call NudgeToFree
    pop de
PlaceFollowerNearPlayer::  ; if slot $e2 is in use
    ld hl, $c5e2
    bit 1, [hl]
    ret z
    ld hl, $c1e0
    ld a, [$c213]
    cp a, $80
    jr nz, .L_00_2333
    inc l
.L_00_2333:
    ld e, [hl]
    inc h
    ld d, [hl]
    ld l, $e2
NudgeToFree::  ; move object L to the nearest free half-cell, trying the offsets of NudgeOffsets
    push hl
    ld hl, NudgeOffsets
.L_00_233c:
    push de
    ld a, [hl+]
    ld b, a
    ld a, [hl+]
    ld c, a
    add a, e
    ld e, a
    cp a, $8b
    jr nc, .L_00_2377
    ld a, d
    add a, b
    ld d, a
    cp a, $8b
    jr nc, .L_00_2377
    ldh a, [hAreaFlags]
    and a, $10
    jr nz, .L_00_2363
    ldh a, [hMapWidthHalf]
    cp a, e
    jr z, .L_00_2377
    jr c, .L_00_2377
    ld a, [wMapHeight]
    cp a, d
    jr z, .L_00_2377
    jr c, .L_00_2377
.L_00_2363:
    push de
    push hl
    ld a, c
    or a, b
    jr z, .L_00_237a
    inc d
    call IsBlocked
    jr nz, .L_00_2375
    inc e
    call IsBlocked
    jr z, .L_00_237a
.L_00_2375:
    pop hl
    pop de
.L_00_2377:
    pop de
    jr .L_00_233c
.L_00_237a:
    pop hl
    pop de
    pop hl
    pop hl
    ld [hl], d
    dec h
    ld [hl], e
    ret
PlayWarpCellSound::  ; stop looping sounds
    push hl
    ld l, $00
    push de
    farcall SoundStopSfxByMaskEntry
    pop de
    ldh a, [hAreaFlags]
    and a, $10
    jr nz, .L_00_23d8
    sla e
    sla d
    ld a, e
    ld e, d
    ld d, a
    push de
    call HalfCellsToMapAddr
    pop de
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $5c
    jr nz, .L_00_23ab
    sfx_near $14
    jr .L_00_23d8
.L_00_23ab:
    cp a, $5d
    jr nz, .L_00_23b3
    sfx_near $13
    jr .L_00_23d8
.L_00_23b3:
    cp a, $5a
    jr nz, .L_00_23bb
    sfx_near $15
    jr .L_00_23d8
.L_00_23bb:
    cp a, $2b
    jr nz, .L_00_23d8
    sfx_near $26
    ldh a, [hCurObject]
    cp a, $e0
    jr nz, .L_00_23d8
    ldh a, [hLinked]
    or a, a
    jr nz, .L_00_23d8
    ld hl, $0005
    farcall ShowSceneEntry
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
.L_00_23d8:
    pop hl
    ret
IsWarpSuppressed::  ; L = player slot: NZ while its grace counter ($c9b2 + L&1
    push hl
    ld a, l
    and a, $01
    add a, $b2
    ld l, a
    ld h, $c9
    ld a, [hl]
    pop hl
    or a, a
    ret
CheckWarpUnderPlayer::  ; after a player's step: when it stands on a whole cell that matches an entry of the area list (kind-3 warp or an overworld entrance in $c500) take the warp (link play: tell the partner first); body of StepObject's end
    call IsWarpSuppressed
    ret nz
    push hl
    dec h
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_2401
    ld a, [hl]
    bit 0, a
    jr z, .L_00_2423
    ld e, a
    dec h
    ld a, [hl]
    bit 0, a
    jr z, .L_00_2423
    jr .L_00_240d
.L_00_2401:
    ld a, [hl]
    srl a
    jr c, .L_00_2423
    ld e, a
    dec h
    ld a, [hl]
    srl a
    jr c, .L_00_2423
.L_00_240d:
    ld d, a
    ld hl, $c500
    ld c, $20
.L_00_2413:
    ld a, [hl+]
    cp a, $ff
    jr z, .L_00_2423
    cp a, d
    jr nz, .L_00_241f
    ld a, [hl]
    cp a, e
    jr z, .L_00_2425
.L_00_241f:
    inc l
    dec c
    jr nz, .L_00_2413
.L_00_2423:
    pop hl
    ret
.L_00_2425:
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_243b
    ld a, l
    sub a, $01
    srl a
    ld hl, wEntries
    ld c, a
    rlca
    add a, c
    add a, l
    inc a
    ld l, a
    jr .L_00_245c
.L_00_243b:
    ld hl, wEntries
    ld a, [wEntryCount]
    ld c, a
.L_00_2442:
    ld a, [hl+]
    and a, $1f
    cp a, d
    jr nz, .L_00_2455
    ld a, [hl]
    and a, $1f
    cp a, e
    jr nz, .L_00_2455
    ld a, [hl]
    and a, $c0
    cp a, $c0
    jr z, .L_00_245c
.L_00_2455:
    inc l
    inc l
    dec c
    jr nz, .L_00_2442
    jr .L_00_2423
.L_00_245c:
    ldh a, [hLinked]
    or a, a
    jr z, TakeWarpWithSound
    inc l
    ld a, [hl-]
    ld b, a
    ld a, [$c21d]
    or a, a
    jr nz, LinkCheckPartnerAtWarp
    ld a, l
    ld [$cf4e], a
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld a, [hl]
    ld [$cf5a], a
    inc h
    ld a, [hl]
    ld [$cf5b], a
    pop hl
    ld a, l
    call RemoveObjectFromArea
    ld a, b
    ld [$c21c], a
    ld a, $02
    ld [$c926], a
    jp PlayWarpCellSound
LinkRespawnViaWarp::  ; link play: after a player died with c926 = 2
    ld a, $ff
    ld [$cf5a], a
    ld a, [$c21d]
    ld l, a
    ldh [hCurObject], a
    push hl
    ld a, [$cf4e]
    ld l, a
    ld h, $c3
    jr TakeWarp
.cancel:  ; in LinkCheckPartnerAtWarp: cancel the warp
    pop hl
    jp TakeWarp.popReturn
LinkCheckPartnerAtWarp::  ; link play branch of CheckWarpUnderPlayer: warp (with sound) only when the partner's area c21c is unset
    ld a, [$c21c]
    cp a, $ff
    jr z, TakeWarpWithSound
    cp a, b
    jp nz, TakeWarp.popReturn
    ld a, [$cf5a]
    cp a, $ff
    jr z, TakeWarpWithSound
    push hl
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld a, [$cf5a]
    cp a, [hl]
    jr nz, LinkRespawnViaWarp.cancel
    inc h
    ld a, [$cf5b]
    cp a, [hl]
    jr nz, LinkRespawnViaWarp.cancel
    pop hl
TakeWarpWithSound::  ; PlayWarpCellSound
    call PlayWarpCellSound
TakeWarp::  ; warp through the entry at HL-1: load area byte 2, place the player by its arrival field (FORMATS 6)
    dec l
    ld a, [hl+]
    and a, $e0
    swap a
    ld b, a
    ld a, [hl+]
    and a, $20
    swap a
    rrca
    or a, b
    push af
    ld a, [wCurArea]
    ld [$c25e], a
    ld a, $80
    ldh [rLCDC], a
    ld a, [hl]
    call EnterArea
    pop af
    pop hl
    push hl
    cp a, $0f
    jr nz, .L_00_24f7
    call WrapToEdge
    jr .L_00_2532
.L_00_24f7:
    ld b, a
    ld d, $c3
    rlca
    add a, b
    ld e, a
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_252f
    push hl
    ld a, [$c25e]
    cp a, $2d
    jr nz, .L_00_250d
    ld a, $29
.L_00_250d:
    cp a, $42
    jr nz, .L_00_2513
    ld a, $2f
.L_00_2513:
    cp a, $56
    jr nz, .L_00_2519
    ld a, $43
.L_00_2519:
    cp a, $66
    jr nz, .L_00_251f
    ld a, $57
.L_00_251f:
    cp a, $a6
    jr nz, .L_00_2525
    ld a, $88
.L_00_2525:
    cp a, $b3
    jr nz, .L_00_252b
    ld a, $aa
.L_00_252b:
    call FindEntranceTo
    pop hl
.L_00_252f:
    call PlaceOnArrival
.L_00_2532:
    call PlaceCompanionsNearObject
    call SnapScrollToCell
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_2546
    xor a, a
    ldh [hScrollStepY], a
    ldh [hScrollStepX], a
    call SwitchOverworldSection
.L_00_2546:
    call DestroyObjectsAtPlayers
    call GetPlayerMapAddr
    farcall ClearRoomIfInsideEntry
    call CallSaveGame
    call CheckStoryEvents
    ldh a, [rLCDC]
    cp a, $80
    jr nz, .popReturn
    call EnableLcd
    call RedrawScreenBlank
.popReturn:  ; in TakeWarp: pop HL and return (shared by the link warp branches)
    pop hl
    ret
EnterArea::  ; load area A (far call to LoadArea) and map bank 1 again
    ld l, a
    farcall Bank3EntryTable
    ld a, $01
    rst $08
    ret
BarLengthFromValue::  ; A = value: ((A + 7) / 8) & 15 + $f6: the number of bar segments (status bar rows count it up)
    add a, $07
    rrca
    rrca
    rrca
    and a, $0f
    add a, $f6
    ret
ApplyVBlankUpdates::  ; VBlank: do the HUD work requested in hFF9A (see RequestVBlankUpdate): digits at $9ce0
    push hl
    push bc
    push de
    ldh a, [hVBlankWork]
    rrca
    jr nc, .L_00_2598
    ld a, [$d632]
    ld b, a
    and a, $f0
    swap a
    ld hl, $9ce0
    add a, $dc
    ld [hl+], a
    ld a, b
    and a, $0f
    add a, $dc
    ld [hl+], a
    ld b, $fe
    jp EndVBlankUpdate
.L_00_2598:
    rrca
    jr nc, .L_00_25ee
    ld a, [wMaxHealth]
    call BarLengthFromValue
    ld d, a
    ld a, [wMaxMagic]
    call BarLengthFromValue
    ld e, a
    ld a, [$cce0]
    call BarLengthFromValue
    ld b, a
    ld a, [wMagic]
    call BarLengthFromValue
    ld c, a
    ld hl, $9d00
.L_00_25ba:
    ld a, $ef
    bit 7, d
    jr nz, .L_00_25c7
    ld a, $eb
    bit 7, b
    jr nz, .L_00_25c7
    dec a
.L_00_25c7:
    ld [hl+], a
    ld a, $ef
    bit 7, e
    jr nz, .L_00_25d5
    ld a, $e9
    bit 7, c
    jr nz, .L_00_25d5
    dec a
.L_00_25d5:
    ld [hl], a
    inc d
    inc e
    inc b
    inc c
    ld a, l
    add a, $1f
    ld l, a
    jr nc, .L_00_25e1
    inc h
.L_00_25e1:
    cp a, $40
    jr nz, .L_00_25ba
    ld a, h
    cp a, $9e
    jr nz, .L_00_25ba
    ld b, $fd
    jr EndVBlankUpdate
.L_00_25ee:
    rrca
    jr nc, .L_00_260c
    ld bc, rDIV
.L_00_25f4:
    ld hl, $c2b0
    ld a, [hl]
    ld [hl], b
    inc l
    cp a, b
    jr z, .L_00_2608
    ld d, a
    ld a, [hl+]
    ld e, a
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    dec c
    jr nz, .L_00_25f4
.L_00_2608:
    ld b, $fb
    jr EndVBlankUpdate
.L_00_260c:
    rrca
    jr nc, ApplyVBlankItem2Icon
    ld de, $8fc0
    ld b, $f7
    ld a, [wBItem]
LoadItemIconTiles::  ; A = item (0 means 5)
    or a, a
    jr nz, .L_00_261c
    ld a, $05
.L_00_261c:
    rrca
    rrca
    ld c, a
    and a, $3f
    add a, $40
    ld h, a
    ld a, c
    and a, $c0
    ld l, a
    ld c, $40
    ld a, $0c
    ld [rROMB], a
.L_00_262f:
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_00_262f
    ldh a, [hCurBank]
    ld [rROMB], a
    jr EndVBlankUpdate
ApplyVBlankItem2Icon::  ; VBlank request bit: copy the tiles of the item in $d618 to $8f80 (via LoadItemIconTiles)
    rrca
    jr nc, .L_00_2649
    ld de, $8f80
    ld a, [$d618]
    ld b, $ef
    jr LoadItemIconTiles
.L_00_2649:
    ld b, $00
EndVBlankUpdate::  ; clear in hVBlankWork the bits not set in B (B = and-mask)
    ldh a, [hVBlankWork]
    and a, b
    ldh [hVBlankWork], a
    pop de
    pop bc
    pop hl
    ret
ClearEvictedSlotRefs::  ; L = $28 + slot: when the slot's kind byte is 1-8
    push hl
    dec l
    ld a, [hl]
    bit 7, a
    jr nz, .L_00_2670
    or a, a
    jr z, .L_00_2670
    cp a, $09
    jr nc, .L_00_2670
    ld a, l
    sub a, $28
    ld hl, $de00
.L_00_2668:
    cp a, [hl]
    jr nz, .L_00_266d
    ld [hl], $ff
.L_00_266d:
    inc l
    jr nz, .L_00_2668
.L_00_2670:
    pop hl
    ret
HandlePlayer2Input::  ; player 2 (slot $e1
    ldh a, [hLinked]
    or a, a
    ret z
    ld a, [$c217]
    ldh [hScrollStepY], a
    ld b, a
    ld a, $ff
    ld [$c217], a
    ld a, [$c25f]
    or a, a
    ret nz
    ld a, [$c21d]
    cp a, $e1
    ret z
    ld a, b
    and a, $3f
    cp a, $3f
    ret z
    cp a, $05
    jr nz, .L_00_269c
    ld a, $ff
    ld [$c25f], a
    ret
.L_00_269c:
    cp a, $06
    jr nz, .L_00_26a6
    ldh [$ffa4], a
    xor a, a
    ldh [hScrollStepY], a
    ld b, a
.L_00_26a6:
    ld a, [wPanelFlags]
    bit 6, a
    jr nz, .L_00_26c1
    bit 4, a
    jr nz, .L_00_26cd
    bit 1, a
    jr z, .L_00_26d9
    ld c, b
    call LinkDecodePadByte
    ld h, a
    ld l, $55
    farcall InventoryHandleInputEntry
    ret
.L_00_26c1:
    ld c, b
    call LinkDecodePadByte
    ld h, a
    ld l, $01
    farcall TalkHandleInputEntry
    ret
.L_00_26cd:
    ld c, b
    call LinkDecodePadByte
    ld h, a
    ld l, $01
    farcall SceneHandleInputEntry
    ret
.L_00_26d9:
    ld de, $c26a
    ld hl, $c9e1
    call MaskPadWhileShotLive
    ldh a, [hScrollStepY]
    and a, $3f
    jr nz, .L_00_26f1
    ld a, [$c255]
    and a, $7f
    ld [$c255], a
    ret
.L_00_26f1:
    ld a, [$c255]
    rlca
    ret c
    ld a, b
    and a, $07
    jr z, .L_00_272b
    ld l, $e1
    ld c, a
    ld a, $70
    dec c
    jr z, .L_00_270f
    ld a, $f0
    dec c
    jr z, .L_00_270f
    ld a, $0f
    dec c
    jr z, .L_00_270f
    ld a, $07
.L_00_270f:
    push bc
    ld [$c267], a
    ld c, a
    ld a, b
    and a, $18
    jr z, .L_00_2726
    ld hl, $c5e1
    ld a, [hl]
    xor a, $04
    ld [hl], a
    ld a, c
    call SetObjectSprite
    jr .L_00_272a
.L_00_2726:
    ld a, c
    call StartObjectMoveSliding
.L_00_272a:
    pop bc
.L_00_272b:
    ld a, b
    rrca
    rrca
    rrca
    and a, $07
    cp a, $05
    jr nz, .L_00_273a
    farcall PauseGameEntry
    ret
.L_00_273a:
    cp a, $06
    jr z, .L_00_2742
    cp a, $04
    jr nz, .L_00_2753
.L_00_2742:
    ld a, [wPanelFlags]
    or a, $02
    ld [wPanelFlags], a
    ld a, [$c255]
    or a, $80
    ld [$c255], a
    ret
.L_00_2753:
    ld de, $d697
    ld hl, $c9e1
    push af
    and a, $02
    call nz, UseEquippedItem
    pop af
    ld de, $d698
    ld hl, $cae1
    rrca
    jp c, UseEquippedItem
    ret
ReturnToCastle::  ; UpdateGameFrame when $c262 is set (bank 2 inventory writes 1 or 2 after selecting cell $5f): revives dead players; value 1 only sets $d639 bit 5; otherwise loads area $5e (Lord British's Castle) with both players at (30
    ld hl, $cbe0
    bit 6, [hl]
    call nz, RevivePlayerEntry
    ld hl, $cbe1
    bit 6, [hl]
    call nz, RevivePlayerEntry
    ld a, $80
    ldh [rLCDC], a
    ld hl, $c262
    ld a, [hl]
    ld [hl], $00
    dec a
    jr nz, .L_00_278e
    ld hl, $d639
    set 5, [hl]
    ret
.L_00_278e:
    ld a, [wCurArea]
    cp a, $5e
    jr z, .L_00_27c3
    ld a, $5e
    call EnterArea
    call SnapScrollToCell
    ld hl, $c1e0
    ld de, $c1e1
    ld a, [$c213]
    cp a, $80
    jr nz, .L_00_27ac
    inc l
    dec e
.L_00_27ac:
    ld a, $1e
    ld [hl], a
    ld [de], a
    inc h
    inc d
    ld a, $12
    ld [hl], a
    ld a, $14
    ld [de], a
    inc h
    inc d
    xor a, a
    ld [hl], a
    ld [de], a
    call CallSaveGame
    call PlaceFollowerNearPlayer
.L_00_27c3:
    ld a, $c4
    ldh [rOBP0], a
    ld a, [wPanelFlags]
    or a, a
    jr z, .L_00_27d1
    farcall LeaveModalScreenClearEntry
.L_00_27d1:
    xor a, a
    ld [wPanelFlags], a
    ld [wTalkSpeaker], a
    ld [$c9bb], a
    call RedrawScreenBlank
    jp EnableLcd
FindFreeMissile::  ; find a free missile record (10 bytes from $d7c3); NZ and HL = record
    ld hl, wMissiles
.L_00_27e4:
    ld a, [hl]
    or a, a
    jr nz, .L_00_27ec
    ld a, l
    cp a, $ff
    ret nz
.L_00_27ec:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_00_27f3
    inc h
.L_00_27f3:
    cp a, $f9
    jr nz, .L_00_27e4
    ret
FreeMissile::  ; HL = missile record: clear its OAM sprites
    push hl
    push bc
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    dec l
    dec l
    dec l
    push hl
    ld a, l
    ld hl, wLiveMissile
.L_00_2807:
    cp a, [hl]
    jr z, .L_00_2818
    inc l
    jr nz, .L_00_2807
    ld hl, $cae0
.L_00_2810:
    cp a, [hl]
    jr z, .L_00_2818
    inc l
    jr nz, .L_00_2810
    jr .L_00_281a
.L_00_2818:
    xor a, a
    ld [hl], a
.L_00_281a:
    pop hl
    dec l
    dec l
    dec l
    ld c, $0a
    xor a, a
.L_00_2821:
    ld [hl+], a
    dec c
    jr nz, .L_00_2821
    pop bc
    pop hl
    ret
MissileSlotFromRecord::  ; A = missile record's low byte - 3: A = $80 + 2 * record number (its object slot)
    ld d, a
    ld e, $00
    ld a, $c0
.L_00_282d:
    cp a, d
    jr z, .L_00_2835
    add a, $0a
    inc e
    jr nz, .L_00_282d
.L_00_2835:
    ld a, e
    rlca
    add a, $80
    ret
SetMissileStartByDirection4::  ; C = direction (0 up
    ld a, c
    push af
    and a, $06
    rlca
    rlca
    rlca
    ld c, a
    pop af
    or a, a
    jr nz, .L_00_2849
    dec d
    dec d
    ret
.L_00_2849:
    cp a, $02
    jr nz, .L_00_2851
    inc b
    inc e
    inc e
    ret
.L_00_2851:
    inc c
    cp a, $04
    jr nz, .L_00_285a
    inc c
    inc d
    inc d
    ret
.L_00_285a:
    inc b
    dec e
    dec e
    ret
GetFacingStart::  ; L = player slot: DE = the square one step in the direction the player faces ($c266 + L&1 through VectorToDirection) via SetMissileStartByDirection4
    ld a, l
    and a, $01
    add a, $66
    ld e, a
    ld d, $c2
    ld a, [de]
    call VectorToDirection
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ldh a, [hAreaFlags]
    and a, $10
    jr nz, .L_00_287a
    bit 0, d
    jr z, .L_00_287a
    inc d
.L_00_287a:
    jp SetMissileStartByDirection4
SpawnActorAtEntryKeepType::  ; SpawnActorAtEntry with $ffa8 saved and restored
    ldh a, [$ffa8]
    ld b, a
    push bc
    call SpawnActorAtEntry
    pop bc
    ld a, b
    ldh [$ffa8], a
    ret
UseItem48ToggleActor4b::  ; item $48: costs 32 magic; toggles actor type $4b on the free square ahead (removes it when it is already there
    ld a, $20
    call HasMagicForCost
    jr nz, .L_00_28ed
    push bc
    call GetFacingStart
    res 0, e
    res 0, d
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_28a2
    set 0, e
    set 0, d
.L_00_28a2:
    call IsBlocked
    jr nz, .L_00_28ec
    inc e
    call IsBlocked
    jr nz, .L_00_28ec
    dec e
    res 0, e
    res 0, d
    ld hl, $c1e3
.L_00_28b5:
    ld a, [hl]
    and a, $fe
    cp a, e
    jr nz, .L_00_28cf
    inc h
    ld a, [hl]
    dec h
    and a, $fe
    cp a, d
    jr nz, .L_00_28cf
    ld h, $cd
    ld a, [hl]
    cp a, $4c
    jr nz, .L_00_28ec
    call RemoveObject
    jr .L_00_28e3
.L_00_28cf:
    inc l
    jr nz, .L_00_28b5
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_28dc
    set 0, e
    set 0, d
.L_00_28dc:
    ld c, $4b
    call SpawnActorAtEntryKeepType
    jr nz, .L_00_28ec
.L_00_28e3:
    pop de
    push de
    ld b, $20
    call SpendMagic
    sfx $1b
.L_00_28ec:
    pop de
.L_00_28ed:
    jp EndItemUse
UseItem3dOnCell4d::  ; item $3d: when the square ahead is cell $4d replace it by a floor cell (FindFloorCellNear)
    push de
    call GetFacingStart
    call HalfCellsToMapAddr
    pop bc
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $4d
    jr nz, .L_00_2919
    push bc
    call FindFloorCellNearEntry
    push hl
    call ReplaceMapCell
    pop hl
    call MapAddrToHalfCells
    sfx_near $40
    call SpawnExplosion
    pop de
    ld a, $3d
    call ConsumeInventoryItem
.L_00_2919:
    jp EndItemUse
ConsumeInventoryItem::  ; A = item id
    push de
    ld b, a
    ld a, e
    and a, $80
    ld e, a
    ld c, $11
.L_00_2924:
    ld a, [de]
    cp a, b
    jr nz, .L_00_293f
    set 5, e
    ld a, [de]
    res 5, e
    or a, a
    jr z, .L_00_293f
    set 5, e
    sub a, $01
    daa
    ld [de], a
    res 5, e
    or a, a
    jr nz, .L_00_293d
    xor a, a
    ld [de], a
.L_00_293d:
    pop de
    ret
.L_00_293f:
    inc e
    dec c
    jr nz, .L_00_2924
    pop de
    xor a, a
    ld [de], a
    bit 7, e
    ret nz
    ld a, $08
    bit 0, e
    jr nz, .L_00_2950
    rlca
.L_00_2950:
    jp RequestVBlankUpdate
HasMagicFor8::  ; HasMagicForCost with cost 8 (one bar segment)
    ld a, $08
HasMagicForCost::  ; L = player
    push de
    ld e, a
    ld a, l
    and a, $01
    rrca
    add a, $35
    ld c, a
    ld b, $d6
    ld a, [bc]
    add a, $07
    cp a, e
    pop de
    jr c, .L_00_2969
    xor a, a
    ret
.L_00_2969:
    or a, $ff
    ret
SpendMagic8::  ; SpendMagic with B = 8
    ld b, $08
SpendMagic::  ; DE = address of the magic byte
    ld a, [de]
    sub a, b
    cp a, $c0
    jr c, .L_00_2975
    xor a, a
.L_00_2975:
    ld [de], a
    push hl
    ld a, e
    and a, $80
    rlca
    add a, $58
    ld l, a
    ld h, $cf
    ld [hl], $00
    pop hl
    ld a, $02
    bit 7, e
    ret nz
    jp RequestVBlankUpdate
UseItem40SummonActor31::  ; item $40: costs 8 magic; if the square ahead is free and no object blocks it
    call HasMagicFor8
    jr nz, .L_00_2a07
    push bc
    push hl
    push de
    ld a, l
    and a, $01
    add a, $66
    ld e, a
    ld d, $c2
    ld a, [de]
    call VectorToDirection
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_00_29c3
    ld a, c
    or a, a
    jr nz, .L_00_29b1
    dec d
    jr .L_00_29b4
.L_00_29b1:
    call SetMissileStartByDirection4
.L_00_29b4:
    pop bc
    call IsTerrainBlockedEntry
    jr nz, .L_00_2a05
    inc e
    call IsTerrainBlockedEntry
    jr nz, .L_00_2a05
    dec e
    jr .L_00_29e0
.L_00_29c3:
    ld a, c
    or a, a
    jr nz, .L_00_29c8
    inc d
.L_00_29c8:
    call SetMissileStartByDirection4
    push de
    call HalfCellsToMapAddr
    pop de
    pop bc
    ld a, [hl]
    cp a, $09
    jr c, .L_00_29e0
    bit 0, e
    jr z, .L_00_2a05
    inc hl
    ld a, [hl]
    cp a, $09
    jr nc, .L_00_2a05
.L_00_29e0:
    ld hl, $c5e3
.L_00_29e3:
    bit 1, [hl]
    jr z, .L_00_29ef
    ld h, $c4
    ld a, [hl]
    or a, a
    jr z, .L_00_2a05
    ld h, $c5
.L_00_29ef:
    inc l
    jr nz, .L_00_29e3
    ld c, $31
    sfx_near $41
    call SpawnActorAtEntryKeepType
    jr nz, .L_00_2a05
    ld h, $cf
    pop bc
    pop de
    push de
    push bc
    ld [hl], c
    call SpendMagic8
.L_00_2a05:
    pop hl
    pop bc
.L_00_2a07:
    jp EndItemUse
UseItem41::  ; item $41: costs 8 magic
    call HasMagicFor8
    jr nz, .endUse
    push de
    ld e, c
    ld d, b
    call SpendMagic8
    pop de
    push de
    ld a, $41
    call ConsumeInventoryItem
    pop de
    ld a, e
    and a, $80
    rlca
    add a, $e0
    ld l, a
    ld h, $cb
    set 5, [hl]
    sfx $42
.endUse:  ; in UseItem41: jp EndItemUse
    jp EndItemUse
UseItem3bHeal::  ; item $3b: costs 8 magic
    call HasMagicFor8
    jr nz, UseItem41.endUse
    ld e, c
    ld d, b
    dec e
    ld a, [de]
    inc e
    ld c, a
    ld a, e
    and a, $80
    rlca
    add a, $e0
    ld l, a
    ld h, $cc
    ld a, [hl]
    add a, $08
    cp a, c
    jr c, .L_00_2a48
    ld a, c
.L_00_2a48:
    ld [hl], a
    call SpendMagic8
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $3e
    jr UseItem41.endUse
UseItemSummonActor::  ; items $3a
    ld bc, $3508
    cp a, $43
    jr z, .L_00_2a66
    ld bc, $3610
    cp a, $3a
    jr z, .L_00_2a66
    ld bc, $3718
.L_00_2a66:
    push bc
    ld a, c
    push af
    call HasMagicForCost
    jr nz, .L_00_2aaa
    pop af
    push af
    push de
    ld e, c
    ld d, b
    ld b, a
    call SpendMagic
    pop de
    pop af
    ld b, $43
    sub a, $08
    jr z, .L_00_2a87
    ld b, $3a
    sub a, $08
    jr z, .L_00_2a87
    ld b, $44
.L_00_2a87:
    ld a, b
    call ConsumeInventoryItem
    pop bc
    ld c, b
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld b, $00
    ld a, c
    cp a, $35
    jr nz, .L_00_2a9b
    ld b, $06
.L_00_2a9b:
    call SpawnActorsEntry
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $3d
    jr .L_00_2aac
.L_00_2aaa:
    pop af
    pop bc
.L_00_2aac:
    jp EndItemUse
UseItem39FreezeObjects::  ; item $39: costs 24 magic; every other object in use gets $ce |= $1e (the actor dispatcher skips it) and $cb bit 0
    ld a, $18
    call HasMagicForCost
    jr nz, .L_00_2ada
    ld e, c
    ld d, b
    ld b, $18
    call SpendMagic
    ld b, l
    ld hl, $c5e0
    ld c, h
.L_00_2ac2:
    bit 1, [hl]
    jr z, .L_00_2ad5
    ld a, l
    cp a, b
    jr z, .L_00_2ad5
    ld h, $ce
    ld a, [hl]
    or a, $1e
    ld [hl], a
    ld h, $cb
    set 0, [hl]
    ld h, c
.L_00_2ad5:
    inc l
    jr nz, .L_00_2ac2
    sfx $3c
.L_00_2ada:
    jp EndItemUse
UseItem3c::  ; item $3c: costs 32 magic
    ld a, $20
    call HasMagicForCost
    jr nz, .L_00_2b0c
    push de
    ld e, c
    ld d, b
    ld b, $20
    call SpendMagic
    pop de
    ld a, $3c
    call ConsumeInventoryItem
    ld b, l
    ld hl, $c5e0
.L_00_2af6:
    bit 1, [hl]
    jr z, .L_00_2afc
    res 7, [hl]
.L_00_2afc:
    inc l
    jr nz, .L_00_2af6
    sfx $3f
    ld b, $08
    ldh a, [$ffa8]
    push af
    call RunGameEvent
    pop af
    ldh [$ffa8], a
.L_00_2b0c:
    jp EndItemUse
UseItem46::  ; item $46: costs 24 magic when $cf0b+L&1 is clear; stores the object's $c8 byte + 1 there and sets $c8 to $ff
    ld a, l
    and a, $01
    add a, $0b
    ld e, a
    ld d, $cf
    ld a, [de]
    or a, a
    jr nz, .L_00_2b37
    ld a, $18
    call HasMagicForCost
    jr nz, .L_00_2b37
    push de
    ld e, c
    ld d, b
    ld b, $18
    call SpendMagic
    pop de
    ld h, $c8
    ld a, [hl]
    or a, a
    jr z, .L_00_2b32
    inc a
.L_00_2b32:
    ld [de], a
    ld [hl], $ff
    sfx $45
.L_00_2b37:
    jp EndItemUse
UseItem3fDropItem3e::  ; item $3f: when $cf09 bit 7 is set and the area is not the overworld
    ld a, [$cf09]
    rlca
    jr nc, .L_00_2b86
    ldh a, [hAreaFlags]
    and a, $10
    jr nz, .L_00_2b86
    push de
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    bit 0, e
    jr z, .L_00_2b51
    inc e
.L_00_2b51:
    bit 0, d
    jr z, .L_00_2b56
    inc d
.L_00_2b56:
    push hl
    push de
    call HalfCellsToMapAddr
    ld a, [hl]
    pop de
    pop hl
    cp a, $1f
    jr z, .L_00_2b6e
    cp a, $60
    jr z, .L_00_2b6e
    cp a, $88
    jr c, .L_00_2b85
    cp a, $8e
    jr nc, .L_00_2b85
.L_00_2b6e:
    ld a, e
    ld [$cf09], a
    ld a, d
    ld [$cf0a], a
    ld bc, $003e
    call MakeItemEntry
    pop de
    push de
    ld a, $3f
    call ConsumeInventoryItem
    sfx $91
.L_00_2b85:
    pop de
.L_00_2b86:
    jp EndItemUse
UseEquippedItem::  ; DE = $d617 (B item) or $d618 (A item) of player L
    ld a, [hl]
    or a, a
    ret nz
    ld b, h
    ld h, $ce
    ld a, [hl]
    ld h, b
    and a, $1e
    ret nz
    ld a, e
    and a, $7f
    sub a, $17
    bit 7, e
    jr z, .L_00_2b9f
    add a, $02
.L_00_2b9f:
    add a, $27
    ld c, a
    ldh [$ffa8], a
    ld b, $c9
    ld a, [bc]
    or a, a
    ret nz
    ld a, [de]
    ldh [hScrollStepY], a
    cp a, $3e
    call z, ConsumeInventoryItem
    ld a, l
    and a, $01
    add a, $66
    ld c, a
    ld b, $c2
    ld a, [bc]
    or a, a
    ret z
    ld b, a
    and a, $f0
    jr z, .L_00_2bcb
    ld c, $00
    bit 7, b
    jr nz, .L_00_2bd3
    ld c, $04
    jr .L_00_2bd3
.L_00_2bcb:
    ld c, $02
    bit 3, b
    jr z, .L_00_2bd3
    ld c, $06
.L_00_2bd3:
    ldh a, [hScrollStepY]
    cp a, $36
    jr z, .L_00_2bdd
    cp a, $37
    jr nz, .L_00_2be8
.L_00_2bdd:
    ld b, a
    ld a, e
    and a, $80
    add a, $35
    ld e, a
    ld a, [de]
    or a, a
    ret z
    ld a, b
.L_00_2be8:
    push hl
    push de
    push af
    cp a, $3d
    jp z, UseItem3dOnCell4d
    cp a, $40
    jp z, UseItem40SummonActor31
    cp a, $41
    jp z, UseItem41
    cp a, $3b
    jp z, UseItem3bHeal
    cp a, $43
    jp z, UseItemSummonActor
    cp a, $44
    jp z, UseItemSummonActor
    cp a, $3a
    jp z, UseItemSummonActor
    cp a, $39
    jp z, UseItem39FreezeObjects
    cp a, $3c
    jp z, UseItem3c
    cp a, $3f
    jp z, UseItem3fDropItem3e
    cp a, $46
    jp z, UseItem46
    cp a, $48
    jp z, UseItem48ToggleActor4b
    call FireWeapon
EndItemUse::  ; after UseEquippedItem: set the use cooldown ($c927 + slot) to $14; items $36/$37 cost 1 magic here
    ldh a, [$ffa8]
    ld l, a
    ld h, $c9
    ld [hl], $14
    pop af
    pop de
    pop hl
    cp a, $36
    jr z, .L_00_2c3b
    cp a, $37
    ret nz
.L_00_2c3b:
    ld a, [hl]
    or a, a
    ret z
    ld a, e
    and a, $80
    add a, $35
    ld l, a
    ld h, d
    dec [hl]
    ld a, l
    and a, $80
    rlca
    add a, $58
    ld l, a
    ld h, $cf
    ld [hl], $00
    bit 7, l
    ret nz
    ld a, $02
    jp RequestVBlankUpdate
FireWeaponIfStill::  ; HL = object's move vector ($c3xx): nothing when it is moving; else A = B = weapon kind: FireWeapon (bank 1 actors use it through FireWeaponIfStillEntry)
    ld a, [hl]
    or a, a
    ret nz
    ld a, b
FireWeapon::  ; A = weapon / item kind
    push hl
    cp a, $2d
    jr z, .L_00_2c72
    cp a, $2e
    jr z, .L_00_2c72
    cp a, $30
    jr z, .L_00_2c72
    cp a, $31
    jr z, .L_00_2c72
    cp a, $35
    jr nz, .L_00_2c7a
.L_00_2c72:
    ld h, $c0
    bit 4, [hl]
    jr z, .L_00_2c7a
    pop hl
    ret
.L_00_2c7a:
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    push af
    ld a, l
    and a, $1f
    ld h, a
    xor a, a
    ld [$c26b], a
    pop af
    cp a, $34
    jr nz, .dispatchB
    set 5, h
    ld l, $40
    ld b, $08
    sfx_near $05
.spawnTurned:  ; in FireWeapon: direction to C
    call SetMissileStartByDirectionC
    set 6, c
.spawnPlain:  ; in FireWeapon: spawn with A = 0
    xor a, a
.spawnWithA:  ; in FireWeapon: SpawnMissile
    call SpawnMissile
    pop hl
    ld [hl], a
    xor a, a
    ld [$c268], a
    jp ShowAttackPose
.dispatchB:  ; in FireWeapon: second kind dispatch ($37 $33 $60 $36 $61 $38 $32 $2f)
    cp a, $37
    jr nz, .L_00_2cc0
    set 6, h
    ld l, $50
    ld b, $1a
    sfx_near $07
.L_00_2cb3:
    push bc
    call SetMissileStartByDirectionC
    ld a, c
    pop bc
    and a, $fc
    or a, $80
    ld c, a
    jr .spawnPlain
.L_00_2cc0:
    cp a, $33
    jr nz, .L_00_2cd1
    set 6, h
    ld l, $40
    ld b, $0b
    sfx_near $05
.L_00_2ccc:
    call SetMissileStartByDirectionC
    jr .spawnPlain
.L_00_2cd1:
    set 6, h
    cp a, $60
    jr nz, .L_00_2cdf
    sfx_near $00
    ld l, $a0
    ld b, $13
    jr .L_00_2ccc
.L_00_2cdf:
    set 5, h
    ld l, $60
    ld b, $0e
    cp a, $36
    jr z, .L_00_2cef
    res 6, h
    cp a, $61
    jr nz, .L_00_2cf3
.L_00_2cef:
    sfx_near $09
    jr .spawnTurned
.L_00_2cf3:
    set 6, h
    cp a, $38
    jr nz, .L_00_2d0e
    res 5, h
    ld l, $20
    call SetMissileStartByDirectionC
    ld b, $17
    ld a, c
    and a, $fc
    or a, $80
    or a, $40
    ld c, a
    ld a, $80
    jr .spawnWithA
.L_00_2d0e:
    ld l, $40
    ld b, $20
    res 6, h
    cp a, $32
    jr z, .L_00_2cb3
    cp a, $2f
    jr nz, .dispatchC
    sfx_near $3b
    set 6, h
    ld l, $20
    ld b, $02
    ld a, c
    xor a, $04
    ld c, a
    jr .L_00_2cb3
.dispatchC::  ; in FireWeapon: third kind dispatch ($35 $30 $31 $3e $62-$66 $2d $2e $5d $5c $42)
    res 5, h
    set 6, h
    cp a, $35
    jr nz, .L_00_2d3f
    sfx_near $0a
    ld l, $28
    ld b, $15
    call SetMissileStartByDirection4
    set 3, c
    jr .L_00_2d84
.L_00_2d3f:
    cp a, $30
    jr z, .L_00_2d4b
    cp a, $31
    jr nz, .L_00_2d56
    res 6, h
    set 7, h
.L_00_2d4b:
    ld l, $28
    ld b, $11
    sfx_near $06
.L_00_2d51:
    call SetMissileStartByDirection4
    jr .L_00_2d84
.L_00_2d56:
    cp a, $3e
    jr nz, .L_00_2d70
    ld a, h
    or a, $e0
    ld h, a
    ld l, $18
    sfx_near $0b
    call SetMissileStartByDirectionC
    res 1, c
    set 6, c
    ld b, $05
    ld a, $40
    jp .spawnWithA
.L_00_2d70:
    ld b, a
    ld a, h
    and a, $1f
    ld h, a
    ld a, b
    cp a, $62
    jr nz, .L_00_2d87
    ld bc, $0700
    ld l, $18
.L_00_2d7f:
    ld a, $80
    ld [$c26b], a
.L_00_2d84:
    jp .spawnPlain
.L_00_2d87:
    cp a, $63
    jr nz, .L_00_2d92
    ld l, $08
    ld bc, $0600
    jr .L_00_2d7f
.L_00_2d92:
    cp a, $64
    jr nz, .L_00_2dab
    set 7, h
    ld l, $70
    ld b, $1a
    push bc
    sfx_near $07
    call SetMissileStartByDirectionC
    ld a, c
    pop bc
    and a, $fc
    or a, $c0
    ld c, a
    jr .L_00_2d84
.L_00_2dab:
    cp a, $65
    jr nz, .L_00_2dc7
    sfx_near $31
    ld l, $08
    ld a, c
    and a, $04
    ld c, a
    call SetMissileStartByDirectionC
    ld a, $40
    bit 5, c
    jr z, .L_00_2dc2
    or a, $02
.L_00_2dc2:
    ld c, a
    ld b, $fc
    jr .L_00_2d84
.L_00_2dc7:
    cp a, $66
    jr nz, .L_00_2dd4
    set 5, h
    ld l, $20
    ld b, $9c
    jp .L_00_2d51
.L_00_2dd4:
    cp a, $2d
    jr z, .L_00_2ddc
    cp a, $2e
    jr nz, .L_00_2dec
.L_00_2ddc:
    ld l, $28
    ld b, $28
    push af
    sfx_near $39
    call SetMissileStartByDirection4
    pop af
    sub a, $2d
.L_00_2de9:
    jp .spawnWithA
.L_00_2dec:
    cp a, $5d
    jr nz, .L_00_2e03
    sfx_near $23
    set 5, h
    call NextRandom
    and a, $38
    add a, $18
    ld l, a
    call SetMissileStartByDirectionC
    ld b, $01
    jr .L_00_2de9
.L_00_2e03:
    cp a, $5c
    jr nz, .L_00_2e17
    pop hl
    ld h, $c3
    ld a, [hl]
    or a, a
    ret nz
    ldh a, [$ffa8]
    push af
    call RevivePlayerEntry
    pop af
    ldh [$ffa8], a
    ret
.L_00_2e17:
    cp a, $42
    jr nz, .L_00_2e2f
    sfx_near $43
    ld l, $f0
    call SetMissileStartByDirectionC
    ld a, c
    and a, $fc
    or a, $40
    ld c, a
    ld a, $80
    ld b, $04
    jp .spawnWithA
.L_00_2e2f:
    pop hl
    ret
MissileNextPosition::  ; HL = missile record (+1 = kind)
    inc l
    ld b, a
    ld a, [hl-]
    cp a, $17
    jr c, .L_00_2e58
    cp a, $1a
    jr nc, .L_00_2e58
    dec l
    ld d, [hl]
    inc d
    dec l
    ld e, [hl]
    ld a, b
    and a, $70
    jr z, .L_00_2e4d
    dec d
    bit 7, b
    jr nz, .L_00_2e4d
    inc d
    inc d
.L_00_2e4d:
    ld a, b
    and a, $07
    ret z
    dec e
    bit 3, b
    ret nz
    inc e
    inc e
    ret
.L_00_2e58:
    dec l
    ld d, [hl]
    inc d
    dec l
    ld e, [hl]
    ld a, b
    and a, $70
    jr z, .L_00_2e67
    bit 7, b
    jr z, .L_00_2e67
    dec d
.L_00_2e67:
    ld a, b
    and a, $07
    ret z
    bit 3, b
    ret nz
    inc e
    ret
CanPassBlockedCell::  ; wBlockedCell found by IsBlocked: Z when a flying object / missile may cross it (overworld: terrain test; rooms: cells $af $ae $bb; else a bit table at 1:$4080 indexed by cell); NZ otherwise
    ldh a, [hAreaFlags]
    bit 4, a
    jp nz, IsTerrainBlockedEntry
    and a, $08
    jr z, .L_00_2e8c
    ld a, [wBlockedCell]
    cp a, $af
    jr z, .L_00_2eab
    cp a, $ae
    jr z, .L_00_2eab
    cp a, $bb
    jr z, .L_00_2eab
    xor a, a
    ret
.L_00_2e8c:
    ld a, [wBlockedCell]
    ld b, a
    rrca
    rrca
    rrca
    and a, $1f
    add a, $80
    ld l, a
    ld h, $40
    ld a, b
    and a, $07
    ld b, a
    inc b
    ld a, [hl]
.L_00_2ea0:
    dec b
    jr z, .L_00_2ea6
    rlca
    jr .L_00_2ea0
.L_00_2ea6:
    rlca
    jr nc, .L_00_2eab
    xor a, a
    ret
.L_00_2eab:
    or a, $ff
    ret
TestMissileStep::  ; HL = missile record: Z when its next square is free; reacts to the cells it hits (breakable $94/$95 become $95/$52
    push bc
    push hl
    call MissileNextPosition
    ldh a, [hMapWidthHalf]
    ld b, a
    ld a, [wMapHeight]
    ld c, a
    ldh a, [hAreaFlags]
    and a, $10
    jr nz, .L_00_2ec8
    ld a, d
    cp a, c
    jr nc, .L_00_2f2d
    ld a, e
    cp a, b
    jr nc, .L_00_2f2d
.L_00_2ec8:
    inc l
    inc l
    inc l
    ld a, [hl]
    cp a, $04
    jr nz, .L_00_2f0f
    xor a, a
    ld [$c268], a
    inc l
    inc l
    inc l
    inc l
    ld a, [hl]
    and a, $1f
    add a, $e0
    ldh [hCurObject], a
    ld hl, $c1ff
    ld [hl], e
    inc h
    ld [hl], d
    ld h, $c5
    ld [hl], $38
    push de
    call IsBlocked
    push af
    xor a, a
    ld hl, $c1ff
    ld [hl], a
    inc h
    ld [hl], a
    ld h, $c5
    ld [hl], a
    inc a
    ld [$c268], a
    pop af
    pop de
    jr nz, .L_00_2f12
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    call PressCell42
    xor a, a
    jr .L_00_2f2a
.L_00_2f0f:
    call IsBlocked
.L_00_2f12:
    jr z, .L_00_2f2a
    ld a, [wBlockedCell]
    cp a, $94
    jr z, .L_00_2f67
    cp a, $95
    jr z, .L_00_2f67
    cp a, $5f
    jr z, .L_00_2f31
    cp a, $5e
    jr z, .L_00_2f3d
    call CanPassBlockedCell
.L_00_2f2a:
    pop hl
    pop bc
    ret
.L_00_2f2d:
    or a, $ff
    jr .L_00_2f2a
.L_00_2f31:
    pop hl
    push hl
    inc l
    ld a, [hl]
    cp a, $1a
    jr z, .L_00_2f3d
    cp a, $1b
    jr nz, .L_00_2f2d
.L_00_2f3d:
    pop hl
    push hl
    ld a, [hl]
    call MissileNextPosition
    call HalfCellsToMapAddr
    push hl
    call FindFloorCellNearEntry
    pop hl
    push hl
    ld a, [wFoundFloorCell]
    call ReplaceMapCell
    pop hl
    call MapAddrToHalfCells
    sfx_near $02
    ld bc, $0600
    ld hl, $1f10
    xor a, a
    ld [$c26b], a
    call SpawnMissile
    jr .L_00_2f2d
.L_00_2f67:
    inc a
    cp a, $95
    jr z, .L_00_2f6e
    ld a, $52
.L_00_2f6e:
    pop hl
    push hl
    ld c, a
    push bc
    ld a, [hl]
    call MissileNextPosition
    sfx_near $38
    call HalfCellsToMapAddr
    pop bc
    push bc
    ld a, c
    push hl
    call ReplaceMapCell
    pop hl
    pop bc
    ld a, c
    cp a, $52
    jr nz, .L_00_2f2d
    ldh a, [hAreaFlags]
    and a, $20
    jr nz, .L_00_2f2d
    call ClearRoomAndRequestRedraw
    jr .L_00_2f2d
SpawnMissileFollowUp::  ; HL = missile record: when its kind is $20 clear flag bit 3 and spawn a follow-up missile (kind $18) one step ahead
    push de
    push bc
    push hl
    inc l
    inc l
    inc l
    inc l
    ld a, [hl]
    cp a, $20
    jr nz, .L_00_2fc3
    pop hl
    push hl
    ld a, [hl]
    res 3, a
    push hl
    ld [hl-], a
    and a, $30
    rrca
    rrca
    rrca
    ld c, a
    ld a, [hl-]
    ld b, a
    dec l
    ld d, [hl]
    dec l
    ld e, [hl]
    pop hl
    inc l
    inc l
    inc l
    ld h, [hl]
    ld l, b
    call SetMissileStartByDirection4
    ld b, l
    ld l, $18
    xor a, a
    call SpawnMissile
.L_00_2fc3:
    pop hl
    pop bc
    pop de
    ret
SpawnMissileRingFixed::  ; play sound 2 and spawn 8 missiles (one per direction) of kind $1a
    ld c, $00
    sfx_near $02
.L_00_2fcb:
    push hl
    push de
    push bc
    call SetMissileStartByDirectionC
    ld a, c
    and a, $fc
    or a, $c0
    ld c, a
    ld b, $1a
    ld l, $08
    xor a, a
    call SpawnMissile
    pop bc
    pop de
    pop hl
    inc c
    ld a, c
    cp a, $08
    jr nz, .L_00_2fcb
    ret
MissileSpecialStep::  ; HL = missile record
    ld b, a
    dec l
    dec l
    dec l
    dec l
    ld a, [hl-]
    ld [$c92e], a
    ld a, [hl+]
    ld [$c203], a
    inc l
    ld a, [hl+]
    rlca
    jp nc, .L_00_3112
.L_00_2ffc:
    push hl
    push bc
    dec l
    dec l
    dec l
    ld a, [hl+]
    inc l
    cp a, $04
    jr nz, .L_00_3036
    ld a, b
    or a, a
    jr z, .L_00_303e
    push hl
    ld c, l
    dec c
    dec c
    inc l
    inc l
    ld a, [hl]
    and a, $1f
    add a, $e0
    ld l, a
    ld h, $c9
    ld a, c
    cp a, [hl]
    jr z, .L_00_3021
    inc h
    cp a, [hl]
    jr nz, .L_00_3023
.L_00_3021:
    ld [hl], $00
.L_00_3023:
    pop hl
    set 5, [hl]
    dec l
    push hl
    ld a, l
    sub a, $04
    ld l, a
    push de
    ld e, [hl]
    inc l
    ld d, [hl]
    sfx_near $44
    pop de
    pop hl
    jr .L_00_3046
.L_00_3036:
    bit 5, [hl]
    jr z, .L_00_3041
    ld a, b
    or a, a
    jr z, .L_00_3041
.L_00_303e:
    jp .L_00_3124
.L_00_3041:
    set 5, [hl]
    dec l
    res 6, [hl]
.L_00_3046:
    ld a, l
    sub a, $04
    ld l, a
    call MissileSlotFromRecord
    ld e, a
    ld d, $d7
    ld a, [de]
    sub a, [hl]
    ld c, a
    inc l
    inc e
    ld a, [de]
    sub a, [hl]
    ld b, a
    ld de, RstReset
    jr z, .L_00_3062
    inc d
    rlca
    jr c, .L_00_3062
    inc d
.L_00_3062:
    ld a, c
    or a, a
    jr z, .L_00_306b
    inc e
    rlca
    jr c, .L_00_306b
    inc e
.L_00_306b:
    ld a, d
    swap a
    or a, e
    jr z, .L_00_30dc
    ld d, $00
    cp a, $10
    jr z, .L_00_3096
    inc d
    cp a, $12
    jr z, .L_00_3096
    inc d
    cp a, $02
    jr z, .L_00_3096
    inc d
    cp a, $22
    jr z, .L_00_3096
    inc d
    cp a, $20
    jr z, .L_00_3096
    inc d
    cp a, $21
    jr z, .L_00_3096
    inc d
    cp a, $01
    jr z, .L_00_3096
    inc d
.L_00_3096:
    sla d
    sla d
    sla d
    bit 7, b
    jr z, .L_00_30a4
    ld a, b
    cpl
    inc a
    ld b, a
.L_00_30a4:
    bit 7, c
    jr z, .L_00_30ac
    ld a, c
    cpl
    inc a
    ld c, a
.L_00_30ac:
    ld e, c
    ld a, b
    or a, a
    jr z, .L_00_30ba
    ld e, b
    ld a, c
    or a, a
    jr z, .L_00_30ba
    cp a, b
    jr nc, .L_00_30ba
    ld e, c
.L_00_30ba:
    pop bc
    pop hl
    ld b, l
    dec l
    dec l
    dec l
    ld a, [hl]
    ld l, b
    cp a, $04
    jr z, .L_00_30d3
    inc l
    inc l
    ld a, e
    cp a, $1f
    jr c, .L_00_30cf
    ld a, $1f
.L_00_30cf:
    rlca
    rlca
    rlca
    ld [hl], a
.L_00_30d3:
    ld l, b
    dec l
    dec l
    ld a, [hl]
    and a, $c7
    or a, d
    ld [hl], a
    ret
.L_00_30dc:
    ld c, l
    ld a, l
    add a, $08
    ld l, a
    ld a, [hl]
    and a, $f0
    ld b, a
    ld a, [hl]
    inc a
    and a, $0f
    jr z, .L_00_3124
    or a, b
    ld [hl-], a
    dec l
    ld a, l
    sub a, $07
    call MissileSlotFromRecord
    ld e, a
    ld d, $d7
    ld a, [hl]
    and a, $1f
    add a, $e0
    ld l, a
    ld h, $c5
    bit 1, [hl]
    jr z, .L_00_3124
    ld h, $c1
    ld a, [hl]
    ld [de], a
    inc h
    inc e
    ld a, [hl]
    ld [de], a
    pop bc
    pop hl
    ld b, $00
    jp .L_00_2ffc
.L_00_3112:
    rlca
    jr nc, .L_00_3126
    push hl
    push bc
    inc l
    ld c, [hl]
    ld a, l
    sub a, $06
    ld l, a
    ld d, [hl]
    dec l
    ld e, [hl]
    ld h, c
    call SpawnMissileRing
.L_00_3124:
    pop bc
    pop hl
.L_00_3126:
    push hl
    dec l
    dec l
    dec l
    ld a, [hl]
    cp a, $06
    jr nz, MissileEndOfStepByKind
    inc [hl]
    pop hl
    ld a, [hl+]
    ld e, a
    inc l
    ld a, $18
    ld [hl], a
    ld d, $07
SetMissileOamTiles::  ; D = sprite number
    ld a, e
    or a, a
    ret z
    ld a, d
    ld d, $c0
    call GetSpriteTileSlot
    ld [de], a
    inc e
    inc e
    inc e
    inc e
    add a, $02
    ld [de], a
    ldh [hOamDmaPending], a
    ret
MissileEndOfStepByKind::  ; dispatch on the missile kind when its step ends: $fa-$fc effects
    cp a, $fa
    jr nc, StepMissileKindsFaToFc
    cp a, $1e
    jr z, .L_00_3167
    cp a, $1f
    jr z, .L_00_3167
    cp a, $01
    jr z, .ringThenFree
    cp a, $27
    jr z, .L_00_3165
    cp a, $26
    jr nz, .free
.L_00_3165:
    pop hl
    ret
.L_00_3167:
    jp StepMissileKinds1E1F
.free:  ; in MissileEndOfStepByKind: pop HL and FreeMissile
    pop hl
    jp FreeMissile
.ringThenFree:  ; in MissileEndOfStepByKind: kind 1: fixed ring
    pop hl
    push hl
    push bc
    inc l
    ld c, [hl]
    ld a, l
    sub a, $06
    ld l, a
    ld d, [hl]
    dec l
    ld e, [hl]
    ld h, c
    call SpawnMissileRingFixed
    pop bc
    jr .free
StepMissileKindsFaToFc::  ; effect missiles $fa-$fc: three-phase chain (fa -> fb -> fc) that spawns / matches neighbours and sets the OAM tiles; purpose per kind unverified
    inc l
    bit 5, [hl]
    jr z, .L_00_31dc
    cp a, $fb
    jr nz, .L_00_3191
    dec l
    ld de, $fc08
    inc [hl]
    jr .L_00_31e5
.L_00_3191:
    inc l
    ld a, [hl+]
    and a, $03
    dec a
    ld d, a
    cp a, $ff
    jr z, MissileEndOfStepByKind.free
    inc l
    ld e, [hl]
    ld hl, wMissiles
.L_00_31a0:
    ld a, [hl]
    or a, a
    jr z, .L_00_31ce
    cp a, $fa
    jr nz, .L_00_31ce
    push hl
    inc l
    inc l
    ld a, [hl+]
    and a, $03
    cp a, d
    jr nz, .L_00_31cd
    inc l
    ld a, [hl]
    cp a, e
    jr nz, .L_00_31cd
    pop hl
    inc [hl]
    inc l
    set 5, [hl]
    ld de, $fb08
    inc l
    inc l
    inc l
    inc l
    ld [hl], e
    dec l
    dec l
    ld a, [hl+]
    ld e, a
    inc l
    call SetMissileOamTiles
    jr .L_00_31d9
.L_00_31cd:
    pop hl
.L_00_31ce:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_00_31d5
    inc h
.L_00_31d5:
    cp a, $f9
    jr nz, .L_00_31a0
.L_00_31d9:
    jp MissileEndOfStepByKind.free
.L_00_31dc:
    dec l
    cp a, $fc
    jr nz, .L_00_31f1
    ld de, $fb08
.L_00_31e4:
    dec [hl]
.L_00_31e5:
    ld a, l
    add a, $05
    ld l, a
    ld [hl], e
    pop hl
    ld a, [hl+]
    ld e, a
    inc l
    jp SetMissileOamTiles
.L_00_31f1:
    cp a, $fb
    jp nz, MissileEndOfStepByKind.free
    push bc
    push hl
    dec l
    dec l
    dec l
    ld e, [hl]
    inc l
    ld d, [hl]
    ld b, $fc
    inc l
    inc l
    inc l
    ld a, [hl]
    and a, $42
    ld c, a
    dec d
    dec d
    and a, $02
    jr z, .L_00_3211
    inc d
    inc d
    inc d
    inc d
.L_00_3211:
    inc l
    ld a, [hl+]
    inc a
    cp a, $04
    jr z, .L_00_322e
    inc l
    ld h, [hl]
    ld l, $08
    call SpawnMissile
    pop hl
    pop bc
    ld de, $fa00
    jr nz, .L_00_31e4
    ld e, $08
    inc l
    set 5, [hl]
    dec l
    jr .L_00_31e4
.L_00_322e:
    pop hl
    pop bc
    inc l
    set 5, [hl]
    inc l
    inc l
    inc l
    inc l
    ld a, $08
    ld [hl], a
    pop hl
    ret
StepMissileKinds1E1F::  ; kinds $1e/$1f: toggle two map patches (ChangeMetatileSlotsEntry
    ld a, b
    or a, a
    jr z, .L_00_3242
    pop hl
    ret
.L_00_3242:
    inc l
    ld a, [hl+]
    bit 1, [hl]
    jr z, .animate
    rrca
    ld hl, $c9b4
    ld a, [hl]
    ld b, $02
    jr c, .L_00_325c
    ld de, $fbc2
    bit 1, [hl]
    jr z, .freeKind1E1F
    res 1, [hl]
    jr .applyChange
.L_00_325c:
    ld de, $ddc4
    bit 0, [hl]
    jr z, .freeKind1E1F
    res 0, [hl]
    dec b
.applyChange::  ; in StepMissileKinds1E1F: change the metatile slots
    and a, b
    call nz, ChangeMetatileSlotsEntry
.freeKind1E1F:  ; in StepMissileKinds1E1F: free the missile
    jp MissileEndOfStepByKind.free
.animate:  ; in StepMissileKinds1E1F: toggle flags and rewrite the sprite tiles
    ld b, a
    bit 0, [hl]
    jr nz, .L_00_3279
    ld de, $1f10
    set 0, [hl]
    jr .L_00_327e
.L_00_3279:
    set 1, [hl]
    ld de, $1e10
.L_00_327e:
    inc l
    inc l
    inc l
    ld [hl], e
    pop hl
    ld a, [hl+]
    ld e, a
    inc l
    ld a, e
    or a, a
    ret z
    push bc
    ld a, b
    ld bc, $0002
    rrca
    jr nc, .L_00_3294
    ld bc, $02fe
.L_00_3294:
    ld a, d
    ld d, $c0
    call GetSpriteTileSlot
    add a, b
    ld [de], a
    inc e
    inc e
    inc e
    inc e
    add a, c
    ld [de], a
    ldh [hOamDmaPending], a
    pop bc
    ret
AnimateMissile::  ; HL = missile record flags byte: advance its direction / animation bits and rewrite the tiles and attributes of its OAM pair
    ld a, [hl]
    ld d, a
    and a, $e3
    ld e, a
    ld a, d
    add a, $04
    and a, $1c
    ld d, a
    or a, e
    ld [hl-], a
    dec l
    ld e, $00
    ld a, [hl]
    cp a, $17
    jr nz, .L_00_32d3
    push de
    push hl
    inc l
    ld a, [hl-]
    dec l
    dec l
    ld d, [hl]
    dec l
    ld e, [hl]
    and a, $40
    ld a, $08
    jr nz, .L_00_32cc
    ld a, $2b
.L_00_32cc:
    call PlaySoundNearA
    pop hl
    pop de
    ld a, $17
.L_00_32d3:
    cp a, $20
    jr nz, .L_00_32e4
    push de
    push hl
    dec l
    dec l
    ld d, [hl]
    dec l
    ld e, [hl]
    sfx_near $17
    pop hl
    pop de
    ld a, $20
.L_00_32e4:
    cp a, $1a
    jr z, .L_00_32fc
    cp a, $1b
    jr z, .L_00_32fc
    cp a, $26
    jr z, .L_00_32fc
    cp a, $27
    jr z, .L_00_32fc
    cp a, $02
    jr z, .L_00_32fc
    cp a, $03
    jr nz, .L_00_3301
.L_00_32fc:
    xor a, $01
    ld [hl+], a
    jr .L_00_332d
.L_00_3301:
    ld a, d
    ld b, $ff
    rrca
    rrca
    and a, $07
    jr z, .L_00_332a
    ld b, $01
    dec a
    jr z, .L_00_332a
    dec a
    jr z, .L_00_332a
    ld b, $ff
    ld e, $40
    dec a
    jr z, .L_00_332a
    dec a
    jr z, .L_00_332a
    ld b, $01
    ld e, $60
    dec a
    jr z, .L_00_332a
    dec a
    jr z, .L_00_332a
    ld b, $ff
    ld e, $20
.L_00_332a:
    ld a, [hl]
    add a, b
    ld [hl+], a
.L_00_332d:
    ld b, a
    inc l
    inc l
    ld a, [hl]
    or a, a
    ret z
    ld l, e
    ld e, a
    ld d, $c0
    ld a, b
    call GetSpriteTileSlot
    ld b, a
    bit 5, l
    jr z, .L_00_3342
    add a, $02
.L_00_3342:
    ld [de], a
    inc e
    ld a, l
    ld [de], a
    inc e
    inc e
    inc e
    ld a, b
    bit 5, l
    jr nz, .L_00_3350
    add a, $02
.L_00_3350:
    ld [de], a
    inc e
    ld a, l
    ld [de], a
    ld a, $01
    ldh [hOamDmaPending], a
    ret
UpdateMissiles::  ; every frame (UpdateGameFrame): walk the missile records from wMissiles
    ld a, $01
    ld [$c268], a
    ld hl, wMissiles
.L_00_3361:
    ld a, [hl]
    or a, a
    jr nz, .L_00_3378
.L_00_3365:
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_00_336c
    inc h
.L_00_336c:
    cp a, $f9
    jr nz, .L_00_3361
    xor a, a
    ld [$c268], a
    ret
.L_00_3375:
    ld l, c
    jr .L_00_3365
.L_00_3378:
    ld c, l
    inc l
    ld a, [hl]
    bit 2, a
    jr nz, .L_00_33be
    bit 3, a
    jr z, .L_00_3386
    call SpawnMissileFollowUp
.L_00_3386:
    inc l
.L_00_3387:
    inc l
    inc l
    inc l
    ld a, [hl]
    and a, $f8
    jr z, .L_00_33a0
    ld b, a
    ld a, [hl]
    inc a
    and a, $03
    jr nz, .L_00_33ad
    ld a, b
    sub a, $08
    jr nz, .L_00_33ae
.L_00_339b:
    call MissileSpecialStep
    jr .L_00_3375
.L_00_33a0:
    ld a, [hl]
    inc a
    and a, $03
    jr nz, .L_00_33a7
    xor a, a
.L_00_33a7:
    ld [hl-], a
    or a, a
    jr nz, .L_00_3375
    jr .L_00_33b2
.L_00_33ad:
    or a, b
.L_00_33ae:
    ld [hl-], a
    rrca
    jr nc, .L_00_3375
.L_00_33b2:
    dec l
    dec l
    dec l
    ld a, [hl+]
    rlca
    jr nc, .L_00_3375
    call AnimateMissile
    jr .L_00_3375
.L_00_33be:
    ld b, a
    dec l
    dec l
    ld a, [hl]
    or a, a
    jr nz, .L_00_33e5
    ld a, b
    rrca
    rrca
    rrca
    and a, $07
    add a, $a7
    ld e, a
    ld d, $3f
    jr nc, .L_00_33d3
    inc d
.L_00_33d3:
    ld a, [de]
    ld [hl], a
    call TestMissileStep
    jr nz, .L_00_33dd
    ld a, [hl]
    jr .L_00_33e5
.L_00_33dd:
    ld a, l
    add a, $06
    ld l, a
    ld a, $ff
    jr .L_00_339b
.L_00_33e5:
    push bc
    dec l
    ld de, RstReset
    ld c, a
    and a, $f0
    jr z, .L_00_341d
    swap c
    dec c
    bit 3, c
    jr nz, .L_00_33f8
    inc d
    inc d
.L_00_33f8:
    dec d
    bit 6, b
    jr z, .L_00_3400
    dec c
    sub a, $10
.L_00_3400:
    and a, $70
    cp a, $10
    jr nz, .L_00_3416
    res 3, c
    ld a, d
    add a, [hl]
    cp a, $ff
    jr nz, .L_00_3410
    ld a, $89
.L_00_3410:
    cp a, $8a
    jr nz, .L_00_3415
    xor a, a
.L_00_3415:
    ld [hl], a
.L_00_3416:
    swap c
    ld a, c
    and a, $0f
    jr z, .L_00_3440
.L_00_341d:
    dec c
    bit 3, c
    jr nz, .L_00_3424
    inc e
    inc e
.L_00_3424:
    dec e
    bit 6, b
    jr z, .L_00_342a
    dec c
.L_00_342a:
    ld a, c
    and a, $07
    jr nz, .L_00_3440
    res 3, c
    ld a, e
    dec l
    add a, [hl]
    cp a, $ff
    jr nz, .L_00_343a
    ld a, $89
.L_00_343a:
    cp a, $8a
    jr nz, .L_00_343f
    xor a, a
.L_00_343f:
    ld [hl+], a
.L_00_3440:
    inc l
    bit 6, b
    jr z, .L_00_3449
    sla e
    sla d
.L_00_3449:
    ld [hl], c
    pop bc
    inc l
    inc l
    inc l
    inc l
    ld a, [hl-]
    or a, a
    jp z, .L_00_3387
    push hl
    sub a, $02
    ld l, a
    sla d
    sla e
    ld h, $c0
    ld a, [hl]
    add a, d
    ld [hl+], a
    ldh [hOamDmaPending], a
    ld a, [hl]
    add a, e
    ld [hl+], a
    inc l
    inc l
    ld a, [hl]
    add a, d
    ld [hl+], a
    ld a, [hl]
    add a, e
    ld [hl], a
    pop hl
    jp .L_00_3387
PreloadPlayerSpriteTiles::  ; GetSpriteTileSlot for the 5 sprites that follow the player's current sprite $c4e0
    ld a, [$c4e0]
    inc a
    ld b, a
    ld c, $05
.L_00_3479:
    ld a, b
    call GetSpriteTileSlot
    inc b
    dec c
    jr nz, .L_00_3479
    ret
ShowAttackPose::  ; after a weapon use by player L (< $e2
    ld a, l
    cp a, $e2
    ret nc
    ld h, $cb
    bit 6, [hl]
    ret nz
    and a, $01
    ld e, a
    add a, $69
    ld c, a
    ld b, $c2
    ld a, $20
    ld [bc], a
    ld a, e
    add a, $66
    ld e, a
    ld d, $c2
    ld a, [de]
    ld h, $c4
    ld c, $00
    ld b, a
    ld de, $2002
    and a, $f0
    jr z, .L_00_34b1
    rlca
    jr c, .L_00_34bd
    ld de, $1c02
    jr .L_00_34bd
.L_00_34b1:
    ld de, DrawRowCells.nextCell
    bit 3, b
    jr z, .L_00_34bd
    ld c, $20
    ld de, $1a00
.L_00_34bd:
    ld a, [hl]
    ld b, a
    inc h
    inc h
    ld a, [hl]
    or a, a
    ret z
    ld l, a
    ld a, d
    and a, $fc
    rrca
    rrca
    add a, b
    call GetSpriteTileSlot
    ld b, a
    ld h, $c0
    ld a, d
    and a, $03
    add a, b
    ld [hl+], a
    ld a, c
    ld [hl+], a
    inc l
    inc l
    ld a, e
    add a, b
    ld [hl+], a
    ld a, c
    ld [hl], a
    jp RequestOamDma
TickItemCooldowns::  ; every frame: decrement the four item cooldowns $c927-$c92a
    ld hl, wItemCooldowns
    ld c, $04
.L_00_34e7:
    ld a, [hl]
    or a, a
    jr z, .L_00_34ec
    dec [hl]
.L_00_34ec:
    inc l
    dec c
    jr nz, .L_00_34e7
    ld hl, wAttackPose
    call TickAttackPose
    ld hl, $c26a
TickAttackPose::  ; HL = $c269 / $c26a: count it down; at 0 redraw the player (SetObjectSprite) with its facing vector ($c266 / $c267)
    ld a, [hl]
    or a, a
    ret z
    dec a
    ld [hl], a
    ret nz
    ld a, l
    sub a, $69
    ld e, a
    add a, $66
    ld c, a
    ld b, $c2
    ld a, e
    add a, $e0
    ld l, a
    ld a, [bc]
    jp SetObjectSprite
GetMissileKindAddr::  ; A = low byte of a missile record: DE = $d7xx or $d8xx pointing at that record's kind byte ($d7 when A is one of $c3 $cd $d7 $de $eb $f5); layout unverified
    ld e, a
    ld d, $d7
    cp a, $c3
    ret z
    cp a, $cd
    ret z
    cp a, $d7
    ret z
    cp a, $de
    ret z
    cp a, $eb
    ret z
    cp a, $f5
    ret z
    inc d
    ret
IsBlockingMissileEitherPage::  ; HL = record byte: Z when IsBlockingMissile holds for it or for the same offset on the next page
    call IsBlockingMissile
    ret z
    inc h
IsBlockingMissile::  ; HL = record byte: NZ when empty
    ld a, [hl]
    or a, a
    jr nz, .L_00_3533
    or a, $ff
    ret
.L_00_3533:
    call GetMissileKindAddr
    ld a, [de]
    cp a, $11
    ret z
    cp a, $12
    ret z
    cp a, $15
    ret z
    cp a, $16
    ret z
    cp a, $28
    ret z
    cp a, $29
    ret
MaskPadWhileShotLive::  ; B = pad byte
    ld a, [de]
    or a, a
    ret z
    ld a, [hl]
    or a, a
    jr nz, .L_00_3559
    inc h
    ld a, [hl]
    dec h
    or a, a
    jr nz, .L_00_3559
    ld a, $01
    ld [de], a
.L_00_3559:
    call IsBlockingMissileEitherPage
    ret nz
    ld b, $00
    ret
GetMissileResistMask::  ; B = missile kind
    ld c, $80
    ld a, b
    ld b, e
    cp a, $01
    ret z
    cp a, $13
    jr z, .L_00_35db
    cp a, $14
    jr z, .L_00_35db
    ld c, $40
    cp a, $02
    ret z
    cp a, $03
    ret z
    cp a, $15
    jr z, .L_00_35db
    cp a, $16
    jr z, .L_00_35db
    ld c, $20
    cp a, $04
    ret z
    cp a, $1a
    jr z, .L_00_35db
    cp a, $1b
    jr z, .L_00_35db
    ld c, $10
    cp a, $05
    ret z
    cp a, $17
    jr c, .L_00_3599
    cp a, $1a
    jr c, .L_00_35db
.L_00_3599:
    ld c, $08
    cp a, $08
    jr c, .L_00_35a2
    cp a, $0b
    ret c
.L_00_35a2:
    cp a, $20
    jr c, .L_00_35aa
    cp a, $23
    jr c, .L_00_35db
.L_00_35aa:
    ld c, $04
    cp a, $0b
    jr c, .L_00_35b3
    cp a, $0e
    ret c
.L_00_35b3:
    cp a, $1e
    jr z, .L_00_35db
    cp a, $1f
    jr z, .L_00_35db
    ld c, $02
    cp a, $0e
    jr c, .L_00_35c4
    cp a, $11
    ret c
.L_00_35c4:
    cp a, $25
    jr z, .L_00_35db
    cp a, $26
    jr z, .L_00_35db
    ld c, $01
    cp a, $11
    ret z
    cp a, $12
    ret z
    cp a, $80
    jr nc, .L_00_35db
    ld c, $00
    ret
.L_00_35db:
    inc de
    ret
RollLootDrop::  ; B = drop code: high nibble = chance (compared with a random nibble)
    ld b, a
    ldh a, [hAreaFlags]
    and a, $18
    ret nz
    push hl
    call NextRandom
    ld c, a
    and a, $0f
    ld d, a
    ld a, b
    and a, $f0
    swap a
    cp a, d
    jr c, .L_00_365e
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld a, b
    and a, $0f
    cp a, $0c
    jr z, .L_00_3664
    cp a, $0d
    jr z, .L_00_366b
    cp a, $0e
    jr c, .L_00_3612
    ld a, $01
    jr z, .L_00_360d
    ld a, $03
.L_00_360d:
    bit 7, c
    jr z, .L_00_3612
    inc a
.L_00_3612:
    ld c, $04
    dec a
    jr z, .L_00_3638
    inc c
    dec a
    jr z, .L_00_3638
    ld c, $02
    dec a
    jr z, .L_00_3638
    inc c
    dec a
    jr z, .L_00_3638
    ld c, $00
    dec a
    jr z, .L_00_3638
    inc c
    dec a
    jr z, .L_00_3638
    ld c, $1f
    dec a
    jr z, .L_00_3638
    dec c
    dec a
    jr z, .L_00_3638
    ld c, $22
.L_00_3638:
    ld b, $00
    res 0, e
    res 0, d
    push de
    push bc
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $1f
    jr z, .L_00_3659
    cp a, $60
    jr z, .L_00_3659
    cp a, $88
    jr c, .L_00_3660
    cp a, $8e
    jr nc, .L_00_3660
.L_00_3659:
    pop bc
    pop de
    call MakeItemEntry
.L_00_365e:
    pop hl
    ret
.L_00_3660:
    pop bc
    pop de
    pop hl
    ret
.L_00_3664:
    ld h, $5f
    call SpawnMissileRing
    pop hl
    ret
.L_00_366b:
    inc d
    call HalfCellsToMapAddr
    ld a, $36
    call ReplaceMapCell
    pop hl
    ret
SpawnExplosionAtObject::  ; L = object: SpawnExplosion at its square
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
SpawnExplosion::  ; DE = square: sound 2 and a missile of kind 6 (speed $10
    sfx_near $02
    ld bc, $0600
    ld hl, $1f10
    xor a, a
    ld [$c26b], a
    call SpawnMissile
    xor a, a
    ld [$c268], a
    ret
CountVisitedAreas::  ; count the set bits of the visited-areas bitmap ($d640
    ld hl, wVisitedAreas
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_3699
    ld l, $c0
.L_00_3699:
    ld bc, $0020
.L_00_369c:
    ld a, [hl+]
    ld d, $07
.L_00_369f:
    rlca
    jr nc, .L_00_36a3
    inc b
.L_00_36a3:
    dec d
    jr nz, .L_00_369f
    dec c
    jr nz, .L_00_369c
    ld a, b
    ret
HandlePlayerDeath::  ; player L died: revive ghosts first
    push hl
    ld hl, $cbe0
    bit 6, [hl]
    call nz, RevivePlayerEntry
    ld hl, $cbe1
    bit 6, [hl]
    call nz, RevivePlayerEntry
    ldh a, [hLinked]
    or a, a
    jr nz, .L_00_36d5
    call CountVisitedAreas
    cp a, $32
    jr nc, .L_00_36d5
    ld a, [wActorAggression]
    cp a, $ff
    jr z, .L_00_36d5
    rlca
    or a, $01
    ld [wActorAggression], a
.L_00_36d5:
    ld a, [wPanelFlags]
    and a, $a1
    jr z, .L_00_36e0
    farcall LeaveModalScreenClearEntry
.L_00_36e0:
    xor a, a
    ld [wPanelFlags], a
    ld [wTalkSpeaker], a
    ld [$c9bb], a
    pop hl
    ld h, $c5
    res 1, [hl]
    ld a, l
    xor a, $01
    ld l, a
    res 1, [hl]
.L_00_36f5:
    ld a, [wShakeStep]
    jr z, .L_00_36ff
    call UpdateScreenShakeEntry
    jr .L_00_36f5
.L_00_36ff:
    ld hl, $0001
    farcall ShowSceneEntry
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_3723
    ld hl, $0101
    farcall ShowSceneEntry
    ld a, [$c21d]
    or a, a
    jr z, .L_00_3723
    ld l, a
    call RestorePlayerHealthAndMagic
    xor a, a
    ld [$c21c], a
    ld [$c21d], a
.L_00_3723:
    pop hl
    jp RestorePlayerHealthAndMagic
DestroyObject::  ; L = object: players go through HandlePlayerDeath (link play: partner and area bookkeeping first); monsters lose OAM and flash
    push hl
    ld a, l
    cp a, $e2
    jr nc, .L_00_3799
    ld c, a
    ldh a, [hLinked]
    or a, a
    jp z, HandlePlayerDeath
    ld a, [$c21d]
    or a, a
    jr z, .L_00_3762
    ld a, [$c21c]
    cp a, $ff
    jp z, HandlePlayerDeath
    ld a, [$cf57]
    or a, a
    jp nz, HandlePlayerDeath
    ld l, c
    call RestorePlayerHealthAndMagic
    pop hl
    farcall SoundResetEntry
    sfx $8f
    ld a, [$c926]
    dec a
    jp z, LinkRespawnViaAreaChange
    dec a
    jp z, LinkRespawnViaWarp
    jp CallDebugMonitor
.L_00_3762:
    ld a, $ff
    ld [$c21c], a
    ld a, c
    call RemoveObjectFromArea
    call SpawnExplosionAtObject
    farcall SoundResetEntry
    sfx $8f
    pop hl
    push hl
    ld a, l
    cp a, $e0
    jr nz, .L_00_378d
    ld a, [wPanelFlags]
    and a, $a1
    jr z, .L_00_3795
    farcall LeaveModalScreenClearEntry
    ld a, [wPanelFlags]
    and a, $5e
    jr .L_00_3792
.L_00_378d:
    ld a, [wPanelFlags]
    and a, $a1
.L_00_3792:
    ld [wPanelFlags], a
.L_00_3795:
    pop hl
    jp ClearObjectFlash
.L_00_3799:
    ld h, $cd
    ld a, [hl]
    cp a, $1a
    jr nz, .L_00_37b1
    ld a, [wCurArea]
    cp a, $1d
    jr nz, .L_00_37b1
    ld a, [$d639]
    or a, $08
    and a, $fb
    ld [$d639], a
.L_00_37b1:
    ld h, $ce
    bit 7, [hl]
    jr z, DestroyMonster.afterPush
    ld b, l
.L_00_37b8:
    ld h, $cf
    ld c, [hl]
    push bc
    call DestroyMonster
    pop bc
    ld l, c
    ld a, l
    cp a, b
    jr nz, .L_00_37b8
    pop hl
    ret
DestroyMonster::  ; L = object: push HL then monster death (37c8 entry has HL pushed already): clear OAM
    push hl
.afterPush:  ; in DestroyMonster: entry with HL already pushed
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
    call SpawnExplosionAtObject
    pop hl
    call ClearObjectFlash
    ld a, [$cf0d]
    cp a, $ff
    jr z, .L_00_3803
    push hl
    cp a, $02
    jr nc, .L_00_37fd
    ld h, $cd
    ld a, [hl]
    dec a
    cp a, $ff
    jr z, .L_00_37fd
    ld c, $06
    call GetActorRecordAddr
    ld a, [de]
    and a, $0f
    add a, $01
    daa
    ld e, a
    ld a, [$cf0d]
    rrca
    call AddBcdByteToCounter
.L_00_37fd:
    pop hl
    ld a, $ff
    ld [$cf0d], a
.L_00_3803:
    jp ClearObjectSlot
StartHitFlashChain::  ; L = object: StartHitFlash for it and for every other part of a big monster (link in $cf) until a live one
    push hl
    ld h, $ce
    bit 7, [hl]
    jr z, StartHitFlash
.L_00_380d:
    call StartHitFlashSaveHl
    ld h, $cf
    ld l, [hl]
    ld h, $cd
    ld a, [hl]
    or a, a
    jr z, .L_00_380d
    pop hl
    ret
StartHitFlashSaveHl::  ; StartHitFlash that keeps HL (pushes it first)
    push hl
StartHitFlash::  ; L = object: put it in the hit-flash list $c900 with timer 10 (reuse its entry or take a free one)
    ld b, l
    ld hl, wHitFlashList
    ld c, $10
.L_00_3822:
    ld a, [hl+]
    cp a, b
    jr nz, .L_00_382b
    ld a, $0a
    ld [hl], a
    pop hl
    ret
.L_00_382b:
    inc l
    dec c
    jr nz, .L_00_3822
    ld hl, wHitFlashList
    ld c, $10
.L_00_3834:
    ld a, [hl+]
    or a, a
    jr nz, .L_00_383e
    ld a, $0a
    ld [hl-], a
    ld [hl], b
    pop hl
    ret
.L_00_383e:
    inc l
    dec c
    jr nz, .L_00_3834
    pop hl
    ret
TickHitFlashes::  ; every 2nd frame: for each flashing object toggle the palette bit $10 of both OAM halves and count the timer down; at 0 restore the palette and drop the entry
    ld a, [$c254]
    inc a
    ld [$c254], a
    rrca
    ret c
    ld hl, wHitFlashList
    ld c, $10
.L_00_3852:
    ld a, [hl+]
    or a, a
    jr z, .L_00_388a
    ld e, a
    ld b, [hl]
    dec [hl]
    ld d, $c6
    ld a, [de]
    or a, a
    jr z, .L_00_3876
    ld e, a
    ld d, $c0
    inc e
    ldh [hOamDmaPending], a
    dec b
    jr z, .L_00_387b
    ld a, [de]
    xor a, $10
    ld [de], a
    inc e
    inc e
    inc e
    inc e
    ld a, [de]
    xor a, $10
    ld [de], a
    jr .L_00_388a
.L_00_3876:
    dec b
    jr nz, .L_00_388a
    jr .L_00_3887
.L_00_387b:
    ld a, [de]
    and a, $ef
    ld [de], a
    inc e
    inc e
    inc e
    inc e
    ld a, [de]
    and a, $ef
    ld [de], a
.L_00_3887:
    dec l
    xor a, a
    ld [hl+], a
.L_00_388a:
    inc l
    dec c
    jr nz, .L_00_3852
    ret
ReduceDamageByArmor::  ; A = armor id
    push de
    sub a, $27
    ld e, a
    ld a, c
    rrca
    rrca
    rrca
    and a, $1f
    ld d, a
.L_00_389a:
    dec e
    jr z, .L_00_38a0
    add a, d
    jr .L_00_389a
.L_00_38a0:
    or a, a
    jr nz, .L_00_38a4
    inc a
.L_00_38a4:
    ld d, a
    ld a, c
    sub a, d
    jr nz, .L_00_38aa
    inc a
.L_00_38aa:
    ld c, a
    pop de
    ret
TryBlockWithShield::  ; HL = the player's shield missile record pointer ($c9xx)
    ld a, c
    or a, a
    jr nz, .L_00_38b9
    or a, $ff
    ret
.L_00_38b4:
    pop hl
.L_00_38b5:
    pop de
    or a, $ff
    ret
.L_00_38b9:
    push de
    ld d, $00
    ld a, b
    cp a, e
    jr nz, .L_00_38c9
    ld e, $6e
    ld a, c
    and a, $22
    jr z, .L_00_38d5
    jr .L_00_38d4
.L_00_38c9:
    ld a, c
    bit 0, c
    jr nz, .L_00_38b5
    ld e, $a8
    and a, $a0
    jr z, .L_00_38d5
.L_00_38d4:
    inc d
.L_00_38d5:
    ld a, c
    and a, e
    jr z, .L_00_38db
    set 7, d
.L_00_38db:
    ld a, d
    ldh [$ff91], a
    ld a, [hl]
    or a, a
    jr z, .L_00_38b5
    call GetMissileKindAddr
    ld a, [de]
    cp a, $28
    jr z, .L_00_38ee
    cp a, $29
    jr nz, .L_00_38b5
.L_00_38ee:
    inc e
    ld a, [$c92e]
    rrca
    rrca
    rrca
    and a, $07
    xor a, $04
    ldh [$ff9d], a
    push hl
    ld h, a
    ld a, [de]
    rrca
    rrca
    rrca
    and a, $07
    cp a, h
    jr z, .L_00_3913
    inc a
    and a, $07
    cp a, h
    jr z, .L_00_3913
    sub a, $02
    and a, $07
    cp a, h
    jr nz, .L_00_38b4
.L_00_3913:
    pop hl
    inc e
    ldh a, [$ff91]
    and a, $01
    jr z, .L_00_393b
    ld a, l
    cp a, $e2
    jr nc, .L_00_393b
    and a, $01
    rrca
    add a, $35
    push hl
    ld l, a
    ld h, $d6
    ld a, [hl]
    or a, a
    jr z, .L_00_38b4
    dec [hl]
    pop hl
    ld a, l
    cp a, $e0
    jr nz, .L_00_393b
    ld a, $02
    push bc
    call RequestVBlankUpdate
    pop bc
.L_00_393b:
    ld a, [de]
    and a, $01
    jr z, .L_00_3943
.L_00_3940:
    xor a, a
    pop de
    ret
.L_00_3943:
    ldh a, [$ff91]
    rlca
    jr nc, .L_00_3940
    push hl
    push bc
    ld [hl], $00
    ld a, [$c203]
    ld b, $2f
    cp a, $02
    jr z, .L_00_399e
    cp a, $03
    jr z, .L_00_399e
    ld b, $49
    cp a, $04
    jr z, .L_00_399e
    ld b, $34
    cp a, $08
    jr z, .L_00_399e
    cp a, $09
    jr z, .L_00_399e
    cp a, $0a
    jr z, .L_00_399e
    dec b
    cp a, $0b
    jr z, .L_00_399e
    cp a, $0c
    jr z, .L_00_399e
    cp a, $0d
    jr z, .L_00_399e
    ld b, $36
    cp a, $0e
    jr z, .L_00_399e
    cp a, $0f
    jr z, .L_00_399e
    cp a, $10
    jr z, .L_00_399e
    ld b, $60
    cp a, $13
    jr z, .L_00_399e
    cp a, $14
    jr z, .L_00_399e
    ld b, $37
    cp a, $1a
    jr z, .L_00_399e
    cp a, $1b
    jr z, .L_00_399e
    ld b, $32
.L_00_399e:
    push hl
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    sfx_near $3a
    pop hl
    ldh a, [$ff9d]
    ld c, a
    call FireWeaponIfStill
    pop bc
    pop hl
    xor a, a
    pop de
    ret
TryBlockWithShields::  ; TryBlockWithShield for the player's two shield slots ($c9xx
    push hl
    ld h, $c9
    call TryBlockWithShield
    pop hl
    ret z
    push hl
    ld h, $ca
    call TryBlockWithShield
    pop hl
    ret
DamageObject::  ; L = target object
    ld h, $c4
    ld a, [hl]
    dec a
    ret z
    ld h, $cd
    ld a, [hl]
    dec a
    cp a, $ff
    jr nz, .L_00_39e8
    ld de, wHitFlashList
    ld c, $10
.L_00_39d4:
    ld a, [de]
    cp a, l
    ret z
    inc e
    inc e
    dec c
    jr nz, .L_00_39d4
.L_00_39dc:
    ld de, $c920
    ld a, l
    cp a, $e0
    jr z, .L_00_39f4
    ld e, $23
    jr .L_00_39f4
.L_00_39e8:
    ld a, l
    cp a, $e2
    jr z, .L_00_39dc
    ld a, [hl]
    dec a
    ld c, $08
    call GetActorRecordAddr
.L_00_39f4:
    ld a, d
    ld [$cf06], a
    call GetMissileResistMask
    ld a, [de]
    and a, c
    ret nz
    call TryBlockWithShields
    ret z
    dec h
    ldh a, [hDamage]
    ld c, a
    ld a, l
    cp a, $e2
    jr nc, .L_00_3a1a
    rrca
    and a, $80
    add a, $16
    push hl
    ld l, a
    ld h, $d6
    ld a, [hl]
    pop hl
    or a, a
    call nz, ReduceDamageByArmor
.L_00_3a1a:
    ld a, [hl]
    sub a, c
    ld [hl], a
    jr z, .L_00_3a21
    jr nc, .L_00_3a38
.L_00_3a21:
    ld e, b
    ld a, [$cf06]
    ld d, a
    inc de
    inc de
    ld a, [de]
    or a, a
    call nz, RollLootDrop
    ldh a, [hCurObject]
    push af
    call DestroyObject
    pop af
    ldh [hCurObject], a
    jr .L_00_3a6a
.L_00_3a38:
    call StartHitFlashChain
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    ld a, l
    cp a, $e0
    jr nz, .L_00_3a49
    sfx_near $0c
    jr .L_00_3a4b
.L_00_3a49:
    sfx_near $01
.L_00_3a4b:
    ld h, $c4
    ld a, [hl]
    cp a, $6c
    jr nz, .L_00_3a6a
    push hl
    call FindFreeObjectSlot
    ld e, l
    pop hl
    jr nz, .L_00_3a6a
    ld h, $c0
    ld d, h
    ld c, $10
.L_00_3a5f:
    ld a, [hl]
    ld [de], a
    inc h
    inc d
    dec c
    jr nz, .L_00_3a5f
    ld d, $c6
    xor a, a
    ld [de], a
.L_00_3a6a:
    ld a, l
    cp a, $e0
    ret nz
    ld a, $02
    jp RequestVBlankUpdate
FindLiveSegment::  ; L = a part of a big monster ($ce bit 7): follow the $cf links until a part with a type ($cd) is found
    ld h, $ce
    bit 7, [hl]
    ret z
.L_00_3a78:
    ld h, $cd
    ld a, [hl]
    or a, a
    ret nz
    ld h, $cf
    ld l, [hl]
    jr .L_00_3a78
CheckMissileHits::  ; for every live missile record
    ld hl, wMissiles
.nextRecord:  ; in CheckMissileHits: loop head over the missile records
    ld a, [hl]
    or a, a
    jr nz, .testRecord
.advance:  ; in CheckMissileHits: step to the next record (+10)
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_00_3a90
    inc h
.L_00_3a90:
    cp a, $f9
    jr nz, .nextRecord
    ret
.testRecord:  ; in CheckMissileHits: test one live record against the objects
    push hl
    dec l
    dec l
    ld d, [hl]
    dec l
    ld e, [hl]
    ld l, $e0
.objectLoop:  ; in CheckMissileHits: loop over objects from $e0
    ld h, $c5
    rst $28
    bit 1, [hl]
    jr nz, .objectNear
.nextObject:  ; in CheckMissileHits: next object
    rst $28
    inc l
    jr nz, .objectLoop
.recordDone:  ; in CheckMissileHits: pop HL
    pop hl
    jr .advance
.objectNear:  ; in CheckMissileHits: object within 1 cell of the missile
    ld h, $c2
    ld a, [hl]
    sub a, d
    inc a
    cp a, $03
    jr nc, .nextObject
    dec h
    ld a, [hl]
    sub a, e
    inc a
    cp a, $03
    jr nc, .nextObject
    ld a, l
    ldh [hCurObject], a
    call FindLiveSegment
    ld c, l
    pop hl
    push hl
    inc l
    inc l
    ld b, [hl]
    inc l
    inc l
    ld a, [hl]
    and a, $1f
    add a, $e0
    cp a, c
    jr nz, .L_00_3ae0
.L_00_3ad2:
    bit 5, b
    jr z, .restoreObject
    pop hl
    push hl
    inc l
    inc l
    inc l
    call FreeMissile
    jr .recordDone
.L_00_3ae0:
    push bc
    ld b, a
    ld a, [wActorAggression]
    or a, a
    ld a, b
    pop bc
    jr z, .L_00_3af3
    cp a, $e2
    jr nc, .L_00_3af3
    ld a, c
    cp a, $e2
    jr c, .L_00_3ad2
.L_00_3af3:
    ld a, [hl+]
    and a, $e0
    jr z, .touchNoDamage
    rrca
    rrca
    ldh [hDamage], a
    ld b, l
    ld a, l
    sub a, $05
    ld l, a
    ld a, [hl]
    ld l, b
    ld b, a
    push de
    push bc
    dec l
    dec l
    dec l
    dec l
    ld a, [hl+]
    ldh [hActorMoveVector], a
    ld a, [hl+]
    and a, $20
    jr z, .L_00_3b1d
    call NextRandom
    and a, $10
    jr z, .L_00_3b1d
    pop bc
    ld l, c
    jr .L_00_3b2d
.L_00_3b1d:
    inc l
    ld a, [hl+]
    and a, $1f
    ld [$cf0d], a
    ld a, [hl]
    call MissileSpecialStep
    pop bc
    ld l, c
    call DamageObject
.L_00_3b2d:
    pop de
.restoreObject::  ; in CheckMissileHits: reload hCurObject then continue
    ldh a, [hCurObject]
    ld l, a
    jp .nextObject
.touchNoDamage:  ; in CheckMissileHits: missile without damage touches the object (kind 4 / $fa+ flags)
    ld a, l
    sub a, $05
    ld l, a
    ld a, [hl]
    cp a, $04
    jr z, .L_00_3b5e
    cp a, $fa
    jr c, .restoreObject
    ld c, $1e
.L_00_3b43:
    ldh a, [hCurObject]
    ld l, a
    call FindLiveSegment
    ld h, $cb
    ld a, [hl]
    or a, $0f
    ld [hl], a
    ld h, $ce
    ld a, [hl]
    or a, c
    ld [hl], a
    ld h, $c0
    set 3, [hl]
    ldh a, [hCurObject]
    ld l, a
    jp .nextObject
.L_00_3b5e:
    ld a, l
    add a, $05
    ld l, a
    ld a, $ff
    call MissileSpecialStep
    ld c, $02
    jr .L_00_3b43
StepMapAddrInBounds::  ; HL = map address
    ld a, l
    and a, b
    add a, e
    cp a, b
    jr z, .L_00_3b73
    jr nc, .L_00_3b91
.L_00_3b73:
    ld a, d
    bit 7, a
    jr z, .L_00_3b7f
    add a, l
    ld l, a
    jr c, .L_00_3b7d
    dec h
.L_00_3b7d:
    jr .L_00_3b84
.L_00_3b7f:
    add a, l
    ld l, a
    jr nc, .L_00_3b84
    inc h
.L_00_3b84:
    ld a, h
    cp a, $d0
    jr c, .L_00_3b91
    ld a, [wMapLastPage]
    cp a, h
    jr c, .L_00_3b91
    xor a, a
    ret
.L_00_3b91:
    or a, $ff
    ret
ClearRoomAroundHalfCells::  ; DE = square (x
    ldh a, [hAreaFlags]
    and a, $20
    ret nz
    call HalfCellsToMapAddr
    farcall ClearRoomAroundEntry
    ld a, [wRoomChanged]
    or a, a
    ret z
    ld [$cf4c], a
    ret
RedrawAfterRelocate::  ; A = object slot that was just moved by a jump / teleport: player 1 redraws the whole screen
    cp a, $e0
    jr nz, .L_00_3bbf
    call ClearRoomAroundHalfCells
    ld a, [wPanelFlags]
    and a, $a1
    ret nz
    call SnapScrollToCell
    call RedrawScreen
    jp FreeNonPlayerSprites
.L_00_3bbf:
    cp a, $e1
    jr nz, .L_00_3bd8
    push hl
    call z, ClearRoomAroundHalfCells
    ld a, [wPanelFlags]
    and a, $52
    jr nz, .L_00_3bd7
    ld a, [wRoomChanged]
    or a, a
    jr z, .L_00_3bd7
    ld [$c9b1], a
.L_00_3bd7:
    pop hl
.L_00_3bd8:
    ld h, $c6
    ld a, [hl]
    or a, a
    ret z
    call ClearObjectOam
    xor a, a
    ld [hl], a
    ret
GetCellAttribute::  ; HL = cell address: A = attribute nibble ($00 $04 $08 $0c: mask $0c) from the bank 1 table at $4000 + cell/2
    push hl
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    ld b, a
    srl a
    ld h, $40
    ld l, a
    ld a, [hl]
    bit 0, b
    jr nz, .L_00_3bf7
    swap a
.L_00_3bf7:
    and a, $0c
    pop hl
    ret
UseArrowCells::  ; ApplyCellEffects
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $68
    ret c
    cp a, $6c
    ret nc
    push hl
    ld de, $f000
    sub a, $68
    jr z, .L_00_3c1c
    ld d, $10
    dec a
    jr z, .L_00_3c1c
    ld de, $0001
    dec a
    jr z, .L_00_3c1c
    ld e, $ff
.L_00_3c1c:
    ldh a, [hMapWidthHalf]
    cp a, $40
    jr nz, .L_00_3c24
    sla d
.L_00_3c24:
    rrca
    dec a
    ld b, a
    ld c, $04
    ld a, d
    add a, e
    ld d, a
    call StepMapAddrInBounds
    push hl
    jr nz, .L_00_3c72
.L_00_3c32:
    call StepMapAddrInBounds
    jr nz, .L_00_3c48
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $68
    jr c, .L_00_3c45
    cp a, $6c
    jr c, .L_00_3c5b
.L_00_3c45:
    dec c
    jr nz, .L_00_3c32
.L_00_3c48:
    pop hl
    push hl
    call StepMapAddrInBounds
    jr nz, .L_00_3c72
    call GetCellAttribute
    jr z, .L_00_3c5b
    pop hl
    push hl
    call GetCellAttribute
    jr nz, .L_00_3c72
.L_00_3c5b:
    call MapAddrToHalfCells
    ldh a, [hCurObject]
    ld l, a
    ld h, $cb
    ld a, [hl]
    or a, $0f
    ld [hl], a
    ld h, $c1
    ld [hl], e
    inc h
    ld [hl], d
    sfx_near $22
    ld a, l
    call RedrawAfterRelocate
.L_00_3c72:
    pop hl
    pop hl
    ret
UseTeleportCells::  ; ApplyCellEffects
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $66
    ret nz
    push hl
    ld d, [hl]
    push de
    call MapAddrToHalfCells
    ld b, d
    ld c, e
    ld hl, wMap
    xor a, a
    ldh [$ffa8], a
    pop de
.L_00_3c8d:
    ld a, [hl]
    cp a, d
    jr nz, .L_00_3cbd
    push de
    push hl
    push bc
    call MapAddrToHalfCells
    pop bc
    push de
    ld a, d
    sub a, b
    bit 7, a
    jr z, .L_00_3ca1
    cpl
    inc a
.L_00_3ca1:
    ld d, a
    ld a, e
    sub a, c
    bit 7, a
    jr z, .L_00_3caa
    cpl
    inc a
.L_00_3caa:
    add a, d
    ld d, a
    ldh a, [$ffa8]
    ld l, a
    ld h, $d4
    ld [hl], d
    inc l
    pop de
    ld [hl], d
    inc l
    ld [hl], e
    inc l
    ld a, l
    ldh [$ffa8], a
    pop hl
    pop de
.L_00_3cbd:
    inc l
    jr nz, .L_00_3c8d
    inc h
    ld a, [wMapLastPage]
    cp a, h
    jr nc, .L_00_3c8d
    ld hl, wTalkBuffer
    ldh a, [$ffa8]
    or a, a
    jr z, .L_00_3cfa
    ld c, a
    ld b, $ff
.L_00_3cd2:
    ld a, [hl+]
    or a, a
    jr z, .L_00_3cde
    cp a, b
    jr nc, .L_00_3cde
    ld b, a
    ld d, [hl]
    inc l
    ld e, [hl]
    dec l
.L_00_3cde:
    inc l
    inc l
    ld a, l
    cp a, c
    jr nz, .L_00_3cd2
    inc b
    jr z, .L_00_3cfa
    call IsCellBlockedByObjectEntry
    jr nz, .L_00_3cfa
    ldh a, [hCurObject]
    ld l, a
    ld h, $c1
    ld [hl], e
    inc h
    ld [hl], d
    sfx_near $21
    ld a, l
    call RedrawAfterRelocate
.L_00_3cfa:
    pop hl
    ret
DestroyObjectsAtPlayers::  ; DestroyObjectsAtObject for player 1 (and the partner when linked)
    ld hl, $c1e0
    ldh a, [hLinked]
    or a, a
    jr z, DestroyObjectsAtObject
    ld e, l
    ld d, h
    inc e
    ld a, [$c213]
    cp a, $81
    jr z, .L_00_3d10
    dec e
    inc l
.L_00_3d10:
    push de
    call DestroyObjectsAtObject
    pop hl
DestroyObjectsAtObject::  ; HL = the object's $c1xx byte: DestroyObject every in-use slot $e3+ within one cell of its square (monsters standing where a player arrives)
    ld e, [hl]
    inc h
    ld d, [hl]
    ld b, l
    ld hl, $c5e0
    ld a, b
    cp a, $e3
    jr nc, .L_00_3d23
    ld l, $e3
.L_00_3d23:
    rst $28
    ld a, l
    cp a, $e2
    jr z, .L_00_3d4a
    bit 1, [hl]
    jr z, .L_00_3d4a
    ld a, l
    cp a, b
    jr z, .L_00_3d4a
    ld h, $c2
    ld a, [hl]
    cp a, d
    jr nz, .L_00_3d48
    dec h
    ld a, [hl]
    sub a, e
    inc a
    cp a, $03
    jr nc, .L_00_3d48
    push hl
    push de
    push bc
    call DestroyObject
    pop bc
    pop de
    pop hl
.L_00_3d48:
    ld h, $c5
.L_00_3d4a:
    rst $28
    inc l
    jr nz, .L_00_3d23
    ret
HandleWhirlpool::  ; UpdateGameFrame: $ce0f (set by ObjectContact) = object that touched something: >= $e3 DestroyObject
    ld a, [wContactSlot]
    or a, a
    jr z, .L_00_3d8a
    ld l, a
    xor a, a
    ld [wContactSlot], a
    ld a, l
    cp a, $e3
    jp nc, DestroyObject
    ld h, $c4
    ld a, [hl]
    cp a, $1c
    ret nz
    push hl
    ld hl, $0003
    farcall ShowSceneEntry
    pop hl
    ld h, $c1
    ld [hl], $45
    inc h
    ld [hl], $33
    inc h
    ld [hl], $00
    push hl
    call DestroyObjectsAtPlayers
    pop hl
    call SnapScrollToCell
    call SwitchOverworldSection
    call RedrawScreenBlank
    jp EnableLcd
.L_00_3d8a:
    ld hl, $d639
    bit 7, [hl]
    jr z, .L_00_3dd2
    res 7, [hl]
    ld hl, $cf51
    ld de, $c1e0
    ld c, $03
.L_00_3d9b:
    ld a, [hl+]
    ld [de], a
    inc d
    ld a, [hl+]
    ld [de], a
    dec d
    inc e
    dec c
    jr nz, .L_00_3d9b
    ld a, [$cf50]
    call EnterArea
    call SnapScrollToCell
    ld hl, $c2e0
    call SetScrollFromObjectEntry
    xor a, a
    ldh [hScrollStepY], a
    ldh [hScrollStepX], a
    call SwitchOverworldSection
    call SavePlayerPositions
    ld a, [wPanelFlags]
    and a, $a1
    jr nz, .L_00_3dc9
    call RedrawScreenBlank
.L_00_3dc9:
    ld a, [$cf4f]
    ld l, a
    ld h, $cd
    ld [hl], $30
    ret
.L_00_3dd2:
    ld a, [$c92f]
    cp a, $01
    ret nz
    xor a, a
    ld [$c92f], a
    ld a, [wCurArea]
    ld [$cf50], a
    ld hl, $cbe1
    ld a, [hl-]
    or a, [hl]
    push af
    bit 6, [hl]
    call nz, RevivePlayerEntry
    ld hl, $cbe1
    bit 6, [hl]
    call nz, RevivePlayerEntry
    ld hl, $cf51
    ld de, $c1e0
    ld bc, $1a03
    pop af
    bit 6, a
    jr z, .L_00_3e04
    dec b
.L_00_3e04:
    ld a, [de]
    inc d
    ld [hl+], a
    ld a, [de]
    inc d
    ld [hl+], a
    xor a, a
    ld [de], a
    dec d
    dec d
    inc e
    dec c
    jr nz, .L_00_3e04
    ld a, b
    call EnterArea
    call SnapScrollToCell
    ld l, $e0
    ld de, wEntries
    call PlaceOnArrival
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_3e2e
    ld l, $e1
    ld de, wEntries
    call PlaceOnArrival
.L_00_3e2e:
    call CallSaveGame
    jp RedrawScreenBlank
CheckStoryEvents::  ; UpdateGameFrame: plays scene 0 (celebration) when the quest flag of the current area is set in $d638; opens the talk panel for the speaker of player 1 ($c9ba) and player 2 ($c9bb); speaker $58 with $d63a = $ff plays scene 0 once more
    ld a, [$d638]
    ld c, a
    or a, a
    jr z, .L_00_3e4e
    ld a, [wCurArea]
    cp a, $0b
    jr nz, .L_00_3e4e
    bit 7, c
    jr z, .L_00_3e4e
.L_00_3e46:
    ld hl, RstReset
    farcall ShowSceneEntry
    ret
.L_00_3e4e:
    cp a, $13
    jr nz, .L_00_3e56
    bit 5, c
    jr nz, .L_00_3e46
.L_00_3e56:
    cp a, $0d
    jr nz, .L_00_3e5e
    bit 6, c
    jr nz, .L_00_3e46
.L_00_3e5e:
    cp a, $16
    jr nz, .L_00_3e66
    bit 4, c
    jr nz, .L_00_3e46
.L_00_3e66:
    cp a, $17
    jr nz, .L_00_3e6e
    bit 3, c
    jr nz, .L_00_3e46
.L_00_3e6e:
    cp a, $12
    jr nz, .L_00_3e76
    bit 2, c
    jr nz, .L_00_3e46
.L_00_3e76:
    cp a, $15
    jr nz, .L_00_3e7e
    bit 1, c
    jr nz, .L_00_3e46
.L_00_3e7e:
    cp a, $14
    jr nz, .L_00_3e86
    bit 0, c
    jr nz, .L_00_3e46
.L_00_3e86:
    ld a, [wTalkSpeaker]
    or a, a
    jr z, .L_00_3eb9
    cp a, $58
    jr nz, .L_00_3eaa
    ld a, [$d63a]
    inc a
    jr nz, .L_00_3eaa
    ld hl, $d63b
    bit 2, [hl]
    jr nz, .L_00_3eaa
    ld [wTalkSpeaker], a
    set 2, [hl]
    ld hl, RstReset
    farcall ShowSceneEntry
    ret
.L_00_3eaa:
    ld a, [wPanelFlags]
    rlca
    jr c, .L_00_3eb9
    xor a, a
    ld [wMapRequest], a
    ld l, a
    farcall TalkOpenPanelEntry
.L_00_3eb9:
    ld a, [$c9bb]
    or a, a
    ret z
    cp a, $58
    jr nz, .L_00_3edc
    ld a, [$d63a]
    inc a
    jr nz, .L_00_3edc
    ld hl, $d63b
    bit 2, [hl]
    jr nz, .L_00_3edc
    ld [$c9bb], a
    set 2, [hl]
    ld hl, RstReset
    farcall ShowSceneEntry
    ret
.L_00_3edc:
    ld a, [wPanelFlags]
    rlca
    rlca
    ret c
    xor a, a
    ld [wMapRequest], a
    ld l, $01
    farcall TalkOpenPanelEntry
    ret
ReenterAreaOnFlag::  ; UpdateGameFrame: when $d639 bit 5 is set (bank 2 sets it): clear it
    ld hl, $d639
    bit 5, [hl]
    ret z
    res 5, [hl]
    ld a, [wPanelFlags]
    and a, $a1
    jr z, .L_00_3f00
    farcall LeaveModalScreenClearEntry
.L_00_3f00:
    xor a, a
    ld [wPanelFlags], a
    ld [wTalkSpeaker], a
    ld [$c9bb], a
    ld hl, $c5e0
    set 1, [hl]
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_3f17
    inc l
    set 1, [hl]
.L_00_3f17:
    ldh a, [hAreaFlags]
    and a, $18
    jr z, .L_00_3f70
    ld hl, $c5e0
    ld d, h
    ld e, $cd
.L_00_3f23:
    bit 1, [hl]
    jr z, .L_00_3f35
    ld h, e
    ld a, [hl]
    cp a, $02
    ld h, d
    jr nz, .L_00_3f35
    push de
    push hl
    call DestroyObject
    pop hl
    pop de
.L_00_3f35:
    inc l
    jr nz, .L_00_3f23
    ld hl, $c1e0
    ld [hl], $2b
    inc h
    ld [hl], $41
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_3f4b
    inc l
    ld [hl], $41
    dec h
    ld [hl], $2b
.L_00_3f4b:
    ld a, $03
.L_00_3f4d:
    ld b, a
    ld a, $80
    ldh [rLCDC], a
    ld a, b
    call EnterArea
    call SnapScrollToCell
    call DestroyObjectsAtPlayers
    call PlaceFollowerNearPlayer
    call GetPlayerMapAddr
    farcall ClearRoomIfInsideEntry
    call RedrawScreenBlank
    ld a, $c4
    ldh [rOBP0], a
    jp EnableLcd
.L_00_3f70:
    ld hl, $cf00
    ld de, $c1e0
    ld a, [hl+]
    ld [de], a
    inc d
    ld a, [hl+]
    ld [de], a
    ldh a, [hLinked]
    or a, a
    jr z, .L_00_3f87
    dec d
    inc e
    ld a, [hl+]
    ld [de], a
    inc d
    ld a, [hl+]
    ld [de], a
.L_00_3f87:
    ld a, [wCurArea]
    ld [$cf04], a
    jr .L_00_3f4d
    INCBIN "assets/bank_00/3f8f.bin"
FollowerActorTypes::  ; 8 actor types for the quest flags of $d638 (first set bit from bit 7): $5c $5f $69 $73 $62 $6a $6e $65; read by SpawnFollowerAtPlayer
    INCBIN "assets/bank_00/3fd9_FollowerActorTypes.bin"
