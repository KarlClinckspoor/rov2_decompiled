INCLUDE "src/hardware.inc"
INCLUDE "src/constants.inc"
INCLUDE "src/macros.inc"

SECTION "bank04", ROMX[$4000], BANK[4]

SoundResetEntry::  ; stub: SoundReset (silence every channel and re-init the driver); called by bank 5 talk command $ed $0b and by screens that start fresh
    jp SoundReset
SoundPlayIfIdleEntry::  ; stub: SoundPlayIfIdle; PlaySound (0:$0061) calls it with L = sound id
    jp SoundPlayIfIdle
SoundUpdateEntry::  ; stub: SoundUpdate (one driver tick); called by the VBlank/main loop in bank 0
    jp SoundUpdate
SoundPlayEntry::  ; stub: SoundPlay (play even while a song runs)
    jp SoundPlay
SoundStopSfxByMaskEntry::  ; stub: SoundStopSfxByMask; L = mask of looping effects to cut
    jp SoundStopSfxByMask
SoundFadeOutIfPlayingEntry::  ; stub: SoundFadeOutIfPlaying
    jp SoundFadeOutIfPlaying
SoundPlayEntryB::  ; stub: SoundPlay (second stub for the same routine)
    jp SoundPlay
SoundSetMusicFlagEntry::  ; stub: SoundSetMusicFlag (not reached in coverage)
    jp SoundSetMusicFlag
SoundScriptPush::  ; push a frame onto the channel's script stack (stack pointer in [D:$a2]): HL (return or loop address)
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
SoundLoadWave::  ; A = wave index; copy 16 bytes from the pointer table SoundWavePointers to wave RAM $ff30 and set NR30 = $80
    push hl
    ld hl, SoundWavePointers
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
SoundStepWaveCycle::  ; ping-pong the wave index in $ca5d between $0d and $14 (bit 7 = going down) and load that wave; used for new wave-channel notes while $ca5e is set
    push bc
    ld a, [wSoundWaveIndex]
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
    ld [wSoundWaveIndex], a
    and a, $7f
    call SoundLoadWave
    pop bc
    ret
SoundCmdFadeOut::  ; script command: $ca5a = next byte (fade-out speed)
    ld a, [hl+]
    ld [wSoundFadeOutSpeed], a
    xor a, a
    ld [wSoundFadeOutAcc], a
    jp SoundScriptStep
SoundCmdFadeIn::  ; script command: $ca5c = next byte (fade-in speed)
    ld a, [hl+]
    ld [wSoundFadeInSpeed], a
    ld a, $11
    ldh [rNR50], a
    jp SoundScriptStep
SoundCmdSetEnvelope::  ; script command: envelope-script pointer of the channel ($9b/$b5) = next two bytes
    ld e, $9b
    ld a, [hl+]
    ld [de], a
    ld e, $b5
    ld a, [hl+]
    ld [de], a
    jr SoundCmdNext
SoundCmdSetParam::  ; script command: channel byte $a1 (wave length / noise NR43 bits) = next byte
    ld a, [hl+]
    ld e, $a1
    ld [de], a
    jr SoundCmdNext
SoundCmdResetIfFlag::  ; script command: if $c9b0 is nonzero reset the whole driver (SoundReset)
    ld a, [$c9b0]
    or a, a
    jp nz, SoundReset
    jr SoundCmdNext
SoundLoopStep::  ; loop end with A = count: decrement; still nonzero go back to the loop start
    dec a
    jp nz, SoundLoopBack
    dec e
    dec e
    jr SoundScriptDropFrame
SoundCmdExtended::  ; script command group 0: next byte selects wave
    ld a, [hl+]
    dec a
    jr z, .cmdSetWave
    dec a
    jr z, SoundCmdSetParam
    dec a
    jp z, SoundCmdWriteDuty
    dec a
    jr z, SoundCmdSetWaveVolume
    dec a
    jr z, .cmdSetArpeggio
    dec a
    jr z, SoundCmdResetIfFlag
    dec a
    jr z, SoundCmdFadeOut
    jr SoundCmdFadeIn
