# Lane C2 - sound driver (bank 4) and talk (bank 5)

Method: read all of `src/bank_04.asm` and `src/bank_05.asm`, cross-read the callers (`xref.py`), decoded text with
`tools/rov2_text.py`, probed the sound entries (`probe.py 4:4003 --force`, `4:466d --force` with pokes). Rows: 92
routines/data in banks 4-5 plus 20 local labels (`names/proposed-c2.csv`, accepted by `merge_names.py` with 0 problems).
`rov1-matches.csv` says 5:`$440b` resembles rov1's `PlayMusicSaveRegs`: **false match** (it only has the same push/pop
shape; the call is `farcall L_00_09f8, 1`, a bank-1 object redraw). Named `TalkRefreshObject`.

## 1. Sound driver (bank 4)

Entry stubs (`4:4000`-`4:4015`, each `jp`): reset, play-if-idle, update, play (twice), stop-by-mask, fade-out,
set-music-flag. `PlaySound` (0:$0061) calls `4:$4003` with **L = sound id**. The VBlank/main loop (0:$05bd, 0:$0e9a)
calls the update stub `4:$4006` once a frame (`$ce02` makes extra ticks, see RAM).

**Sound ids.** L >= $80 is a song (index L-$80); below it an effect. `SoundPlay` (466d): song -> `SoundStartSong`
(A = index*12); effect -> `SoundSfxMap[L]` (4:4807, first $80 bytes) = record number, then `SoundStartSfx` reads the
9-byte record at `SoundSfxRecords + 9*n` (4:7410, 339 records). Ids $1c (random variation via `$ca53`) and $28
(not while $5b is playing) have special cases.

**Idle gate (probed).** `SoundPlayIfIdle` (the target of 4:$4003, hence of `PlaySound`/`sfx`) returns without doing
anything while a song is running (`SoundIsIdle` = all four channels point at the idle script `$4802/$4804`). Poking
$ca9e/$ca9f = a song script and calling 4:4003 changed nothing but the return address; calling 4:466d (the forced entry,
stubs 4009/4012) started the effect (wrote $cab1.., NR11). With no song running 4:4003 started song $83 (probe: the
duration table at $ca64, the three short durations at $ca61, four script pointers at $ca9e/$ca9f ... filled by
`SoundStartSong`). So in this game effects are dropped during music unless a forced call is used (bank 2 once, `l=$46`).

**Channels.** Four 256-byte pages: `$ca00` pulse 1, `$cb00` pulse 2, `$cc00` wave, `$cd00` noise. The driver indexes them
with D = page, E = offset. Per-channel offsets (all within `$90`-`$b5`):

| off | meaning |
|---|---|
| $90 | arpeggio rate (0 = slide mode); on carry of `$93` the arpeggio steps (`SoundArpeggioStep`) |
| $91 | slide counter / arpeggio index |
| $92,$93 | slide delta (16 bit, added to the pitch each tick) / arpeggio count and accumulator |
| $94,$95 | current pitch (16 bit); `SoundWriteFreq` shifts it right 5 for NRx3/NRx4 |
| $96,$97 | slide-script pointer (lo,hi) / arpeggio table pointer and base note |
| $98,$99 | the slide/arpeggio pointer restored at every new note (set by `SoundCmdSetSlide`) |
| $9a,$b4 | envelope-script pointer (lo,hi): records (duration, NRx2 value), $ff = relative jump (`SoundNextEnvelope`) |
| $9b,$b5 | the envelope pointer reloaded at each note (`SoundCmdSetEnvelope`) |
| $9c | envelope step counter |
| $9d | tick counter of the note (`SoundScriptTick`) |
| $9e,$9f | music script pointer (idle = `$4802`) |
| $a0 | NRx4 flags for the next write: bit 7 trigger, bit 6 length enable |
| $a1 | channel parameter: wave length (NR31) / noise NR43 low bits / duty |
| $a2 | script stack pointer (stack grows from $a5: frames of lo, hi, count) |
| $a3 | transposition added to the note number |
| $b1 | effect time left (0 none, $ff until cut) |
| $b2 | effect flags: bits 0-2 priority, bit 5 chain to the next record when finished |
| $b3 | effect record id (`$ca5f` is the one being started) |

