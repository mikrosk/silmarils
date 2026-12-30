; Sound effects off means all effects.
;
; Two script commands switch the sound effects on and off: the menu option SOUNDS uses
; them, and in the game a hero who cannot hear for some hours. In the original they
; set a flag that only the film speech looks at; all other effects go on. In the
; DOS version nothing of the effects is heard while they are off; the music goes on.
;
; Here the commands set a flag of the mixing code (fx_on in mixer.s; the original's
; mixer looks at it, too). While effects are off
; - an endless sound, like rain, stands still. It goes on when effects are switched on
;   again, and it can also be started meanwhile, so the background sounds are there again;
; - an effect that plays only some times is stopped, and none is started. It would
;   otherwise be heard hours later.
;
; No added code: two routines of the original that nothing calls make room for it.

SO_REP		equ	24			; voice: pieces to play, negative = endless
SO_VOICE	equ	32			; its length

		org	at_soundson		; script command: effects on
; original:
;		move.b	#1,sounds_on
; new:
		nop				; (keeps the relocated long in place)
		st	fx_on

		org	at_soundsoff		; script command: effects off
; original:
;		clr.b	sounds_on
; new:
		bra.w	so_off

		org	at_speechon		; start of a block of film speech
; original:
;		tst.b	sounds_on
; new:
		tst.b	fx_on

		org	at_effecttype		; script command: start an effect; a0 = sound
; original:
;		move.b	(a0),d1			; type of the sound: 1 or 2 can be played
;		cmp.b	#1,d1
;		beq.w	at_effecttype+$12
;		cmp.b	#2,d1
;		bne.w	at_effecttype+$4c
; new:
		bsr.w	so_start
		bne.s	at_effecttype+$4c
		bra.s	at_effecttype+$12

; In two pieces, because an address inside the program is allowed only where the original
; has one, and only in a piece of 16 bytes or less (see patch.py). The four bytes
; between them are an address of the original.
		org	free_routine		; unused code -> start of an effect
; original:
;		movem.l	d0/a0,-(sp)		; (nothing leads here)
;		clr.w	d0
;		move.b	free_byte,d0
;		lsl.w	#5,d0
;		movea.l	#$f2,a0
; new:
; in:  a0 = sound
; out: Z = start it; d1 changed
so_start:	mc68020
		tst.b	fx_on(pc)
		mc68000
		bne.s	so_type
		tst.w	fx_repeat
		bpl.s	so_no
		bra.s	so_type

		org	free_routine+$14
; original:
;		adda.w	d0,a0
;		move.l	a0,free_long
;		movea.l	#$4f2,a0
; new:
so_type:	move.b	(a0),d1
		subq.b	#1,d1
		lsr.b	#1,d1			; 0 for 1 and 2
		rts
so_no:		moveq	#1,d1
		rts

		org	free_places+$10		; unused code -> effects off
; original:
;		move.l	#free_value,$68		; (nothing leads here)
;		bsr.w	free_places+$3c
;		tst.w	d0
;		beq.w	free_places+$2e
;		lea	free_word,a0
;		clr.w	(a0)
;		rts
;		lea	game_data,a0
; new:
; out: d0/a0-a1 changed
so_off:		lea	fx_on(pc),a1
		clr.b	(a1)
		lea	fx_voices(pc),a1
		moveq	#4-1,d0
.voice:		tst.w	SO_REP(a1)
		ble.s	.next
		bsr.w	effect_stop
.next:		lea	SO_VOICE(a1),a1
		dbf	d0,.voice
		rts

		ADDED
