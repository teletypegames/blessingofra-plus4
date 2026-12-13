; -----------------------------------------------------------
; sound.asm - single-voice SFX driver on TED voice 2 (the one
; that can do noise): each effect is a waveform + start pitch
; + per-frame pitch slide + duration; the TED has no envelope,
; so the volume decays in software, a step every few frames
; -----------------------------------------------------------

!source "lib/acmelib/core/plus4/sfx1.asm"

; ---- effect tables:
; cursor, select, rotate, deny, win, lose, shot, hit ----
sfxn_lo:  !byte $a5, $1c, $69, $28, $1c, $7e, $b4, $8e
sfxn_hi:  !byte $03, $03, $02, $00, $03, $03, $03, $03
sfxslide: !byte $00, $0c, $fa, $00, $04, $f0, $fa, $f2
sfxwave:  !byte $20, $20, $60, $20, $20, $20, $20, $60
sfxdec:   !byte $01, $02, $02, $02, $05, $06, $01, $02
sfxdur:   !byte $04, $0a, $08, $0c, $28, $30, $03, $08

!source "lib/acmelib/core/plus4/sfx1_vars.asm"