.cmdSetArpeggio:  ; extended command 5: three bytes into $96
    ld a, [hl+]
    ld e, $96
    ld [de], a
    ld a, [hl+]
    ld e, $92
    ld [de], a
    ld e, $90
    ld a, [hl+]
    ld [de], a
    jr SoundCmdNext
.cmdSetWave:  ; extended command 1: wave index (bit 7 = cycle waves)
    ld a, [hl+]
    push af
    and a, $80
    ld [wSoundWaveCycle], a
    pop af
    and a, $7f
    ld [wSoundWaveIndex], a
    call SoundLoadWave
    jr SoundCmdNext
SoundCmdDispatch::  ; a script command ($3d-$3f in the low 6 bits): the high bits and bit 0 select extended
    ld a, [hl+]
    rlca
    rlca
    and a, $07
    jr z, SoundCmdExtended
    dec a
    jr z, SoundCmdJump
    dec a
    jr z, SoundCmdCall
    dec a
    jr z, SoundCmdReturn
    dec a
    jr z, SoundCmdSetEnvelope
    dec a
    jr z, SoundCmdSetSlide
    dec a
    jr z, SoundCmdLoopStart
    ld a, [hl+]
    ld e, $a3
    ld [de], a
SoundCmdNext::  ; jump to SoundScriptStep (command finished)
    jr SoundScriptStep
SoundCmdSetWaveVolume::  ; script command: NR32 = next byte (wave output level)
    ld a, [hl+]
    ldh [rNR32], a
    jr SoundScriptStep
SoundCmdSetSlide::  ; script command: slide/arpeggio mode off ($90 = 0)
    ld e, $90
    xor a, a
    ld [de], a
    ld e, $98
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    jr SoundScriptStep
SoundCmdReturn::  ; script command: return from a call (frame count 0) or go to the loop-end code (count nonzero)
    ld e, $a2
    ld a, [de]
    ld e, a
    dec e
    ld a, [de]
    or a, a
    jp nz, SoundLoopStep
    dec e
    ld a, [de]
    ld h, a
    dec e
    ld a, [de]
    ld l, a
SoundScriptDropFrame::  ; store E as the new script stack pointer ($a2)
    ld a, e
    ld e, $a2
    ld [de], a
    jr SoundScriptStep
SoundLoopBack::  ; store the decremented loop count and set HL = the loop start from the frame
    ld [de], a
    dec e
    ld a, [de]
    ld h, a
    dec e
    ld a, [de]
    ld l, a
    jr SoundScriptStep
