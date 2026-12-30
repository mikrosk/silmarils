; Place and size of the pictures that stand in the 3D view: plants of the map,
; objects, animals.
;
; The original's projection (original/projection.s) cuts the rotated position and
; the depth to whole map units and cuts the quotients; size and hot spot are cut
; again after it (original/plant.s, original/object.s). The error depends on
; where the camera is: when the camera moves, a picture that should drift slowly
; over the screen jumps to and fro by some pixels, most of all with the small
; steps of camera.s.
;
; Here the camera's position has 4 and the rotated position 9 fraction bits, and
; only the finished coordinates on the screen are rounded: left edge, bottom edge,
; width and height. The depth stays in whole units: it is only compared with rows
; and limits.
;
; What is out of view (behind the camera, far outside at the side) goes the
; engine's way. The factors of the projection are the window's (the menu settings
; "level of detail" and "3D window" change them). A plant nearer than the
; engine's limit or beyond the largest depth is not drawn: the engine would decide
; that with its own, whole depth, and draw one more picture of another size.
;
; The search for the object under the mouse pointer runs the same routines.
;
; Window record (a2): 10, 12 centre, 22 x, 24 y, 26 z, 112 and 118 distance and
; factor of x, 116 and 122 the same of y and size, 146 and 148 smallest and
; largest depth.
; Picture: 2 width - 1, 4 height - 1, 1 bit 5 = double size.
; Hot spot: 4 x, 6 y from the centre.

WINDOW		equ	view_window		; long, window record of the view being drawn
CELLHEIGHT	equ	cell_height		; word
SPR		equ	pic_address		; result for an object: 0 picture.l, 4 left, 6 top,
						; 8 depth, 10 mirror.b, 12 height - 1, 14 width - 1,
						; 16, 18 scale

; ---- patched places

		org	at_plantcell			; plants: height of the cell
; original:
;		move.w	cell_height,d2
; new:
		jsr	spr_cell

		org	at_objectpos			; objects: the position is projected
; original:
;		move.w	d3,pic_left
; new:
		jsr	spr_object

; replaced or bypassed routines, to read: original/projection.s, original/plant.s, original/object.s

		ADDED
		mc68020

		dc.b	"LND1"			; for test scripts, see main.s: address and size of the camera's fields
		dc.w	sm_vars+sm_fld,sm_size

; Called from at_plantcell: fills in the record of the picture. Continues at the call of
; the drawing routine (plant_draw), or behind the replaced instruction if the engine
; has to do it.
; in:  a0 = record of the picture, a1 = map (cell types at a1 + 16 + type),
;      d0, d1 = position of the cell - camera, d7.w = type, a3 = picture
; out: no register changed, or d2/a2 as after the replaced instruction
spr_cell:	movem.l	d0-d7/a0-a6,-(sp)
		lea	stinit(pc),a2
		adda.l	#CELLHEIGHT-stinit,a2
		move.w	(a2),d2
		sub.w	-612(a1),d2
		movea.l	WINDOW-CELLHEIGHT(a2),a2
		bsr.w	spr_view
		bmi.w	.other
		cmp.w	146(a2),d5
		blt.w	.none			; nearer than plants are drawn
		move.w	30(sp),d7		; type
		move.w	d5,16(a0)
		move.w	28(a1,d7.w),34(a0)
		moveq	#0,d3
		move.b	21(a1,d7.w),d3		; the picture is reduced by 2^d3
		move.b	d3,28(a0)
		lea	stinit(pc),a4
		adda.l	#no_hotspot-stinit,a4	; hot spot in the centre, not mirrored
		move.l	a3,d2
		adda.l	(a3),a3
		cmpi.b	#3,(a3)
		bne.s	.picture
		movea.l	a3,a4			; with a hot spot: the picture is another one
		move.w	2(a3),d4
		add.w	d4,d4
		add.w	d4,d4
		ext.l	d4
		add.l	d4,d2
		movea.l	d2,a3
		adda.l	(a3),a3
.picture:	move.l	d2,8(a0)
		move.b	1(a4),48(a0)
		move.l	d6,d2
		lsr.l	#5,d2
		move.w	d2,44(a0)
		move.w	d2,46(a0)
		btst	#5,1(a3)
		bne.s	.double
		addq.w	#1,d3
