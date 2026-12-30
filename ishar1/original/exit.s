; The original's end of the program, $120c-$1259, and its sound-off routine,
; $69aa-$6a0d (called through $66d2); see quit.s.
; Labels and comments are added; addresses are those of the original.

		org	$120c
o_exit:
		jsr	$66d2
		jsr	$1792			; keyboard interrupt, console buffer
		jsr	timerb_off		; Timer B, vectors $70 and $120
		jsr	$1714			; video mode
		dc.w	$a009			; show the mouse
		move.w	#$ffff,-(sp)		; Setscreen: old address
		move.l	$2e,-(sp)
		move.l	$2e,-(sp)
		move.w	#5,-(sp)
		trap	#14
		adda.l	#12,sp
o_exit_pterm:
		move.l	$10856,-(sp)		; leave supervisor mode
		move.w	#32,-(sp)
		trap	#1
		adda.l	#6,sp
		clr.w	-(sp)			; Pterm0
		trap	#1
		rts

		org	$69aa
o_sound_off:
		move.b	#255,$10906
		bsr.w	$6ab8			; stop all effects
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
		move.l	$952e,$13c		; old vector: the MFP interrupt is still enabled
		move.b	#7,$484
		move.w	#129,-(sp)		; Unlocksnd
		trap	#14
		lea	2(sp),sp
		movem.l	(sp)+,d0/a0
		move.w	(sp)+,sr
		rts
