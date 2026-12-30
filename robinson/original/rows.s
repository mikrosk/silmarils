; The original's loop over the rows of cells, $17c9a-$18503 (replaced by
; landscape.s). in: a2 = window, a3 = map record
; Labels and comments are added; x... = address in the original.

		org	$17c9a
o_rows:
		movem.l	d0-d7/a0-a6,-(sp)
		move.w	#$8000,head_depth
		move.w	2(a2),d1		; depth of the first object of the window
		movea.l	objects,a1
		move.w	6(a1,d1.w),d1
		beq.w	x17cc0
		move.w	16(a1,d1.w),head_depth
x17cc0:		move.w	d1,head_object
		tst.w	162(a2)			; sky
		beq.w	x17cd2
		bsr.w	$18504
x17cd2:		clr.b	$17c7c
		clr.b	$17c7d
		clr.l	$17c96
		move.w	#1000,$17c80
		move.w	#1000,$17c84
		move.w	#1000,$17c88
		move.w	#1000,$17c82
		move.w	#1000,$17c86
		move.w	#1000,$17c8a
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
		bsr.w	$152d4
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
		bge.w	x17dd8
		move.w	d0,d1
x17dd8:		cmp.w	-640(a1),d3
		ble.w	x17ea6
x17de0:		move.w	d0,-606(a1)
		clr.w	d0
		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
		move.l	-636(a1),d2
		add.l	d2,-640(a1)
		cmp.w	-660(a1),d6		; outside the map: nothing, or mirrored
		bhi.w	x17e22
		cmp.w	-658(a1),d7
		bls.w	x17e6a
		cmpi.b	#1,-1022(a1)
		bne.w	x17e84
		move.w	d6,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d7
		bra.w	x17e4e
x17e22:		cmpi.b	#1,-1022(a1)
		bne.w	x17e84
		clr.w	d0
		cmp.w	-660(a1),d6
		blt.w	x17e3c
		move.w	-660(a1),d0
		add.w	d0,d0
x17e3c:		sub.w	d6,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d7
		bhi.w	x17e74
x17e4e:		blt.w	x17e62
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
x17e62:		suba.w	d7,a0
		suba.w	d7,a0
		bra.w	x17e78
x17e6a:		move.w	d6,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
x17e74:		adda.w	d7,a0
		adda.w	d7,a0
x17e78:		clr.w	d0
		move.b	1(a0),d0
		move.l	a0,$17c96
x17e84:		add.w	d0,d0
		add.w	-602(a1),d0
		move.w	(a6,d0.w),d0		; y from the height table
		add.w	-622(a1),d0
		move.w	d0,-608(a1)
		cmp.w	d1,d0
		ble.w	x17e9e
		move.w	d0,d1
x17e9e:		cmp.w	-640(a1),d3
		bgt.w	x17de0
x17ea6:		cmp.w	-660(a1),d4		; this cell: outside the map?
		bhi.w	x17ed2
		cmp.w	-658(a1),d5
		bls.w	x17f1a
		cmpi.b	#1,-1022(a1)
		bne.w	o_next_cell
		move.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d5
		bra.w	x17efe
x17ed2:		cmpi.b	#1,-1022(a1)
		bne.w	o_next_cell
		clr.w	d0
		cmp.w	-660(a1),d4
		blt.w	x17eec
		move.w	-660(a1),d0
		add.w	d0,d0
x17eec:		sub.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		cmp.w	-658(a1),d5
		bhi.w	x17f24
x17efe:		blt.w	x17f12
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
		adda.w	-658(a1),a0
x17f12:		suba.w	d5,a0
		suba.w	d5,a0
		bra.w	x17f28
x17f1a:		move.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
x17f24:		adda.w	d5,a0
		adda.w	d5,a0
x17f28:		clr.w	d0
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
		ble.w	x17f70
		move.w	d0,-582(a1)
		move.w	-604(a1),d0
x17f70:		sub.w	d0,d1			; height of the strip
		ble.w	x17f7a
		bsr.w	$15ad2			; draw it
x17f7a:		swap	d1
		tst.b	20(a1,d1.w)		; 0 ground, 1 plant, negative: second layer
		beq.w	x17f96
		bmi.w	o_roof
		cmpi.b	#1,20(a1,d1.w)
		bne.w	o_next_cell
		bsr.w	$17b1e
x17f96:		clr.w	$17c7c
o_next_cell:
		move.w	d3,strip_left		; next cell of the row
		clr.w	d0
		cmp.w	right_edge,d3
		bgt.w	x17fbe
		add.l	a4,d4
		addx.w	d0,d4
		add.l	a5,d5
		addx.w	d0,d5
		add.l	a3,d3
		addx.w	d0,d3
		bra.w	o_cell
x17fbe:		movem.l	(sp)+,d6-d7
		move.l	(sp)+,-640(a1)