Page-global bytes live in `$ca50`-`$ca5f` (see RAM). Songs: header at `SoundSongData + 12*n` = tempo T, three short
durations, four script pointers (pulse 1, pulse 2, wave, noise; the idle `$4802` pointer = unused channel). `SoundStartSong`
builds `$ca64..$ca83` = T, 2T ... 32T (duration table), copies the three short durations to `$ca61-$ca63`, and
sets each page's script pointer, tick counter 1, transposition `$f4` (-12), default slide pointer `$51f4`, default
envelope `$4877`.

**Script bytes** (`SoundScriptStep` at 414d): low 6 bits `$00`-`$3b` = note (index into `SoundFreqTable`, plus
transposition `$a3`; with `$90`/arpeggio set the pitch is taken differently), `$3c` = rest, `$3d`-`$3f` = command.
Bits 7,6 of a note select the duration: nonzero = one of `$ca61-$ca63`; 0 = next byte indexes the table at `$ca63` (so
byte 1 = T). Commands (`SoundCmdDispatch`, selector = bits 7,6 and bit 0 of the command byte): 0 extended (next byte:
1 wave (+ bit 7 = cycle waves), 2 param `$a1`, 3 NR11/NR21 write, 4 NR32, 5 arpeggio (3 bytes), 6 reset if `$c9b0`, 7
fade-out, else fade-in), 1 jump, 2 call, 3 return / loop end, 4 set envelope pointer, 5 set slide pointer, 6 loop start
(count), 7 transpose. Subroutines/loops use the per-channel stack through `SoundScriptPush`.

**Update** (`SoundUpdate`, 41cc): while `$ca50` is set (reset in progress) nothing happens. Otherwise each channel:
arpeggio step or slide step -> `SoundScriptTick` -> envelope countdown (`SoundNextEnvelope`) -> write NRx3/NRx4
(`SoundWriteFreq`; noise path at `.L_04_433a`). Then `SoundServiceQueue`, the fade-out and fade-in on NR50
(`$ca5a`/`$ca5c`: speed added to `$ca59`/`$ca5b`, each carry changes volume by $11; at volume 0 the fade-out resets
the driver), then each channel's effect timer `$b1` (at expiry the channel is silenced and, when bit 5 of `$b2` is
set, the next record `$b3+1` starts), and the wave-channel effect wave cycling (`$ca54`-`$ca58`).

**Effects.** `SoundStartSfx` compares the new record's priority (bits 0-2 of its first byte) against `$b2 & 7` of the
channel; a lower priority loses (the ids $26 $29 $2a $30 $3b are then queued by `SoundQueueSfx` in a 16-entry ring at
`$cb70`, `$ca51` write / `$ca52` read). A record whose bit 6 is set is followed by another 9-byte record (one effect on
several channels). Bit 7 of the first byte = wave-channel record (loads a wave, `$ca54`-`$ca58` cycling data).
`SoundStopSfxByMask` (L mask; callers in bank 1 pass `$10`, `$20`, `$00`...) cuts the looping effects `$4d` (noise),
`$4e/$4f` and `$5b` (pulses), `$65` (wave).

**Fades.** `SoundFadeOutIfPlaying` (stub 400f, used by cutscene/screen code) sets `$ca5a = 5` when a song plays.

## 2. Talk (bank 5)

Bank 2 starts a talk (`farcall L_05_4000`, `$c9ba` = speaker + 1 of the current player, bit 7 = box open) and resumes
a paused one with `L_05_4003` (HL = saved pointer from `$c9bc/$c9bd`, player 2 `$c9be/$c9bf`). `$ce01` is the player
(0 = player 1 draws and plays sound, 1 = player 2: `TalkSelectPlayer` sets bit 7 of L so every `$d6xx` access reads the
second copy at `+$80`, and the drawers do nothing).

- `TalkRunSpeaker` (402b): HL = `TalkDictionary`; scan blocks for id = `[$c9ba]-1` (blocks end with `$ff`, the
  list with a second `$ff`); draw the name (`TalkDrawSpeakerName` into the box title at `$9c75`), wait (0:`$0336`), skip
  to the record for `wCurArea` or `$01`, then `TalkInterpret`. `TalkRunScript` (4032) skips the lookup (C = $ff).
