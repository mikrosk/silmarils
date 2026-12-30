; The original's routine that computes where an object is shown, $14b6e-$14d43;
; sprites.s takes over at $14c32 and comes back at $14d0c. in: a1 + d1.w = object,
; a2 = window. out: pic_...
; Labels and comments are added; x... = address in the original.

		org	$14b6e
o_object:
		movem.l	d0-d7/a0-a6,-(sp)
		lea	(a1,d1.w),a0
		move.l	18(a0),d3
		andi.l	#$00ffffff,d3
		move.b	29(a0),d4		; number of views from different sides
		cmp.b	#1,d4
		ble.w	x14bc8
		move.w	36(a0),d5		; the one for this angle
		sub.w	56(a2),d5
		addi.w	#900,d5
		bmi.w	x14ba4
x14b9c:		subi.w	#360,d5
		bpl.w	x14b9c
x14ba4:		addi.w	#360,d5
		ext.w	d4
		mulu.w	d5,d4
		addi.l	#180,d4
		divu.w	#360,d4
		cmp.b	29(a0),d4
		blt.w	x14bc0
		clr.w	d4
x14bc0:		add.w	d4,d4
		add.w	d4,d4
		ext.l	d4
		add.l	d4,d3
x14bc8:		lea	no_hotspot,a1
		movea.l	d3,a3
		adda.l	(a3),a3
		cmpi.b	#3,0(a3)			; a picture with a hot spot
		bne.w	x14bee
		movea.l	a3,a1
		move.w	2(a3),d0
		add.w	d0,d0
		add.w	d0,d0
		ext.l	d0
		add.l	d0,d3
		movea.l	d3,a3
		adda.l	(a3),a3
x14bee:		move.l	d3,pic_address
		move.b	18(a0),d0
		move.b	1(a1),d3
		eor.b	d3,d0
		move.b	d0,pic_mirror
		cmpi.b	#128,28(a0)		; position on the screen, not in the map?
		beq.w	o_object_flat
		move.w	22(a0),d0		; position relative to the camera
		move.w	24(a0),d1
		move.w	26(a0),d2
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		sub.w	26(a2),d2
		bsr.w	$1514a
		add.w	10(a2),d3
		add.w	12(a2),d4
		move.w	d3,pic_left
		move.w	d4,pic_top
		move.w	d5,pic_depth
		clr.w	d3
		move.b	28(a0),d3		; reduction 2^n; from 8 on: size (n - 8) / 8
o_object_size:
		btst	#5,1(a3)
		beq.w	x14c56
		add.w	d6,d6
x14c56:		move.w	d6,pic_scale_x
		move.w	d6,pic_scale_y
		cmp.b	#8,d3
		blt.w	x14c82
		subi.w	#8,d3
		mulu.w	d3,d6
		lsr.l	#3,d6
		move.w	d6,pic_scale_x
		move.w	d6,pic_scale_y
		move.w	#3,d3
x14c82:		addq.b	#1,d3
		move.w	4(a3),d7		; height and width
		addq.w	#1,d7
		muls.w	pic_scale_y,d7
		add.l	d7,d7
		asr.l	d3,d7
		addi.l	#255,d7
		asr.l	#8,d7
		subq.l	#1,d7
		bpl.w	x14ca4
		clr.w	d7
x14ca4:		move.w	2(a3),d6
		addq.w	#1,d6
		muls.w	pic_scale_x,d6
		add.l	d6,d6
		asr.l	d3,d6
		addi.l	#255,d6
		asr.l	#8,d6
		subq.l	#1,d6
		bpl.w	x14cc4
		clr.w	d6
x14cc4:		move.w	d6,pic_width
		move.w	d7,pic_height
		move.w	4(a3),d1		; top and left edge: hot spot * size (cut)
		lsr.w	#1,d1
		sub.w	6(a1),d1
		muls.w	pic_scale_y,d1
		asr.l	#8,d1
		neg.l	d1
		add.l	d1,d1
		asr.l	d3,d1
		add.w	d1,pic_top
		move.w	2(a3),d0
		lsr.w	#1,d0
		sub.w	4(a1),d0
		muls.w	pic_scale_x,d0
		asr.l	#8,d0
		neg.l	d0
		add.l	d0,d0
		asr.l	d3,d0
		add.w	d0,pic_left
		movem.l	(sp)+,d0-d7/a0-a6
		rts
o_object_flat:
		move.w	22(a0),d0
		add.w	10(a2),d0
		move.w	d0,pic_left
		move.w	12(a2),d0
		sub.w	26(a0),d0
		move.w	d0,pic_top
		move.w	24(a0),pic_depth
		move.w	44(a0),d6
		move.w	46(a0),d6
		clr.w	d3
		bra.w	o_object_size