; ---- the next row
o_next_row:
		move.l	d6,d4
		move.l	d7,d5
		move.l	-700(a1),d1		; exact start of the row
		add.l	d1,-680(a1)
		move.l	-696(a1),d1
		add.l	d1,-676(a1)
		cmpa.l	#1,a4			; move to it along the row: which cell comes first depends on this
		beq.w	x17ffc
		cmpa.l	#$ffff,a4
		beq.w	x18034
		cmpa.l	#1,a5
		beq.w	x1806c
		bra.w	x180a4
x17ffc:		add.w	-668(a1),d7
		tst.w	-700(a1)
		bpl.w	x18014
		bra.w	x18028
x1800c:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x18014:		cmp.w	-680(a1),d6
		blt.w	x1800c
		bra.w	x180dc
x18020:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x18028:		cmp.w	-680(a1),d6
		bgt.w	x18020
		bra.w	x180dc
x18034:		add.w	-668(a1),d7
		tst.w	-700(a1)
		bpl.w	x1804c
		bra.w	x18060
x18044:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x1804c:		cmp.w	-680(a1),d6
		blt.w	x18044
		bra.w	x180dc
x18058:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x18060:		cmp.w	-680(a1),d6
		bgt.w	x18058
		bra.w	x180dc
x1806c:		add.w	-672(a1),d6
		tst.w	-696(a1)
		bpl.w	x18084
		bra.w	x18098
x1807c:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x18084:		cmp.w	-676(a1),d7
		blt.w	x1807c
		bra.w	x180dc
x18090:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x18098:		cmp.w	-676(a1),d7
		bgt.w	x18090
		bra.w	x180dc
x180a4:		add.w	-672(a1),d6
		tst.w	-696(a1)
		bpl.w	x180bc
		bra.w	x180d0
x180b4:		sub.l	a4,d6
		subx.w	d0,d6
		sub.l	a5,d7
		subx.w	d0,d7
x180bc:		cmp.w	-676(a1),d7
		blt.w	x180b4
		bra.w	x180dc
x180c8:		add.l	a4,d6
		addx.w	d0,d6
		add.l	a5,d7
		addx.w	d0,d7
x180d0:		cmp.w	-676(a1),d7
		bgt.w	x180c8
		bra.w	x180dc
x180dc:		move.l	-594(a1),d1		; haze
		add.l	d1,-598(a1)
		move.b	-597(a1),shade
		move.l	-732(a1),d1		; depth of the next row
		add.l	d1,-736(a1)
		bpl.w	x180fc
		sub.l	d1,-736(a1)
x180fc:		move.l	-724(a1),d1
		add.l	d1,-728(a1)
		move.l	-636(a1),d3
		swap	d3
		movea.l	d3,a3
		move.l	-640(a1),d3
		swap	d3
		move.l	-624(a1),-632(a1)
		tst.w	-590(a1)		; last rows: keep the start on the screen
		bmi.w	x181a0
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
		bsr.w	$152d4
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
		bgt.w	x1818c
		move.w	#1,d1
x1818c:		move.l	-728(a1),d0		; horizon for this row
		divs.w	d1,d0
		add.w	-618(a1),d0
		andi.l	#$ffff,d0
		move.l	d0,-624(a1)
x181a0:		move.w	-736(a1),d0		; objects behind this row
		cmp.w	head_depth,d0
		bgt.w	x181b2
		bsr.w	$14d44
x181b2:		adda.w	-602(a1),a6
		move.l	-736(a1),d0		; nearest of the 50 distances in the height table
		sub.l	-712(a1),d0
		asr.l	#8,d0
		move.w	-610(a1),d1
		divs.w	d1,d0
		andi.l	#$ffff,d0
		cmpi.w	#1,-590(a1)
		bne.w	x181da
		move.w	#49,d0
x181da:		cmp.w	#49,d0
		bls.w	x181f0
		ble.w	x181ee
		move.w	#49,d0
		bra.w	x181f0
x181ee:		clr.l	d0
x181f0:		lsl.l	#8,d0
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
		clr.b	$17c7c
		clr.b	$17c7d
		subq.w	#1,-590(a1)		; rows left; three more after the last one
		bpl.w	o_row
		cmpi.w	#$fffd,-590(a1)
		bge.w	o_row
		move.w	#$ffff,d0
		bsr.w	$14d44
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- second layer over a cell (roofs, bridges)
o_roof:
		movem.l	d2/d6-d7,-(sp)
		move.b	#1,$17c7f
		move.w	$17c80,d6
		move.w	$17c82,d7
		move.w	d1,-(sp)
		move.l	$17c96,d0
		beq.w	x18386
		movea.l	d0,a0
		move.w	(a0),d1
		clr.w	d2
		move.b	d1,d2
		move.w	d2,$17c94
		andi.w	#$3f00,d1
		lsr.w	#3,d1
		addi.w	#$f400,d1
		tst.b	20(a1,d1.w)
		bpl.w	x18320
		move.w	22(a1,d1.w),d2
		adda.l	16(a1,d1.w),a0
		clr.w	d1
		move.b	1(a0),d1
		move.w	d1,d0
		sub.w	$17c94,d1
		ble.w	x18320
		sub.w	d1,d2
		ble.w	x18320
		add.w	$17c94,d2
		move.w	d0,d1
		cmp.w	d0,d2
		bge.w	x182c8
		sub.w	$17c94,d2
		move.w	d2,d1