SoundCmdLoopStart::  ; script command: push (HL
    ld a, [hl+]
    call SoundScriptPush
    jr SoundScriptStep
SoundCmdWriteDuty::  ; script command: NR11 (pulse 1) or NR21 (pulse 2) = next byte
    ld a, $ca
    ld c, $11
    cp a, d
    jr z, .L_04_4137
    ld c, $16
.L_04_4137:
    ld a, [hl+]
    ldh [c], a
    jr SoundScriptStep
SoundCmdCall::  ; script command: call the subroutine at the next two bytes (frame with count 0)
    ld c, [hl]
    inc hl
    ld b, [hl]
    inc hl
    xor a, a
    call SoundScriptPush
    ld l, c
    ld h, b
    jr SoundScriptStep
SoundScriptTick::  ; HL = channel tick counter ($9d): decrement; on zero read the script pointer and fall into SoundCmdJump / SoundScriptStep
    dec [hl]
    ret nz
    inc l
SoundCmdJump::  ; script command: HL = word at HL (jump); falls into SoundScriptStep
    ld a, [hl+]
    ld h, [hl]
    ld l, a
SoundScriptStep::  ; read the channel script at HL: a note (low 6 bits $00-$3b
    ld a, [hl]
    and a, $3f
    cp a, $3d
    jp nc, SoundCmdDispatch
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
    ld a, [wSoundWaveCycle]
    or a, a
    call nz, SoundStepWaveCycle
.L_04_417f:
    ld a, c
    add a, a
    ld hl, SoundFreqTable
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
    call SoundNextSlide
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
    ld bc, wSoundDurations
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
SoundUpdate::  ; one driver tick: every channel (pages $ca-$cd) steps its pitch slide or arpeggio
    ld a, [wSoundBusy]
    or a, a
    ret nz
    ld a, [wSoundFadeOutSpeed]
    or a, a
    jr nz, .L_04_41e1
    ld a, [wSoundFadeInSpeed]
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
    call c, SoundArpeggioStep
    jr .L_04_4208
.L_04_41f3:
    ld l, $91
    dec [hl]
    jr nz, .L_04_41fc
    call SoundNextSlide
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
    call SoundScriptTick
    ld l, $9c
    ld h, d
    dec [hl]
    call z, SoundNextEnvelope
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
    call SoundWriteFreq
.L_04_4244:
    ld e, $a0
    xor a, a
    ld [de], a
    inc d
    ld a, d
    cp a, $ce
    jp c, .L_04_41e3
    call SoundServiceQueue
    ld a, [wSoundFadeOutSpeed]
    or a, a
    jr z, .L_04_4275
    ld c, a
    ld a, [wSoundFadeOutAcc]
    add a, c
    ld [wSoundFadeOutAcc], a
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
    call SoundReset
.L_04_4275:
    ld a, [wSoundFadeInSpeed]
    or a, a
    jr z, .L_04_429b
    ld c, a
    ld a, [wSoundFadeInAcc]
    add a, c
    ld [wSoundFadeInAcc], a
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
    ld [wSoundFadeInSpeed], a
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
    call SoundStartSfx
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
    call SoundLoadWave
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
SoundArpeggioStep::  ; next arpeggio step of the channel: index $91 mod count $92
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
    ld hl, SoundFreqTable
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
SoundNextSlide::  ; read the next slide record (count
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
SoundWriteFreq::  ; A:L = 16-bit pitch: shift right 5 to 11 bits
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
SoundNextEnvelope::  ; read the next envelope record (duration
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
SoundQueueSfx::  ; an effect that cannot start now: for ids $26 $29 $2a $30 $3b store (channel page D
    ld a, [wSoundCurSfx]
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
    ld a, [wSfxQueueRead]
    ld c, a
    ld a, [wSfxQueueWrite]
    ld l, a
    add a, $02
    and a, $1f
    cp a, c
    ret z
    ld [wSfxQueueWrite], a
    ld a, l
    add a, $70
    ld l, a
    ld h, $cb
    ld [hl], d
    inc l
    ld [hl], b
    ret
SoundServiceQueue::  ; start the oldest queued effect once its channel is free (or has an ended effect)
    ld a, [wSfxQueueWrite]
    ld c, a
    ld a, [wSfxQueueRead]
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
    call SoundStartSfx
.L_04_4452:
    ld a, [wSfxQueueRead]
    add a, $02
    and a, $1f
    ld [wSfxQueueRead], a
    ret
SoundStartSfx::  ; L = effect record index: look it up in SoundSfxRecords (9 bytes each)
    ld a, $77
    ldh [rNR50], a
    ld a, l
    ld [wSoundCurSfx], a
    ld h, $00
    ld d, h
    ld e, l
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, de
    ld de, SoundSfxRecords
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
    call SoundLoadWave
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
    jp SoundQueueSfx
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
    ld a, [wSoundCurSfx]
    ld e, $b3
    ld [de], a
    pop hl
    ld a, [hl]
    bit 6, a
    ret z
    ld a, [wSoundCurSfx]
    inc a
    ld [wSoundCurSfx], a
    ld a, l
    add a, $09
    ld l, a
    jr nc, .L_04_455d
    inc h
.L_04_455d:
    jp .L_04_4471
SoundReset::  ; silence everything: NR52 off then on
    ld a, $ff
    ld [wSoundBusy], a
    xor a, a
    ldh [rNR52], a
    ldh [rNR50], a
    ld [wSfxQueueWrite], a
    ld [wSfxQueueRead], a
    ld [wAmbientSounds], a
    ld c, $14
    ldh [c], a
    ld c, $19
    ldh [c], a
    ld c, $1e
    ldh [c], a
    ld c, $23
    ldh [c], a
    ld [wSoundExtraTicks], a
    ld [wSoundFadeOutSpeed], a
    ld [wSoundFadeInSpeed], a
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
    ld [wSoundBusy], a
    ld a, $ff
    ldh [rNR51], a
    ret
SoundStartSong::  ; A = (song - $80) * 12: reset
    push af
    di
    call SoundReset
    pop af
    ld hl, SoundSongData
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
SoundFadeOutIfPlaying::  ; if any song is playing set the fade-out speed ($ca5a = 5)
    call SoundIsIdle
    ret z
    ld a, $05
    ld [wSoundFadeOutSpeed], a
    ret
SoundSetMusicFlag::  ; $c256 = 1 if any song is playing
    xor a, a
    ld [wFoundFloorCell], a
    call SoundIsIdle
    ret z
    ld a, $01
    ld [wFoundFloorCell], a
    ret
SoundIsIdle::  ; Z when all four channels sit on the idle script ($4802/$4804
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
SoundPlayIfIdle::  ; as SoundPlay
    call SoundIsIdle
    ret nz
SoundPlay::  ; L = sound id: $80 and up starts song L-$80 (SoundStartSong)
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
    jp SoundStartSong
.L_04_467d:
    ld e, a
    ld d, $00
    ld hl, SoundSfxMap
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
    jp SoundStartSfx
SoundCutSfx::  ; end the channel's effect at the next tick ($b1 = 1); L restored from B
    ld l, $b1
    ld [hl], $01
    ld l, b
    ret
SoundStopSfxByMask::  ; L = mask: bit 7 cuts effect $4d on the noise channel
    ld a, l
    ld l, $b3
    or a, a
    jr nz, SoundClearSfxChain.stopSfxByMaskLoop
    ld h, $ca
    ld a, [hl]
    cp a, $4e
    call z, SoundClearSfxChain
    cp a, $4f
    call z, SoundClearSfxChain
    inc h
    ld a, [hl]
    cp a, $4e
    call z, SoundClearSfxChain
    cp a, $4f
    ret nz
SoundClearSfxChain::  ; clear the channel's effect flags ($b2) so it does not chain to the next effect
    ld l, $b2
    ld [hl], $00
    ld l, b
    ret
.stopSfxByMaskLoop:  ; shared tail (jr from SoundStopSfxByMask): end the effects of the channels whose bits are set in A
    ld c, a
    ld b, l
    rlc c
    jr nc, .L_04_46fb
    ld h, $cd
    ld a, [hl]
    cp a, $4d
    jr nz, .L_04_46fb
    call SoundCutSfx
.L_04_46fb:
    rlc c
    jr nc, .L_04_4718
    ld h, $ca
    ld a, [hl]
    cp a, $4e
    call z, SoundCutSfx
    cp a, $4f
    call z, SoundCutSfx
    inc h
    ld a, [hl]
    cp a, $4e
    call z, SoundCutSfx
    cp a, $4f
    call z, SoundCutSfx
.L_04_4718:
    rlc c
    jr nc, .L_04_472b
    ld h, $ca
    ld a, [hl]
    cp a, $5b
    call z, SoundCutSfx
    inc h
    ld a, [hl]
    cp a, $5b
    call z, SoundCutSfx
.L_04_472b:
    rlc c
    jr nc, .L_04_4737
    ld h, $cc
    ld a, [hl]
    cp a, $65
    call z, SoundCutSfx
.L_04_4737:
    ret
SoundFreqTable::  ; word per note index: the 11-bit pitch values (103 notes)
    INCBIN "assets/bank_04/4738_SoundFreqTable.bin"
SoundSfxMap::  ; first $80 bytes: effect id (L) to record index in SoundSfxRecords; the rest holds envelope scripts (unverified)
    INCBIN "assets/bank_04/4807_SoundSfxMap.bin"
SoundSongData::  ; song headers (12 bytes: tempo
    INCBIN "assets/bank_04/4a80_SoundSongData.bin"
SoundWavePointers::  ; 21 pointers to 16-byte wave patterns
    INCBIN "assets/bank_04/73e6_SoundWavePointers.bin"
SoundSfxRecords::  ; effect records
    INCBIN "assets/bank_04/7410_SoundSfxRecords.bin"
