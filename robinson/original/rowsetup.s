; The original's set-up of the rows, $18856-$18b25 (replaced by landscape.s):
; slope of a row, step from row to row, haze. in: a2 = window, a3 = map record
; Labels and comments are added; x... = address in the original.

		org	$18856
o_rowsetup:
		movem.l	d0-d7/a0-a6,-(sp)
		move.w	-960(a3),d7
		move.w	-888(a3),d0		; far edge of the view: larger along x or y?
		sub.w	-894(a3),d0
		move.w	d0,$18852
		bpl.w	x18872
		neg.w	d0
x18872:		move.w	-886(a3),d1
		sub.w	-892(a3),d1
		move.w	d1,$18854
		bpl.w	x18886
		neg.w	d1
x18886:		cmp.w	d1,d0
		bge.w	x18918
		move.w	d1,-688(a3)		; along y
		move.w	-874(a3),d2
		sub.w	-880(a3),d2
		bpl.w	x1889e
		neg.w	d2
x1889e:		move.w	d2,-684(a3)
		move.w	-888(a3),d0
		sub.w	-894(a3),d0
		ext.l	d0
		move.l	d7,-(sp)
		divs.w	d1,d0
		move.w	d0,d7
		sub.w	d0,d0
		asr.l	#1,d0
		divs.w	d1,d0
		ext.l	d0
		add.w	d0,d0
		swap	d7
		sub.w	d7,d7
		add.l	d7,d0
		move.l	(sp)+,d7
		move.l	d0,-708(a3)
		move.l	#$10000,d0
		tst.w	$18854
		bpl.w	x188de
		move.l	#$ffff0000,d0
x188de:		move.l	d0,-704(a3)
		move.w	-892(a3),d0
		sub.w	-880(a3),d0
		move.l	-708(a3),d1
		asr.l	#2,d1
		muls.w	d1,d0
		asr.l	#8,d0
		asr.l	#6,d0
		tst.l	-704(a3)
		bpl.w	x18900
		neg.w	d0
x18900:		add.w	-882(a3),d0
		sub.w	-894(a3),d0
		bpl.w	x1890e
		neg.w	d0
x1890e:		asr.w	d7,d0
		move.w	d0,-590(a3)
		bra.w	x189a2
x18918:		move.w	d0,-688(a3)		; along x
		move.w	-876(a3),d2
		sub.w	-882(a3),d2
		bpl.w	x1892a
		neg.w	d2
x1892a:		move.w	d2,-684(a3)
		move.w	d0,d1
		move.w	-886(a3),d0
		sub.w	-892(a3),d0
		ext.l	d0
		move.l	d7,-(sp)
		divs.w	d1,d0
		move.w	d0,d7
		sub.w	d0,d0
		asr.l	#1,d0
		divs.w	d1,d0
		ext.l	d0
		add.w	d0,d0
		swap	d7
		sub.w	d7,d7
		add.l	d7,d0
		move.l	(sp)+,d7
		move.l	d0,-704(a3)
		move.l	#$10000,d0
		tst.w	$18852
		bpl.w	x1896c
		move.l	#$ffff0000,d0
x1896c:		move.l	d0,-708(a3)
		move.w	-894(a3),d0
		sub.w	-882(a3),d0
		move.l	-704(a3),d1
		asr.l	#2,d1
		muls.w	d1,d0
		asr.l	#8,d0
		asr.l	#6,d0
		tst.l	-708(a3)
		bpl.w	x1898e
		neg.w	d0
x1898e:		add.w	-880(a3),d0
		sub.w	-892(a3),d0
		bpl.w	x1899c
		neg.w	d0
x1899c:		asr.w	d7,d0
		move.w	d0,-590(a3)
