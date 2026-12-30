; The original's routine that draws the sky, $182b2-$1845f, up to the area below it;
; landscape.s changes four places in it. in: a2 = window, a3 = map record
; Labels and comments are added; x... = address in the original.

		org	$182b2
o_sky:
		tst.b	$13b94
		bne.w	$184b6
		movem.l	d0-d7/a0-a6,-(sp)
		movea.l	164(a2),a0
		movea.l	a0,a1
		adda.l	(a0),a0
		clr.w	d3
		cmpi.b	#3,(a0)			; picture and line of its horizon
		bne.w	x182e6
		movea.l	a0,a4
		move.w	2(a4),d0
		add.w	d0,d0
		add.w	d0,d0
		adda.w	d0,a1
		movea.l	a1,a0
		adda.l	(a0),a0
		move.w	6(a4),d3
x182e6:		cmpi.b	#1,(a0)
		beq.w	$184b8
		move.w	-850(a3),d0		; y of the far left corner of the view
		add.w	12(a2),d0
		add.w	d3,d0
		move.w	4(a0),d3
		addq.w	#1,d3
		lsr.w	#1,d3
		sub.w	d3,d0
		move.w	d0,sky_line
		move.w	56(a2),d0		; yaw * factor, modulo width
		muls.w	168(a2),d0
		lsr.l	#8,d0
		sub.w	view_left,d0
		ext.l	d0
		move.w	2(a0),d1
		addq.w	#1,d1
		divs.w	d1,d0
		swap	d0
		neg.w	d0
		bpl.w	x1832c
		add.w	d1,d0
x1832c:		andi.w	#$fffe,d0		; even positions only
		move.w	d0,sky_offset
		neg.w	d0
		add.w	d1,d0			; width up to the right edge of the picture
		cmp.w	view_width,d0
		ble.w	x1834a
		move.w	view_width,d0
x1834a:		move.w	d0,$13b92
		movea.l	line_table,a1
		move.w	view_top,d0
		sub.w	$190de,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a1,d0.w),a1
		adda.w	view_left,a1
		move.w	$190e4,d5
		sub.w	view_width,d5
		move.w	sky_line,d7		; one colour above the picture
		sub.w	view_top,d7
		ble.w	x183c0
		cmp.w	view_height,d7
		ble.w	x1839c
		move.w	view_height,d7
x1839c:		subq.w	#1,d7
		move.b	8(a0),d0
		move.b	d0,d1
		lsl.w	#8,d0
		move.b	d1,d0
		move.w	d0,d1
		swap	d0
		move.w	d1,d0
		move.l	d0,d1
		move.l	d0,d2
		move.l	d0,d3
		move.w	view_width,d6
		jsr	$18506
x183c0:		move.w	sky_line,d1		; visible lines
		cmp.w	view_top,d1
		bge.w	x183d6
		move.w	view_top,d1
x183d6:		move.w	sky_line,d7
		add.w	4(a0),d7
		cmp.w	view_bottom,d7
		ble.w	x183f0
		move.w	view_bottom,d7
x183f0:		sub.w	d1,d7
		ble.w	$18460
		move.l	a0,-(sp)
		move.w	2(a0),d1
		addq.w	#1,d1
		clr.l	d3
		move.w	view_top,d0
		sub.w	sky_line,d0
		ble.w	x18414
		mulu.w	d1,d0
		move.l	d0,d3
x18414:		move.w	sky_offset,d0
		ext.l	d0
		add.l	d0,d3
		lea	8(a0,d3.l),a0
		movea.l	a0,a4
		move.w	$13b92,d0		; words - 1 up to the right edge of the picture
		lsr.w	#1,d0
		subq.w	#1,d0

; ---- one line
x1842e:		tst.w	d0
		blt.w	x1843c
		move.w	d0,d3
x18436:		move.w	(a0)+,(a1)+
		dbf	d3,x18436
x1843c:		move.w	view_width,d3		; rest of the line from the left edge of the picture
		lsr.w	#1,d3
		sub.w	d0,d3
		subq.w	#2,d3
		blt.w	x18454
		suba.w	d1,a0
x1844e:		move.w	(a0)+,(a1)+
		dbf	d3,x1844e
x18454:		adda.w	d5,a1
		adda.w	d1,a4
		movea.l	a4,a0
		dbf	d7,x1842e
		movea.l	(sp)+,a0
