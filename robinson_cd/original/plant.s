; The original's routine that draws a plant of the map, $1789a-$179f5; sprites.s
; takes over at $178c8 and comes back at $179ec. in: a1 = map record, d1.w = type,
; d4, d5 = cell
; Labels and comments are added; x... = address in the original.

		org	$1789a
o_plant:
		movem.l	d0-d7/a0-a6,-(sp)
		move.w	d1,d7
		movea.l	plant_record,a0
		move.l	16(a1,d7.w),d3		; picture
		beq.w	x179f0
		movea.l	d3,a3
		move.w	-960(a1),d0		; cell -> position relative to the camera
		lsl.w	d0,d4
		lsl.w	d0,d5
		move.w	d4,d0
		sub.w	-616(a1),d0
		move.w	d5,d1
		sub.w	-614(a1),d1
		move.w	-736(a1),d4
		move.w	cell_height,d2
		sub.w	-612(a1),d2
		movea.l	view_window,a2
		bsr.w	$146ea
		move.w	d3,d0
		move.w	d4,d1
		move.w	d5,d2
		move.l	a3,d3
		cmp.w	146(a2),d2
		bge.w	x178f0
		move.w	#$ffff,d2
x178f0:		add.w	-620(a1),d0		; centre of the window
		move.w	d0,12(a0)
		add.w	-618(a1),d1
		move.w	d1,14(a0)
		move.w	d2,16(a0)
		move.w	d6,44(a0)
		move.w	d6,46(a0)
		tst.w	d2			; too near
		bmi.w	x179f0
		bra.w	x17936
		bsr.w	$14824			; (not reached)
		add.w	-620(a1),d0
		move.w	d0,12(a0)
		move.w	cell_y,14(a0)
		move.w	d4,16(a0)
		move.w	d1,44(a0)
		move.w	d1,46(a0)
x17936:		move.w	28(a1,d7.w),34(a0)	; colour table, reduction 2^n
		move.b	21(a1,d7.w),28(a0)
		lea	no_hotspot,a2
		adda.l	(a3),a3
		cmpi.b	#3,(a3)			; a picture with a hot spot
		bne.w	x17964
		movea.l	a3,a2
		move.w	2(a3),d0
		add.w	d0,d0
		add.w	d0,d0
		ext.l	d0
		add.l	d0,d3
		movea.l	d3,a3
		adda.l	(a3),a3
x17964:		move.l	d3,8(a0)
		move.b	1(a2),d0
		move.b	d0,48(a0)
		move.b	28(a0),d3		; height and width (cut)
		btst	#5,1(a3)
		bne.w	x17980
		addq.b	#1,d3
x17980:		move.w	4(a3),d7
		addq.w	#1,d7
		muls.w	46(a0),d7
		lsr.l	#8,d7
		add.l	d7,d7
		asr.l	d3,d7
		subq.l	#1,d7
		bpl.w	x17998
		clr.w	d7
x17998:		move.w	2(a3),d6
		addq.w	#1,d6
		muls.w	44(a0),d6
		lsr.l	#8,d6
		add.l	d6,d6
		asr.l	d3,d6
		subq.l	#1,d6
		bpl.w	x179b0
		clr.w	d6
x179b0:		move.w	d6,40(a0)
		move.w	d7,42(a0)
		move.w	4(a3),d0		; left and top edge: hot spot * size (cut)
		lsr.w	#1,d0
		sub.w	6(a2),d0
		muls.w	46(a0),d0
		asr.l	#8,d0
		neg.l	d0
		add.l	d0,d0
		asr.l	d3,d0
		add.w	d0,14(a0)
		move.w	2(a3),d0
		lsr.w	#1,d0
		sub.w	4(a2),d0
		muls.w	44(a0),d0
		asr.l	#8,d0
		neg.l	d0
		add.l	d0,d0
		asr.l	d3,d0
		add.w	d0,12(a0)
		bsr.w	$18c06			; draw
x179f0:		movem.l	(sp)+,d0-d7/a0-a6
		rts
