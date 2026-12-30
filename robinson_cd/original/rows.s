; The original's loop over the rows of cells, $17a14-$182b1 (replaced by
; landscape.s). in: a2 = window, a3 = map record
; Labels and comments are added; x... = address in the original.

		org	$17a14
o_rows:
		movem.l	d0-d7/a0-a6,-(sp)
		move.w	#$8000,head_depth
		move.w	2(a2),d1		; depth of the first object of the window
		movea.l	objects,a1
		move.w	6(a1,d1.w),d1
		beq.w	x17a3a
		move.w	16(a1,d1.w),head_depth
x17a3a:		move.w	d1,head_object
		tst.w	162(a2)			; sky
		beq.w	x17a4c
		bsr.w	$182b2
x17a4c:		clr.b	$179f6
		clr.b	$179f7
		clr.l	$17a10
		move.w	#1000,$179fa
		move.w	#1000,$179fe
		move.w	#1000,$17a02
		move.w	#1000,$179fc
		move.w	#1000,$17a00
		move.w	#1000,$17a04
		movea.l	a3,a1
		movea.l	map_columns,a2
		movea.l	height_table,a6
		clr.l	-602(a1)
		clr.l	-636(a1)
		sub.l	d4,d4
		move.w	-930(a1),d4		; cell in the far left corner
		sub.l	d5,d5
		move.w	-928(a1),d5
		move.l	d4,d6
		move.l	d5,d7
		swap	d6
		swap	d7
		move.l	d6,-680(a1)		; exact start of the row, 16.16
		move.l	d7,-676(a1)
		swap	d6
		swap	d7
		move.l	-708(a1),d0		; steps from cell to cell
		swap	d0
		movea.l	d0,a4
		move.l	-704(a1),d0
		swap	d0
		movea.l	d0,a5
		sub.l	d0,d0
		move.w	-850(a1),d0		; horizon
		add.w	-618(a1),d0
		move.l	d0,-624(a1)
		move.w	-960(a1),d2		; first corner on the screen and distance of two corners
		move.w	d6,d0
		asl.w	d2,d0
		move.w	d7,d1
		asl.w	d2,d1
		sub.w	-864(a1),d0
		sub.w	-862(a1),d1
		move.w	d0,d2
		move.w	d1,d3
		add.w	-888(a1),d2
		sub.w	-894(a1),d2
		add.w	-886(a1),d3
		sub.w	-892(a1),d3
		move.w	-736(a1),d4
		bsr.w	$14860
		sub.w	d0,d1
		add.w	-620(a1),d0
		andi.l	#$ffff,d0
		swap	d0
		move.l	d0,-640(a1)
		ext.l	d1
		asl.l	#8,d1
		divs.w	-932(a1),d1
		ext.l	d1
		asl.l	#8,d1
		move.l	d1,-636(a1)
		clr.w	d0
		bra.w	o_next_row

; ---- the cells of a row; d4, d5 = cell, d6, d7 = cell of the next row, d3 = x
o_row:
		move.l	-640(a1),-(sp)
		movem.l	d6-d7,-(sp)
o_cell:
		move.w	-608(a1),d0		; height of the next row at the end of this strip
		move.w	-606(a1),d1
		cmp.w	d0,d1
		bge.w	x17b52
		move.w	d0,d1
x17b52:		cmp.w	-640(a1),d3
		ble.w	x17c20
x17b5a:		move.w	d0,-606(a1)
		clr.w	d0
		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
		move.l	-636(a1),d2
		add.l	d2,-640(a1)
		cmp.w	-660(a1),d6		; outside the map: nothing, or mirrored
		bhi.w	x17b9c
		cmp.w	-658(a1),d7
		bls.w	x17be4
		cmpi.b	#1,-1022(a1)
		bne.w	x17bfe
		move.w	d6,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d7
		bra.w	x17bc8
