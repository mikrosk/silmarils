; The original's set-up of the height table when a 3D window is opened,
; $18b26-$18c0f: y of 256 heights at 50 distances. landscape.s makes a different
; table at $18b52 and skips the rest up to $18bdc. in: a2 = window, a3 = map record
; Labels and comments are added; x... = address in the original.

		org	$18b26
o_heights:
		movem.l	d0-d7/a0-a6,-(sp)
		move.w	-1012(a3),d0
		add.w	d0,108(a2)
		sub.w	d0,102(a2)
		bsr.w	$14e24
		move.w	-1012(a3),d0
		sub.w	d0,108(a2)
		add.w	d0,102(a2)
		move.l	-812(a3),d0
		swap	d0
		clr.w	d0
		move.l	d0,-712(a3)
		movea.l	height_table,a0
		clr.w	d0
		move.l	#49,d2
		move.l	-788(a3),d0		; depth, step
		sub.l	-812(a3),d0
		asl.l	#8,d0
		divs.w	d2,d0
		ext.l	d0
		move.l	d0,d4
		move.l	-748(a3),d0		; horizon, step
		sub.l	-760(a3),d0
		divs.w	d2,d0
		ext.l	d0
		move.l	d0,d1
		move.l	-760(a3),d0
		move.l	-812(a3),d5
		swap	d5
		clr.w	d5
		subq.l	#1,d4
		move.w	d4,-610(a3)
		asl.l	#8,d4
x18b92:		movem.l	d0/d2,-(sp)		; one distance
		move.l	d5,d3
		swap	d3
		add.w	-936(a3),d3
		divs.w	d3,d0
		ext.l	d0
		lsl.l	#8,d0
		move.w	#254,d2
		clr.l	d3
		move.w	#$4e20,(a0)+		; height 0 = hole
		add.l	d0,d3
x18bb0:		swap	d3
		neg.w	d3
		move.w	d3,(a0)+
		neg.w	d3
		swap	d3
		add.l	d0,d3
		dbf	d2,x18bb0
		movem.l	(sp)+,d0/d2
		add.l	d4,d5
		add.l	d1,d0
		subq.w	#1,d2
		bne.w	x18b92
		move.w	#255,d1			; distance 49: only holes
		move.w	#$4e20,d0
x18bd6:		move.w	d0,(a0)+
		dbf	d1,x18bd6
o_heights_rest:
		move.l	#1608,d0
		move.w	#360,d2
		divu.w	d2,d0
		muls.w	108(a2),d0
		muls.w	d2,d0
		move.w	#320,d2
		divs.w	d2,d0
		addi.w	#128,d0
		andi.w	#$ff00,d0
		muls.w	d2,d0
		move.w	#360,d2
		divs.w	d2,d0
		move.w	d0,$145be
		movem.l	(sp)+,d0-d7/a0-a6
		rts
