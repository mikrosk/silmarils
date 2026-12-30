; The original's two routines that project the start of a row, $15298-$1530b; only
; its rows (rows.s) and a part of plant.s that is never reached called them.
; landscape.s has other code there. in: d0, d1 = position relative to the camera
; (rowstart2: d2, d3 = a second one), d4 = depth of the row, a1 = map record
; (-650, -652 cosine and sine of the yaw, -938, -940 factor and distance of x,
; -934, -936 of y). out: d0 = x on the screen relative to the centre; rowstart:
; d1 = size * 256, rowstart2: d1 = x of the second position
; Labels and comments are added; x... = address in the original.

		org	$15298
o_rowstart:
		muls.w	-650(a1),d0		; to the side
		muls.w	-652(a1),d1
		add.l	d1,d0
		moveq	#9,d2
		asr.l	d2,d0
		muls.w	-938(a1),d0
		move.w	d4,d2
		add.w	-940(a1),d2
		bgt.w	x152b8
		move.w	#1,d2
x152b8:		divs.w	d2,d0
		move.w	-934(a1),d1		; size
		ext.l	d1
		asl.l	#8,d1
		move.w	d4,d2
		add.w	-936(a1),d2
		bgt.w	x152d0
		move.w	#1,d2
x152d0:		divs.w	d2,d1
		rts
o_rowstart2:
		muls.w	-650(a1),d0
		muls.w	-652(a1),d1
		add.l	d1,d0
		muls.w	-650(a1),d2
		muls.w	-652(a1),d3
		add.l	d3,d2
		move.l	d2,d1
		moveq	#9,d2
		asr.l	d2,d0
		asr.l	d2,d1
		muls.w	-938(a1),d0
		muls.w	-938(a1),d1
		move.w	d4,d2
		add.w	-940(a1),d2
		bgt.w	x15306
		move.w	#1,d2
x15306:		divs.w	d2,d0
		divs.w	d2,d1
		rts