x17b9c:		cmpi.b	#1,-1022(a1)
		bne.w	x17bfe
		clr.w	d0
		cmp.w	-660(a1),d6
		blt.w	x17bb6
		move.w	-660(a1),d0
		add.w	d0,d0
x17bb6:		sub.w	d6,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d7
		bhi.w	x17bee
x17bc8:		blt.w	x17bdc
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
x17bdc:		suba.w	d7,a0
		suba.w	d7,a0
		bra.w	x17bf2
x17be4:		move.w	d6,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
x17bee:		adda.w	d7,a0
		adda.w	d7,a0
x17bf2:		clr.w	d0
		move.b	1(a0),d0
		move.l	a0,$17a10
x17bfe:		add.w	d0,d0
		add.w	-602(a1),d0
		move.w	(a6,d0.w),d0		; y from the height table
		add.w	-622(a1),d0
		move.w	d0,-608(a1)
		cmp.w	d1,d0
		ble.w	x17c18
		move.w	d0,d1
x17c18:		cmp.w	-640(a1),d3
		bgt.w	x17b5a
x17c20:		cmp.w	-660(a1),d4		; this cell: outside the map?
		bhi.w	x17c4c
		cmp.w	-658(a1),d5
		bls.w	x17c94
		cmpi.b	#1,-1022(a1)
		bne.w	o_next_cell
		move.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d5
		bra.w	x17c78
x17c4c:		cmpi.b	#1,-1022(a1)
		bne.w	o_next_cell
		clr.w	d0
		cmp.w	-660(a1),d4
		blt.w	x17c66
		move.w	-660(a1),d0
		add.w	d0,d0
x17c66:		sub.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d5
		bhi.w	x17c9e
x17c78:		blt.w	x17c8c
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
x17c8c:		suba.w	d5,a0
		suba.w	d5,a0
		bra.w	x17ca2
x17c94:		move.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
x17c9e:		adda.w	d5,a0
		adda.w	d5,a0
x17ca2:		clr.w	d0
		swap	d1
		move.w	(a0),d1			; type and height
		move.b	d1,d0
		move.w	d0,cell_height
		andi.w	#$3f00,d1
		lsr.w	#3,d1
		addi.w	#$f400,d1
		swap	d1
		add.w	d0,d0
		move.w	(a6,d0.w),d0		; y from the height table
		add.w	-630(a1),d0
		move.w	d0,cell_y
		move.w	d0,-582(a1)
		move.w	-604(a1),d2
		move.w	d0,-604(a1)
		move.w	d2,d0
		cmp.w	-604(a1),d0
		ble.w	x17cea
		move.w	d0,-582(a1)
		move.w	-604(a1),d0
x17cea:		sub.w	d0,d1			; height of the strip
		ble.w	x17cf4
		bsr.w	$1502a			; draw it
x17cf4:		swap	d1
		tst.b	20(a1,d1.w)		; 0 ground, 1 plant, negative: second layer
		beq.w	x17d10
		bmi.w	o_roof
		cmpi.b	#1,20(a1,d1.w)
		bne.w	o_next_cell
		bsr.w	$1789a
x17d10:		clr.w	$179f6
o_next_cell:
		move.w	d3,strip_left		; next cell of the row
		addi.w	#32,$153e0
		clr.w	d0
		cmp.w	right_edge,d3
		bgt.w	x17d40
		add.l	a4,d4
		addx.w	d0,d4
		add.l	a5,d5
		addx.w	d0,d5
		add.l	a3,d3
		addx.w	d0,d3
		bra.w	o_cell
x17d40:		movem.l	(sp)+,d6-d7
		move.l	(sp)+,-640(a1)

