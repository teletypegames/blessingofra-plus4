; -----------------------------------------------------------
; common.asm - routines shared by the states: screen drawing,
; text printing, big block font, input and the RNG
; -----------------------------------------------------------

ACMELIB_CLS_POST = 1
!macro acmelib_cls_post {
    stx ncells           ; no actors left to lift off the new screen
}
!source "lib/acmelib/core/common/cls.asm"

!source "lib/acmelib/core/common/print.asm"

!source "lib/acmelib/core/common/row_ptr.asm"

; read joystick port 2 merged with w/a/s/d + space (the runner),
; active-high bits in A and joyb
read_joy:
    lda #$ff             ; no keyboard column: the stick alone
    sta KBD_COLS
    lda #$fd             ; strobe: joystick 2
    sta TED_KBD
    lda TED_KBD
    jsr joy_bits
    sta joyb
    lda #$fd             ; keyboard column 1: w / a / s
    jsr key_col
    and #$02             ; 'w' = up: row bit 1
    bne rj_now
    lda joyb
    ora #JOY_UP
    sta joyb
rj_now:
    lda keyrow
    and #$04             ; 'a' = left: row bit 2
    bne rj_noa
    lda joyb
    ora #JOY_LEFT
    sta joyb
rj_noa:
    lda keyrow
    and #$20             ; 's' = down: row bit 5
    bne rj_nos
    lda joyb
    ora #JOY_DOWN
    sta joyb
rj_nos:
    lda #$fb             ; 'd' = right: keyboard column 2, row bit 2
    jsr key_col
    and #$04
    bne rj_nod
    lda joyb
    ora #JOY_RIGHT
    sta joyb
rj_nod:
    lda #$7f             ; space = fire: keyboard column 7, row bit 4
    jsr key_col
    and #$10
    bne rj_nosp
    lda joyb
    ora #JOY_FIRE
    sta joyb
rj_nosp:
    lda #$ff
    sta KBD_COLS
    lda joyb
    rts

; read joystick port 1 merged with i/j/k/l + return (the wall
; spinner), active-high bits in A and joyb2
read_joy2:
    lda #$ff
    sta KBD_COLS
    lda #$fb             ; strobe: joystick 1
    sta TED_KBD
    lda TED_KBD
    jsr joy_bits
    sta joyb2
    lda #$ef             ; keyboard column 4: i / j / k
    jsr key_col
    and #$02             ; 'i' = up: row bit 1
    bne rk_noi
    lda joyb2
    ora #JOY_UP
    sta joyb2
rk_noi:
    lda keyrow
    and #$04             ; 'j' = left: row bit 2
    bne rk_noj
    lda joyb2
    ora #JOY_LEFT
    sta joyb2
rk_noj:
    lda keyrow
    and #$20             ; 'k' = down: row bit 5
    bne rk_nok
    lda joyb2
    ora #JOY_DOWN
    sta joyb2
rk_nok:
    lda #$df             ; 'l' = right: keyboard column 5, row bit 2
    jsr key_col
    and #$04
    bne rk_nol
    lda joyb2
    ora #JOY_RIGHT
    sta joyb2
rk_nol:
    lda #$fe             ; return = fire: keyboard column 0, row bit 1
    jsr key_col
    and #$02
    bne rk_noret
    lda joyb2
    ora #JOY_FIRE
    sta joyb2
rk_noret:
    lda #$ff
    sta KBD_COLS
    lda joyb2
    rts

; ---- strobe keyboard column A (0 = selected) with both
; joysticks deselected; the rows come back in A and keyrow,
; active low ----
key_col:
    sta KBD_COLS
    lda #$ff
    sta TED_KBD
    lda TED_KBD
    sta keyrow
    rts

; ---- the raw joystick latch in A -> active-high direction
; bits + JOY_FIRE; only the picked port is latched, so either
; fire line counts ----
joy_bits:
    sta keyrow
    eor #$ff
    and #$0f
    sta jtmp
    lda keyrow
    and #$c0
    cmp #$c0
    beq jb_nofire
    lda jtmp
    ora #JOY_FIRE
    rts
jb_nofire:
    lda jtmp
    rts

; fire held on either side? (stick fire, space or return)
; returns A != 0 when pressed
start_pressed:
    jsr read_joy
    and #JOY_FIRE
    bne sp_done
    jsr read_joy2
    and #JOY_FIRE
