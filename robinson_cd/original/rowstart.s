; The original's two routines that project the start of a row, $14824-$14897; only
; its rows (rows.s) and a part of plant.s that is never reached called them.
; landscape.s has other code there. in: d0, d1 = position relative to the camera
; (rowstart2: d2, d3 = a second one), d4 = depth of the row, a1 = map record
; (-650, -652 cosine and sine of the yaw, -938, -940 factor and distance of x,
; -934, -936 of y). out: d0 = x on the screen relative to the centre; rowstart:
; d1 = size * 256, rowstart2: d1 = x of the second position
; Labels and comments are added; x... = address in the original.

		org	$14824
o_rowstart:
		muls.w	-650(a1),d0		; to the side
		muls.w	-652(a1),d1
		add.l	d1,d0
		moveq	#9,d2
		asr.l	d2,d0
		muls.w	-938(a1),d0
		move.w	d4,d2
		add.w	-940(a1),d2
		bgt.w	x14844
		move.w	#1,d2
x14844:		divs.w	d2,d0
		move.w	-934(a1),d1		; size
		ext.l	d1
		asl.l	#8,d1
		move.w	d4,d2
		add.w	-936(a1),d2
		bgt.w	x1485c
		move.w	#1,d2
x1485c:		divs.w	d2,d1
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
		bgt.w	x14892
		move.w	#1,d2
x14892:		divs.w	d2,d0
		divs.w	d2,d1
		rts
