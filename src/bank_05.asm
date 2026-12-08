INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank05", ROMX[$4000], BANK[5]

TalkRunSpeakerEntry::  ; stub: TalkRunSpeaker; bank 2 starts a talk with it ($c9ba = speaker
    jp TalkRunSpeaker
TalkRunScriptEntry::  ; stub: TalkRunScript; bank 2 resumes a paused talk (HL = saved pointer)
    jp TalkRunScript
TalkSkipBranch::  ; skip the failed branch of a test: HL scans to the $00 that ends the branch (nested $fa/$f9 counted); Z if the record ended first ($ff/$fe)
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
TalkRunSpeaker::  ; find the speaker [$c9ba]-1 in the talk data
    ld hl, TalkDictionary
    ld c, $00
    jr TalkBegin
TalkRunScript::  ; interpret the talk text at HL directly (no speaker lookup)
    ld c, $ff
TalkBegin::  ; clear the player's saved resume pointer ($c9bc/$c9be)
    push hl
    ld hl, wTalkResume
    ld de, wTalkSpeaker
    ld a, [wTalkPlayer]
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
    jr nz, .startOfText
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
    call TalkDrawSpeakerName
    call WaitVideoIdle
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
    jr z, .startOfText
    cp a, b
    jr nz, .L_05_4067
.startOfText:  ; text of the record starts: buffer at $d400
    ld b, $00
    ld de, wTalkBuffer
TalkInterpret::  ; talk interpreter: copy characters to the buffer at $d400
    ld a, [hl+]
    or a, a
    jr z, .endOfBranch
    cp a, $46
    jr nc, .phrase
    ld [de], a
    inc e
    jr TalkInterpret
.phrase:  ; byte $46-$ec: expand phrase n from the dictionary (nesting counted in B)
    cp a, $ed
    jr nc, .L_05_40a5
    sub a, $46
    push hl
    ld hl, TalkDictionary
    ld c, a
    inc c
    inc b
.L_05_4093:
    dec c
    jr z, TalkInterpret
.L_05_4096:
    ld a, [hl+]
    or a, a
    jr nz, .L_05_4096
    jr .L_05_4093
.endOfBranch:  ; $00/$fe/$ff: end of a branch; at top level the buffer is drawn (TalkEnd)
    ld a, b
    or a, a
    jp z, TalkEnd
    dec b
    pop hl
    jr TalkInterpret
.L_05_40a5:
    inc a
    jr z, .endOfBranch
    inc a
    jr z, .endOfBranch
    inc a
    jr z, .cmdSetFlag
    inc a
    jr z, .cmdClearFlag
    inc a
    jr z, .cmdTestFlag
    inc a
    jr z, .cmdThen
    inc a
    jr z, .cmdElse
    inc a
    jr z, .cmdRandomTest
    inc a
    jr z, .cmdHasItem
    inc a
    jr z, .cmdCoinsAtLeast
    jp .L_05_4156
.cmdSetFlag:  ; $fd: set flag n
    ld a, [hl+]
    push hl
    call TalkFlagAddress
    call TalkEscortHook
    or a, [hl]
.L_05_40cf:
    ld [hl], a
    pop hl
    jr TalkInterpret
.cmdClearFlag:  ; $fc: clear flag n
    ld a, [hl+]
    push hl
    call TalkFlagAddress
    cpl
    and a, [hl]
    jr .L_05_40cf
.cmdTestFlag:  ; $fb: $ce00 = flag n
    ld a, [hl+]
    push hl
    call TalkFlagAddress
    and a, [hl]
    ld [wTalkTest], a
    pop hl
    jr TalkInterpret
.cmdThen:  ; $fa: continue if $ce00 is nonzero
    ld a, [wTalkTest]
    or a, a
    jr nz, TalkInterpret
.L_05_40ee:
    call TalkSkipBranch
    jr z, .endOfBranch
    jr TalkInterpret
.cmdElse:  ; $f9: continue if $ce00 is zero
    ld a, [wTalkTest]
    or a, a
    jr z, .L_05_4105
    jr .L_05_40ee
.cmdRandomTest:  ; $f8: $ce00 = random bit ($10)
    call NextRandom
    and a, $10
    ld [wTalkTest], a
.L_05_4105:
    jp TalkInterpret
.cmdHasItem:  ; $f7 n: $ce00 = the inventory ($d600-$d610) or the equipment bytes $d616-$d618 hold item n
    xor a, a
    ld [wTalkTest], a
    ld a, [hl+]
    ld c, $11
    push hl
    ld hl, wInventory
    call TalkSelectPlayer
.L_05_4116:
    cp a, [hl]
    jr nz, .L_05_411f
.L_05_4119:
    ld [wTalkTest], a
    pop hl
    jr .L_05_4105
.L_05_411f:
    inc l
    dec c
    jr nz, .L_05_4116
    ld hl, $d616
    call TalkSelectPlayer
    cp a, [hl]
    jr z, .L_05_4119
    ld hl, wBItem
    call TalkSelectPlayer
    cp a, [hl]
    jr z, .L_05_4119
    inc l
    cp a, [hl]
    jr z, .L_05_4119
    pop hl
    jr .L_05_4105
.cmdCoinsAtLeast:  ; $f6: $ce00 = coins ($d632) >= BCD argument
    xor a, a
    ld [wTalkTest], a
    call TalkReadBcd
    push hl
    ld hl, $d632
    call TalkSelectPlayer
    ld a, [hl]
    pop hl
    cp a, c
    jr c, .L_05_4105
    ld a, $01
    ld [wTalkTest], a
    jr .L_05_4105
.L_05_4156:
    inc a
    jr z, .cmdPayCoins
    inc a
    jr z, .cmdGiveItem
    inc a
    jr z, .cmdAddCoins
    inc a
    jr z, TalkCmdTakeItem
    jp TalkCmdDispatchEdToF1
.cmdPayCoins:  ; $f5: coins -= BCD argument; player 1 flags the HUD
    call TalkReadBcd
    push hl
    ld hl, $d632
    call TalkSelectPlayer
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
    call RequestVBlankUpdate
    pop bc
    jr .L_05_4105
.cmdAddCoins:  ; $f3: coins += BCD argument (max 99)
    call TalkReadBcd
    push hl
    ld hl, $d632
    call TalkSelectPlayer
    ld a, [hl]
    add a, c
    daa
    jr nc, .L_05_4172
    ld a, $99
    jr .L_05_4172
.cmdGiveItem:  ; $f4 n: add item n to the inventory (TalkGiveItemLoop)
    ld a, [hl+]
    push bc
    ld c, a
    push hl
    ld hl, wInventory
    call TalkSelectPlayer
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
    jr nc, TalkCmdDone
    ld [hl], c
    jr TalkCmdDone
.L_05_41b4:
    ld b, $11
TalkGiveItemLoop::  ; command give item: scan the 17 inventory slots ($d600) for an empty one (gets item C) or the same item (count at +$20
    ld a, [hl]
    or a, a
    jr nz, TalkGiveItemSlotUsed
    ld [hl], c
TalkAddItemCount::  ; count of the slot at HL + 1 (calls 0:$09dc)
    call IncItemCount
TalkCmdDone::  ; pop the registers a command pushed and carry on with the text
    pop hl
    pop bc
TalkContinue::  ; jp TalkInterpret
    jp TalkInterpret
TalkGiveItemSlotUsed::  ; inventory slot in use: same item with count 99 skips it
    cp a, c
    jr nz, .L_05_41cf
    set 5, l
    ld a, [hl]
    cp a, $99
    jr nz, TalkAddItemCount
    res 5, l
.L_05_41cf:
    inc l
    dec b
    jr nz, TalkGiveItemLoop
    jr TalkCmdDone
TalkCmdTakeItem::  ; command take item: find the item C in the inventory and lower its count (BCD)
    ld a, [hl+]
    push bc
    ld c, a
    push hl
    ld hl, wInventory
    call TalkSelectPlayer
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
    jr nz, TalkCmdDone
    res 5, l
    ld [hl], $00
    jr TalkCmdDone
.L_05_41f8:
    res 5, l
.L_05_41fa:
    inc l
    dec b
    jr nz, .L_05_41e1
    jr TalkCmdDone
TalkCmdDispatchEdToF1::  ; the commands $f1 (if at)
    inc a
    jp z, TalkCmdIfAt
    inc a
    jr z, .L_05_4214
    inc a
    jr z, TalkCmdMenuInline
    inc a
    jr z, TalkCmdRunTrigger
    inc a
    jp z, TalkCmdAction
    jp CallDebugMonitor
.L_05_4214:
    call TalkPause
    ld hl, TalkMenuYesNo
TalkDrawMenuOptions::  ; draw the option text at HL (comma-separated
    ld de, $9dcf
    ld a, $0b
    call TalkPutTile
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
    ld hl, TalkDictionary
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
    call TalkDrawCharOrSpace
    jr .L_05_4226
TalkCmdMenuInline::  ; command $ef: pause
    push de
    call TalkDrawMenuOptions
    pop de
    jp TalkPause
TalkCmdRunTrigger::  ; command $ee xy: run the event records of trigger BCD xy (0:$0626
    call TalkReadBcd
    push hl
    push bc
    push de
    ld b, a
    ld hl, wTalkBuffer
    ld [hl], a
    call RunEventRecordsFar
    pop de
    pop bc
    pop hl
    jp TalkInterpret
TalkCmdAction::  ; command $ed n: n >= $10 plays sound n+$70; 1 restarts the game (jp EntryTable)
    ld a, [hl+]
    cp a, $10
    jp nc, .cmdPlaySound
    dec a
    jp z, EntryTable
    dec a
    jr z, .L_05_4293
    dec a
    jr z, .cmdRaiseStrength
    dec a
    jr z, .cmdRaiseIntelligence
    dec a
    jr z, .cmdRaiseSpeed
    dec a
    jp z, TalkPause
    jp TalkCmdActionExt
.L_05_4293:
    inc hl
.L_05_4294:
    jp TalkInterpret
.cmdRaiseStrength:  ; $ed 3: +3 on $d613 and +8 on the pair at $d633/$d634 (strength per the rune texts)
    push hl
    push bc
    ld c, $00
    call TalkStatAddress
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
    call z, RequestVBlankUpdate
    pop bc
    pop hl
    jr .L_05_4294
.cmdRaiseIntelligence:  ; $ed 4: +3 on $d614 and +8 on the pair at $d635/$d636
    push hl
    push bc
    ld c, $01
    call TalkStatAddress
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
    call z, RequestVBlankUpdate
    pop bc
    pop hl
    jr .L_05_4294
.cmdRaiseSpeed:  ; $ed 5: +3 on $d615 and $d637 += $33 (max $ff)
    push hl
    push bc
    ld c, $02
    call TalkStatAddress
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
.cmdPlaySound:  ; $ed n (n >= $10): PlaySound n+$70
    add a, $70
    push hl
    push bc
    push de
    ld l, a
    farcall SoundPlayIfIdleEntry
    pop de
    pop bc
    pop hl
    jr .L_05_4294
TalkPause::  ; page break: save HL as the resume pointer ($c9bc/$c9be)
    ld a, b
    or a, a
    jp nz, TalkContinue
    push de
    ld de, wTalkResume
    ld bc, wTalkSpeaker
    ld a, [wTalkPlayer]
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
    jp TalkDrawBuffer
TalkCmdIfAt::  ; command $f1 xy: the test result $ce00 = 1 when the speaker's object is at that cell (half-cells / 2)
    xor a, a
    ld [wTalkTest], a
    ld a, [hl+]
    push de
    dec a
    ld e, a
    ld a, [hl+]
    dec a
    ld d, a
    push hl
    call TalkFindSpeakerObject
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
    ld [wTalkTest], a
.L_05_4358:
    pop hl
    pop de
TalkContinueB::  ; jp TalkInterpret
    jp TalkInterpret
TalkCmdActionExt::  ; command $ed 7-$0d: 7 sets and 8 clears bit 0 of the speaker's object byte at $ceXX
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
    jp CallDebugMonitor
.L_05_4375:
    push hl
    call TalkFindSpeakerObject
    jr nz, .L_05_4382
    ld h, $ce
    set 0, [hl]
.L_05_437f:
    call TalkRefreshObject
.L_05_4382:
    pop hl
    jr TalkContinueB
.L_05_4385:
    push hl
    call TalkFindSpeakerObject
    jr nz, .L_05_4382
    ld h, $ce
    res 0, [hl]
    jr .L_05_437f
.L_05_4391:
    push hl
    call TalkFindSpeakerObject
    jr nz, .L_05_4382
    ld h, $ce
    ld a, [hl]
    and a, $01
    ld [wTalkTest], a
    jr .L_05_4382
.L_05_43a1:
    push bc
    call TalkReadBcd
    push hl
    call TalkFindSpeakerObject
    jr nz, .L_05_43ae
    ld h, $c4
    ld [hl], c
.L_05_43ae:
    pop hl
    pop bc
.L_05_43b0:
    jp TalkInterpret
.L_05_43b3:
    push hl
    push bc
    push de
    farcall SoundResetEntry
    pop de
    pop bc
    pop hl
    jr .L_05_43b0
.L_05_43bf:
    push bc
    push hl
    ld hl, wMaxMagic
    call TalkSelectPlayer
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
    call z, RequestVBlankUpdate
    jr .L_05_43ae
.L_05_43dd:
    push hl
    xor a, a
    ld [wTalkTest], a
    ld hl, $d63a
    call TalkSelectPlayer
    ld a, [hl]
    pop hl
    cp a, $ff
    jr nz, .L_05_43b0
    ld [wTalkTest], a
    jr .L_05_43b0
TalkFindSpeakerObject::  ; find the object whose type+1 ($cdxx
    ld a, [wTalkPlayer]
    ld hl, wTalkSpeaker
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
TalkRefreshObject::  ; save BC DE HL and run 0:$09f8 (bank 1 farcall) to redraw the object
    push hl
    push bc
    push de
    farcall ReloadObjectFromType, 1
    pop de
    pop bc
    pop hl
    ret
TalkDrawSpeakerName::  ; draw the speaker name at HL into the box title at DE (wraps at a space after 3 letters); in area $af six speakers get a developer name from a table instead
    ld a, [wCurArea]
    cp a, $af
    jr nz, .L_05_4465
    ld bc, wTalkSpeaker
    ld a, [wTalkPlayer]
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
    call TalkDrawChar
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
    ld hl, TalkDictionary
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
    call TalkDrawChar
.L_05_44ad:
    inc c
    jr .L_05_4468
TalkFlagAddress::  ; A = flag number (1-64): HL = $d638 + (n-1)/8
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
TalkEscortHook::  ; after a flag in the first flag byte is set: the speaker's object (matched in $c5e3.. by type) moves into slot $e2 unless one is there; returns A = mask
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
    ld de, wTalkSpeaker
    ld a, [wTalkPlayer]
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
    call TalkRefreshObject
    ld h, $c6
    ld a, [hl]
    or a, a
    call nz, ClearObjectOam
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
    farcall RemoveObject, 1
    pop de
    pop hl
    pop bc
    ld a, b
    pop bc
    ret
TalkReadBcd::  ; read two argument bytes at HL (each digit + 1): C = BCD value
    ld a, [hl+]
    dec a
    swap a
    ld c, a
    ld a, [hl+]
    dec a
    or a, c
    ld c, a
    ret
TalkSelectPlayer::  ; if $ce01 is nonzero (player 2) set bit 7 of L so HL addresses that player's copy
    push af
    ld a, [wTalkPlayer]
    or a, a
    jr z, .L_05_453a
    set 7, l
.L_05_453a:
    pop af
    ret
TalkStatAddress::  ; HL = $d613 + C (player 2: +$80)
    ld hl, $d613
    ld b, $00
    add hl, bc
    ld a, [wTalkPlayer]
    or a, a
    jr z, .L_05_454a
    set 7, l
.L_05_454a:
    ld a, [hl]
    add a, $03
    daa
    ld [hl], a
    ret
TalkEnd::  ; end of the talk: if text is left in the buffer draw it
    ld a, e
    or a, a
    jp nz, TalkDrawBuffer
    ld hl, wTalkSpeaker
    ld a, [wTalkPlayer]
    or a, a
    jr z, .L_05_456a
    inc l
    ld [hl], $00
    ld a, [wPanelFlags]
    and a, $bf
    ld [wPanelFlags], a
    ret
.L_05_456a:
    ld [hl], $00
    farcall LeaveModalScreenEntry
    ret
TalkDrawCharOrSpace::  ; A = text code: $01 (space) only advances the column
    dec a
    jr z, TalkSkipColumn
TalkDrawChar::  ; A = text code: convert to a tile (code-1
    dec a
    cp a, $0c
    jr nc, TalkPutTile
    add a, $dc
TalkPutTile::  ; write tile A to the BG map at DE and advance E; player 1 waits for the VBlank window (LY $91-$99); player 2 draws nothing
    push af
    ld a, [wTalkPlayer]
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
TalkSkipColumn::  ; advance E by one column
    inc e
    ret
TalkDrawBuffer::  ; draw the zero-ended text at $d400 into the box at $9cef
    xor a, a
    ld [de], a
    ld de, $9cef
    ld hl, wTalkBuffer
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
    call TalkDrawCharOrSpace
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
    call TalkDrawCharOrSpace
    jr .L_05_45d9
TalkMenuYesNo::  ; the text Yes
    INCBIN "assets/bank_05/45ea_TalkMenuYesNo.bin"
TalkDictionary::  ; phrase dictionary then the speakers (FORMATS 10)
    INCBIN "assets/bank_05/4616_TalkDictionary.bin"
    dw FireWeapon.dispatchC
    dw CheckMissileHits.restoreObject
    dw ApplyVBlankItem2Icon
    INCBIN "assets/bank_05/6ba9.bin"
    dw MissileNextPosition
    dw QueuePriceTagTiles.writeTile
    dw FireWeapon.dispatchC
    INCBIN "assets/bank_05/738c.bin"
