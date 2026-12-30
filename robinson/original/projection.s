; The original's projection, $1514a-$15297 (used by plant.s, object.s, corners.s;
; sprites.s computes the same with fractions). in: d0, d1, d2.w = x, y, z relative
; to the camera, a2 = window. out: d3, d4 = x, y on the screen relative to the
; centre, d5 = depth, d6 = size * 256
; Labels and comments are added; x... = address in the original.

		org	$1514a
o_project:
		movem.l	d7/a0,-(sp)
		move.w	56(a2),d7		; rotate by the yaw
		add.w	d7,d7
		lea	cosine_table,a0
		move.w	(a0,d7.w),d3
		lea	sine_table,a0
		move.w	(a0,d7.w),d4
		move.w	d0,d5
		muls.w	d4,d5
		move.w	d1,d6
		muls.w	d3,d6
		sub.l	d5,d6
		muls.w	d3,d0
		muls.w	d4,d1
		add.l	d1,d0
		move.l	d6,d1			; cut to whole units here
		moveq	#9,d6
		asr.l	d6,d0
		asr.l	d6,d1
		cmp.w	148(a2),d1		; beyond the largest depth?
		bgt.w	x151ee
		move.w	52(a2),d7		; pitch
		neg.w	d7
		add.w	d7,d7
		lea	sine_table,a0
		move.w	(a0,d7.w),d7
		muls.w	d1,d7
		asr.l	d6,d7
		ext.l	d2
		add.l	d7,d2
		neg.l	d2
		muls.w	118(a2),d0		; factors of x and y
		muls.w	122(a2),d2
		move.w	122(a2),d6
		ext.l	d6
		asl.l	#8,d6
		move.w	d1,d7			; depth + distance, at least 1
		add.w	112(a2),d7
		bgt.w	x151c2
		move.w	#1,d7
x151c2:		move.l	d0,d3
		divs.w	d7,d3			; x (the quotient is cut)
		bvs.w	x15202
x151ca:		move.w	d1,d7			; y and size
		add.w	116(a2),d7
		bgt.w	x151d8
		move.w	#1,d7
x151d8:		move.l	d2,d4
		divs.w	d7,d4
		bvs.w	x15234
x151e0:		divs.w	d7,d6
		bvs.w	x15266
x151e6:		move.w	d1,d5
x151e8:		movem.l	(sp)+,d7/a0
		rts
x151ee:		moveq	#-1,d1			; too far away
		sub.l	d0,d0
		sub.l	d2,d2
		clr.w	d3
		clr.w	d4
		move.w	d1,d5
		move.w	#256,d6
		bra.w	x151e8
x15202:		tst.w	d7			; overflow: largest value
		bpl.w	x1521e
		tst.l	d3
		bmi.w	x15216
		move.w	#$8000,d3
		bra.w	x151ca
x15216:		move.w	#$7fff,d3
		bra.w	x151ca
x1521e:		tst.l	d3
		bpl.w	x1522c
		move.w	#$8000,d3
		bra.w	x151ca
x1522c:		move.w	#$7fff,d3
		bra.w	x151ca
x15234:		tst.w	d7
		bpl.w	x15250
		tst.l	d4
		bmi.w	x15248
		move.w	#$8000,d4
		bra.w	x151e0
x15248:		move.w	#$7fff,d4
		bra.w	x151e0
x15250:		tst.l	d4
		bpl.w	x1525e
		move.w	#$8000,d4
		bra.w	x151e0
x1525e:		move.w	#$7fff,d4
		bra.w	x151e0
x15266:		tst.w	d7
		bpl.w	x15282
		tst.l	d6
		bmi.w	x1527a
		move.w	#$8000,d6
		bra.w	x151e6
x1527a:		move.w	#$7fff,d6
		bra.w	x151e6
x15282:		tst.l	d6
		bpl.w	x15290
		move.w	#$8000,d6
		bra.w	x151e6
x15290:		move.w	#$7fff,d6
		bra.w	x151e6
