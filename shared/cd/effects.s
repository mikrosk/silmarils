; Sound effects at the volume the scripts ask for.
;
; The script command that starts an effect has a volume, 0 to 127. The original
; notes it, but gives every voice the constant 63, and its mixer does not look
; at the volume of an effect at all: all effects play at full volume, also those that
; the scripts want quiet or fade in and out by starting them again and again with
; another volume. The DOS version of the game uses it.
;
; Here a voice gets volume / 2, that is 0 to 63 (0 for a negative number), and both
; mixers play it with (that + 1) / 64, the same rule as for the music. 127 is the
; full volume as before. Film speech has its own mark in the same byte, 127, and
; always plays at full volume. This file changes the original's mixer, which plays
; below a 68040; the other one is in mixer.s.
;
; No added code. The original's mixer takes the samples of an effect from its volume
; table, as those of the music (row 0-63 = volume 1-64). Each of the two loops is two
; bytes longer for that and begins two bytes earlier.

; ---- the script command. a3 = channel: volume at 3, priority at 4. d3 is saved by the
; routine and not used in between.
		org	at_startvolume		; start of an effect
; original:
;		move.b	4(a3),fx_priority	; (nothing reads it)
; new:
		move.b	3(a3),d3
		bpl.s	.positive
		moveq	#0,d3
.positive:

		org	at_startvolume+$5e	; the volume of the voice
; original:
;		move.b	#63,fx_volume
; new:
		lsr.b	#1,d3
		move.b	d3,fx_volume

; ---- the original's mixer, see original/mixer.s. a1 = voice: volume in the byte at 11;
; a5 = volume table. d2 = row * 256 + sample; d1, a3 and a4 are not used in these loops.
		mc68020

		org	at_effectfirst		; first voice of a side
; original:
;		move.w	8(a1),d2
;		movea.l	12(a1),a3
; new:
		move.w	11(a1),d2		; volume * 256
		andi.w	#$3f00,d2		; speech: 63, too

		org	at_effectfirst+$2a
; original:
;		move.w	buffer_count,d7
;		sub.w	d4,d6
;		subx.l	d5,d0
;		bcs.s	at_effectfirst+$5e
;		move.b	(a0,d0.l),d2
;		ext.w	d2
;		asl.w	#6,d2
;		move.w	d2,(a2)+
;		addq.w	#2,a2
;		dbf	d7,at_effectfirst+$30
; new:
		move.w	buffer_count(pc),d7
.first:		sub.w	d4,d6
		subx.l	d5,d0
		bcs.s	at_effectfirst+$5e
		move.b	(a0,d0.l),d2
		move.w	(a5,d2.w*2),d1
		asl.w	#6,d1
		move.w	d1,(a2)+
		addq.w	#2,a2
		dbf	d7,.first

		org	at_effectfirst+$6e	; next piece: back into the loop
; original:
;		bpl.s	at_effectfirst+$36
; new:
		bpl.s	at_effectfirst+$34

		org	at_effectfirst+$74
; original:
;		bra.s	at_effectfirst+$36
; new:
		bra.s	at_effectfirst+$34

		org	at_effectadd		; a voice that is added
; original:
;		move.w	10(a1),d2
;		movea.l	12(a1),a3
; new:
		move.w	11(a1),d2
		andi.w	#$3f00,d2

		org	at_effectadd+$2a
; original:
;		move.w	buffer_count,d7
;		sub.w	d4,d6
;		subx.l	d5,d0
;		bcs.s	at_effectadd+$74
;		move.b	(a0,d0.l),d2
;		ext.w	d2
;		asl.w	#6,d2
;		add.w	d2,(a2)+
;		bvs.s	at_effectadd+$60
;		addq.w	#2,a2
;		dbf	d7,at_effectadd+$30
; new:
		move.w	buffer_count(pc),d7
.add:		sub.w	d4,d6
		subx.l	d5,d0
		bcs.s	at_effectadd+$74
		move.b	(a0,d0.l),d2
		move.w	(a5,d2.w*2),d1
		asl.w	#6,d1
		add.w	d1,(a2)+
		bvs.s	at_effectadd+$60
		addq.w	#2,a2
		dbf	d7,.add

		org	at_effectadd+$82
; original:
;		bpl.s	at_effectadd+$36
; new:
		bpl.s	at_effectadd+$34

		org	at_effectadd+$88
; original:
;		bra.s	at_effectadd+$36
; new:
		bra.s	at_effectadd+$34

		mc68000

		ADDED