; ---- the next row
o_next_row:
		move.l	d6,d4
		move.l	d7,d5
		clr.w	d0
		move.l	d4,d1			; start of the texture from the cell
		add.l	d5,d1
		addx.w	d0,d1
		lsl.w	#4,d1
		move.w	d1,$153e0
		move.l	-700(a1),d1		; exact start of the row
		add.l	d1,-680(a1)
		move.l	-696(a1),d1
		add.l	d1,-676(a1)
		cmpa.l	#1,a4			; move to it along the row: which cell comes first depends on this
		beq.w	x17d8e
		cmpa.l	#$ffff,a4
		beq.w	x17dc2
		cmpa.l	#1,a5
		beq.w	x17df6
		bra.w	x17e2a
x17d8e:		add.w	-668(a1),d7
		tst.w	-700(a1)
		bpl.w	x17da6
		bra.w	x17db8
x17d9e:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x17da6:		cmp.w	-680(a1),d6
		blt.s	x17d9e
		bra.w	x17e5e
x17db0:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x17db8:		cmp.w	-680(a1),d6
		bgt.s	x17db0
		bra.w	x17e5e
x17dc2:		add.w	-668(a1),d7
		tst.w	-700(a1)
		bpl.w	x17dda
		bra.w	x17dec
x17dd2:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x17dda:		cmp.w	-680(a1),d6
		blt.s	x17dd2
		bra.w	x17e5e
x17de4:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x17dec:		cmp.w	-680(a1),d6
		bgt.s	x17de4
		bra.w	x17e5e
x17df6:		add.w	-672(a1),d6
		tst.w	-696(a1)
		bpl.w	x17e0e
		bra.w	x17e20
x17e06:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x17e0e:		cmp.w	-676(a1),d7
		blt.s	x17e06
		bra.w	x17e5e
x17e18:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x17e20:		cmp.w	-676(a1),d7
		bgt.s	x17e18
		bra.w	x17e5e
x17e2a:		add.w	-672(a1),d6
		tst.w	-696(a1)
		bpl.w	x17e42
		bra.w	x17e54
x17e3a:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x17e42:		cmp.w	-676(a1),d7
		blt.s	x17e3a
		bra.w	x17e5e
x17e4c:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x17e54:		cmp.w	-676(a1),d7
		bgt.s	x17e4c
		bra.w	x17e5e
x17e5e:		move.l	-594(a1),d1		; haze
		add.l	d1,-598(a1)
		move.b	-597(a1),shade
		move.l	-732(a1),d1		; depth of the next row
		add.l	d1,-736(a1)
		bpl.w	x17e7e
		sub.l	d1,-736(a1)
x17e7e:		move.l	-724(a1),d1
		add.l	d1,-728(a1)
		move.l	-636(a1),d3
		swap	d3
		movea.l	d3,a3
		move.l	-640(a1),d3
		swap	d3
		move.l	-624(a1),-632(a1)
		tst.w	-590(a1)		; last rows: keep the start on the screen
		bmi.w	x17f22
		move.l	d3,-(sp)
		move.l	d4,-(sp)
		move.w	-960(a1),d2		; start of the row on the screen and distance of two corners
		move.w	d6,d0
		asl.w	d2,d0
		move.w	d7,d1
		asl.w	d2,d1
		sub.w	-864(a1),d0
		sub.w	-862(a1),d1
		move.w	d0,d2
		move.w	d1,d3
		add.w	-888(a1),d2
		sub.w	-894(a1),d2
		add.w	-886(a1),d3
		sub.w	-892(a1),d3
		move.w	-736(a1),d4
		bsr.w	$14860
		sub.w	d0,d1
		add.w	-620(a1),d0
		andi.l	#$ffff,d0
		swap	d0
		move.l	d0,-640(a1)
		ext.l	d1
		asl.l	#6,d1
		divs.w	-932(a1),d1
		ext.l	d1
		asl.l	#8,d1
		asl.l	#2,d1
		move.l	d1,-636(a1)
		move.l	(sp)+,d4
		move.l	(sp)+,d3
		move.w	-736(a1),d1
		add.w	-936(a1),d1
		bgt.w	x17f0e
		move.w	#1,d1