x182c8:		sub.w	d0,d1
		neg.w	d1
		add.w	d0,d0
		add.w	-602(a1),d0
		move.w	(a6,d0.w),d0
		add.w	-622(a1),d0
		move.w	d0,$17c80
		add.w	d1,d1
		add.w	-602(a1),d1
		move.w	(a6,d1.w),d1
		add.w	-622(a1),d1
		move.w	d1,$17c82
		clr.l	$17c96
		tst.b	$17c7d
		bne.w	x1832a
		move.b	#1,$17c7d
		move.w	#$1388,$17c88
		move.w	#$ec78,$17c8a
		bra.w	x18386
x18320:		clr.b	$17c7d
		bra.w	x18386
x1832a:		move.w	$17c88,$17c84
		move.w	$17c8a,$17c86
		cmp.w	d6,d0
		ble.w	x18346
		move.w	d0,d6
x18346:		move.w	d6,$17c88
		cmp.w	$17c84,d6
		bge.w	x1835c
		move.w	$17c84,d6
x1835c:		cmp.w	d7,d1
		bge.w	x18364
		move.w	d1,d7
x18364:		move.w	d7,$17c8a
		cmp.w	$17c86,d7
		ble.w	x1837a
		move.w	$17c86,d7
x1837a:		cmp.w	d7,d6
		bge.w	x18386
		clr.b	$17c7f
x18386:		move.w	(sp)+,d1
		move.w	d4,d0
		add.w	d0,d0
		add.w	d0,d0
		movea.l	(a2,d0.w),a0
		adda.w	d5,a0
		adda.w	d5,a0
		adda.l	16(a1,d1.w),a0
		move.w	22(a1,d1.w),d2
		clr.b	$17c7e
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
		ble.w	x184fc
		sub.w	d1,d2
		ble.w	x184fc
		add.w	cell_height,d2
		cmp.w	d0,d2
		bge.w	x183ea
		sub.w	cell_height,d2
		move.w	d2,d1
		move.b	#1,$17c7e
x183ea:		sub.w	d0,d1
		neg.w	d1
		add.w	d0,d0
		move.w	(a6,d0.w),d0
		add.w	-630(a1),d0
		move.w	d0,roof_y
		move.w	-582(a1),d2
		move.w	d0,-582(a1)
		swap	d2
		move.w	$17c8c,d2
		move.w	d0,$17c8c
		move.w	d2,d0
		swap	d2
		cmp.w	$17c8c,d0
		ble.w	x1842c
		move.w	d0,-582(a1)
		move.w	$17c8c,d0
x1842c:		tst.b	$17c7e
		bne.w	x1843c
		move.w	d2,d1
		bra.w	x18446
x1843c:		add.w	d1,d1
		move.w	(a6,d1.w),d1
		add.w	-630(a1),d1
x18446:		move.w	d1,$17c92
		swap	d2
		move.w	$17c8e,d2
		move.w	d1,$17c8e
		move.w	d2,d1
		swap	d2
		cmp.w	$17c8e,d1
		bge.w	x18474
		move.w	d1,$17c92
		move.w	$17c8e,d1
x18474:		move.w	d1,$17c90
		tst.b	$17c7c
		beq.w	x184f4
		sub.w	d0,d1
		ble.w	x184f4
		tst.b	$17c7f
		beq.w	x184bc
		bra.w	x184e0
		tst.b	$17c7d
		beq.w	x184e0
		move.w	$17c80,d6
		sub.w	d0,d6
		cmp.w	d6,d1
		bge.w	x184e0
		move.w	d1,d6
		clr.b	$17c7e
		bra.w	x184e0
x184bc:		sub.w	d0,d6
		ble.w	x184d6
		sub.w	d0,d7
		cmp.w	d7,d1
		bgt.w	x184e0
		clr.b	$17c7e
		move.w	d6,d1
		bra.w	x184e0
x184d6:		add.w	d0,d1
		move.w	d7,d0
		sub.w	d7,d1
		ble.w	x184f4
x184e0:		move.w	-604(a1),-(sp)
		move.w	$17c8c,-604(a1)
		bsr.w	$15bb6
		move.w	(sp)+,-604(a1)
x184f4:		move.b	#1,$17c7c
x184fc:		movem.l	(sp)+,d2/d6-d7
		bra.w	o_next_cell
