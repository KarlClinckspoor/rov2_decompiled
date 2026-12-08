; RAM variables, named from their use (see docs/FORMATS.md §4).
DEF wFarCallStub    EQU $c220   ; jp nnnn, patched by FarCall
DEF wCurArea        EQU $c20b   ; the current area ($00-$b7)
DEF wPrevArea       EQU $c20c   ; the area before it
DEF wEntryCount     EQU $c20d   ; number of entries at wEntries
DEF wEntries        EQU $c300   ; the area's 3-byte entries (warps and others)
DEF wMap            EQU $d000   ; the current area: up to 32 x 32 cells, row-major, stride = width
DEF wPrevMap        EQU $d900   ; the previous area's map
DEF hHeld           EQU $ff8c   ; buttons held
DEF hPressed        EQU $ff8d   ; buttons newly pressed
DEF hCurBank        EQU $ff8e   ; the mapped ROM bank, kept by rst $08
DEF hAreaFlags      EQU $ff97   ; the area record's flags byte

; Naming lane C1 (bank-0 core; names/notes-c1.md)
DEF wMetatileKeys   EQU $c128 ; 40 bytes: cell value per VRAM metatile slot, $ff free ($c228 variants)
DEF wSpriteKeys     EQU $c180 ; 47 bytes: sprite number per OBJ tile slot, $ff free ($c480 ages)
DEF wMetatileCount  EQU $c200 ; metatile loads queued (list at $c100+n)
DEF wMetatileVariant EQU $c202 ; variant part of the metatile cache key
DEF wMapHeight      EQU $c205 ; map height in cells
DEF wOutsideCell    EQU $c206 ; cell value drawn outside the map (area record byte 1)
DEF wMapLastPage    EQU $c207 ; last page of wMap in use ($d0-$d3)
DEF wSpriteLoadCount EQU $c227 ; sprite tile loads queued (list at $c27f+n)
DEF wTriggerFired   EQU $c700 ; 2 x 16 trigger values recently fired (per player), 16-tick timers at +$10 (FORMATS 3)
DEF wMissiles       EQU $d7c3 ; 10-byte missile records (see FindFreeMissile)
DEF hScrollStepY    EQU $ff8f ; pending scroll step in half-cells (dy), consumed by DrawScrollEdges
DEF hScrollStepX    EQU $ff90 ; pending scroll step (dx)
DEF hOamDmaPending  EQU $ff92 ; non-zero: VBlank runs the OAM DMA routine at $ff80
DEF hLinked         EQU $ff93 ; non-zero: two-player link game (bank 2 init stores it)
DEF hVBlankWork     EQU $ff9a ; bits requested with RequestVBlankUpdate (0 digits, 1 bars, 2 write list, 3/4 item icons)
DEF hScrollY        EQU $ff9b ; SCY, copied to rSCY by the VBlank handler
DEF hScrollX        EQU $ff9c ; SCX, copied to rSCX
DEF hRandom         EQU $ff9f ; 4 bytes, the NextRandom state ($ff9f-$ffa2)
DEF hFrameCount     EQU $ffa6 ; incremented every VBlank
DEF hFrameTick      EQU $ffa7 ; incremented every VBlank, cleared by IdleLoop
DEF hFrameRandom    EQU $ffa9 ; a random byte drawn once per frame (EndFrame)
DEF hCurObject      EQU $ffab ; slot of the object being stepped / triggering
DEF hMapWidthHalf   EQU $ffae ; map width in half-cells: $20 (16 cells) or $40 (32); bit 6 set = 32 wide
DEF hBgQueueRead    EQU $ffb0 ; BG cell queue read pointer (queue at $dd00, 3-byte records)
DEF hBgQueueWrite   EQU $ffb1 ; BG cell queue write pointer