- `TalkInterpret` (407a): reads text: `$01`-`$45` characters into the buffer at `$d400` (DE), `$46`-`$ec` phrase n (HL
  pushed, B counts nesting; the phrase dictionary is walked by skipping zero-ended strings), `$00` ends a branch/phrase
  (at top level `TalkEnd` or, if the buffer is not empty, `TalkDrawBuffer`), `$ed`-`$ff` commands. Commands
  (names are the `.cmd...` locals): `$fd`/`$fc` flag set/clear (`TalkFlagAddress`: flag n is bit (n-1)&7 of byte
  `$d638+(n-1)/8`, the mask is returned in A), `$fb` flag test into `$ce00`, `$fa`/`$f9` then/else (skip the branch with
  `TalkSkipBranch`), `$f8` random bit, `$f7` has item (inventory `$d600`-`$d610` + equipment `$d616`-`$d618`), `$f6`
  coins >= (coins are BCD at `$d632`), `$f5` pay, `$f3` add (cap 99), `$f4` give item (`TalkGiveItemLoop`: 17 slots,
  count at +$20, `$d616` keeps the best of items `$29`-`$2c`), `$f2` take item, `$f1` if speaker at (x,y),
  `$f0`/`$ef` menus (draw the options at `$9dcf`, pause), `$ee` run a trigger (0:`$0626` -> 0:`$1f1e`, FORMATS 3),
  `$ed` actions: see below. Two-digit arguments are read by `TalkReadBcd` (each byte is digit+1).