x17f0e:		move.l	-728(a1),d0		; horizon for this row
		divs.w	d1,d0
		add.w	-618(a1),d0
		andi.l	#$ffff,d0
		move.l	d0,-624(a1)
x17f22:		move.w	-736(a1),d0		; objects behind this row
		cmp.w	head_depth,d0
		bgt.w	x17f34
		bsr.w	$142f0
x17f34:		adda.w	-602(a1),a6
		move.l	-736(a1),d0		; nearest of the 50 distances in the height table
		sub.l	-712(a1),d0
		asr.l	#8,d0
		move.w	-610(a1),d1
		divs.w	d1,d0
		andi.l	#$ffff,d0
		cmpi.w	#1,-590(a1)
		bne.w	x17f5c
		move.w	#49,d0
x17f5c:		cmp.w	#49,d0
		bls.w	x17f72
		ble.w	x17f70
		move.w	#49,d0
		bra.w	x17f72
x17f70:		clr.l	d0
x17f72:		lsl.l	#8,d0
		lsl.l	#1,d0
		add.l	height_table,d0
		sub.l	a6,d0
		move.w	d0,-602(a1)
		move.l	-640(a1),d2
		move.w	view_left,d0
		subi.w	#16,d0
		move.w	d0,strip_left
		move.w	view_bottom,d0
		move.w	d0,-608(a1)
		move.w	d0,-604(a1)
		movem.l	d0-d1,-(sp)
		move.l	#$200000,d0		; step in the texture for this cell width
		move.l	a3,d1
		rol.l	#8,d1
		divu.w	d1,d0
		move.l	d0,d1
		swap	d1
		swap	d0
		clr.w	d0
		rol.l	#8,d0
		tst.w	d1
		beq.w	x17fc6
		addq.w	#1,d0
x17fc6:		move.l	d0,$153d8
		movem.l	(sp)+,d0-d1
		clr.b	$179f6
		clr.b	$179f7
		subq.w	#1,-590(a1)		; rows left; three more after the last one
		bpl.w	o_row
		cmpi.w	#$fffd,-590(a1)
		bge.w	o_row
		move.w	#$ffff,d0
		bsr.w	$142f0
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- second layer over a cell (roofs, bridges)
o_roof:
		movem.l	d2/d6-d7,-(sp)
		move.b	#1,$179f9
		move.w	$179fa,d6
		move.w	$179fc,d7
		move.w	d1,-(sp)
		move.l	$17a10,d0
		beq.w	x18134
		movea.l	d0,a0
		move.w	(a0),d1
		clr.w	d2
		move.b	d1,d2
		move.w	d2,$17a0e
		andi.w	#$3f00,d1
		lsr.w	#3,d1
		addi.w	#$f400,d1
		tst.b	20(a1,d1.w)
		bpl.w	x180ce
		move.w	22(a1,d1.w),d2
		adda.l	16(a1,d1.w),a0
		clr.w	d1
		move.b	1(a0),d1
		move.w	d1,d0
		sub.w	$17a0e,d1
		ble.w	x180ce
		sub.w	d1,d2
		ble.w	x180ce
		add.w	$17a0e,d2
		move.w	d0,d1
		cmp.w	d0,d2
		bge.w	x18076
		sub.w	$17a0e,d2
		move.w	d2,d1
x18076:		sub.w	d0,d1
		neg.w	d1
		add.w	d0,d0
		add.w	-602(a1),d0
		move.w	(a6,d0.w),d0
		add.w	-622(a1),d0
		move.w	d0,$179fa
		add.w	d1,d1
		add.w	-602(a1),d1
		move.w	(a6,d1.w),d1
		add.w	-622(a1),d1
		move.w	d1,$179fc
		clr.l	$17a10
		tst.b	$179f7
		bne.w	x180d8
		move.b	#1,$179f7
		move.w	#$1388,$17a02
		move.w	#$ec78,$17a04
		bra.w	x18134
