; Sound effects off means all effects.
;
; Two script commands switch the sound effects on and off: the menu option SOUNDS
; (BACKGROUND SOUNDS in the English menu) uses them, and in the game a hero who is deaf
; for some time. In the original they set a flag that nothing looks at: the
; option only keeps the scripts of the background sounds from being started, all other
; effects go on.
;
; Here every voice gets a volume below 0 while effects are off. Both mixers take that as
; silence, see effects.s. The voices go on unheard, so an endless sound like rain is there
; again when effects are switched on. The music is not changed.
;
; Not the file of the CD version: its mixer has a flag for this.

SN_OFF		equ	$c0			; V_VOL+1 of a voice: bits 0-5 = volume

		org	at_effectswitch		; script commands $101 and $102 in the jump table
; original:
;		dc.w	effects_on-opcodes	; move.b #1,flag / rts
;		dc.w	effects_off-opcodes	; clr.b flag / rts
; new:
		dc.w	sn_on-opcodes
		dc.w	sn_off-opcodes

		org	at_scriptvolume		; script command, effect: its volume
; original:
;		bsr.w	script_value
; new:
		bsr.w	sn_volume

		ADDED

; Script commands. d0/a0 changed, as by the other commands.
sn_on:		lea	fx_voices+V_VOL+1(pc),a0
		moveq	#4-1,d0
.voice:		andi.b	#$ff-SN_OFF,(a0)
		lea	VOICE(a0),a0
		dbf	d0,.voice
		lea	sn_quiet(pc),a0
		clr.b	(a0)
		rts

sn_off:		lea	sn_quiet(pc),a0
		st	(a0)
		lea	fx_voices+V_VOL+1(pc),a0
		moveq	#4-1,d0
.voice:		ori.b	#SN_OFF,(a0)
		lea	VOICE(a0),a0
		dbf	d0,.voice
		rts

; Called from at_scriptvolume.
; out: d7 = volume 0-127, bit 7 set if effects are off. effects.s halves it with the
;      sign, which gives SN_OFF + volume / 2
sn_volume:	bsr.w	script_value
		move.b	sn_quiet(pc),d0
		beq.s	.on
		tas	d7
.on:		rts

sn_quiet:	dc.b	0			; $ff = effects are off
		even