x189a2:		move.w	-590(a3),d1		; number of rows, step from row to row
		move.w	-882(a3),d0
		sub.w	-894(a3),d0
		ext.l	d0
		move.l	d7,-(sp)
		divs.w	d1,d0
		move.w	d0,d7
		sub.w	d0,d0
		asr.l	#1,d0
		divs.w	d1,d0
		ext.l	d0
		add.w	d0,d0
		swap	d7
		sub.w	d7,d7
		add.l	d7,d0
		move.l	(sp)+,d7
		asr.l	d7,d0
		move.l	d0,-700(a3)
		move.w	-880(a3),d0
		sub.w	-892(a3),d0
		ext.l	d0
		move.l	d7,-(sp)
		divs.w	d1,d0
		move.w	d0,d7
		sub.w	d0,d0
		asr.l	#1,d0
		divs.w	d1,d0
		ext.l	d0
		add.w	d0,d0
		swap	d7
		sub.w	d7,d7
		add.l	d7,d0
		move.l	(sp)+,d7
		asr.l	d7,d0
		move.l	d0,-696(a3)
		move.l	#$10000,d0
		tst.l	-700(a3)
		bpl.w	x18a0a
		move.l	#$ffff0000,d0
x18a0a:		move.l	d0,-672(a3)
		move.l	#$10000,d0
		tst.l	-696(a3)
		bpl.w	x18a22
		move.l	#$ffff0000,d0
x18a22:		move.l	d0,-668(a3)
		move.w	-684(a3),d0		; change of the length from row to row
		sub.w	-688(a3),d0
		move.w	-590(a3),d1
		ext.l	d0
		asl.l	#8,d0
		divs.w	d1,d0
		ext.l	d0
		asl.l	#8,d0
		asr.l	d7,d0
		move.l	d0,-692(a3)
		clr.l	-594(a3)		; haze: near and far value
		clr.l	d0
		move.w	158(a2),d0
		swap	d0
		move.l	d0,-598(a3)
		tst.w	152(a2)
		beq.w	x18aa2
		move.l	#$60000,-598(a3)
		move.w	158(a2),d0
		cmp.w	#6,d0
		bgt.w	x18a72
		clr.l	-598(a3)
x18a72:		tst.w	152(a2)
		bmi.w	x18a88
		clr.l	d1
		move.w	160(a2),d1
		swap	d1
		subq.l	#1,d1
		move.l	d1,-598(a3)
x18a88:		swap	d0
		clr.w	d0
		sub.l	-598(a3),d0
		move.w	-590(a3),d1
		addq.w	#1,d1
		asr.l	#8,d0
		divs.w	d1,d0
		ext.l	d0
		asl.l	#8,d0
		move.l	d0,-594(a3)
x18aa2:		move.w	-590(a3),d2		; depth and horizon, first value and step
		move.l	-792(a3),d0
		sub.l	-816(a3),d0
		divs.w	d2,d0
		ext.l	d0
		move.l	d0,-740(a3)
		move.l	-752(a3),d0
		sub.l	-764(a3),d0
		asl.l	#8,d0
		divs.w	d2,d0
		ext.l	d0
		asl.l	#8,d0
		move.l	d0,-732(a3)
		move.l	-784(a3),d0
		sub.l	-808(a3),d0
		divs.w	d2,d0
		ext.l	d0
		move.l	d0,-724(a3)
		move.l	-748(a3),d0
		sub.l	-760(a3),d0
		asl.l	#8,d0
		divs.w	d2,d0
		ext.l	d0
		asl.l	#8,d0
		move.l	d0,-716(a3)
		move.l	-816(a3),d0
		move.l	d0,-744(a3)
		move.l	-812(a3),d0
		add.l	-800(a3),d0
		asr.l	#1,d0
		swap	d0
		clr.w	d0
		move.l	-812(a3),d0
		swap	d0
		clr.w	d0
		move.l	d0,-736(a3)
		move.l	-808(a3),d0
		move.l	d0,-728(a3)
		move.l	-760(a3),d0
		move.l	d0,-720(a3)
		movem.l	(sp)+,d0-d7/a0-a6
		rts