x180ce:		clr.b	$179f7
		bra.w	x18134
x180d8:		move.w	$17a02,$179fe
		move.w	$17a04,$17a00
		cmp.w	d6,d0
		ble.w	x180f4
		move.w	d0,d6
x180f4:		move.w	d6,$17a02
		cmp.w	$179fe,d6
		bge.w	x1810a
		move.w	$179fe,d6
x1810a:		cmp.w	d7,d1
		bge.w	x18112
		move.w	d1,d7
x18112:		move.w	d7,$17a04
		cmp.w	$17a00,d7
		ble.w	x18128
		move.w	$17a00,d7
x18128:		cmp.w	d7,d6
		bge.w	x18134
		clr.b	$179f9
x18134:		move.w	(sp)+,d1
		move.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		adda.w	d5,a0
		adda.w	d5,a0
		adda.l	16(a1,d1.w),a0
		move.w	22(a1,d1.w),d2
		clr.b	$179f8
		move.w	(a0),d1
		clr.w	d0
		move.b	d1,d0
		move.w	d0,roof_height
		andi.w	#$3f00,d1
		lsr.w	#3,d1
		addi.w	#$f400,d1
		swap	d1
		move.w	d0,d1
		sub.w	cell_height,d1
		ble.w	x182aa
		sub.w	d1,d2
		ble.w	x182aa
		add.w	cell_height,d2
		cmp.w	d0,d2
		bge.w	x18198
		sub.w	cell_height,d2
		move.w	d2,d1
		move.b	#1,$179f8
x18198:		sub.w	d0,d1
		neg.w	d1
		add.w	d0,d0
		move.w	(a6,d0.w),d0
		add.w	-630(a1),d0
		move.w	d0,roof_y
		move.w	-582(a1),d2
		move.w	d0,-582(a1)
		swap	d2
		move.w	$17a06,d2
		move.w	d0,$17a06
		move.w	d2,d0
		swap	d2
		cmp.w	$17a06,d0
		ble.w	x181da
		move.w	d0,-582(a1)
		move.w	$17a06,d0
x181da:		tst.b	$179f8
		bne.w	x181ea
		move.w	d2,d1
		bra.w	x181f4
x181ea:		add.w	d1,d1
		move.w	(a6,d1.w),d1
		add.w	-630(a1),d1
x181f4:		move.w	d1,$17a0c
		swap	d2
		move.w	$17a08,d2
		move.w	d1,$17a08
		move.w	d2,d1
		swap	d2
		cmp.w	$17a08,d1
		bge.w	x18222
		move.w	d1,$17a0c
		move.w	$17a08,d1
x18222:		move.w	d1,$17a0a
		tst.b	$179f6
		beq.w	x182a2
		sub.w	d0,d1
		ble.w	x182a2
		tst.b	$179f9
		beq.w	x1826a
		bra.w	x1828e
		tst.b	$179f7
		beq.w	x1828e
		move.w	$179fa,d6
		sub.w	d0,d6
		cmp.w	d6,d1
		bge.w	x1828e
		move.w	d1,d6
		clr.b	$179f8
		bra.w	x1828e
x1826a:		sub.w	d0,d6
		ble.w	x18284
		sub.w	d0,d7
		cmp.w	d7,d1
		bgt.w	x1828e
		clr.b	$179f8
		move.w	d6,d1
		bra.w	x1828e
x18284:		add.w	d0,d1
		move.w	d7,d0
		sub.w	d7,d1
		ble.w	x182a2
x1828e:		move.w	-604(a1),-(sp)
		move.w	$17a06,-604(a1)
		bsr.w	$15114
		move.w	(sp)+,-604(a1)
x182a2:		move.b	#1,$179f6
x182aa:		movem.l	(sp)+,d2/d6-d7
		bra.w	o_next_cell
