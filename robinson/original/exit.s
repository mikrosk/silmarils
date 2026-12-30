; The original's end of the program, $2034-$2081, and its sound-off routine,
; $9528-$958b (called through $924c); see quit.s.
; Labels and comments are added; addresses are those of the original.

		org	$2034
o_exit:
		jsr	$924c
		jsr	$25e6			; keyboard interrupt, console buffer
		jsr	timerb_off		; Timer B, vectors $70 and $120
		jsr	$255e			; video mode
		dc.w	$a009			; show the mouse
		move.w	#$ffff,-(sp)		; Setscreen: old address
		move.l	$2e,-(sp)
		move.l	$2e,-(sp)
		move.w	#5,-(sp)
		trap	#14
		adda.l	#12,sp
o_exit_pterm:
		move.l	$19246,-(sp)		; leave supervisor mode
		move.w	#32,-(sp)
		trap	#1
		adda.l	#6,sp
		clr.w	-(sp)			; Pterm0
		trap	#1
		rts

		org	$9528
o_sound_off:
		move.b	#255,$19302
		bsr.w	$9636			; stop all effects
		move.w	sr,-(sp)
		move.w	#$2700,sr
		movem.l	d0/a0,-(sp)
		move.w	#128,-(sp)		; Locksnd
		trap	#14
		lea	2(sp),sp
		move.w	#0,-(sp)		; Buffoper: off
		move.w	#136,-(sp)
		trap	#14
		lea	4(sp),sp
		move.w	#0,-(sp)		; Setinterrupt: none
		move.w	#1,-(sp)
		move.w	#135,-(sp)
		trap	#14
		lea	6(sp),sp
		move.l	$c130,$13c		; old vector: the MFP interrupt is still enabled
		move.b	#7,$484
		move.w	#129,-(sp)		; Unlocksnd
		trap	#14
		lea	2(sp),sp
		movem.l	(sp)+,d0/a0
		move.w	(sp)+,sr
		rts