.double:	bsr.w	spr_place
		move.w	d0,12(a0)
		move.w	d1,14(a0)
		move.w	d4,40(a0)
		move.w	d7,42(a0)
		movem.l	(sp)+,d0-d7/a0-a6
		addi.l	#plant_draw-plant_next,(sp)
		rts
.other:		addq.w	#1,d7
		beq.s	.engine
.none:		movem.l	(sp)+,d0-d7/a0-a6	; too near or too far: no picture
		addi.l	#plant_drawn-plant_next,(sp)
		rts
.engine:	movem.l	(sp)+,d0-d7/a0-a6
		lea	stinit(pc),a2
		adda.l	#CELLHEIGHT-stinit,a2
		move.w	(a2),d2
		rts

; Called from at_objectpos: computes the place and size of an object. Continues at the
; end of the engine's routine (object_drawn), or behind the replaced instruction if the
; engine has to do it.
; in:  a0 = object, a1 = hot spot, a2 = window, a3 = picture;
;      d3-d6 = result of the engine's projection: x, y, depth, scale
; out: SPR; d0-d2/d7/a5 changed (the engine's routine restores all registers)
spr_object:	movem.l	d3-d6/a4,-(sp)
		tst.w	d5
		bmi.s	.engine			; beyond the largest depth
		movem.w	22(a0),d0-d2
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		sub.w	26(a2),d2
		bsr.s	spr_view
		bmi.s	.engine
		moveq	#0,d3
		move.b	28(a0),d3		; size: 0-7 reduced by 2^d3, from 8 on (d3 - 8)/64
		btst	#5,1(a3)
		beq.s	.single
		add.l	d6,d6
.single:	cmpi.b	#8,d3
		blt.s	.reduced
		subq.w	#8,d3
		mulu.l	d3,d6
		lsr.l	#3,d6
		moveq	#3,d3
.reduced:	addq.w	#1,d3
		movea.l	a1,a4
		lea	stinit(pc),a5
		adda.l	#SPR-stinit,a5
		move.w	10(sp),8(a5)		; the engine's depth: order of drawing
		move.l	d6,d2
		lsr.l	#5,d2
		move.w	d2,16(a5)
		move.w	d2,18(a5)
		bsr.w	spr_place
		move.w	d0,4(a5)
		move.w	d1,6(a5)
		move.w	d7,12(a5)
		move.w	d4,14(a5)
		movem.l	(sp)+,d3-d6/a4
		addi.l	#object_drawn-object_next,(sp)
		rts
.engine:	movem.l	(sp)+,d3-d6/a4
		lea	stinit(pc),a5
		adda.l	#SPR-stinit,a5
		move.w	d3,4(a5)
		rts

; Rotation and projection with the camera of landscape.s.
; in:  d0, d1, d2.w = x, y, z - the camera's (window a2), whole units
; out: N clear: d0, d1 = x, y on the screen * 8, d5 = depth, d6 = pixels per
;      unit * 2^13; N set: not computed here, d7 = -2: beyond the largest depth
;      d0-d7/a4-a5 changed
spr_view:	move.w	#2000,d6
		move.w	#4000,d7
		add.w	d6,d0
		cmp.w	d7,d0
		bhi.w	.no
		add.w	d6,d1
		cmp.w	d7,d1
		bhi.w	.no
		sub.w	d6,d0
		sub.w	d6,d1
		lea	stinit(pc),a5
		adda.l	#view-stinit,a5
		movem.w	v_fx(a5),d3-d5
		ext.l	d0
		ext.l	d1
		ext.l	d2
		lsl.l	#4,d0
		lsl.l	#4,d1
		lsl.l	#4,d2
		add.l	d3,d0
		add.l	d4,d1
		add.l	d5,d2
		exg	d0,d1			; d0 = y, d1 = x, d2 = z, * 16
		move.l	v_cos(a5),d3		; * 16384
		move.l	v_sin(a5),d4
		move.l	d0,d5
		muls.l	d3,d5
		muls.l	d4,d0
		muls.l	d1,d4
		muls.l	d3,d1
		sub.l	d4,d5
		add.l	d1,d0
		moveq	#9,d1
		asr.l	d1,d0
		asr.l	d1,d5
		bmi.w	.no
		moveq	#9,d3
		move.l	d5,d1
		lsr.l	d3,d1			; whole units
		move.w	148(a2),d4
		ext.l	d4
		cmp.l	d4,d1
		bgt.w	.far
		move.l	d0,d4			; limits: with the factors of the normal view the products below stay within 31 bits
		addi.l	#900<<9,d4
		cmpi.l	#1800<<9,d4
		bhi.w	.no
		move.l	d5,d4
		asr.l	#4,d4
		muls.l	v_pit(a5),d4
		asr.l	#8,d4
		asr.l	#2,d4
		lsl.l	#5,d2
		add.l	d4,d2			; height, * 512
		move.l	d2,d4
		addi.l	#3500<<9,d4
		cmpi.l	#7000<<9,d4
		bhi.s	.no

		moveq	#0,d4
		move.w	112(a2),d4
		lsl.l	d3,d4
		add.l	d5,d4
		ble.s	.no
		moveq	#0,d6
		move.w	118(a2),d6		; the window's factor of x
		lsl.l	#3,d6
		muls.l	d6,d0
		bvs.s	.no
		divs.l	d4,d0
		moveq	#0,d4
		move.w	116(a2),d4
		lsl.l	d3,d4
		add.l	d5,d4
		ble.s	.no
		moveq	#0,d6
		move.w	122(a2),d6		; and of y
		lsl.l	#3,d6
		move.l	d6,d7
		neg.l	d7
		muls.l	d7,d2
		bvs.s	.no
		swap	d6
		lsl.l	#3,d6			; * 2^22
		divs.l	d4,d6
		divs.l	d4,d2
		move.l	d1,d5
		move.w	10(a2),d3
		ext.l	d3
		lsl.l	#3,d3
		add.l	d3,d0
		move.w	12(a2),d1
		ext.l	d1
		lsl.l	#3,d1
		add.l	d2,d1
		moveq	#0,d7
		rts
.no:		moveq	#-1,d7
		rts
.far:		moveq	#-2,d7			; beyond the largest depth
		rts


; Place and size of a picture.
; in:  d0, d1 = x, y * 8, d6 = pixels per unit * 2^13, d3 = the picture is
;      reduced by 2^d3 / 2, a3 = picture, a4 = hot spot
; out: d0 = left, d1 = top, d4 = width - 1, d7 = height - 1; d2/d3/d6 changed
spr_place:	addi.w	#9,d3
		moveq	#0,d7
		move.w	4(a3),d7
		move.l	d7,d2
		addq.l	#1,d7
		mulu.l	d6,d7
		lsr.l	d3,d7			; height * 8
		lsr.w	#1,d2
		sub.w	6(a4),d2
		ext.l	d2
		muls.l	d6,d2
		asr.l	d3,d2
		sub.l	d2,d1
		add.l	d7,d1			; bottom * 8
		addq.l	#4,d1
		asr.l	#3,d1
		addq.l	#4,d7
		lsr.l	#3,d7
		bne.s	.high
		moveq	#1,d7
.high:		sub.l	d7,d1
		moveq	#0,d4
		move.w	2(a3),d4
		move.l	d4,d2
		addq.l	#1,d4
		mulu.l	d6,d4
		lsr.l	d3,d4			; width * 8
		lsr.w	#1,d2
		sub.w	4(a4),d2
		ext.l	d2
		muls.l	d6,d2
		asr.l	d3,d2
		sub.l	d2,d0
		addq.l	#4,d0
		asr.l	#3,d0
		addq.l	#4,d4
		lsr.l	#3,d4
		bne.s	.wide
		moveq	#1,d4
.wide:		subq.l	#1,d4
; The drawing routine derives one step for both directions from the height:
; the last column must not be outside the picture.
		moveq	#0,d2
		move.w	4(a3),d2
		addq.l	#1,d2
		lsl.l	#8,d2
		divu.w	d7,d2			; the step, * 256
		subq.l	#1,d7
		move.w	d2,d6
		mulu.w	d4,d6
		moveq	#0,d3
		move.w	2(a3),d3
		addq.l	#1,d3
		lsl.l	#8,d3
		cmp.l	d3,d6
		blo.s	.inside
		subq.l	#1,d3
		divu.w	d2,d3
		moveq	#0,d4
		move.w	d3,d4
.inside:	rts

		mc68000
