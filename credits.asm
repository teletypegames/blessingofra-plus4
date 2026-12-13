; -----------------------------------------------------------
; credits.asm - the same crew as rabbitc64, but a new look:
; rainbow bars scrolling along the top and bottom edges in
; opposite directions, a rainbow sweep across the big
; CREDITS, each crew line in its own fixed color and the
; ai warning pulsing grey-white (no scroller, no parade)
; -----------------------------------------------------------

TTG_CREDITS_INK0   = YELLOW
TTG_CREDITS_INK1   = LGREEN
TTG_CREDITS_INK2   = CYAN
TTG_CREDITS_INK3   = LRED
TTG_CREDITS_PROMPT = YELLOW
!macro ttg_credits_next {
    +fadeto menu_init    ; back to the menu
}

!source "lib/acmelib/ttg/screens/credits.asm"

; ---- tables ----
pulsetbl:                ; grey-white pulse (8 entries, cyclic)
    !byte $21, $41, $51, $71, $71, $51, $41, $21

raintbl:                 ; rainbow ramp
    !byte $32, $48, $67, $45, $53, $5d, $44, $52

; ---- the crew (content ported from rabbitc64) ----
txt_crew0: !scr "mr.zero - tasnadi zsolt"
txt_crew0e:
txt_crew1: !scr "mr.one - tari balazs"
txt_crew1e:
txt_crew2: !scr "mr.two - timar zoltan"
txt_crew2e:
txt_crew3: !scr "mr.three - mezo bela"
txt_crew3e:
txt_ai1:   !scr "warning: this game was"
txt_ai1e:
txt_ai2:   !scr "written by an ai"
txt_ai2e:

; ---- credits variables ----
barphase:  !byte 0       ; edge bar scroll offset