- **`$ed n`** (`TalkCmdAction`): n >= `$10` plays sound n+`$70` via `PlaySound`; 1 jumps to `EntryTable` = `Start`
  (restart; Lord British's "Quit for now"); 2 skips the next byte; 3/4/5 raise a stat (+3 BCD at `$d613+n-3`, and +8
  on the pair `$d633/$d634` or `$d635/$d636`; 5 adds `$33` to `$d637`; the rune texts say 3 strength, 4 intelligence,
  5 speed); 6 page break (`TalkPause`: save HL as resume pointer, draw, return to bank 2 until the player presses a
  key); 7/8/9 set/clear/test bit 0 of the speaker object's `$ceXX`; `$0a` writes the 2-digit value to the object's `$c4XX`
  (Horance's `[do 0a]B3`); `$0b` silences all sound; `$0c` `$d635 = $d636`; `$0d` `$ce00 = ($d63a == $ff)`
  (Lord British's "vanquished the Black Knight" test).
- `TalkFindSpeakerObject` (43f3): objects are matched through `$cdXX` = type+1; the list starts at `$cde0`. `$f1`
  compares `[$c1XX]>>1` and `[$c2XX]>>1` with the arguments (cells of 16 px).
- **Escort hook** (`TalkEscortHook` 44ca): when a flag in the first flag byte (`$d638`, flags 1-8) is set and `$c5e2`
  bit 1 is clear, the speaker's object (matched among `$c5e3`+ with bit 1 set) is redrawn, cleared and its 16
  page bytes are copied to slot `$e2`. This fits the rescued lords starting to follow the Avatar (unverified in play).
- **Pause**: `TalkPause` stores HL in `$c9bc/$c9bd` and sets bit 7 of the speaker byte, then draws; bank 2
  (`L_02_5944`, `L_02_59ef`) resumes with `L_05_4003`.
- **Drawing**: `TalkDrawBuffer` (4592) draws `$d400` at `$9cef` (box text rows), wrapping words at 17 columns, 32 per
  row; `TalkDrawChar` maps a text code to a tile (code-1, then +`$dc` for codes below `$0d`), `TalkPutTile` waits for LY
  `$91`-`$99` (VBlank) and stores it. The speaker title (`TalkDrawSpeakerName`) breaks onto a second line at a space
  after 3 letters; in area `$af` six speakers (names Brian, Raymond, Marc, Alan, Scott, Martin, stored text code minus
  1 at 5:`$45f1`, decoded by hand) use those instead (likely the Origin developers; unverified who).

## 3. RAM proposals

```
DEF wSoundBusy EQU $ca50        ; nonzero while SoundReset runs: SoundUpdate does nothing (set $ff at the start, cleared at the end)
DEF wSfxQueueWrite EQU $ca51    ; ring buffer write index into $cb70 (2 bytes per entry, wraps at $20)
DEF wSfxQueueRead EQU $ca52     ; read index
DEF wSoundFadeOutAcc EQU $ca59  ; accumulator of the fade-out speed
DEF wSoundFadeOutSpeed EQU $ca5a ; fade-out speed (0 = none); at the end SoundReset
DEF wSoundFadeInAcc EQU $ca5b
DEF wSoundFadeInSpeed EQU $ca5c ; fade-in speed
DEF wSoundWaveIndex EQU $ca5d   ; current wave pattern (bit 7 of the script argument = cycling)
DEF wSoundWaveCycle EQU $ca5e   ; bit 7: cycle the wave on each note of the wave channel
DEF wSoundCurSfx EQU $ca5f      ; id of the effect being started
DEF wSoundDurations EQU $ca60   ; $ca61-$ca63 the three short durations, $ca64-$ca83 = tempo*1..32
DEF wSoundQueue EQU $cb70       ; 16 entries (channel page, effect id)
DEF wSoundChannels EQU $ca00    ; four pages: $ca pulse 1, $cb pulse 2, $cc wave, $cd noise (offsets $90-$b5, section 1)
DEF wTalkPlayer EQU $ce01       ; 0 = player 1, nonzero = player 2 (talk draws only for player 1)
DEF wTalkTest EQU $ce00         ; result of the last talk test ($fb $f7 $f6 $f1 $f8 ...); nonzero = true
DEF wTalkSpeaker EQU $c9ba      ; speaker (actor type+1) of player 1, player 2 at $c9bb; bit 7 = box open
DEF wTalkResume EQU $c9bc       ; saved text pointer of player 1 ($c9bc/$c9bd), player 2 $c9be/$c9bf (0 = none)
DEF wTalkBuffer EQU $d400       ; zero-ended text being assembled (phrases expanded) before TalkDrawBuffer
DEF wInventory EQU $d600        ; 17 item ids, counts (BCD) at +$20; equipment $d616-$d618; coins $d632 (BCD); flags $d638-$d63f; player 2 +$80
```

(Only the `$ca5x`, talk and inventory names above passed the two-uses rule; `$d633`-`$d637`, `$d63a` stay numbers: their meaning
is guessed from texts only.) `$ce02`: extra sound ticks pending (read by 0:`$05b6/$05bd/$0e9a`, written by 2:`$4049` and
`SoundReset`): not proposed, belongs to c1/c4.

## 4. Left unnamed / not done

- Local labels of `SoundUpdate`, `SoundStartSfx` (the wave-record half of 4:`$4494`-`$44c1`), `SoundStartSong` stay
  numbered; only commands inside `SoundCmdExtended` and the talk interpreter got local names.
- `$ed 0c` and the `$d633`-`$d637` pairs (current/max values?) are not named: the code is read but the in-game meaning
  (health, magic, speed) was not probed.
- The record layout of `SoundSfxRecords` is understood only for the first bytes (flags/priority, duration, channel in the
  low bits of byte 2, envelope pointer); the rest was not decoded. `SoundSfxMap`'s tail (after `$80` bytes) looks like envelope
  scripts; unverified.

## 5. Open questions for the integrator

- Why effects are ignored during music (`SoundPlayIfIdle`): intended (the game plays effects only between songs) or a
  limitation; the forced entry exists (`SoundPlay`, stubs 4009/4012) but is used once (2:`$5119`/`$4012`).
- Cross-lane: `L_00_0336` (wait until the screen update/scroll state is idle), `L_00_03b6` (OR A into `hFF9A`, a HUD
  dirty mask: 1 = coins, 2 = stats), `L_00_0626` (run trigger B: bank 1 `L_00_1f1e`), `L_00_0540`/`L_00_0566` (remove an object),
  `L_00_09dc` (count at +$20 += 1 BCD), `L_00_09f8` (object redraw via bank 1) are all bank-0 helpers the talk uses: the c1 lane
  should name them; I did not propose them.