; Naming lane C2 (sound driver and talk; names/notes-c2.md)
DEF wTalkSpeaker    EQU $c9ba ; speaker (actor type+1) of player 1, player 2 at $c9bb; bit 7 = box open
DEF wTalkResume     EQU $c9bc ; saved text pointer of player 1 ($c9bc/$c9bd), player 2 $c9be/$c9bf (0 = none)
DEF wSoundChannels  EQU $ca00 ; four pages: $ca pulse 1, $cb pulse 2, $cc wave, $cd noise (offsets $90-$b5)
DEF wSoundBusy      EQU $ca50 ; nonzero while SoundReset runs: SoundUpdate does nothing
DEF wSfxQueueWrite  EQU $ca51 ; ring buffer write index into wSoundQueue (2 bytes per entry, wraps at $20)
DEF wSfxQueueRead   EQU $ca52 ; read index
DEF wSoundFadeOutAcc EQU $ca59 ; accumulator of the fade-out speed
DEF wSoundFadeOutSpeed EQU $ca5a ; fade-out speed (0 = none)
DEF wSoundFadeInAcc EQU $ca5b ; accumulator of the fade-in speed
DEF wSoundFadeInSpeed EQU $ca5c ; fade-in speed
DEF wSoundWaveIndex EQU $ca5d ; current wave pattern (bit 7 of the script argument = cycling)
DEF wSoundWaveCycle EQU $ca5e ; bit 7: cycle the wave on each note of the wave channel
DEF wSoundCurSfx    EQU $ca5f ; id of the effect being started
DEF wSoundDurations EQU $ca60 ; $ca61-$ca63 the three short durations, $ca64-$ca83 = tempo*1..32
DEF wSoundQueue     EQU $cb70 ; 16 entries (channel page, effect id)
DEF wTalkTest       EQU $ce00 ; result of the last talk test; nonzero = true
DEF wTalkPlayer     EQU $ce01 ; 0 = player 1, nonzero = player 2
DEF wTalkBuffer     EQU $d400 ; zero-ended text being assembled (phrases expanded) before TalkDrawBuffer
DEF wInventory      EQU $d600 ; 17 item ids, counts (BCD) at +$20; equipment $d616-$d618; coins $d632; flags $d638-$d63f; player 2 +$80

; Naming lane C3 (actors, items and events in bank 1; names/notes-c3.md)
DEF wPriceTags      EQU $c1b0 ; kind-2 price tags: (price index, wMap address lo, hi) triples
DEF wFoundFloorCell EQU $c256 ; cell value picked by FindFloorCellNear (chest replacement) and kept by MakeItem
DEF wTriggerCell    EQU $c25a ; word, hi at $c25a and lo at $c25b: wMap address of the cell that fired the trigger / event find
DEF wActorPhase     EQU $c264 ; 0-2: which third of the object slots UpdateActors visits this frame
DEF wTargetRange    EQU $c26c ; maximum distance in half-cells for the actor target searches, set by a behaviour
DEF wTimerPhase     EQU $c26f ; which of the eight timers UpdateEventTimers steps this frame
DEF wItemCells      EQU $c4b0 ; 16 item slots: the item's cell value ($20 + byte 2), $ff = free; $c5b0 the cell under it, $c6b0 field
DEF wEventTimers    EQU $c740 ; eight game-event timers stepped by UpdateEventTimers ($c746/$c747: 16-bit)
DEF wSwitchBits     EQU $c748 ; switches 0-7 of the area (kind-2 actions $10-$1f); a set bit stops game-event timer n
DEF wCellCountdown  EQU $c74b ; countdown started by BumpCell; UpdateEventTimers animates cells and fires game event $fa at 0
DEF wEntryIndex     EQU $c92b ; index of the entry MakeEntry is making
DEF wCooldownList   EQU $c930 ; 16 x (slot, timer): actors that just attacked
DEF wShakeStep      EQU $c9b9 ; screen shake step (0 = none), index into the table at 1:$41a4
DEF wMarkedPos      EQU $cf07 ; x, y in half-cells set by kind-2 action $2a ($80,$80 = none); read by behaviour 40
DEF wAmbientSounds  EQU $cf30 ; bits of the looping ambient effects playing ($cf31 this frame, $cf32 last frame, $cf33 count)
DEF wActorRng       EQU $cf40 ; running sum of hFrameRandom, updated by RunActorBehavior; bits gate attacks
DEF wActorAggression EQU $cf42 ; mask of the wActorRng bits ActorCannotAttack checks (0 = always may attack); doubles + 1 on a death, halves every 3rd area load down to wDifficulty (notes-c4)
DEF wBlockedCell    EQU $cf4d ; the cell value IsBlocked found in front of the mover
DEF wHiddenRoomCells EQU $d700 ; 128 bytes: 1 bit per wMap cell (32 wide); set = room not entered yet, drawn as wOutsideCell (BuildRoomBitmap, FloodClearRoom)
DEF hActorMoveVector EQU $ffad ; the vector ActorTryMove last tried

