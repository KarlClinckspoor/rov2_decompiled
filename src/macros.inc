; Macros for the rst helpers that take inline operands (see tools/gb_dis.py).

; Far call: rst $10 (FarCall, 0:$02e3) reads the target and its bank from the 3 bytes after the rst, maps the bank,
; calls the target through the WRAM stub wFarCallStub and maps the caller's bank again on return.
; `farcall Label` uses the label's own bank; `farcall Label, N` names the bank (for targets in bank 0).
MACRO farcall
    rst $10
    dw \1
    IF _NARG > 1
        db \2
    ELSE
        db BANK(\1)
    ENDC
ENDM

; rst $18 (PlaySound, 0:$0061): the byte after the rst goes to bank 4's second entry (4:$4003) in L.
; Most likely a sound effect number; the name is a guess until the sound driver is read.
MACRO sfx
    rst $18
    db \1
ENDM

; rst $20 (0:$0082): the same call, made only when the object at DE is near the player (by $c1e0 / $c2e0).
MACRO sfx_near
    rst $20
    db \1
ENDM
