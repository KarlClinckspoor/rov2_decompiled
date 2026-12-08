INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank03", ROMX[$4000], BANK[3]

Bank3EntryTable::  ; 7 jumps; entry 0 is LoadArea
    jp LoadArea
PickInitialsAndDifficultyEntry::  ; stub: jp PickInitialsAndDifficulty (TitleScreen
    jp PickInitialsAndDifficulty
LinkStartTwoPlayerGameEntry::  ; stub: jp LinkStartTwoPlayerGame (UpdateGameFrame when $c263 is set)
    jp LinkStartTwoPlayerGame
HideObjectsInOtherRoomsEntry::  ; stub: jp HideObjectsInOtherRooms (UpdateGameFrame while $cf4c is set)
    jp HideObjectsInOtherRooms
ConfirmEraseSaveEntry::  ; stub: jp ConfirmEraseSave (SelectChampion)
    jp ConfirmEraseSave
PushObjectsOnArrowCellsEntry::  ; stub: jp PushObjectsOnArrowCells (EndFrame)
    jp PushObjectsOnArrowCells
ShowSplashScreenEntry::  ; stub: jp ShowSplashScreen (BootInitAndTitle)
    jp ShowSplashScreen
OverworldWalk::  ; overworld walkability: one bit per half-cell, 144 a row, set = blocked (FORMATS 1)
    INCBIN "assets/bank_03/4015_OverworldWalk.bin"
D_03_4240::
    INCBIN "assets/bank_03/4240.bin"
D_03_4280::
    INCBIN "assets/bank_03/4280.bin"
D_03_4400::
    INCBIN "assets/bank_03/4400.bin"
D_03_4dc0::
    INCBIN "assets/bank_03/4dc0.bin"
D_03_5c2d::
    INCBIN "assets/bank_03/5c2d.bin"
CopySpecialTalkText::  ; object L: look up (speaker $cdxx - 1
    ld h, $cd
    ld a, [hl]
    dec a
    ld c, a
    ld h, $ce
    bit 0, [hl]
    jr z, .L_03_5c89
    set 7, c
.L_03_5c89:
    ld hl, D_03_6a15
    ld de, wTalkBuffer
    ld a, [wCurArea]
    ld b, a
.L_03_5c93:
    ld a, [hl+]
    cp a, c
    jr z, .L_03_5c9c
.L_03_5c97:
    inc hl
    inc hl
    inc hl
    jr .L_03_5c93
.L_03_5c9c:
    ld a, [hl]
    cp a, b
    jr nz, .L_03_5c97
    inc hl
    ld a, [hl+]
    ld h, [hl]
    ld l, a
.L_03_5ca4:
    ld a, [hl+]
    ld [de], a
    inc e
    or a, a
    jr nz, .L_03_5ca4
    ret
ReadBitsB::  ; read B bits MSB first into A from the stream at HL (byte in E; bits left in D)
    xor a, a
.L_03_5cac:
    rl e
    rla
    dec d
    jr nz, .L_03_5cb6
    ld e, [hl]
    inc hl
    ld d, $08
.L_03_5cb6:
    dec b
    jr nz, .L_03_5cac
    ret
ResetTileCaches::  ; the tileset class of the area changed (hAreaFlags bits 3/4): wait for queued metatile loads
    ld a, [wPanelFlags]
    and a, $81
    ret nz
.L_03_5cc0:
    ld a, [wMetatileCount]
    or a, a
    jr nz, .L_03_5cc0
    call ResetMetatileCache
    ld hl, $de00
    ld bc, rP1
    jp FillBytes
SwapBytesCE::  ; swap C bytes between [HL+] and [DE+] (E wraps in its page)
    ld b, [hl]
    ld a, [de]
    ld [hl+], a
    ld a, b
    ld [de], a
    inc e
    dec c
    jr nz, SwapBytesCE
    ret
CopyBytesFromDE::  ; copy C bytes from [DE+] to [HL+] (E wraps in its page)
    ld a, [de]
    ld [hl+], a
    inc e
    dec c
    jr nz, CopyBytesFromDE
    ret
SwapOrSaveAreaState::  ; B = area being entered: when it is wPrevArea swap the current map and object arrays with the saved ones (wPrevMap $d900
    ld a, [$cf04]
    or a, a
    jr z, .L_03_5cee
    xor a, a
    ld [$cf04], a
    ret
.L_03_5cee:
    ldh a, [hAreaFlags]
    and a, $10
    jr z, .L_03_5cf8
    ld a, b
    cp a, $09
    ret c
.L_03_5cf8:
    ld a, [wPrevArea]
    cp a, b
    jr nz, .L_03_5d69
    ld a, $01
    ld [$c209], a
    ld hl, wMap
    ld de, wPrevMap
    ld c, $04
.L_03_5d0b:
    ld b, [hl]
    ld a, [de]
    ld [hl+], a
    ld a, b
    ld [de], a
    inc e
    jr nz, .L_03_5d0b
    inc d
    dec c
    jr nz, .L_03_5d0b
    ld de, $c1e3
    ld hl, $c1c3
    ld c, $0f
.L_03_5d1f:
    ld b, [hl]
    ld a, [de]
    ld [hl+], a
    ld a, b
    ld [de], a
    inc e
    jr nz, .L_03_5d1f
    inc d
    inc h
    ld e, $e3
    ld l, $c3
    dec c
    jr nz, .L_03_5d1f
    ld de, wEventTimers
    ld hl, $c880
    ld c, $10
    call SwapBytesCE
    ld de, wHiddenRoomCells
    ld hl, $c800
    ld c, $80
    call SwapBytesCE
    ld de, wItemCells
    ld hl, $c890
    ld c, $10
    call SwapBytesCE
    ld de, $c5b0
    ld hl, $c8a0
    ld c, $10
    call SwapBytesCE
    ld de, $c6b0
    ld hl, $c8b0
    ld c, $10
    call SwapBytesCE
    jr .L_03_5dc2
.L_03_5d69:
    ld hl, wMap
    ld de, wPrevMap
    ld bc, $0400
    call CopyBytes
    ld de, $c1e3
    ld hl, $c1c3
    ld c, $0f
.L_03_5d7d:
    ld a, [de]
    ld [hl+], a
    inc e
    jr nz, .L_03_5d7d
    inc d
    inc h
    ld e, $e3
    ld l, $c3
    dec c
    jr nz, .L_03_5d7d
    ld de, wEventTimers
    ld hl, $c880
    ld c, $10
    call CopyBytesFromDE
    ld de, wHiddenRoomCells
    ld hl, $c800
    ld c, $80
    call CopyBytesFromDE
    ld de, wItemCells
    ld hl, $c890
    ld c, $10
    call CopyBytesFromDE
    ld de, $c5b0
    ld hl, $c8a0
    ld c, $10
    call CopyBytesFromDE
    ld de, $c6b0
    ld hl, $c8b0
    ld c, $10
    call CopyBytesFromDE
.L_03_5dc2:
    ld a, [wCurArea]
    cp a, $09
    jr nc, .L_03_5dcb
    ld a, $fe
.L_03_5dcb:
    ld [wPrevArea], a
    ret
SetAreaSize::  ; area flags A: hAreaFlags, width, height and the last map page ($c207); C to $c206
    ld b, $d0
    ld de, $2020
    ldh [hAreaFlags], a
    ldh [$ffb4], a
    rrca
    jr nc, .L_03_5dde
    inc b
    rlc d
.L_03_5dde:
    rrca
    jr nc, .L_03_5de4
    inc b
    rlc e
.L_03_5de4:
    and a, $c0
    cp a, $c0
    jr nz, .L_03_5deb
    inc b
.L_03_5deb:
    ld a, d
    ldh [hMapWidthHalf], a
    ld a, e
    ld [wMapHeight], a
    ld a, b
    ld [wMapLastPage], a
    ld a, c
    ld [wOutsideCell], a
    ret
SaveOverworldActors::  ; leaving the overworld: write x
    ld a, b
    cp a, $09
    ret c
    ld c, $1a
    ld hl, $c952
    ld de, $cde3
.L_03_5e07:
    ld a, [de]
    cp a, $30
    jr nz, .L_03_5e40
    ld a, [hl]
    cp a, $2f
    jr z, .L_03_5e40
    cp a, $1b
    jr z, .L_03_5e40
    push hl
    push de
    push bc
    ld b, e
.L_03_5e19:
    inc e
    inc l
    inc l
    inc l
    dec c
    jr z, .L_03_5e3d
    ld a, [hl]
    cp a, $1b
    jr z, .L_03_5e29
    cp a, $2f
    jr nz, .L_03_5e19
.L_03_5e29:
    ld a, [de]
    or a, a
    jr nz, .L_03_5e19
    ld d, $c0
    ld h, d
    ld l, b
    ld c, $10
.L_03_5e33:
    ld b, [hl]
    ld a, [de]
    ld [hl], a
    ld a, b
    ld [de], a
    inc d
    inc h
    dec c
    jr nz, .L_03_5e33
.L_03_5e3d:
    pop bc
    pop de
    pop hl
.L_03_5e40:
    inc e
    inc l
    inc l
    inc l
    dec c
    jr nz, .L_03_5e07
    push bc
    ld hl, D_03_5c2d
    ld bc, wActorTable
    ld e, $e3
.L_03_5e50:
    ld d, $cd
    ld a, [de]
    or a, a
    jr z, .L_03_5e7c
    dec a
    cp a, [hl]
    jr z, .L_03_5e6a
    cp a, $2f
    jr nz, .L_03_5e7c
    ld a, [hl]
    cp a, $1b
    jr nz, .L_03_5e7c
    inc c
    inc c
    ld a, $2f
    ld [bc], a
    dec c
    dec c
.L_03_5e6a:
    ld d, $c5
    ld a, [de]
    and a, $02
    jr z, .L_03_5e7c
    ld d, $c1
    ld a, [de]
    ld [bc], a
    inc c
    inc d
    ld a, [de]
    ld [bc], a
    inc c
    jr .L_03_5e86
.L_03_5e7c:
    dec hl
    dec hl
    ld a, [hl+]
    ld [bc], a
    inc c
    ld a, [hl+]
    ld [bc], a
    inc c
    ld a, [hl]
    ld [bc], a
.L_03_5e86:
    inc hl
    inc hl
    inc hl
    ld a, [hl]
    inc a
    jr z, .L_03_5e91
    inc c
    inc e
    jr nz, .L_03_5e50
.L_03_5e91:
    pop bc
    ret
PatchOverworldCells::  ; when $d639 bit 6 is set: write the (cell
    ld a, [$d639]
    and a, $40
    ret z
    ld hl, D_03_6965
    ld a, [wCurArea]
    or a, a
    jr z, .L_03_5eb4
    ld hl, D_03_699a
    dec a
    jr z, .L_03_5eb4
    ld hl, D_03_6981
    dec a
    dec a
    jr z, .L_03_5eb4
    ld hl, D_03_69ad
    dec a
    ret nz
.L_03_5eb4:
    ld a, [hl+]
    cp a, $ff
    ret z
    ld e, [hl]
    inc hl
    ld d, [hl]
    inc hl
    ld [de], a
    jr .L_03_5eb4
DecayAssistLevel::  ; not linked: every third call halve $cf42 (the assist level that each death raises) down to the chosen difficulty $d63d
    ldh a, [hLinked]
    or a, a
    ret nz
    ld a, [$cf43]
    inc a
    cp a, $03
    jr nz, .L_03_5edc
    ld a, [wDifficulty]
    ld b, a
    ld a, [wActorAggression]
    cp a, b
    jr z, .L_03_5edb
    rrca
    and a, $7f
    ld [wActorAggression], a
.L_03_5edb:
    xor a, a
.L_03_5edc:
    ld [$cf43], a
    ret
LoadArea::  ; enter area A: find the record, decode the map into wMap and the lists after it (FORMATS 2-3)
    push af
    call CheckStoryProgress
    call DecayAssistLevel
    pop af
    ld b, a
    push af
    cp a, $09
    jr c, .L_03_5ef5
    ld hl, $c3e0
    xor a, a
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
.L_03_5ef5:
    ldh a, [hAreaFlags]
    and a, $10
    call nz, SaveOverworldActors
    xor a, a
    ld [$c209], a
    inc a
    ldh [$ffb2], a
    call SwapOrSaveAreaState
    ld a, [wCurArea]
    ld c, a
    pop af
    ld [wCurArea], a
    ld d, a
    ldh a, [hAreaFlags]
    ld [$c21e], a
    ld b, a
    ld a, c
    cp a, $6a
    jr z, .L_03_5f1f
    ld a, b
    and a, $10
    jr z, .L_03_5f3a
.L_03_5f1f:
    ld a, [wScenesEnabled]
    or a, a
    jr z, .L_03_5f3a
    ld hl, CavernTitleAreas
.L_03_5f28:
    ld a, [hl+]
    or a, a
    jr z, .L_03_5f3a
    cp a, d
    jr nz, .L_03_5f28
    push de
    ldh [hActorMoveVector], a
    ld hl, $0004
    farcall ShowSceneEntry
    pop de
.L_03_5f3a:
    ld a, [wPanelFlags]
    rrca
    jr c, .L_03_5f7c
    ld hl, $c228
    ld c, $28
.L_03_5f45:
    ld a, [hl]
    or a, a
    jr z, .L_03_5f4e
    dec h
    ld a, $ff
    ld [hl], a
    inc h
.L_03_5f4e:
    inc l
    dec c
    jr nz, .L_03_5f45
    ld hl, wMetatileKeys
    ld b, $28
.L_03_5f57:
    ld a, [hl]
    or a, a
    jr z, .L_03_5f6f
    cp a, $09
    jr nc, .L_03_5f6f
    push hl
    ld a, l
    sub a, $28
    ld hl, $de00
.L_03_5f66:
    cp a, [hl]
    jr nz, .L_03_5f6b
    ld [hl], $ff
.L_03_5f6b:
    inc l
    jr nz, .L_03_5f66
    pop hl
.L_03_5f6f:
    inc l
    dec b
    jr nz, .L_03_5f57
    ld hl, $c228
    ld bc, $0028
    call FillBytes
.L_03_5f7c:
    ld hl, $c540
    ld bc, rNR41
    call FillBytes
    ld hl, $c400
    ld bc, $ff7a
    call FillBytes
    ld hl, wTriggerFired
    ld bc, rNR10
    call FillBytes
    ld hl, $c720
    ld bc, rNR10
    call FillBytes
    ld hl, $c750
    ld bc, $0010
    call FillBytes
    call ClearObjectHiddenFlags
    xor a, a
    ld [$c9b4], a
    ld a, $07
    ld [wTimerPhase], a
    ld [$cf4c], a
    ld hl, $d639
    res 4, [hl]
    ld a, [$c209]
    or a, a
    jr nz, .L_03_5fd5
    ld hl, wEventTimers
    ld bc, $0009
    call FillBytes
    ld hl, wItemCells
    ld bc, rNR10
    call FillBytes
.L_03_5fd5:
    call FindAreaRecord
    jr nz, .L_03_5fdf
    call SetAreaSize
    jr .L_03_605b
.L_03_5fdf:
    ld a, [$cf0e]
    ld l, a
    ld a, [$cf0f]
    ld h, a
    ld a, [hl+]
    ld c, [hl]
    inc hl
    call SetAreaSize
    ld de, wEntries
    ld a, [hl+]
    ld c, a
.L_03_5ff2:
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_03_5ff2
    ld d, $08
    ld a, [hl+]
    ld e, a
    ld bc, wMap
.L_03_5fff:
    push bc
    ld bc, $0200
    xor a, a
.L_03_6004:
    rl e
    rla
    dec d
    jr nz, .L_03_600e
    ld e, [hl]
    inc hl
    ld d, $08
.L_03_600e:
    dec b
    jr nz, .L_03_6004
    cp a, $03
    jr nz, .L_03_603a
    ld bc, $0303
    xor a, a
.L_03_6019:
    rl e
    rla
    dec d
    jr nz, .L_03_6023
    ld e, [hl]
    inc hl
    ld d, $08
.L_03_6023:
    dec b
    jr nz, .L_03_6019
    cp a, $07
    jr nz, .L_03_603a
    ld bc, $040a
    call ReadBitsB
    cp a, $0f
    jr nz, .L_03_603a
    ld bc, $0619
    call ReadBitsB
.L_03_603a:
    add a, c
    pop bc
    push de
    ld e, a
    ld d, $c3
    ld a, [de]
    pop de
    ld [bc], a
    inc c
    jr nz, .L_03_5fff
    inc b
    ld a, [wMapLastPage]
    cp a, b
    jr nc, .L_03_5fff
    ld a, d
    cp a, $08
    jr nz, .L_03_6053
    dec l
.L_03_6053:
    ld a, l
    ld [$c74a], a
    ld a, h
    ld [$c749], a
.L_03_605b:
    ldh a, [hAreaFlags]
    bit 3, a
    jr z, .L_03_6067
    ld c, a
    xor a, a
    ld [$c209], a
    ld a, c
.L_03_6067:
    and a, $10
    jr z, .L_03_606e
    ld hl, OverworldEntries
.L_03_606e:
    ld a, [hl+]
    push af
    and a, $7f
    ld c, a
    ld [wEntryCount], a
    ld de, wEntries
.L_03_6079:
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_03_6079
    ld a, [hl+]
    push af
    and a, $1f
    jr z, .L_03_609e
    ld de, $c540
    call CopyBytesA
    push hl
    ld hl, $c540
    ld de, $cf38
    ld a, $08
    call CopyBytesA
    pop hl
.L_03_609e:
    ld a, [hl+]
    push af
    and a, $f0
    jr z, .L_03_60af
    swap a
    ld b, a
    rlca
    add a, b
    ld de, $c400
    call CopyBytesA
.L_03_60af:
    pop af
    and a, $0f
    jr z, .L_03_60be
    ld b, a
    rlca
    rlca
    add a, b
    ld de, $c42e
    call CopyBytesA
.L_03_60be:
    pop af
    swap a
    rrca
    and a, $07
    jr z, .L_03_60cd
    rlca
    ld de, $c750
    call CopyBytesA
.L_03_60cd:
    pop af
    rlca
    jr nc, .L_03_60db
    ld a, [hl+]
    and a, $07
    inc a
    ld de, $cf38
    call CopyBytesA
.L_03_60db:
    call PatchOverworldCells
    ldh a, [hAreaFlags]
    ld b, a
    ld a, [$c21e]
    ld c, a
    xor a, b
    and a, $18
    call nz, ResetTileCaches
    ld a, c
    and a, b
    and a, $10
    ret nz
    ld hl, $d7c0
    ld bc, $0040
    call FillBytes
    inc b
    call ClearPages
    farcall SetUpAreaEntriesEntry
    ld a, [wScenesEnabled]
    or a, a
    jr z, .L_03_610f
    ld hl, wWarpGrace
    ld [hl], $05
    inc l
    ld [hl], $05
.L_03_610f:
    call ReloadFlaggedMetatileSlot
    ld a, [$c21c]
    inc a
    jr nz, .L_03_611f
    ld a, [$c21d]
    ld l, a
    call RestorePlayerHealthAndMagic
.L_03_611f:
    xor a, a
    ld [$c21c], a
    ld [$c21d], a
    ld [wActorPhase], a
    ld a, [wPanelFlags]
    and a, $a1
    jr nz, .L_03_613c
    call ResetSpritesAndMissiles
    ldh a, [$ffb3]
    or a, a
    jr nz, .L_03_613c
    farcall EnsurePlayerSprite, 1
.L_03_613c:
    ldh a, [hLinked]
    or a, a
    jr z, .L_03_6165
    ldh a, [hAreaFlags]
    and a, $10
    jr nz, .L_03_6158
    ldh a, [rLCDC]
    push af
    call WaitForVBlank
    xor a, a
    ldh [rLCDC], a
    ldh [rLY], a
    pop af
    ldh [rLCDC], a
    call SoundUpdateIfPending
.L_03_6158:
    ldh a, [$ffb3]
    or a, a
    jr nz, .L_03_6165
    ld hl, $c5e0
    set 1, [hl]
    inc l
    set 1, [hl]
.L_03_6165:
    ld a, [$c209]
    or a, a
    ret nz
    farcall BuildRoomBitmapEntry
    ret
PutTextTilesAfterVBlank::  ; WaitForVBlank
    call WaitForVBlank
PutTextTiles::  ; draw the zero-ended string at [HL+] as tiles (character + $3b) at [DE+]
    ld a, [hl+]
    or a, a
    ret z
    add a, $3b
    ld [de], a
    inc e
    jr PutTextTiles
PickInitialsAndDifficulty::  ; new game: EnterInitials
    call EnterInitials
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
    farcall SoundFadeOutIfPlayingEntry
    ld hl, D_03_4240
    ld de, $8000
    ld bc, $0c01
    call CopyTilesToVram
    ld hl, $9c00
    ld c, $04
.L_03_6198:
    call WaitForVBlank
    ld a, $ef
.L_03_619d:
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld [hl], a
    inc l
    jr nz, .L_03_619d
    call SoundUpdateIfPending
    inc h
    dec c
    jr nz, .L_03_6198
    ld de, $9c81
    ld hl, D_03_6942
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld de, $9d08
    ld hl, D_03_6954
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld de, $9d28
    ld hl, D_03_6959
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld de, $9d48
    ld hl, D_03_6960
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld hl, $c000
    ld [hl], $50
    inc l
    ld [hl], $38
    inc l
    ld [hl], $03
    inc l
    ld c, $14
    xor a, a
.L_03_61ea:
    ld [hl+], a
    dec c
    jr nz, .L_03_61ea
    ld a, $e4
    ldh [rBGP], a
    ld a, $c4
    ldh [rOBP0], a
    ld a, $8b
    ldh [rLCDC], a
    ldh [hOamDmaPending], a
    ld bc, $0010
.L_03_61ff:
    push bc
    call ReadJoypad
    pop bc
    or a, a
    jr z, .L_03_621a
.L_03_6207:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_03_6207
    dec c
    jr nz, .L_03_61ff
    ldh a, [rOBP0]
    xor a, $c4
    ldh [rOBP0], a
    ld c, $10
    jr .L_03_61ff
.L_03_621a:
    push bc
    call ReadJoypad
    pop bc
    or a, a
    jr nz, .L_03_6235
.L_03_6222:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_03_6222
    dec c
    jr nz, .L_03_621a
    ldh a, [rOBP0]
    xor a, $c4
    ldh [rOBP0], a
    ld c, $10
    jr .L_03_621a
.L_03_6235:
    ld e, a
    and a, $0c
    jr nz, .L_03_6260
    ld d, $01
    bit 7, e
    jr nz, .L_03_6246
    ld d, $ff
    bit 6, e
    jr z, .L_03_6222
.L_03_6246:
    ld a, b
    add a, d
    cp a, $ff
    jr nz, .L_03_624e
    ld a, $02
.L_03_624e:
    cp a, $03
    jr nz, .L_03_6253
    xor a, a
.L_03_6253:
    ld b, a
    rlca
    rlca
    rlca
    add a, $50
    ld [$c000], a
    ldh [hOamDmaPending], a
    jr .L_03_61ff
.L_03_6260:
    ld a, $03
    inc b
    dec b
    jr z, .L_03_626c
    ld a, $01
    dec b
    jr z, .L_03_626c
    xor a, a
.L_03_626c:
    ld [wDifficulty], a
    ret
InitMenuScreen::  ; LCDC = $8f
    ld a, $8f
    ldh [rLCDC], a
    ld hl, D_03_4280
    ld de, $8800
    ld bc, $0c0e
    call CopyTilesToVram
    ld hl, D_03_4dc0
    ld de, $8000
    ld bc, $0901
    call CopyTilesToVram
    ld a, $e4
    ldh [rBGP], a
    ld a, $c4
    ldh [rOBP0], a
    xor a, a
    ldh [rSCY], a
    ldh [rSCX], a
    ret
EnterInitials::  ; Enter Your Initials screen: 9 x 3 letter grid (A-Z and a blank)
    call InitMenuScreen
    ld de, $9c20
    ld hl, D_03_6914
    call PutTextTilesAfterVBlank
    ld hl, $9c88
    ld a, $e6
    ld [hl+], a
    ld [hl+], a
    ld [hl+], a
    ld hl, $8040
    ld a, $ff
    ld [hl+], a
    ld [hl+], a
    ld c, $1e
    xor a, a
.L_03_62b8:
    ld [hl+], a
    dec c
    jr nz, .L_03_62b8
    call SoundUpdateIfPending
    ld hl, $9d01
    ld bc, $8018
    call WaitForVBlank
    ld [hl], $e6
    inc l
    inc l
    ld [hl], $e7
.L_03_62ce:
    inc l
    inc l
    ld [hl], b
    inc b
    ld a, b
    cp a, $87
    jr z, .L_03_62db
    cp a, $90
    jr nz, .L_03_62df
.L_03_62db:
    ld a, l
    add a, $2e
    ld l, a
.L_03_62df:
    dec c
    jr nz, .L_03_62ce
    call SoundUpdateIfPending
    ld de, $9e04
    ld hl, D_03_6928
    call PutTextTilesAfterVBlank
    ld e, $23
    ld hl, D_03_6934
    call PutTextTiles
    call SoundUpdateIfPending
    ld hl, $c000
    ld a, $0e
    ld [hl], $4e
    inc l
    ld [hl+], a
    inc l
    inc l
    ld [hl], $4e
    inc l
    add a, $08
    ld [hl+], a
    ld [hl], $02
    inc l
    inc l
    ld [hl], $38
    inc l
    ld [hl], $48
    inc l
    ld [hl], $04
    ldh [hOamDmaPending], a
    ld e, $1d
    ld c, $10
.L_03_631c:
    push de
    push bc
    call ReadJoypad
    pop bc
    pop de
    ldh a, [hPressed]
    or a, a
    jr nz, .L_03_633b
.L_03_6328:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_03_6328
    dec c
    jr nz, .L_03_631c
    ldh a, [rOBP0]
    xor a, $c4
    ldh [rOBP0], a
    ld c, $10
    jr .L_03_631c
.L_03_633b:
    bit 3, a
    ret nz
    ld b, $09
    rlca
    jr c, .L_03_636d
    ld b, $f7
    rlca
    jr c, .L_03_636d
    ld b, $ff
    rlca
    jr c, .L_03_636d
    ld b, $01
    rlca
    jr c, .L_03_636d
    ld d, $d6
    ld a, [de]
    ld l, a
    inc e
    ld a, e
    cp a, $20
    jr nz, .L_03_635e
    ld e, $1d
.L_03_635e:
    ld a, e
    sub a, $1d
    rlca
    rlca
    rlca
    add a, $48
    ld [$c009], a
    ldh [hOamDmaPending], a
    ld b, $00
.L_03_636d:
    ld d, $d6
    ld a, [de]
    add a, b
    cp a, $80
    jr c, .L_03_6377
    add a, $1b
.L_03_6377:
    cp a, $1b
    jr c, .L_03_637d
    sub a, $1b
.L_03_637d:
    ld [de], a
    ld b, $00
    cp a, $09
    jr c, .L_03_638e
    inc b
    sub a, $09
    cp a, $09
    jr c, .L_03_638e
    inc b
    sub a, $09
.L_03_638e:
    swap a
    add a, $0e
    ld d, a
    ld a, b
    swap a
    add a, $4e
    ld hl, $c000
    ld [hl+], a
    ld [hl], d
    inc l
    inc l
    inc l
    ld [hl+], a
    ld a, d
    add a, $08
    ld [hl], a
    ldh [hOamDmaPending], a
    ld a, $c4
    ldh [rOBP0], a
    ld a, e
    sub a, $1d
    add a, $88
    ld l, a
    ld h, $9c
    ld d, $d6
    ld a, [de]
    ld b, $d5
    cp a, $1a
    jr z, .L_03_63c4
    ld b, $e6
    cp a, $02
    jr c, .L_03_63c4
    ld b, $7e
.L_03_63c4:
    add a, b
    push af
    call WaitForVBlank
    pop af
    ld [hl], a
    call SoundUpdateIfPending
    jp .L_03_631c
CheckStoryProgress::  ; A = area just entered (not the overworld
    cp a, $09
    ret c
    cp a, $19
    ret z
    cp a, $1a
    ret z
    ld a, [wScenesEnabled]
    or a, a
    ret z
    ldh a, [$ffb3]
    or a, a
    ret nz
    ld hl, wVisitedAreas
    ldh a, [hLinked]
    or a, a
    jr z, .L_03_63ed
    ld l, $c0
.L_03_63ed:
    ld bc, $0020
.L_03_63f0:
    ld a, [hl+]
    ld d, $07
.L_03_63f3:
    rlca
    jr nc, .L_03_63f7
    inc b
.L_03_63f7:
    dec d
    jr nz, .L_03_63f3
    dec c
    jr nz, .L_03_63f0
    ld hl, D_03_68ec
    ld de, wStoryPending
    ld a, [de]
    ld e, $40
    rlca
    ld c, $07
.L_03_6409:
    rlca
    jr c, .L_03_6413
    rrc e
    inc hl
    dec c
    jr nz, .L_03_6409
    ret
.L_03_6413:
    ld a, b
    cp a, [hl]
    ret c
    ld hl, wStoryPending
    ld a, e
    cp a, $02
    jr nz, .L_03_6422
    ld [hl], $00
    jr .L_03_6425
.L_03_6422:
    cpl
    and a, [hl]
    ld [hl], a
.L_03_6425:
    ld a, $07
    sub a, c
    ld l, a
    farcall PlayCutsceneEntry
    ld a, $80
    ldh [rLCDC], a
    ret
LinkStartTwoPlayerGame::  ; link game: the partner's block arrived in wTalkBuffer ($c263 set by the serial handlers): copy it to $d680
    xor a, a
    ld [$c263], a
    ld [wActorRng], a
    ldh [hFrameRandom], a
    ld [$c272], a
    ld [wPanelFlags], a
    ld a, $e4
    ldh [rBGP], a
    ld hl, RstReset
.L_03_6448:
    dec hl
    push hl
    pop hl
    push hl
    pop hl
    push hl
    pop hl
    ld a, l
    or a, h
    jr nz, .L_03_6448
    call EnableLcd
    ld hl, $9cef
    ld c, $02
.L_03_645b:
    call WaitForVBlank
    ld b, $05
.L_03_6460:
    ld a, $ef
    ld d, $10
.L_03_6464:
    ld [hl+], a
    dec d
    jr nz, .L_03_6464
    ld a, l
    add a, $10
    ld l, a
    jr nc, .L_03_646f
    inc h
.L_03_646f:
    dec b
    jr nz, .L_03_6460
    call SoundUpdateIfPending
    dec c
    jr nz, .L_03_645b
    ld a, [$c213]
    rrca
    jr nc, .L_03_6489
    ld hl, $d460
    ld de, wActorTable
    ld a, $60
    call CopyBytesA
.L_03_6489:
    ld hl, wTalkBuffer
    ld de, $d680
    ld a, $7e
    call CopyBytesA
    ld a, [wDifficulty]
    ld b, a
    ld a, [$d6bd]
    cp a, b
    jr nc, .L_03_649f
    ld a, b
.L_03_649f:
    ld [wActorAggression], a
    ld hl, $d638
    ld de, $cf47
    ld c, $05
.L_03_64aa:
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_03_64aa
    ld l, $38
    ld de, $d6b8
    ld c, $05
.L_03_64b7:
    ld a, [de]
    or a, [hl]
    ld [hl+], a
    inc e
    dec c
    jr nz, .L_03_64b7
    ld l, $38
    ld a, [hl]
    or a, a
    jr z, .L_03_64d3
    ld bc, $8008
.L_03_64c7:
    ld a, b
    and a, [hl]
    jr nz, .L_03_64d2
    rrc b
    dec c
    jr nz, .L_03_64c7
    jr .L_03_64d3
.L_03_64d2:
    ld [hl], b
.L_03_64d3:
    inc l
    inc l
    ld a, [hl+]
    inc l
    xor a, $ff
    and a, [hl]
    ld [hl], a
    ld hl, $d6c0
    ld de, wVisitedAreas
    ld c, $1e
.L_03_64e3:
    ld a, [de]
    or a, [hl]
    ld [hl+], a
    inc e
    dec c
    jr nz, .L_03_64e3
    xor a, a
    ld [hl+], a
    ld [hl], a
    ld [de], a
    inc e
    ld [de], a
    ld de, wSavedPos
    ld a, [$c213]
    rrca
    jr nc, .L_03_6501
    set 7, e
    ld a, [$d692]
    ld [wSaveArea], a
.L_03_6501:
    ld hl, $c1e0
    ld a, [de]
    ld [hl+], a
    ld [hl-], a
    inc e
    inc h
    ld a, [de]
    ld [hl+], a
    ld [hl], a
    ld a, $0b
    ld [$c5e1], a
    ld a, $40
    ld [$cee1], a
    ld a, [$d6b7]
    ld [$c8e1], a
    ld a, [$d6b3]
    ld [$cce1], a
    ld hl, $c4e0
    ld de, wChampion
    ld a, [$c213]
    cp a, $81
    jr z, .L_03_6532
    inc l
    set 7, e
.L_03_6532:
    ld a, [de]
    call SetChampionSprite
    ld a, e
    xor a, $80
    ld e, a
    ld a, l
    xor a, $01
    ld l, a
    ld a, [de]
    call SetChampionSprite
    ld l, $e2
    farcall RemoveObject, 1
    farcall SpawnFollowerAtPlayer, 1
    call SavePlayerPositions
    ldh a, [rSCX]
    ldh [hScrollX], a
    ldh a, [rSCY]
    ldh [hScrollY], a
    xor a, a
    ld [wScenesEnabled], a
    ld a, [wSaveArea]
    call LoadArea
    ld a, $01
    ld [wScenesEnabled], a
    ld a, $c4
    ldh [rOBP0], a
    call ResetSpritesAndMissiles
    farcall EnsurePlayerSprite, 1
    ldh a, [hAreaFlags]
    and a, $20
    jr nz, .L_03_657e
    call GetPlayerMapAddr
    farcall ClearRoomAroundEntry
.L_03_657e:
    farcall RedrawScreenEntry, 1
    ld a, $1b
    call RequestVBlankUpdate
    call EnableLcd
    ld a, $01
    ld [$cf4c], a
    ld a, [$c4e1]
    call PreloadSpriteTiles
    ld a, [$c4e0]
PreloadSpriteTiles::  ; A = sprite number: GetSpriteTileSlotEntry for A + 1 .. A + 5
    inc a
    ld b, a
    ld c, $05
.L_03_659c:
    ld a, b
    call GetSpriteTileSlotEntry
    inc b
    dec c
    jr nz, .L_03_659c
    ret
HideObjectsInOtherRooms::  ; for every live object (bit 1 of $c5xx): when its cell bit in the room bitmap $d700 is still set (another room)
    call ClearObjectHiddenFlags
    ldh a, [hAreaFlags]
    and a, $20
    ret nz
    ld l, $e0
.L_03_65af:
    ld h, $c5
    bit 1, [hl]
    jr z, .L_03_65e9
    ld h, $c1
    ld a, [hl]
    ld c, a
    rrca
    and a, $07
    ld b, a
    ld a, c
    swap a
    and a, $0f
    ld c, a
    inc h
    ld a, [hl]
    inc a
    and a, $fe
    ld h, a
    ldh a, [hMapWidthHalf]
    cp a, $40
    jr nz, .L_03_65d1
    rlc h
.L_03_65d1:
    ld a, h
    add a, c
    ld c, a
    ld a, $80
    inc b
.L_03_65d7:
    dec b
    jr z, .L_03_65dd
    rrca
    jr .L_03_65d7
.L_03_65dd:
    ld b, $d7
    ld h, a
    ld a, [bc]
    cpl
    and a, h
    jr nz, .L_03_65e9
    ld h, $c0
    set 7, [hl]
.L_03_65e9:
    inc l
    jr nz, .L_03_65af
    ret
ClearObjectHiddenFlags::  ; $cf4c = 0; clear bit 7 of $c0e0-$c0ff and bit 6 of every missile record flag
    xor a, a
    ld [$cf4c], a
    ld hl, $c0e0
    ld c, $20
.L_03_65f6:
    res 7, [hl]
    inc l
    dec c
    jr nz, .L_03_65f6
    ld hl, $d7c9
.L_03_65ff:
    res 6, [hl]
    ld a, l
    add a, $0a
    ld l, a
    jr nc, .L_03_6608
    inc h
.L_03_6608:
    cp a, $ff
    jr nz, .L_03_65ff
    ret
ConfirmEraseSave::  ; Erase Existing Saved Game? Yes / No menu with a blinking cursor; $c256 = 0 (Yes) or 1 (No)
    call InitMenuScreen
    ld hl, D_03_4400
    ld de, $8b80
    ld bc, $0c01
    call CopyTilesToVram
    ld hl, D_03_4240
    ld de, $8000
    ld bc, $0c01
    call CopyTilesToVram
    ld de, $9ca3
    ld hl, D_03_68f2
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld de, $9ce3
    ld hl, D_03_6901
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld de, $9d48
    ld hl, D_03_690d
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld de, $9d68
    ld hl, D_03_6911
    call PutTextTilesAfterVBlank
    call SoundUpdateIfPending
    ld hl, $c000
    ld [hl], $60
    inc l
    ld [hl], $40
    inc l
    ld [hl], $03
    inc l
    ld c, $14
    xor a, a
.L_03_6667:
    ld [hl+], a
    dec c
    jr nz, .L_03_6667
    ld a, $8b
    ldh [rLCDC], a
    ldh [hOamDmaPending], a
    ld bc, $0010
.L_03_6674:
    push bc
    call ReadJoypad
    pop bc
    or a, a
    jr z, .L_03_668f
.L_03_667c:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_03_667c
    dec c
    jr nz, .L_03_6674
    ldh a, [rOBP0]
    xor a, $c4
    ldh [rOBP0], a
    ld c, $10
    jr .L_03_6674
.L_03_668f:
    push bc
    call ReadJoypad
    pop bc
    or a, a
    jr nz, .L_03_66aa
.L_03_6697:
    ldh a, [rLY]
    cp a, $10
    jr nz, .L_03_6697
    dec c
    jr nz, .L_03_668f
    ldh a, [rOBP0]
    xor a, $c4
    ldh [rOBP0], a
    ld c, $10
    jr .L_03_668f
.L_03_66aa:
    ld e, a
    and a, $0c
    jr nz, .L_03_66d5
    ld d, $01
    bit 7, e
    jr nz, .L_03_66bb
    ld d, $ff
    bit 6, e
    jr z, .L_03_6697
.L_03_66bb:
    ld a, b
    add a, d
    cp a, $ff
    jr nz, .L_03_66c3
    ld a, $01
.L_03_66c3:
    cp a, $02
    jr nz, .L_03_66c8
    xor a, a
.L_03_66c8:
    ld b, a
    rlca
    rlca
    rlca
    add a, $60
    ld [$c000], a
    ldh [hOamDmaPending], a
    jr .L_03_6674
.L_03_66d5:
    ld a, b
    ld [wFoundFloorCell], a
    xor a, a
    ldh [rBGP], a
    ldh [rOBP0], a
    ret
WallHeadArrowOverride::  ; A = $c9b4 bits 1/0 (wall heads showing)
    rrca
    jr c, .L_03_66f7
    ld a, e
    cp a, $02
    ret c
    dec hl
    ld a, [hl+]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $c2
    ret nz
    ld c, $d3
.L_03_66f2:
    res 0, e
    res 0, d
    ret
.L_03_66f7:
    ldh a, [hMapWidthHalf]
    sub a, $02
    cp a, e
    ret c
    ret z
    inc hl
    ld a, [hl-]
    cp a, $d5
    call nc, ResolveEventCell
    cp a, $c4
    ret nz
    ld c, $cd
    jr .L_03_66f2
PushObjectsOnArrowCells::  ; each frame
    ldh a, [hAreaFlags]
    and a, $18
    ret nz
    ld a, [$ce0e]
    inc a
    and a, $03
    ld [$ce0e], a
    add a, $e0
    ld l, a
.L_03_671d:
    rst $28
    ld h, $c5
    ld a, [hl]
    and a, $02
    jr nz, .L_03_673f
.L_03_6725:
    ld h, $c0
    bit 4, [hl]
    jr z, .L_03_6735
    ld h, $c3
    ld a, [hl]
    or a, a
    jr nz, .L_03_6735
    ld h, $c0
    res 4, [hl]
.L_03_6735:
    rst $28
    ld a, l
    add a, $04
    ld l, a
    cp a, $e0
    jr nc, .L_03_671d
    ret
.L_03_673f:
    ld d, h
    ld h, $c3
    ld a, [hl]
    ld h, d
    or a, a
    jr nz, .L_03_6725
    push hl
    ld h, $c1
    ld e, [hl]
    inc h
    ld d, [hl]
    inc d
    push de
    ld a, l
    ldh [hCurObject], a
    call HalfCellsToMapAddr
    ld a, [hl]
    cp a, $d5
    call nc, ResolveEventCell
    pop de
    ld c, a
    ld a, [$c9b4]
    and a, $03
    call nz, WallHeadArrowOverride
    ld a, c
    cp a, $c9
    jr c, .L_03_67da
    cp a, $d5
    jr nc, .L_03_67da
    ld bc, $7002
    sub a, $c9
    jr z, .L_03_67ac
    ld bc, rP1
    dec a
    jr z, .L_03_67ac
    ld b, $07
    dec a
    jr z, .L_03_67ac
    ld b, $f0
    dec a
    jr z, .L_03_67ac
    ld b, $0f
    dec a
    jr z, .L_03_67de
    inc c
    ld b, $07
    dec a
    jr z, .L_03_67ac
    dec c
    ld b, $70
    dec a
    jr z, .L_03_67ac
    ld b, $ff
    dec a
    jr z, .L_03_67ac
    ld b, $0f
    dec a
    jr z, .L_03_67ac
    ld b, $f0
    dec a
    jr z, .L_03_67ac
    ld b, $07
    dec a
    jr z, .L_03_67de
    ld b, $70
.L_03_67ac:
    bit 4, b
    jr z, .L_03_67ba
    bit 0, b
    jr nz, .L_03_67be
    bit 0, e
    jr nz, .L_03_67e6
    jr .L_03_67be
.L_03_67ba:
    bit 0, d
    jr nz, .L_03_67e6
.L_03_67be:
    ldh a, [hCurObject]
    ld l, a
    ld h, $c0
    res 4, [hl]
    ld a, b
    call StartObjectMoveFromBank3
    ld h, $c3
    ldh a, [hCurObject]
    ld l, a
    ld a, [hl]
    or a, a
    jr z, .L_03_67da
    ld h, $c0
    set 4, [hl]
    ld h, $c7
    ld [hl], $00
.L_03_67da:
    pop hl
    jp .L_03_6725
.L_03_67de:
    bit 0, d
    jr z, .L_03_67be
    ld b, $f0
    jr .L_03_67be
.L_03_67e6:
    ld b, $f7
    bit 0, c
    jr nz, .L_03_67be
    ld b, $7f
    bit 1, c
    jr nz, .L_03_67be
    jr .L_03_67be
ShowSplashScreen::  ; boot splash: "FCI
    ld a, $01
    ldh [hOamDmaPending], a
    call InitMenuScreen
    ld hl, D_03_4400
    ld de, $8b80
    ld bc, $0c01
    call CopyTilesToVram
    ld hl, D_03_4240
    ld de, $8000
    ld bc, $0c01
    call CopyTilesToVram
    call WaitForVBlank
    ld hl, D_03_6853
    ld c, $10
    ld de, $9000
.L_03_681e:
    ld a, [hl+]
    ld [de], a
    inc e
    dec c
    jr nz, .L_03_681e
    call SoundUpdateIfPending
    ld hl, D_03_6863
.L_03_682a:
    ld e, [hl]
    inc hl
    ld a, [hl+]
    or a, a
    jr z, .L_03_683b
    ld d, a
    call PutTextTilesAfterVBlank
    push hl
    call SoundUpdateIfPending
    pop hl
    jr .L_03_682a
.L_03_683b:
    ld hl, RstReset
.L_03_683e:
    dec hl
    push hl
    pop hl
    push hl
    pop hl
    push hl
    pop hl
    push hl
    pop hl
    push hl
    pop hl
    push hl
    pop hl
    ld a, l
    or a, h
    jr nz, .L_03_683e
    xor a, a
    ldh [rBGP], a
    ret
D_03_6853::
    INCBIN "assets/bank_03/6853.bin"
D_03_6863::
    INCBIN "assets/bank_03/6863.bin"
D_03_68ec::
    INCBIN "assets/bank_03/68ec.bin"
D_03_68f2::
    INCBIN "assets/bank_03/68f2.bin"
D_03_6901::
    INCBIN "assets/bank_03/6901.bin"
D_03_690d::
    INCBIN "assets/bank_03/690d.bin"
D_03_6911::
    INCBIN "assets/bank_03/6911.bin"
D_03_6914::
    INCBIN "assets/bank_03/6914.bin"
D_03_6928::
    INCBIN "assets/bank_03/6928.bin"
D_03_6934::
    INCBIN "assets/bank_03/6934.bin"
D_03_6942::
    INCBIN "assets/bank_03/6942.bin"
D_03_6954::
    INCBIN "assets/bank_03/6954.bin"
D_03_6959::
    INCBIN "assets/bank_03/6959.bin"
D_03_6960::
    INCBIN "assets/bank_03/6960.bin"
D_03_6965::
    INCBIN "assets/bank_03/6965.bin"
D_03_6981::
    INCBIN "assets/bank_03/6981.bin"
D_03_699a::
    INCBIN "assets/bank_03/699a.bin"
D_03_69ad::
    INCBIN "assets/bank_03/69ad.bin"
CavernTitleAreas::  ; the 8 areas whose title scene LoadArea starts, ended by 0 (FORMATS 7)
    INCBIN "assets/bank_03/69c0_CavernTitleAreas.bin"
OverworldEntries::  ; the overworld's entry list: 24 entrances (FORMATS 6)
    INCBIN "assets/bank_03/69c9_OverworldEntries.bin"
D_03_6a15::
    INCBIN "assets/bank_03/6a15.bin"
    dw L_03_794b
    dw HandlePlayerInput.pausePressed
    dw L_03_79ba
    INCBIN "assets/bank_03/6bc5.bin"
L_03_794b::
    dec de
    dec de
    ld [hl-], a
    add a, b
    add hl, de
    ld a, [de]
    rla
    ld a, [de]
    dec d
    jr .L_03_7967
    INCBIN "assets/bank_03/7956.bin"
.L_03_7967:
    dec b
    ld [bc], a
    rrca
    add a, c
    ld [$0c02], sp
    ld b, $0e
    inc e
    inc de
    inc e
    inc de
    dec e
    dec e
    dec e
    rrca
    add a, c
    inc de
    dec e
    inc de
    inc e
    ld de, $111a
    jr .L_03_7997
    INCBIN "assets/bank_03/7982.bin"
.L_03_7997:
    ld e, $15
    ld e, $11
    inc e
    ld de, $0e1c
    dec de
    ld c, $96
    add a, b
    add hl, de
    ld c, $19
    inc c
    inc de
    inc c
    inc de
    ld [$080f], sp
    rrca
    ld a, [bc]
    ld c, $0b
    ld c, $18
    dec d
    jr L_03_79cd
L_03_79b6::
    ld a, [de]
    ld a, [de]
    ld a, [de]
    nop
L_03_79ba::
    ld d, $07
    inc d
    add a, b
    dec d
    rlca
    inc d
    add a, c
    jr .L_03_79cb
    INCBIN "assets/bank_03/79c4.bin"
.L_03_79cb:
    pop bc
    ld a, [de]
L_03_79cd::
    rlca
    ld a, [de]
    dec b
    inc de
    dec b
    ld de, $1406
    add a, b
    inc de
    ld [$1113], sp
    inc d
    ld de, $1214
    ld [hl-], a
    add a, b
    inc d
    INCBIN "assets/bank_03/79e1.bin"