; Naming lane C4 (banks 2, 3, 6: screens, save, areas, cutscenes; names/notes-c4.md)
DEF wInvCursor1     EQU $c250 ; player 1 inventory cursor (slot 0-17; bit 7 = a button was seen); player 2 at $c255
DEF wPanelFlags     EQU $c252 ; bit 0/1 inventory open (p1/p2), 5/4 scene on, 7/6 talk panel waits for a button
DEF wVisibleMetatiles EQU $c261 ; distinct metatile cache slots used by the 10 x 10 visible cells (CountVisibleMetatiles)
DEF wRoomChanged    EQU $c26e ; 1 when FloodClearRoom cleared a bit
DEF wActorTable     EQU $c950 ; 26 x (x, y, type): the overworld actors' persistent state (copy saved at $d660)
DEF wMapRequest     EQU $cf05 ; $e0 + player: UpdateEmitters shows the area map (scene 2) for that player
DEF wScenesEnabled  EQU $cf35 ; 0 until play starts; scenes and cutscenes in LoadArea need it
DEF wSaveArea       EQU $d612 ; the saved area (player 1; +$80 player 2)
DEF wBItem          EQU $d617 ; item equipped as the B item (inventory index), $d618 the A item
DEF wChampion       EQU $d619 ; 0-3 champion card (card order to champion not checked); $0b test kit
DEF wScore          EQU $d61a ; 3 BCD bytes, low byte at $d61c
DEF wInitials       EQU $d61d ; 3 bytes, 0-25 = A-Z, 26 = blank
DEF wStoryPending   EQU $d63c ; bits 6..1: cutscenes 0-5 not yet played (starts $7f; CheckStoryProgress)
DEF wDifficulty     EQU $d63d ; 3 Easy, 1 Medium, 0 Hard
DEF wSavedPos       EQU $d63e ; x, y of the saved position (half-cells)
; Naming lane C6 (leftovers; names/notes-c6.md)
DEF wMetatileKeep   EQU $c150 ; 40 bytes, one per metatile slot: 0 = free to reuse, non-zero = in use ($7f)

; Naming lane C5 (bank-0 game logic; names/notes-c5.md)
DEF wPlayerFacing   EQU $c266 ; last move vector of player 1, player 2 at $c267
DEF wAttackPose     EQU $c269 ; attack-pose timers (player 1, player 2 at $c26a): set to 32 by ShowAttackPose
DEF wHitFlashList   EQU $c900 ; 16 x (object slot, timer): objects flashing after a hit
DEF wItemCooldowns  EQU $c927 ; 4 bytes: use cooldown per item slot (p1 B, p1 A, p2 B, p2 A), set to 20 by EndItemUse
DEF wWarpGrace      EQU $c9b2 ; 2 bytes (per player): steps left where warps are ignored (LoadArea sets 5)
DEF wLiveMissile    EQU $c9e0 ; missile record player 1's B item has in flight ($cae0 the A item; +1 player 2)
DEF wSoundExtraTicks EQU $ce02 ; bit 7: a foreground loop runs the sound updates itself; low 7 bits: extra ticks owed
DEF wContactSlot    EQU $ce0f ; object a contact wants handled (HandleWhirlpool)
DEF wMaxHealth      EQU $d634 ; maximum hit points of player 1 (current in $cce0; player 2 $cce1 / $d6b4)
DEF wMagic          EQU $d635 ; current magic of player 1 (player 2 +$80)
DEF wMaxMagic       EQU $d636 ; maximum magic of player 1
DEF hDamage         EQU $ffa3 ; damage handed to DamageObject
DEF wVisitedAreas   EQU $d640 ; 32 bytes, one bit per area (area >> 3, bit 7 - area & 7); $d6c0 is player 2's copy and also where SaveGame keeps the high scores (10 x 6 bytes): not resolved