sp_done:
    rts

!source "lib/acmelib/core/common/start_edge.asm"

RAND_STIR = TED_T1LO     ; the free-running TED timer stirs the LFSR
!source "lib/acmelib/core/common/rand8.asm"

ACMELIB_BIG_ROWPTR = 1   ; the row pointers through row_ptr
!source "lib/acmelib/core/common/big.asm"

!source "lib/acmelib/core/common/mul40.asm"

; 3x5 block font for the big titles (5 bytes per glyph,
; low 3 bits used, MSB side = left)
bigglyphs:
    !byte 0, 0, 0, 0, 0          ;  0 space
    !byte 2, 5, 7, 5, 5          ;  1 A
    !byte 3, 4, 4, 4, 3          ;  2 C
    !byte 6, 5, 5, 5, 6          ;  3 D
    !byte 7, 4, 6, 4, 7          ;  4 E
    !byte 7, 4, 6, 4, 4          ;  5 F
    !byte 7, 2, 2, 2, 7          ;  6 I
    !byte 4, 4, 4, 4, 7          ;  7 L
    !byte 5, 7, 7, 5, 5          ;  8 M
    !byte 6, 5, 5, 5, 5          ;  9 N
    !byte 7, 5, 5, 5, 7          ; 10 O
    !byte 6, 5, 6, 4, 4          ; 11 P
    !byte 6, 5, 6, 5, 5          ; 12 R
    !byte 3, 4, 2, 1, 6          ; 13 S
    !byte 7, 2, 2, 2, 2          ; 14 T
    !byte 5, 5, 2, 2, 2          ; 15 Y
    !byte 3, 4, 5, 5, 7          ; 16 G
    !byte 6, 5, 6, 5, 6          ; 17 B
    !byte 5, 5, 5, 5, 2          ; 18 V
    !byte 5, 5, 7, 5, 5          ; 19 H
    !byte 5, 5, 5, 5, 7          ; 20 U
    !byte 5, 5, 7, 7, 5          ; 21 W

bigmap:                  ; screen code (a=1..z=26) -> glyph index
    !byte  0             ; (unused)
    !byte  1, 17,  2,  3,  4,  5, 16, 19,  6,  0   ; a-j
    !byte  0,  7,  8,  9, 10, 11,  0, 12, 13, 14   ; k-t
    !byte 20, 18, 21,  0, 15,  0                   ; u-z

!source "lib/acmelib/core/common/wash.asm"

wtrows: !byte 1, 2, 3, 4, 5, 7, 8, 9, 10, 11

; ---- shared texts (screen codes) ----
; the title is split so the two lines can be placed apart
txt_t1:      !scr "blessing"
txt_t2:      !scr "of ra"
txt_ttgname: !scr "teletype games"
txt_presents:!scr "presents"
txt_return:  !scr "fire = return"
txt_blank:   !fill 16, $20

washtbl:                 ; gold glow ramp (16 entries, cyclic):
    !byte $29, $38, $48, $58, $57, $67, $77, $71   ; brown up
    !byte $71, $77, $67, $57, $58, $48, $38, $29   ; through
                                                   ; gold to white

; ---- shared variables ----
framectr:  !byte 0       ; frame counter, incremented by the main loop
washphase: !byte 0       ; gold wash offset on the big letters
seed:      !byte $a7     ; rand8 LFSR state
fheld:     !byte 0       ; fire/space edge detection state
joyb:      !byte 0       ; player 1 input bits from read_joy
joyb2:     !byte 0       ; player 2 input bits from read_joy2
keyrow:    !byte 0       ; the last latched keyboard rows
jtmp:      !byte 0       ; joy_bits scratch
prow:      !byte 0       ; print_text: row, column, color, length
pcol:      !byte 0
pcolor:    !byte 0
plen:      !byte 0
bigrow:    !byte 0       ; draw_big: row, column, color, length
bigcol:    !byte 0
bigcolor:  !byte 0
biglen:    !byte 0
bigi:      !byte 0       ; draw_big internals
glyphbase: !byte 0
charx:     !byte 0
rowidx:    !byte 0
bitcnt:    !byte 0
curbits:   !byte 0
rtmp:      !byte 0       ; scratch
rtmp2:     !byte 0
