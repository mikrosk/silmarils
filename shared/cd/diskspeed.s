; Test of the disk speed at the start: no division by zero.
;
; The original reads 150000 bytes of S.TST, counts the time in ticks of 5 ms and divides
; the number of bytes in 200 ticks by it. A disk that needs less than one tick (or
; a disk cache) makes the time 0. TOS ignores the exception, and the result is
; the dividend: the same as for one tick. Here the time is at least one tick;
; every other time gives the same result as in the original.
;
; No added code: the dividend is a constant.

		org	at_disktime		; d5 = 200 Hz counter at the start
; original:
;		sub.l	$4ba.w,d5
;		neg.l	d5
;		move.l	#150000,d1
;		mulu.l	#200,d1
;		divu.l	d5,d1
; new:
		mc68020
		sub.l	$4ba.w,d5
		neg.l	d5
		bne.s	.measured
		moveq	#1,d5
.measured:	move.l	#150000*200,d1
		divu.l	d5,d1			; bytes per second
		nop
		nop
		mc68000

		ADDED
