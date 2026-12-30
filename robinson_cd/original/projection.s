; The original's projection, $146ea-$14823 (used by plant.s, object.s, corners.s;
; sprites.s computes the same with fractions). in: d0, d1, d2.w = x, y, z relative
; to the camera, a2 = window. out: d3, d4 = x, y on the screen relative to the
; centre, d5 = depth, d6 = size * 256
; Labels and comments are added; x... = address in the original.

		org	$146ea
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
		bgt.w	x1478e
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
		bgt.w	x14762
		move.w	#1,d7
x14762:		move.l	d0,d3
		divs.w	d7,d3			; x (the quotient is cut)
		bvs.w	x147a0
x1476a:		move.w	d1,d7			; y and size
		add.w	116(a2),d7
		bgt.w	x14778
		move.w	#1,d7
x14778:		move.l	d2,d4
		divs.w	d7,d4
		bvs.w	x147ca
x14780:		divs.w	d7,d6
		bvs.w	x147f4
x14786:		move.w	d1,d5
x14788:		movem.l	(sp)+,d7/a0
		rts
x1478e:		moveq	#-1,d1			; too far away
		sub.l	d0,d0
		sub.l	d2,d2
		clr.w	d3
		clr.w	d4
		move.w	d1,d5
		move.w	#256,d6
		bra.s	x14788
x147a0:		tst.w	d7			; overflow: largest value
		bpl.w	x147b8
		tst.l	d3
		bmi.w	x147b2
		move.w	#$8000,d3
		bra.s	x1476a
x147b2:		move.w	#$7fff,d3
		bra.s	x1476a
x147b8:		tst.l	d3
		bpl.w	x147c4
		move.w	#$8000,d3
		bra.s	x1476a
x147c4:		move.w	#$7fff,d3
		bra.s	x1476a
x147ca:		tst.w	d7
		bpl.w	x147e2
		tst.l	d4
		bmi.w	x147dc
		move.w	#$8000,d4
		bra.s	x14780
x147dc:		move.w	#$7fff,d4
		bra.s	x14780
x147e2:		tst.l	d4
		bpl.w	x147ee
		move.w	#$8000,d4
		bra.s	x14780
x147ee:		move.w	#$7fff,d4
		bra.s	x14780
x147f4:		tst.w	d7
		bpl.w	x1480e
		tst.l	d6
		bmi.w	x14806
		move.w	#$8000,d6
		bra.s	x14786
x14806:		move.w	#$7fff,d6
		bra.w	x14786
x1480e:		tst.l	d6
		bpl.w	x1481c
		move.w	#$8000,d6
		bra.w	x14786
x1481c:		move.w	#$7fff,d6
		bra.w	x14786
