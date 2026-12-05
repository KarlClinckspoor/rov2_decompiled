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
