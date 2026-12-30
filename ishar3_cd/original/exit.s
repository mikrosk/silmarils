; The original's end of the program, $2044-$208b, and its sound-off routine,
; $8b7a-$8bd1 (called through $8800); see quit.s.
; Labels and comments are added; x... = address in the original.

		org	$2044
o_exit:
		jsr	$8800
		jsr	$2688			; keyboard interrupt, console buffer
		jsr	$2270			; Timer B, vectors $70 and $120
		jsr	$253a			; video mode
		dc.w	$a009			; show the mouse
		move.w	#$ffff,-(sp)		; Setscreen: old address
		move.l	$2e,-(sp)
		move.l	$2e,-(sp)
		move.w	#5,-(sp)
		trap	#14
		lea	12(sp),sp
o_exit_pterm:
		move.l	$18fd6,-(sp)		; leave supervisor mode
		move.w	#32,-(sp)
		trap	#1
		addq.l	#6,sp
		clr.w	-(sp)			; Pterm0
		trap	#1
		rts

		org	$8b7a
o_sound_off:
		move.b	#255,$19092
		bsr.w	$887e			; stop all effects
		move.w	sr,-(sp)
		move.w	#$2700,sr
		movem.l	d0/a0,-(sp)
		move.w	#128,-(sp)		; Locksnd
		trap	#14
		addq.w	#2,sp
		move.w	#0,-(sp)		; Buffoper: off
		move.w	#136,-(sp)
		trap	#14
		addq.w	#4,sp
		move.w	#0,-(sp)		; Setinterrupt: none
		move.w	#1,-(sp)
		move.w	#135,-(sp)
		trap	#14
		addq.w	#6,sp
		move.l	$b748,$13c.w		; old vector: the MFP interrupt is still enabled
		move.b	#7,$484.w
		move.w	#129,-(sp)		; Unlocksnd
		trap	#14
		addq.w	#2,sp
		movem.l	(sp)+,d0/a0
		move.w	(sp)+,sr
		rts
