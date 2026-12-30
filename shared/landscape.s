; The landscape of the 3D view: every square of the map at its exact place.
;
; The map is a grid of corners, 16 units apart, each with a cell: a height (0 = a
; hole), a type (its texture, a plant or a second layer on it) and a brightness.
; The ground between four corners is a square; the engine has a routine that
; fills a strip with upright sides, a slanted top edge and a level bottom with the
; texture of a cell (draw_strip), and one with a slanted bottom edge for the
; second layer (draw_roofstrip).
;
; The original (original/corners.s, rowsetup.s, rows.s) goes through the map in
; rows at a right angle to the view and draws one strip per corner, all corners of
; a row at the row's depth and at equal distances on the screen. That is fast and
; has no gaps, but a cell is drawn up to a cell beside its place, and when the
; camera moves by less than the script's steps (camera.s) the cells jump.
;
; Here every corner is projected on its own and every square is drawn from its
; four corners. The camera's position and angles are taken with fractions from
; the five fields at sm_vars: camera.s fills them in START060.PRG; in the other
; programs steps.s has them, the camera stands on whole values there.
;
; - Chains. A chain is a line of corners that follows a line of equal depth: one
;   corner per column (the map's axis nearer to the screen's x), stepping to the
;   next map line where needed. The squares between two chains are a row.
;   Rows are drawn from far to near, the squares of a row from both ends towards
;   the eye's column (x is projected from a point behind the camera; the eye's
;   column is the column of that point). So a square is always drawn after the
;   ones that it can cover. A chain steps only on the side of the eye's column
;   where a step leads away from the camera towards that column; there a square
;   has its two corners on the eye's side one chain nearer. On the other side the
;   chains follow the map's lines: steps there would break the order.
; - A square is drawn as strips that hang from its edges seen from above: the
;   side edge away from the eye's column and the far edge (in the eye's column:
;   both side edges). They reach down to the lowest corner of the square; the
;   squares drawn later cover what is too much. No gaps: the edges from which the
;   next squares hang are never below that bottom.
; - Left out: a square whose corners run the other way round on the screen (seen
;   from below), if the squares behind it reach down to its near edges anyway; a
;   strip whose top edge has one line of difference is drawn level at its lower
;   end. Both only save time.
; - The cell of a square. A square that rises by STEEP or more shows the cell of
;   its highest corner: a wall looks like its top, from every side. A flatter one
;   shows the cell of its corner with the smallest coordinates: the square in
;   which the game's logic finds that cell (water under the hero). The original
;   takes the far right corner as seen by the camera, so its cells change their
;   squares with the direction of view.
; - Plants stand on corners. Those of a chain are drawn after the row on its near
;   side, objects before a row if they are farther than its far chain.
; - Second layer (roofs, bridges): a square whose four corners have one carries a
;   solid between the lines f and c of the corners (roof). Its top and bottom
;   face and the side faces at its border are drawn as parts between the corners.
;   The solid ends at the plane through the camera at a right angle to the view:
;   a square behind that plane is left out, one that the plane crosses is cut
;   there (clip), and the cut gets a face. So the rock is closed when the eye is
;   beside it, under it or in it. (The original draws one upright strip from c to
;   f per cell and row, down to its last row 16 to 32 units before the camera.)
; - Nearer than the window's limit (16 units) the original draws nothing and lets
;   the last row reach the bottom of the picture. Here the ground is drawn nearer
;   where it lies at least LOWEST below the eye (water: the eye is 12 above it);
;   higher corners are cut off, and the squares before them reach the bottom.
; - Outside the map there is nothing, like a hole. (The map record has a mode
;   "mirrored outside", -1022; the game's scripts never set it, it is not
;   supported here.)
; - What is under the mouse pointer is found by drawing without output (flag
;   PICK): the engine's strip routine takes the whole rectangle of a strip as its
;   cell then. pickedge makes that rectangle begin at the height of the strip's
;   top edge in the pointer's column, so that a click above a slanted edge finds
;   what the picture shows there.
; - 1/(depth + constant) comes from a table with steps of 1/4 unit below a depth
;   of 420, of one unit beyond. It lies in the memory of the engine's table of 50
;   distances x 256 heights, which is not needed, and so do the buffers of three
;   chains and the table of the chains' steps.
;
; The code replaces the original's three routines at their addresses and uses
; more places whose code nothing runs then: two routines that only the
; original's rows called (rowstart_code), the rest of the set-up of the height
; table (heights_code), the original's conversion to bitplanes (c2p_loop, see
; c2p.s), nine pieces of code that the original itself never reaches (each is
; described at its place) and the free area. It is position independent and has
; no absolute longs (patch.py takes the relocation entries of replaced routines
; out of the program); calls between far places are bsr.l.
; Three groups of routines (tables; plants to typerec; faceslab) have their own
; place in the address file: in a program whose areas have other sizes they
; stand elsewhere.
;
; Rotated coordinates have 20 fraction bits, so that the high word counts 1/16
; units: |coordinate| < 2048.
;
; x on the screen = centre + side * fx / (depth + cx)
; y on the screen = centre - fy * p + (z + cy * p - height) * fy / (depth + cy)
; with p = sine of the pitch, fx, cx, fy, cy = 118, 112, 122, 116 of the window
;
; Window record (a2): 2 number, 10, 12 centre, 14-20 left, top, width - 1,
; height - 1, 22 x, 24 y, 26 z, 52 pitch, 56 yaw, 102, 108 smallest, largest
; depth, 162 sky, 168 factor of the sky's scroll position.
; Map record (a1, a3): -960 cell size 2^n, -964 bytes from x to x + 1 (y to
; y + 1: 2), -660, -658 largest x, y.
; Cell: type.b (bits 0-5; 6-7 brightness), height.b (0 = hole).  Type record at
; a1 + 32 * (type - 96): 4.l picture, 16.l picture of the plant or offset of the
; second layer's cell, 20.b 0 ground, 1 plant, < 0 second layer, 22.w how high the
; second layer reaches above the ground.

; the camera of a picture, at view; also used by sprites.s
v_sin		equ	0			; sine and cosine of the yaw, * 16384
v_cos		equ	4
v_pit		equ	8			; sine of - pitch
v_fx		equ	12			; whole - shown position, 1/16 units
v_fy		equ	14
v_fz		equ	16
v_x		equ	20			; 16 fraction bits
v_y		equ	24
v_z		equ	28
v_yaw		equ	32

; ---- patched places

		org	at_heights			; opening a 3D window: height table
; original:
;		movea.l	height_table,a0
; new:
		jsr	tables

		org	at_heightskip			; skip the rest of the height table
; original:
;		clr.w	d0
;		moveq	#49,d2
; new:
		bra.w	heights_rest

		org	at_skyline			; sky: line of the horizon - centre
; original:
;		move.w	-850(a3),d0		; far corner of the view
; new:
		bsr.w	sky_y

		org	at_skyscroll			; sky: scroll position
; original:
;		move.w	56(a2),d0		; yaw, whole degrees
;		muls.w	168(a2),d0
;		lsr.l	#8,d0
; new:
		bsr.w	sky_x
		nop
		nop
		nop

		org	at_skyodd			; sky: odd positions, too
; original:
;		andi.w	#$fffe,d0
; new:
		nop
		nop

		org	at_skywords			; sky: words up to its right edge - 1, rounded up
; original:
;		lsr.w	#1,d0
;		subq.w	#1,d0
; new:
		subq.w	#1,d0
		lsr.w	#1,d0

; replaced or bypassed routines, to read: original/corners.s, original/rows.s, original/rowsetup.s,
; original/rowstart.s, original/sky.s, original/heights.s, original/c2p.s

		mc68020

START		equ	rows_code
END		equ	rows_end
ROWS		equ	rowsetup_code
ROWSEND		equ	rowsetup_end
CAMERA		equ	corners_code
CAMEND		equ	corners_end
SKY		equ	draw_sky
STRIP		equ	draw_strip
STRIP2		equ	draw_roofstrip
PLANT		equ	draw_plant
OBJECTS		equ	draw_objects

; engine's variables, relative to a6
B		equ	view
PREVX		equ	strip_left-B		; left edge of a strip
CELL_H		equ	cell_height-B
SHADE		equ	shade-B
TABLE		equ	height_table-B
MAP		equ	map_columns-B
PICK		equ	search_on-B		; byte: the routines look for the cell under the mouse pointer
MOUSEX		equ	search_x-B		; its x
HEADDEPTH	equ	head_depth-B
HEAD		equ	head_object-B
OBJ		equ	objects-B
LEFT		equ	view_left-B
BOTTOM		equ	view_bottom-B
TEXSTEP		equ	texture_step-B
RIGHT		equ	right_edge-B
L_CUT		equ	roof_slanted-B		; second layer: the bottom edge of the strip is slanted
L_08		equ	roof_right-B		; its right end,
L_0A		equ	roof_lower-B		; lower end
L_0C		equ	roof_upper-B		; and upper end
PEND		equ	pending_lines-B		; lines below that upper end which the engine's routine has not drawn yet

HOLE		equ	20000			; y of a hole
STEEP		equ	8			; a square that rises this much shows the cell of its highest corner
NEARTAB		equ	64*16			; depth 0 in the table in steps of 1/4 from -64
FARTAB		equ	8192-384*4		; depth 0 in the table in steps of 1 from 384
LOWEST		equ	4			; units below the eye: this ground is out of the picture at g_last
CUT		equ	0			; depth of the plane that cuts the second layer off
; plants reach up to 55 units to the side: corners beside the picture where only they
; are drawn
SIDEL		equ	2			; left, further than the three that are projected anyway
SIDER		equ	3			; right
MAXDEPTH	equ	1860
; behind the table of 1/(depth + constant): three buffers for the corners of a chain, 16 bytes each:
; 0 x.w, 2 factor of y.w, 4 address of the cell.l (0: outside the map), 8 y.w,
; 10 height.b, type.b of the cell, 12.b the chain steps between this corner and the next;
; in front of them 0 column of the first corner.w, 2 number of corners.w
BUFN		equ	201+SIDEL+SIDER
BUFSIZE		equ	16+BUFN*16
BUF0		equ	8192+1536*4+16
STEPS		equ	BUF0-16+3*BUFSIZE	; steps of the chains at the columns -128 to 127, see ground
COUNT		equ	256			; and how many there are between a column and the eye's
; ---- called for every picture, before anything is drawn: its camera
; in:  a2 = window, a3 = map record
; out: view: v_...; 148(a2); fields of the map record; no register changed
		org	CAMERA			; corners of the view -> camera with fractions
camera:		movem.l	d0-d7/a0-a6,-(sp)
		move.w	108(a2),d0
		sub.w	-1010(a3),d0
		move.w	d0,148(a2)
		move.l	10(a2),-620(a3)
		move.l	22(a2),-616(a3)
		move.w	26(a2),-612(a3)
		lea	view(pc),a6
		movea.l	a6,a5
		adda.l	#sm_vars+sm_fld-view,a5	; the camera's fields (camera.s or steps.s)
		move.w	22(a2),d0
		bsr.s	.value
		move.l	d0,v_x(a6)
		move.w	d2,v_fx(a6)
		move.w	24(a2),d0
		bsr.s	.value
		move.l	d0,v_y(a6)
		move.w	d2,v_fy(a6)
		move.w	26(a2),d0
		bsr.s	.value
		move.l	d0,v_z(a6)
		move.w	d2,v_fz(a6)
		move.w	52(a2),d0
		bsr.s	.value
		neg.l	d0
		bsr.s	sine
		move.l	d0,v_pit(a6)
		neg.l	d0
		bsr.s	.round
		move.w	d0,-656(a3)
		move.w	56(a2),d0
		bsr.s	.value
		move.l	d0,v_yaw(a6)
		bsr.s	sine
		move.l	d0,v_sin(a6)
		bsr.s	.round
		move.w	d0,-652(a3)
		move.l	v_yaw(a6),d0
		addi.l	#90<<16,d0
		bsr.s	sine
		move.l	d0,v_cos(a6)
		bsr.s	.round
		move.w	d0,-650(a3)
		movem.l	(sp)+,d0-d7/a0-a6
		rts
.round:		add.w	#16,d0			; the engine's sines: * 512
		asr.w	#5,d0
		rts
; in:  d0.w = whole value in the window record, a5 = the camera's field for it
; out: d0.l = the shown value with its fraction, d2.w = whole - shown value in
;      1/16, a5 = next field; d1/d3 changed
.value:		swap	d0
		clr.w	d0
		move.l	2(a5),d1
		lea	sm_size(a5),a5
		move.l	d1,d3
		addi.l	#$8000,d3
		clr.w	d3
		move.l	d0,d2
		cmp.l	d0,d3
		bne.s	.whole			; the field is not of this view, or holds nothing (steps.s)
		move.l	d1,d0
.whole:		sub.l	d0,d2
		asr.l	#8,d2
		asr.l	#4,d2
		rts

; in:  d0.l = angle in degrees, 16 fraction bits
; out: d0.l = sine * 16384; d1-d3/a0 changed
sine:		tst.l	d0
		bpl.s	.pos
		addi.l	#360<<16,d0
		bra.s	sine
.pos:		cmpi.l	#360<<16,d0
		blt.s	.full
		subi.l	#360<<16,d0
		bra.s	.pos
.full:		moveq	#0,d3
		cmpi.l	#180<<16,d0
		blt.s	.half
		subi.l	#180<<16,d0
		moveq	#-1,d3
.half:		cmpi.l	#90<<16,d0
		ble.s	.quarter
		neg.l	d0
		addi.l	#180<<16,d0
.quarter:	moveq	#0,d1
		move.w	d0,d1
		swap	d0
		add.w	d0,d0
		lea	sines(pc),a0
		adda.w	d0,a0
		moveq	#0,d0
		move.w	(a0)+,d0
		move.w	(a0),d2
		sub.w	d0,d2
		ext.l	d2
		muls.l	d2,d1
		addi.l	#$8000,d1
		swap	d1
		ext.l	d1
		add.l	d1,d0
		eor.l	d3,d0
		sub.l	d3,d0
		rts

		include	"sines.i"

		assert	*<=camera_end

		org	place_tables
; ---- called from at_heights when a 3D window is opened: makes the table of
; factor / (depth + distance), pairs of words for x and y
; in:  a3 = map record
; out: no register changed
tables:		movem.l	d0-d7/a0-a6,-(sp)
		lea	view(pc),a6
		move.l	TABLE(a6),d0
		add.l	#15,d0
		and.w	#-16,d0
		movea.l	d0,a5
		move.l	#-64*8+1,d4		; depth * 8, middle of the step
		moveq	#2,d5
		move.w	#2047,d6
		bsr.s	.fill
		move.l	#384*8+4,d4
		moveq	#8,d5
		move.w	#1535,d6
		bsr.s	.fill
		movem.l	(sp)+,d0-d7/a0-a6
		rts
.fill:		move.w	-938(a3),d0
		move.w	-940(a3),d1
		moveq	#15,d3			; 12 fraction bits
		bsr.s	.one
		move.w	-934(a3),d0
		move.w	-936(a3),d1
		moveq	#14,d3			; 11 fraction bits: up to 16 pixels per unit
		bsr.s	.one
		add.l	d5,d4
		dbf	d6,.fill
		rts
.one:		ext.l	d0
		ext.l	d1
		lsl.l	#3,d1
		add.l	d4,d1
		move.l	#32767,d2
		tst.l	d1
		ble.s	.max
		asl.l	d3,d0
		divs.l	d1,d0			; factor / distance
		cmp.l	d2,d0
		bge.s	.max
		move.l	d0,d2
.max:		move.w	d2,(a5)+
		rts

		dcb.b	tables_end-*,0		; (an error here means: code too long)

		org	place_plants
; ---- draws the plants that stand on the corners of the chain in buffer a
; in:  a1 = map record
; out: d0/d1/d3-d5/a0/a2 changed
plants:		movea.l	g_bufa(a6),a2
		tst.b	-9(a2)
		beq.s	.none
		move.w	-14(a2),d3
		bra.s	.next
.corner:	tst.b	13(a2)
		ble.s	.step
		movea.l	4(a2),a0
		move.w	(a0),d1
		andi.w	#$3f00,d1
		lsr.w	#3,d1
		subi.w	#3072,d1
		moveq	#0,d0
		move.b	10(a2),d0
		move.w	d0,CELL_H(a6)
		bsr.s	cellxy
		bsr.w	PLANT
.step:		lea	16(a2),a2
.next:		dbf	d3,.corner
.none:		rts

; in:  a0 = cell, a1 = map record
; out: d4, d5 = its x, y in the map
cellxy:		move.l	a0,d4
		sub.l	g_base(a6),d4
		divu.w	-964(a1),d4		; bytes from x to x + 1
		move.l	d4,d5
		swap	d5
		lsr.w	#1,d5
		rts

; the next chain towards the camera
next:		move.l	g_dd(a6),d0
		sub.l	d0,g_d(a6)
		move.l	g_da(a6),d0
		add.l	d0,g_a(a6)
		move.w	g_sr(a6),d0
		add.w	d0,g_j(a6)
		rts

; ---- called from at_skyscroll in the routine that draws the sky
; in:  a2 = window
; out: d0.w = position of the sky in pixels; d1 changed
sky_x:		move.l	view+v_yaw(pc),d0
		asr.l	#8,d0
		move.w	168(a2),d1
		ext.l	d1
		muls.l	d1,d0
		swap	d0
		rts

; ---- called from at_skyline: horizon = line of height 0 at the largest depth
; in:  a2 = window
; out: d0.w = line of the horizon - centre of the window
sky_y:		move.w	108(a2),d0
		lsl.w	#2,d0
		movem.l	a0,-(sp)
		movea.l	view+g_tab(pc),a0
		lea	FARTAB(a0),a0
		move.w	2(a0,d0.w),d0
		movem.l	(sp)+,a0
		muls.w	view+g_z(pc),d0
		add.l	view+g_yr(pc),d0
		swap	d0
		sub.w	12(a2),d0
		rts

; in:  a0 = cell
; out: d7.w = its type record
typerec:	move.w	(a0),d7
		andi.w	#$3f00,d7
		lsr.w	#3,d7
		subi.w	#3072,d7
		rts

		dcb.b	plants_end-*,0		; (an error here means: code too long)


; ---- Here the original has two routines that project the start of a row (original/rowstart.s). Only
; its rows called them.
		org	rowstart_code			; start of a row on the screen -> haze, line
; ---- haze of the farthest row and its change from row to row (window: 152 on, 158
; near, 160 far)
; in:  a1 = map record, a2 = window, d0.w = number of rows
; out: d0-d2 changed
haze:		clr.l	-594(a1)
		moveq	#0,d1
		move.w	158(a2),d1
		swap	d1
		move.l	d1,-598(a1)
		tst.w	152(a2)
		beq.s	.none
		move.l	#6<<16,d2
		cmp.l	d2,d1
		bgt.s	.from
		moveq	#0,d2
.from:		tst.w	152(a2)
		bmi.s	.step
		moveq	#0,d2
		move.w	160(a2),d2
		swap	d2
		subq.l	#1,d2
.step:		move.l	d2,-598(a1)
		sub.l	d2,d1
		addq.w	#1,d0
		ext.l	d0
		divs.l	d0,d1
		move.l	d1,-594(a1)
.none:		rts

; in:  a3 = corner, d0.w = height
; out: d0.w = y
line:		tst.w	d0
		beq.s	.hole
		lsl.w	#5,d0
		neg.w	d0
		add.w	g_z(a6),d0
		muls.w	2(a3),d0
		add.l	g_yr(a6),d0
		swap	d0
		rts
.hole:		move.w	#HOLE,d0
		rts

		dcb.b	rowstart_end-*,0		; (an error here means: code too long)

; ---- Here the original fills its table of heights (original/heights.s); the patch at at_heightskip jumps
; over it.
		org	heights_code			; table of heights -> strip
; ---- one strip: hangs from an edge down to the lowest corner of the square
; in:  d5, d6 = left, right end; d1, d2 = y there; d7 = type record | bottom;
;      a0 = cell, a1 = map record
; out: d0-d3 changed
strip:		cmp.w	d5,d6
		ble.s	.none
		move.w	d2,-604(a1)		; y at the right end
		move.w	d1,d0
		cmp.w	d2,d0
		ble.s	.upper
		exg	d0,d2
.upper:		move.w	d2,d3			; d0 = upper, d2 = lower end of the top edge
		sub.w	d0,d3
		subq.w	#1,d3
		bhi.s	.slanted
		move.w	d2,d0			; one line of difference: level at the lower end; the
		move.w	d2,-604(a1)		; squares behind reach down to there
.slanted:	move.w	d2,-582(a1)
		move.l	d7,d1
		sub.w	d0,d1
		ble.s	.none
		move.w	d5,PREVX(a6)
		move.w	d6,d3
		tst.b	PICK(a6)
		beq.w	STRIP
; search for the cell under the mouse pointer: the engine's routine takes the
; cell from the registers d4/d5, a4/a5 of its caller (cell * 2 - a4 or a5, in half cells)
		movem.l	d4-d5/a4-a5,-(sp)
		bsr.l	pickedge
		bsr.w	cellxy
		suba.l	a4,a4
		suba.l	a5,a5
		bsr.w	STRIP
		movem.l	(sp)+,d4-d5/a4-a5
.none:		rts

; ---- strip, for a square that has another strip after this one: the cell is kept
; (the engine's routine for flat colours changes a0)
strip_keep:	move.l	a0,-(sp)
		bsr.s	strip
		movea.l	(sp)+,a0
		rts

		dcb.b	heights_rest-*,0		; (an error here means: code too long)

; ---- second layer over a square (roofs, bridges): a solid between the lines f and
; c of its four corners. Only its part before the plane through the camera is
; drawn (clip): the square, or what the plane leaves of it, with 3 to 5 corners.
; The top face is the area between the upper and the lower edges of that part at
; c, the bottom face the same at f the other way up; a side face stands on a near
; edge of the square behind which the next square has none, and always on the
; edge in the plane.
; Called by piece after the ground of the square. It stands in the place of the
; loop of the original's conversion to bitplanes (original/c2p.s), which c2p.s
; has replaced.
; in:  a2-a5 = the corners as for piece, a1 = map record, g_cell0 = the cell with
;      the smallest coordinates
; out: d0-d7/a0 changed
; On the stack: the four corners of 12 bytes: 0 x, 2 factor of y, 4 y of c, 6 y of
; f, 8 cell: the left one, the far one, the right one, the near one (in the eye's
; column: near left, far left, far right, near right). Then:
BEHIND		equ	48			; long here and 12 further: from a corner's cell to the cell
						; behind the square's third and fourth edge (edge = corner * 12)
N		equ	52			; word: corners of the part before the plane - 1
WHOLE		equ	54			; byte: the part is the whole square
V		equ	64			; these corners, 8 bytes: 0 x, 2 the edge of the square that
						; follows (< 0: the edge in the plane), 4 y of c, 6 y of f
CHF		equ	V+64			; bytes: the corners from the leftmost to the rightmost one,
CHB		equ	CHF+10			; forwards and backwards (as offsets from a2)
XS		equ	CHB+10			; x of the corners in ascending order
ROOM		equ	XS+16
		org	c2p_loop			; conversion to bitplanes -> second layer
roof:		movem.l	a2-a5,-(sp)
		tst.b	g_dir(a6)
		beq.s	.order
		exg	a3,a4
.order:		lea	-ROOM(sp),sp
		pea	(a5)
		pea	(a4)
		pea	(a2)
		pea	(a3)
		lea	16(sp),a4
		moveq	#3,d6
.corner:	movea.l	(sp)+,a3
		movea.l	4(a3),a0
		move.l	a0,8(a4)
		bsr.w	roofcell
		beq.w	.gone
		move.l	(a3),(a4)		; x and the factor of y
		bsr.l	line
		move.w	d0,4(a4)
		move.w	d1,d0
		bsr.l	line
		move.w	d0,6(a4)
		lea	12(a4),a4
		dbf	d6,.corner
		movea.l	g_cell0(a6),a0		; the cell that the faces show
		bsr.w	roofcell
		move.l	a0,g_rcell(a6)
		bsr.l	typerec
		swap	d7			; d7 = its type record | free
		movea.l	sp,a2			; a2 = corners
		bsr.l	before			; the part before the plane of the camera
		bmi.w	.leave			; (nothing)
		moveq	#4,d6			; top face: under the upper edges at c, down to the lower ones
		bsr.l	around
		bge.s	.below
		lea	CHF(a2),a4
		lea	CHB(a2),a5
		bsr.l	faces
.below:		moveq	#6,d6			; bottom face: the same at f, the other way up
		bsr.l	around
		ble.s	.beside
		lea	CHB(a2),a4
		lea	CHF(a2),a5
		bsr.l	faces
.beside:
; side faces: is there a square with a second layer behind an edge?
		movea.l	g_rec(a6),a1		; (seg has changed it)
		move.w	g_sr(a6),d6
		ext.l	d6
		muls.l	g_pm(a6),d6		; one map line nearer: the square behind the edge from the near corner on
		move.l	g_pu(a6),d5		; one column to the right: the one behind the edge to it
		tst.b	g_dir(a6)
		beq.s	.sides
		neg.l	d5			; (from the right: the other way round)
		exg	d5,d6
.sides:		move.l	d5,BEHIND(a2)
		move.l	d6,BEHIND+12(a2)
		lea	V(a2),a4
		move.w	N(a2),d0
		addq.w	#1,d0
		lsl.w	#3,d0
		lea	(a4,d0.w),a3		; a3 = behind the corners
.wall:		lea	8(a4),a5		; the edge from a4 to a5
		cmpa.l	a3,a5
		bne.s	.two
		lea	V(a2),a5		; (back to the first corner)
.two:		move.w	2(a4),d0		; which edge of the square is it a part of?
		bmi.s	.open			; none: the one in the plane
		cmp.w	#24,d0
		blt.s	.closed			; a far edge
		bne.s	.near
		tst.b	g_third(a6)
		bne.s	.closed			; (the eye's column has one near edge)
.near:		move.l	BEHIND-24(a2,d0.w),d5
		movea.l	8(a2,d0.w),a0
		adda.l	d5,a0
		bsr.w	roofcell
		beq.s	.open
		move.w	2(a4),d0
		add.w	#12,d0
		cmp.w	#48,d0
		bne.s	.other
		moveq	#0,d0
.other:		movea.l	8(a2,d0.w),a0
		adda.l	d5,a0
		bsr.w	roofcell
		bne.s	.closed
.open:		move.w	(a5),d2			; seen from its front it runs from right to left
		move.w	(a4),d3
		move.w	4(a5),d0
		move.w	4(a4),d1
		move.w	6(a5),d4
		move.w	6(a4),d5
		clr.w	d7
		bsr.l	facepart
		movea.l	g_rec(a6),a1
.closed:	addq.l	#8,a4
		cmpa.l	a3,a4
		bne.s	.wall
		bra.s	.leave
.gone:		lsl.w	#2,d6			; a corner without second layer
		adda.w	d6,sp
.leave:		lea	ROOM(sp),sp
		movem.l	(sp)+,a2-a5
		rts

; ---- second layer of a cell
; in:  a0 = cell (0: none), a1 = map record
; out: Z set: it has none; else d0 = its height c, d1 = its lower line f (heights),
;      a0 = the cell of the second layer; d2/d3 changed
roofcell:	move.l	a0,d2
		beq.s	.none
		move.w	(a0),d2
		andi.w	#$3f00,d2
		lsr.w	#3,d2
		subi.w	#3072,d2
		tst.b	20(a1,d2.w)
		bpl.s	.none
		moveq	#0,d3
		move.b	1(a0),d3		; ground
		move.w	22(a1,d2.w),d1		; how high the layer reaches above the ground
		adda.l	16(a1,d2.w),a0
		moveq	#0,d0
		move.b	1(a0),d0
		move.w	d0,d2
		sub.w	d3,d2			; c - ground
		ble.s	.none
		sub.w	d2,d1
		ble.s	.none
		neg.w	d1
		add.w	d0,d1			; f = c - what is left of that height
		cmp.w	d3,d1
		bge.s	.is
		move.w	d3,d1			; (not below the ground)
.is:		moveq	#1,d2
		rts
.none:		moveq	#0,d2
		rts

; ---- the first of the window's objects and its depth (none: -32768)
; in:  a2 = window, a6
; out: HEADDEPTH, HEAD; d0/d1/a0 changed
head:		move.w	2(a2),d1
		movea.l	OBJ(a6),a0
		moveq	#-128,d0
		lsl.w	#8,d0
		move.w	6(a0,d1.w),d1
		beq.s	.none
		move.w	16(a0,d1.w),d0
.none:		movem.w	d0-d1,HEADDEPTH(a6)
		rts

		dcb.b	c2p_end-*,0		; (an error here means: code too long)

; ---- Here the original chooses a language by a letter and sets a video mode for
; some languages (free_language up to language_done). Its routine, called once,
; sets language 8 and jumps over the choice; with language 8 the rest does
; nothing and ends at language_done. No branch, no address and no table leads
; into this code from elsewhere.
		org	at_language			; start: the language is set
; original:
;		bra.w	free_language+142	; over the choice, to the video mode: none for language 8
; new:
		bra.w	language_done			; the end of the routine

		org	free_language			; choice of a language -> second layer
; ---- second layer: the part of the solid over a square that lies before the plane
; through the camera at the depth CUT. Nothing nearer is drawn, and the edge in
; the plane gets a face (roof): without it the inside of the solid would be open
; there, and with the eye beside the rock, under it or in it the picture would
; show the sky through it.
; A corner is nearer than the plane if its factor of y is larger than the one of
; the plane. On an edge with one such corner the place of the plane is found for
; y from the factors (y in the picture changes with the factor along a line in
; space), for x from the depths of the two corners (along).
; in:  a2 = the four corners as in roof, around the square; d5 = factor of y at
;      the plane; a6
; out: V(a2) = the corners of the part, around it; N(a2) and the flags = how many
;      - 1, negative: none (the square is behind the plane); CHF, CHB, XS (order).
;      a1 = map record; d0-d6/a0/a3-a5 changed
clip:		lea	V(a2),a5
		movea.l	a2,a0
		moveq	#0,d6
.edge:		lea	12(a0),a1		; the edge from a0 to a1
		cmp.w	#36,d6
		bne.s	.pair
		movea.l	a2,a1			; the fourth: back to the first corner
.pair:		cmp.w	2(a0),d5
		slt	d2			; nearer than the plane?
		cmp.w	2(a1),d5
		slt	d3
		tst.b	d2
		bne.s	.behind
		move.w	(a0),(a5)+		; a corner of the part
		move.w	d6,(a5)+
		move.l	4(a0),(a5)+
.behind:	cmp.b	d2,d3
		beq.s	.next			; both on one side
		movea.l	a0,a3
		movea.l	a1,a4
		moveq	#-1,d4			; behind the new corner: the edge in the plane
		tst.b	d3
		bne.s	.cross
		exg	a3,a4			; a3 = the corner before the plane, a4 = the nearer one
		move.w	d6,d4			; behind it: the rest of this edge
.cross:		movea.l	g_rec(a6),a1
		bsr.l	along			; d2 = from a3 to the plane / to a4 in x, * 16384
		move.w	d5,d0
		sub.w	2(a3),d0
		swap	d0
		clr.w	d0
		lsr.l	#2,d0
		move.w	2(a4),d1
		sub.w	2(a3),d1
		divu.w	d1,d0			; d0 = the same in y
		exg	d0,d2
		bsr.s	.between
		move.w	d1,(a5)+		; x
		move.w	d4,(a5)+
		addq.l	#2,a3
		addq.l	#2,a4
		move.w	d2,d0
		bsr.s	.between
		move.w	d1,(a5)+		; y of c
		bsr.s	.between
		move.w	d1,(a5)+		; y of f
.next:		lea	12(a2,d6.w),a0		; (along has changed a0)
		add.w	#12,d6
		cmp.w	#48,d6
		bne.s	.edge
		movea.l	g_rec(a6),a1
		move.l	a5,d0
		sub.l	a2,d0
		sub.w	#V+8,d0
		asr.w	#3,d0
		move.w	d0,N(a2)
		subq.w	#2,d0
		bpl.s	order			; (a part has three corners or more)
		rts
; in:  a3, a4 = at a value of the two corners, d0 = how far from a3 to a4, * 16384
; out: d1 = the value there; a3, a4 at the next value
.between:	move.w	(a4)+,d1
		sub.w	(a3),d1
		muls.w	d0,d1
		asl.l	#2,d1
		swap	d1
		add.w	(a3)+,d1
		rts

; ---- second layer, part of clip: the corners of the part in the orders that the
; faces need: their x in ascending order, and the corners from the leftmost to
; the rightmost one both ways round. Forwards these are the upper edges of a top
; face seen from above.
; in:  a2 = corners with N(a2) >= 2
; out: XS, CHF, CHB; N flag clear; d0-d5/a0/a3-a5 changed
order:		lea	V(a2),a0
		lea	XS(a2),a4
		movea.l	a4,a5
		move.w	N(a2),d5
		moveq	#0,d0			; d0 = the leftmost corner so far, d1 = the rightmost
		moveq	#0,d1			; (bytes from V)
		moveq	#0,d2
.each:		move.w	(a0,d2.w),d3		; x of a corner
		cmp.w	(a0,d0.w),d3
		bge.s	.notleft
		move.w	d2,d0
.notleft:	cmp.w	(a0,d1.w),d3
		blt.s	.notright
		move.w	d2,d1
.notright:	movea.l	a5,a3			; into its place in the list of x
		addq.l	#2,a5
.shift:		cmpa.l	a4,a3
		beq.s	.put
		cmp.w	-(a3),d3
		bge.s	.here
		move.w	(a3),2(a3)
		bra.s	.shift
.here:		addq.l	#2,a3
.put:		move.w	d3,(a3)
		addq.w	#8,d2
		dbf	d5,.each
		lea	CHF(a2),a3		; d2 = all corners (bytes)
		moveq	#8,d4
		bsr.s	.chain
		lea	CHB(a2),a3
		moveq	#-8,d4
.chain:		move.w	d0,d3			; from the leftmost corner
.link:		moveq	#V,d5
		add.w	d3,d5
		move.b	d5,(a3)+
		cmp.w	d1,d3
		beq.s	.end			; to the rightmost
		add.w	d4,d3
		bpl.s	.up
		add.w	d2,d3			; (around)
.up:		cmp.w	d2,d3
		blt.s	.link
		sub.w	d2,d3
		bra.s	.link
.end:		moveq	#0,d5
		rts


		assert	*<=language_done	; (code too long)

; ---- Here the original has a routine for the volume of a sound that fades,
; free_fade. Nothing calls it: no branch, no address and no table of the
; program leads there.
		org	free_fade			; fading volume -> steps of the chains
; ---- the second part of vectors
; in:  d3 = dM, d4 = lm, d7 = the eye's column, a5 = bytes per cell along m, a1, a6
; out: g_uref, g_sl, g_sd, g_sp, g_ll, the table of the steps; d0-d7/a0 changed
steps:
; The chains of corners, see the head: where do they step? A chain follows the
; line of equal depth; it steps from one map line to the next only on that side
; of the eye's column where this leads away from the camera towards the column.
		move.l	g_slope(a6),d6
		bpl.s	.abs
		neg.l	d6
.abs:		cmp.l	#$ffff,d6
		bls.s	.frac
		moveq	#-1,d6			; (45 degrees: a step at every column)
.frac:		movea.l	g_tab(a6),a0
		lea	STEPS(a0),a0
		moveq	#127,d0
.zero:		clr.l	(a0)+
		dbf	d0,.zero
		lea	-512+128(a0),a0		; column 0
		moveq	#0,d1			; fraction of a map line
		moveq	#0,d2			; steps from the eye's column
		move.w	g_sr(a6),d0		; what a step to the right adds to m
		tst.l	d3
		beq.s	.built
		bpl.s	.rside
		neg.w	d0			; depth falls to the right: steps left of the eye's column
		adda.w	d7,a0
		moveq	#127,d5
		add.w	d7,d5
.lstep:		subq.l	#1,a0
		sub.w	d6,d1
		bcc.s	.lsame
		addq.b	#1,d2
		st	(a0)
.lsame:		move.b	d2,COUNT(a0)
		dbf	d5,.lstep
		bra.s	.built
.rside:		addq.w	#1,d7			; depth rises to the right: steps right of the eye's column
		adda.w	d7,a0
		moveq	#126,d5
		sub.w	d7,d5
.rstep:		sub.w	d6,d1
		bcc.s	.rsame
		addq.b	#1,d2
		st	(a0)
.rsame:		addq.l	#1,a0
		move.b	d2,COUNT(a0)
		dbf	d5,.rstep
.built:		move.w	d7,g_uref(a6)		; the column where the steps begin
		ext.l	d0
		move.l	d4,d1
		muls.l	d0,d1
		move.l	d1,g_sl(a6)		; a step: to the side,
		move.l	g_dm(a6),d1
		muls.l	d0,d1
		move.l	d1,g_sd(a6)		; depth,
		move.l	a5,d1
		muls.l	d0,d1
		move.l	d1,g_sp(a6)		; address
		move.l	g_slope(a6),d6
		move.l	d4,d7
		bsr.l	part
		add.l	g_lM(a6),d7
		asr.l	#4,d7
		move.l	d7,g_ll(a6)		; one column further along the line of a chain
		rts

		assert	*<=free_fade_end	; (code too long)

; ---- Here the original has a routine that calls another one with four of its values
; kept, free_values. Nothing calls it: no branch, no address and no table of the
; program leads there.
		org	free_values			; unused routine -> search under the mouse pointer
; ---- search for the cell under the mouse pointer: the engine's routine takes the
; whole rectangle of a strip as ground, from the upper end of its top edge on. So
; that a click above a slanted edge finds what is seen there, the strip gets a
; level top edge at the height of the edge in the pointer's column.
; in:  d0, d2 = upper, lower end of the top edge, -604(a1) = y at the right end,
;      d5, d6 = left, right end, d7 = type record | bottom
; out: d0 = top edge, d1 = type record | height; d2, d4, d5 changed
pickedge:	add.w	d2,d0
		move.w	-604(a1),d2
		sub.w	d2,d0			; d0 = y at the left end
		sub.w	d0,d2			; d2 = from there to the right end
		move.w	MOUSEX(a6),d4
		sub.w	d5,d4			; pixels from the left end to the pointer
		muls	d4,d2
		sub.w	d6,d5			; - width
		divs	d5,d2
		sub.w	d2,d0
		move.l	d7,d1
		sub.w	d0,d1
		rts

		assert	*<=free_values_end	; (code too long)

; ---- Here the original has a routine that copies a rectangle of the screen in two
; ways, free_copy. Nothing calls it: no branch, no address and no table leads
; there from elsewhere.
		org	free_copy			; unused screen copy -> second layer
; ---- second layer, see roof: the part of the square before the plane through the
; camera. Most squares lie before it with all four corners: then the part is the
; square, and the orders of its corners are known. The others go to clip.
; in:  a2 = the four corners as in roof, around the square; a6
; out: as clip; WHOLE(a2)
before:		movea.l	g_tab(a6),a0
		move.w	NEARTAB+2+CUT*16(a0),d5	; d5 = factor of y at the plane
		lea	V(a2),a5
		movea.l	a2,a0
		moveq	#0,d6
.corner:	cmp.w	2(a0),d5
		blt.s	.cut			; nearer than the plane
		move.w	(a0),(a5)+
		move.w	d6,(a5)+
		move.l	4(a0),(a5)+
		lea	12(a0),a0
		add.w	#12,d6
		cmp.w	#48,d6
		bne.s	.corner
		st	WHOLE(a2)
		move.w	#3,N(a2)
		lea	XS(a2),a0
		move.w	(a2),(a0)+		; x of the first,
		move.w	12(a2),d0		; the second,
		move.w	36(a2),d1		; the fourth
		move.w	24(a2),d2		; and the third corner
		tst.b	g_third(a6)
		beq.s	.three
		exg	d1,d2			; (the eye's column: in this order)
		bra.s	.sorted
.three:		cmp.w	d1,d0
		ble.s	.sorted
		exg	d0,d1
.sorted:	cmp.w	(a2),d0			; the first corner the leftmost, the last one the rightmost? Seen
		blt.s	.cut			; nearly along an edge a square has them in another order: the
		cmp.w	d1,d0			; way for all shapes
		bgt.s	.cut
		cmp.w	d2,d1
		bgt.s	.cut
		movem.w	d0-d2,(a0)
		move.l	#(V<<24)|((V+8)<<16)|((V+16)<<8)|(V+24),CHF(a2)
		move.l	#(V<<24)|((V+24)<<16)|((V+16)<<8),CHB(a2)
		moveq	#0,d0
		rts
.cut:		sf	WHOLE(a2)
		bra.l	clip

; ---- second layer, see around: the same for a whole square, from its four corners
; in:  a2 = corners, d6 = 4 or 6: at c or at f
; out: d0 < 0: as seen from above, > 0: from below; d1/d2 changed
quad:		move.w	36(a2),d0
		sub.w	12(a2),d0
		move.w	(a2,d6.w),d1
		sub.w	24(a2,d6.w),d1
		muls.w	d1,d0
		move.w	36(a2,d6.w),d1
		sub.w	12(a2,d6.w),d1
		move.w	(a2),d2
		sub.w	24(a2),d2
		muls.w	d2,d1
		sub.l	d0,d1
		move.l	d1,d0
		rts

; ---- a part of a top or bottom face, see facepart. The engine's routine does not
; draw the same slanted edge in the same way for two strips of different widths
; (it steps along the edge line by line with a coarse slope), so a face and the
; one beside it would leave single pixels open along the edge that they share.
; The near edges of a top face and of a bottom face have rock on their other side
; (a side face, the face in the plane or the face of the next square): there the
; part is drawn MORE lines beyond the edge, and as many more as the edge goes up
; or down within a column (STEEP2 at most).
; in, out: as facepart; d7.w = 0: top face
MORE		equ	2
STEEP2		equ	14
facenear:	move.l	d6,-(sp)
		move.w	d3,-(sp)
		sub.w	d2,(sp)			; width
		tst.w	d7
		bne.s	.bottom
		move.w	d5,d6			; top face: the near edges are its lower ones
		sub.w	d4,d6
		bsr.s	.more
		add.w	d6,d4
		add.w	d6,d5
		bra.s	.draw
.bottom:	move.w	d1,d6			; bottom face: its upper ones
		sub.w	d0,d6
		bsr.s	.more
		sub.w	d6,d0
		sub.w	d6,d1
.draw:		addq.l	#2,sp
		move.l	(sp)+,d6
		bra.l	facepart
; d6 = lines that an edge goes up or down -> lines to add
.more:		bpl.s	.down
		neg.w	d6
.down:		ext.l	d6
		divu.w	4(sp),d6		; within a column
		cmp.w	#STEEP2,d6
		bls.s	.lines
		moveq	#STEEP2,d6
.lines:		addq.w	#MORE,d6
		rts

; ---- draws the part of a face between two x: see faceslab, which does it. The
; engine's routine steps along a slanted edge line by line with a coarse slope,
; and not in the same way for two strips of different widths: beside a steep
; edge it ends up to some lines off, and two faces along one edge would leave
; pixels open. A level edge it draws exactly. So a part with an edge that goes
; up or down by more than SLOPE lines per column is given to faceslab in halves,
; down to single columns, which have level edges.
; in, out: as faceslab
SLOPE		equ	2
facepart:	cmp.w	d2,d3
		ble.s	.none
		movem.w	d0-d5,-(sp)
		sub.w	d2,d3			; width
		sub.w	d0,d1
		bpl.s	.top
		neg.w	d1
.top:		sub.w	d4,d5
		bpl.s	.bottom
		neg.w	d5
.bottom:	cmp.w	d1,d5
		bhs.s	.longer
		move.w	d1,d5			; d5 = lines that the steeper edge covers
.longer:	subq.w	#1,d3
		beq.s	.column
		addq.w	#1,d3
		mulu.w	#SLOPE,d3
		cmp.w	d3,d5
		bls.s	.whole
		bsr.l	middle
		bsr.s	facepart		; the left half
		bsr.l	middle
		move.w	d1,d0
		move.w	d3,d2
		move.w	d5,d4
		move.w	2(sp),d1
		move.w	6(sp),d3
		move.w	10(sp),d5
		lea	12(sp),sp
		bra.s	facepart		; the right half
.column:	movem.w	(sp)+,d0-d5
		move.w	d0,d1
		move.w	d4,d5
		bra.l	faceslab
.whole:		movem.w	(sp)+,d0-d5
		bra.l	faceslab
.none:		rts

; ---- The chains reach some corners beyond the edges of the picture. The squares
; at the outer end of a row whose four corners all lie beside the window are left
; out: they have no pixel in it, and nothing of a second layer over them either.
; (A square at a step of the chain has two corners in the third chain; it is
; given to piece like the others.)
; in:  a2, a3 = the corners of the first square in the chains a and b, g_n =
;      squares
; out: a2, a3, g_n: the first square that is drawn. If none is left, squares goes
;      on with the next part of the row. d0 changed
skip_left:	move.w	LEFT(a6),d0
.square:	tst.b	12(a3)
		bne.s	.drawn
		cmp.w	(a2),d0
		blt.s	.drawn
		cmp.w	(a3),d0
		blt.s	.drawn
		cmp.w	16(a2),d0
		blt.s	.drawn
		cmp.w	16(a3),d0
		blt.s	.drawn
		lea	16(a2),a2
		lea	16(a3),a3
		subq.w	#1,g_n(a6)
		bne.s	.square
		addq.l	#4,sp
		bra.l	squares_right
.drawn:		rts
skip_right:	move.w	RIGHT(a6),d0
.square:	tst.b	-4(a3)
		bne.s	.drawn
		cmp.w	(a2),d0
		bge.s	.drawn
		cmp.w	(a3),d0
		bge.s	.drawn
		cmp.w	-16(a2),d0
		bge.s	.drawn
		cmp.w	-16(a3),d0
		bge.s	.drawn
		lea	-16(a2),a2
		lea	-16(a3),a3
		subq.w	#1,g_n(a6)
		bne.s	.square
		addq.l	#4,sp
		bra.l	squares_mid
.drawn:		rts
		assert	*<=free_copy_end	; (code too long)

; ---- Here the original has a search through the cells of the map, free_search.
; Its routine jumps over it to free_search_end; no other branch, no address and
; no table leads there.
		org	free_search			; unused search -> second layer
; ---- a part of a face is halved, see facepart: the two edges at the x in the
; middle. (The mean of an edge's ends is up to half a column beside the edge: on
; a steep edge that is some lines, and the parts of two faces along one edge
; would leave pixels open.)
; in:  on the stack behind the return address: y of the top edge at the left and
;      the right x, these x, y of the bottom edge there
; out: d0, d2, d4 = the left values, d3 = x in the middle, d1, d5 = y of the edges there
middle:		movem.w	4(sp),d0-d5
		sub.w	d2,d3
		move.w	d3,-(sp)		; width
		asr.w	#1,d3			; of the left half
		sub.w	d0,d1
		muls.w	d3,d1
		divs.w	(sp),d1
		add.w	d0,d1
		sub.w	d4,d5
		muls.w	d3,d5
		divs.w	(sp)+,d5
		add.w	d4,d5
		add.w	d2,d3
		rts

		assert	*<=free_search_end	; (code too long)

; ---- Here the original has a script command that no table of the interpreter
; names, free_command2. No branch and no address leads there either.
		org	free_command2			; unused script command -> second layer
; ---- second layer, see roof: which way round do the corners of the part run on the
; screen, at the height of c or of f?
; in:  a2 = corners (see roof), d6 = 4 or 6: at c or at f
; out: d0 < 0: as seen from above, > 0: from below; d1/d2/d5/a0/a1 changed
around:		tst.b	WHOLE(a2)
		bne.l	quad
		lea	V(a2),a0
		move.w	N(a2),d5
		move.w	d5,d0
		lsl.w	#3,d0
		lea	(a0,d0.w),a1		; the last corner: the one before the first
		moveq	#0,d0
.edge:		move.w	(a0),d1
		sub.w	(a1),d1
		move.w	(a0,d6.w),d2
		add.w	(a1,d6.w),d2
		asr.w	#1,d2
		muls.w	d2,d1
		add.l	d1,d0			; the area under the edges
		movea.l	a0,a1
		addq.l	#8,a0
		dbf	d5,.edge
		tst.l	d0
		rts

		assert	*<=free_command2_end	; (code too long)

; ---- Here the original has code between two unconditional branches that nothing
; leads to, free_branch1: no branch, no address and no table.
		org	free_branch1			; unused code -> second layer
; ---- second layer, see clip: how far along an edge does the plane through the
; camera cross it, measured in the picture's x? x is linear in 1 / (depth +
; distance of x) along a line in space. The factors of the corners are not exact
; enough for this: they change in steps of 1/4 unit of depth, which is much of an
; edge that lies nearly in the plane.
; in:  a3, a4 = the corner before the plane and the nearer one (8: cell),
;      a1 = map record, a6
; out: d2.w = from a3 to the plane / from a3 to a4, * 16384; d0/d1/d3/a0 changed
along:		movea.l	8(a3),a0
		bsr.l	depth
		move.l	d0,d3
		movea.l	8(a4),a0
		bsr.l	depth
		moveq	#12,d1
		asr.l	d1,d3			; depths in 1/256 units: d3 >= 0,
		asr.l	d1,d0			; d0 < 0
		move.l	d3,d1
		sub.l	d0,d1
		swap	d3
		clr.w	d3
		lsr.l	#2,d3
		divu.w	d1,d3			; the same in space, * 16384
		asr.w	#4,d0
		move.w	-940(a1),d1
		lsl.w	#4,d1
		bset	#0,d1			; distance of x in 1/16 units (never 0)
		add.w	d1,d0
		mulu.w	d0,d3
		divu.w	d1,d3
		move.w	d3,d2
		rts

		assert	*<=free_branch1_end	; (code too long)

; ---- Here the original has a script command that no table of the interpreter
; names, free_command1. No branch and no address leads there either.
		org	free_command1			; unused script command -> second layer
; ---- second layer, see roof: a top or bottom face, in parts between the x of the corners
; in:  a2 = corners, a4 = the corners along its upper edges, a5 = along the lower
;      ones (CHF, CHB), d6 = 4 or 6: at c or at f, d7 = type record | free
; out: d0-d5/a0/a1/a3 and d7.w changed
faces:		lea	XS(a2),a0
		move.w	N(a2),d5
		subq.w	#1,d5
.part:		movem.l	d5/a0,-(sp)
		move.w	(a0)+,d2
		move.w	(a0),d3
		cmp.w	d2,d3
		ble.s	.next
		movea.l	a5,a0
		bsr.l	seg
		move.w	d0,d4
		move.w	d1,d5
		movea.l	a4,a0
		bsr.l	seg
		move.w	d6,d7
		subq.w	#4,d7			; 0: top face
		bsr.l	facenear
.next:		movem.l	(sp)+,d5/a0
		addq.l	#2,a0
		dbf	d5,.part
		rts

		assert	*<=free_command1_end	; (code too long)

; ---- Here the original has code between two unconditional branches that nothing
; leads to, free_branch2: no branch, no address and no table.
		org	free_branch2			; unused code -> second layer
; ---- depth of a corner of the map, as row computes it
; in:  a0 = cell, a1 = map record, a6
; out: d0.l = depth, 20 fraction bits
depth:		movem.l	d4-d5,-(sp)
		bsr.l	cellxy
		cmpi.w	#2,g_pM+2(a6)
		bne.s	.rows
		exg	d4,d5			; the rows run along y
.rows:		sub.w	g_M0(a6),d4
		muls.w	g_sm(a6),d4		; column,
		sub.w	g_m0(a6),d5		; map line from the camera's cell
		ext.l	d5
		muls.l	g_dM(a6),d4
		muls.l	g_dm(a6),d5
		add.l	d5,d4
		add.l	g_cd(a6),d4
		move.l	d4,d0
		movem.l	(sp)+,d4-d5
		rts

		assert	*<=free_branch2_end	; (code too long)

; ---- draws the landscape with the plants and objects from far to near; also run
; to find the cell under the mouse pointer
; in:  a2 = window, a3 = map record
; out: no register changed
		org	START
ground:		movem.l	d0-d7/a0-a6,-(sp)
		lea	view(pc),a6
		movea.l	a3,a1
		move.l	a1,g_rec(a6)

		bsr.l	head

		move.l	TABLE(a6),d0
		add.l	#15,d0
		and.w	#-16,d0
		move.l	d0,g_tab(a6)
		movea.l	MAP(a6),a0
		move.l	(a0),g_base(a6)
		move.l	v_pit(a6),d0
		move.w	-936(a1),d1
		ext.l	d1
		muls.l	d0,d1
		moveq	#9,d2
		asr.l	d2,d1
		move.l	v_z(a6),d2
		moveq	#11,d3
		asr.l	d3,d2
		add.l	d2,d1
		move.w	d1,g_z(a6)		; 1/32 units
		move.w	-934(a1),d1
		ext.l	d1
		muls.l	d1,d0
		lsl.l	#2,d0
		neg.l	d0
		swap	d0
		add.w	12(a2),d0
		swap	d0
		add.l	#$8000,d0
		move.l	d0,g_yr(a6)
		move.w	10(a2),d0
		swap	d0
		move.w	#$8000,d0
		move.l	d0,g_xr(a6)

		tst.w	162(a2)
		beq.s	.nosky
		bsr.w	SKY
.nosky:		lea	g_types(a6),a0		; byte 20 of the types: 1 = plant, < 0 = second layer
		lea	-3072+20(a1),a4
		moveq	#63,d0
.types:		move.b	(a4),(a0)+
		lea	32(a4),a4
		dbf	d0,.types

		bsr.l	vectors
		move.w	g_uref(a6),d7
		move.l	g_lm(a6),d4
; the farthest chain: the corner at column g_uref of the camera's map line, then
; whole map lines away
		ext.l	d7
		move.l	g_lM(a6),d0
		muls.l	d7,d0
		add.l	g_cl(a6),d0
		move.l	g_dM(a6),d1
		muls.l	d7,d1
		add.l	g_cd(a6),d1
		move.l	g_dd(a6),d7
		move.w	#370,d2			; at most 200 cells per row
		move.w	-960(a1),d3
		lsl.w	d3,d2
		cmp.w	#MAXDEPTH,d2
		bls.s	.lim
		move.w	#MAXDEPTH,d2
.lim:		cmp.w	108(a2),d2
		bls.s	.farthest
		move.w	108(a2),d2
.farthest:	swap	d2
		clr.w	d2
		lsl.l	#4,d2
		sub.l	d1,d2
		divs.l	d7,d2			; rows
		move.l	d2,d3
		muls.l	d7,d3
		add.l	d3,d1
		move.l	d1,g_d(a6)
		muls.w	g_sr(a6),d2
		neg.l	d2
		move.w	d2,g_j(a6)

; where the left edge of the picture cuts the chain's line: from its corner at g_uref
		moveq	#0,d3
		move.w	10(a2),d3
		sub.w	14(a2),d3
		addq.w	#4,d3
		move.w	-938(a1),d6
		ext.l	d6
		moveq	#12,d7
		asr.l	d7,d1
		move.w	-940(a1),d7
		ext.l	d7
		lsl.l	#8,d7
		add.l	d7,d1
		muls.l	d3,d1
		divs.l	d6,d1
		lsl.l	#8,d1			; from the centre to the left edge, 16 fraction bits
		muls.l	d4,d2
		add.l	d2,d0
		asr.l	#4,d0			; (the sum is < 2048 << 20 only here)
		add.l	d0,d1
		neg.l	d1
		move.l	d1,g_a(a6)
		move.l	g_dd(a6),d1
		asr.l	#8,d1
		asr.l	#4,d1
		muls.l	d3,d1
		divs.l	d6,d1
		lsl.l	#8,d1
		move.l	d4,d2
		asr.l	#4,d2
		tst.w	g_sr(a6)
		bmi.s	.left
		neg.l	d2
.left:		add.l	d2,d1
		move.l	d1,g_da(a6)

		move.w	18(a2),d0		; pixels -> cells at the smallest size, 16 fraction bits
		addq.w	#8,d0
		swap	d0
		clr.w	d0
		lsr.l	#4,d0
		move.w	-938(a1),d1
		ext.l	d1
		divu.l	d1,d0
		move.w	-960(a1),d1
		lsl.l	#4,d0
		lsr.l	d1,d0
		move.l	d0,g_cells(a6)
		move.w	-934(a1),d0		; depth where the factor of the heights reaches 16
		asr.w	#4,d0
		sub.w	-936(a1),d0
		addq.w	#1,d0
		moveq	#-16,d1			; (the last chain is nearer than this)
		cmp.w	d1,d0
		bge.s	.last
		move.w	d1,d0
.last:		swap	d0
		clr.w	d0
		lsl.l	#4,d0
		move.l	d0,g_last(a6)
		move.w	102(a2),d0
		swap	d0
		clr.w	d0
		lsl.l	#4,d0
		move.l	d0,g_near(a6)
		move.l	g_d(a6),d1
		sub.l	d0,d1
		divs.l	g_dd(a6),d1
		move.w	d1,g_haze(a6)		; rows up to there: the haze changes with each
		move.w	d1,d0
		bsr.w	haze
		move.w	#1,-590(a1)		; the strips look at its sign
		sf	g_third(a6)
		movea.l	g_tab(a6),a4
		lea	BUF0(a4),a4
		move.l	a4,g_bufa(a6)
		bsr.w	row
		bsr.w	next
		movea.l	g_bufa(a6),a4
		lea	BUFSIZE(a4),a4
		move.l	a4,g_bufb(a6)
		lea	BUFSIZE(a4),a0
		move.l	a0,g_bufc(a6)
		bsr.w	row

; one row of squares after the other: between the chains in buffer a and b; c gets
; the chain after them, g_d is the depth of the one in b
.rows:		move.l	g_d(a6),d0
		cmp.l	#-16<<20,d0
		blt.w	.done
; pixels per cell -> step in the texture: 1 + 32 / width, integer | fraction swapped
		add.l	g_dd(a6),d0
		moveq	#16,d1
		move.w	-960(a1),d2
		lsl.l	d2,d1
		movea.l	g_tab(a6),a0
		cmp.l	#420<<20,d0
		blt.s	.near
		asr.l	#2,d0
		lea	FARTAB-NEARTAB(a0),a0
.near:		swap	d0
		and.w	#-4,d0
		muls.w	NEARTAB(a0,d0.w),d1
		lsr.l	#8,d1
		move.l	#$200000,d0
		divu.w	d1,d0
		swap	d0
		clr.w	d0
		rol.l	#8,d0
		addq.w	#1,d0
		move.l	d0,TEXSTEP(a6)

		bsr.w	next
		movea.l	g_bufc(a6),a4
		bsr.w	row
		subq.w	#1,g_haze(a6)
		bmi.s	.clear
		move.l	-594(a1),d0
		add.l	d0,-598(a1)
.clear:		move.b	-597(a1),SHADE(a6)
; objects farther than the far chain of the row
		move.l	g_dd(a6),d0
		add.l	d0,d0
		add.l	g_d(a6),d0
		asr.l	#4,d0
		move.l	d0,-736(a1)
		swap	d0
		cmp.w	HEADDEPTH(a6),d0
		bgt.s	.squares
		bsr.w	OBJECTS
.squares:	bsr.w	squares
		bsr.w	plants
		movem.l	g_bufa(a6),d0-d2
		move.l	d1,g_bufa(a6)
		move.l	d2,g_bufb(a6)
		move.l	d0,g_bufc(a6)
		bra.w	.rows

.done:		moveq	#-1,d0
		bsr.w	OBJECTS
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- projects the corners of the chain g_j from the left to the right edge
; in:  a4 = buffer
; out: a1 = map record; all others but a6 changed
row:		movea.l	g_rec(a6),a1
		move.l	g_a(a6),d0
		divs.l	g_ll(a6),d0
		subq.l	#3+SIDEL,d0		; three and SIDEL corners left of the picture
		add.w	g_uref(a6),d0
		cmp.w	#-126,d0
		bge.s	.first
		moveq	#-126,d0
.first:		ext.l	d0			; d0 = column of the first corner
		movea.l	g_tab(a6),a2
		lea	STEPS+128(a2),a2
		adda.l	d0,a2			; the steps from this column on
		moveq	#0,d2
		move.b	COUNT(a2),d2
		muls.w	g_sr(a6),d2
		add.w	g_j(a6),d2
		ext.l	d2			; d2 = map line of the first corner - the camera's
		move.l	g_lM(a6),d6
		muls.l	d0,d6
		move.l	g_lm(a6),d1
		muls.l	d2,d1
		add.l	d1,d6
		add.l	g_cl(a6),d6		; d6 = to the side
		move.l	g_dM(a6),d7
		muls.l	d0,d7
		move.l	g_dm(a6),d1
		muls.l	d2,d1
		add.l	d1,d7
		add.l	g_cd(a6),d7		; d7 = depth
		move.w	d0,-16(a4)
		clr.w	-10(a4)			; no second layer, no plants so far
		move.w	d0,d3
		muls.w	g_sm(a6),d3
		add.w	g_M0(a6),d3		; d3, d4 = the corner in the map
		move.w	d2,d4
		add.w	g_m0(a6),d4
		move.w	d3,-12(a4)

; is all of the chain inside the map, and not on its outermost lines?
		move.w	g_d(a6),d1
		asr.w	#4,d1
		add.w	-940(a1),d1
		ext.l	d1
		muls.l	g_cells(a6),d1
		swap	d1
		add.w	#6+SIDEL+SIDER,d1	; corners in this chain at most
		move.w	d1,d5
		muls.w	g_sm(a6),d5
		add.w	d3,d5			; M of the last one
		move.w	g_max(a6),d2
		subq.w	#2,d2
		move.w	d3,d0
		subq.w	#1,d0
		cmp.w	d2,d0
		bhi.s	.edge
		subq.w	#1,d5
		cmp.w	d2,d5
		bhi.s	.edge
		move.w	-16(a4),d0
		add.w	d1,d0
		cmp.w	#127,d0
		ble.s	.lastcol
		moveq	#127,d0
.lastcol:	sub.w	-16(a4),d0
		moveq	#0,d5
		move.b	COUNT(a2,d0.w),d5
		muls.w	g_sr(a6),d5
		move.w	g_m0(a6),d0
		add.w	g_j(a6),d0		; m at the column g_uref
		add.w	d0,d5			; and of the last corner
		move.w	g_max+2(a6),d2
		subq.w	#2,d2
		subq.w	#1,d0
		cmp.w	d2,d0
		bhi.s	.edge
		subq.w	#1,d5
		cmp.w	d2,d5
		bhi.s	.edge
		move.w	d4,d0
		subq.w	#1,d0
		cmp.w	d2,d0
.edge:		shi	g_edge(a6)
		movea.l	g_base(a6),a0
		bhi.s	.fixed
		ext.l	d3
		muls.l	g_pM(a6),d3
		adda.l	d3,a0
		ext.l	d4
		muls.l	g_pm(a6),d4
		adda.l	d4,a0
		movea.l	g_pu(a6),a3
		move.l	g_sp(a6),g_pcarry(a6)
		bra.s	.table
.fixed:		suba.l	a3,a3			; the addresses are found later
		clr.l	g_pcarry(a6)

.table:		move.w	#SIDER,g_side(a6)
		movea.l	a2,a1
		movea.l	a4,a2			; the first corner
		move.l	g_lM(a6),d4
		move.l	g_dM(a6),d5
		move.l	g_sd(a6),d0
		movea.l	g_tab(a6),a5
		cmpi.l	#420<<20,g_d(a6)
		blt.s	.near
		asr.l	#2,d7			; steps of one unit
		asr.l	#2,d5
		asr.l	#2,d0
		lea	FARTAB(a5),a5
		bra.s	.go
.near:		lea	NEARTAB(a5),a5
.go:		move.l	d0,g_dcarry(a6)
		move.w	g_z(a6),d3
; a0 = cell, a1 = steps, a4 = buffer, a5 = table; d4, d5, a3 = from column to column
.corner:	move.l	d7,d0
		swap	d0
		and.w	#-4,d0
		move.l	(a5,d0.w),d1		; factors of x | y
		move.w	d1,2(a4)
		move.l	d6,d2
		swap	d2
		move.l	a0,4(a4)
		moveq	#$3f,d0
		and.b	(a0),d0
		move.b	g_types(a6,d0.w),13(a4)	; a plant or a second layer on it?
		bne.s	.special
.plain:		move.w	(a0),d0
		rol.w	#8,d0
		move.w	d0,10(a4)		; height, type
		lsr.w	#8,d0
		beq.s	.hole
		lsl.w	#5,d0
		neg.w	d0
		add.w	d3,d0
		muls.w	d1,d0
		add.l	g_yr(a6),d0
		swap	d0
.y:		move.w	d0,8(a4)
		swap	d1
		muls.w	d1,d2
		add.l	g_xr(a6),d2
		swap	d2
		move.w	d2,(a4)
		lea	16(a4),a4
		cmp.w	RIGHT(a6),d2
		bgt.s	.right
.more:		add.l	d4,d6
		add.l	d5,d7
		adda.l	a3,a0
		move.b	(a1)+,-4(a4)		; a step behind this corner?
		beq.s	.corner
		add.l	g_sl(a6),d6
		add.l	g_dcarry(a6),d7
		adda.l	g_pcarry(a6),a0
		bra.s	.corner
.hole:		move.w	#HOLE,d0
		bra.s	.y
.special:	bmi.s	.second
		st	-9(a2)			; this chain has plants
		bra.s	.plain
.second:	st	-10(a2)			; and corners with a second layer
		bra.s	.plain
.right:		subq.w	#1,g_side(a6)
		bpl.s	.more

		move.l	a4,d0
		sub.l	a2,d0
		lsr.l	#4,d0
		move.w	d0,-14(a2)		; number of corners
		movea.l	g_rec(a6),a1
		movea.l	a2,a3
		movea.l	a2,a5
		tst.b	g_edge(a6)
		beq.w	.inside
; corners outside the map: holes that are not drawn
		move.w	-12(a3),d3
		movea.l	g_tab(a6),a2
		lea	STEPS+128+COUNT(a2),a2
		adda.w	-16(a3),a2
		move.w	g_m0(a6),d4
		add.w	g_j(a6),d4
.cell:		moveq	#0,d1
		move.b	(a2)+,d1
		muls.w	g_sr(a6),d1
		add.w	d4,d1			; d3, d1 = the corner in the map
		cmp.w	g_max(a6),d3
		bhi.s	.out
		cmp.w	g_max+2(a6),d1
		bhi.s	.out
		move.w	d3,d0
		mulu.w	g_pM+2(a6),d0
		mulu.w	g_pm+2(a6),d1
		add.l	d1,d0
		add.l	g_base(a6),d0
		movea.l	d0,a0
		move.l	a0,4(a3)
		moveq	#$3f,d0
		and.b	(a0),d0
		move.b	g_types(a6,d0.w),13(a3)
		beq.s	.usual
		bmi.s	.layer
		st	-9(a5)
		bra.s	.usual
.layer:		st	-10(a5)
.usual:		move.w	(a0),d0
		rol.w	#8,d0
		move.w	d0,10(a3)
		lsr.w	#8,d0
		bsr.w	line
		bra.s	.set
.out:		clr.l	4(a3)
		clr.l	10(a3)
		move.w	#HOLE,d0
.set:		move.w	d0,8(a3)
		add.w	g_sm(a6),d3
		lea	16(a3),a3
		cmpa.l	a4,a3
		blo.s	.cell
		movea.l	a5,a3
; Nearer than the window's limit only the ground that leaves the picture at the
; bottom before the last chain is drawn. Where it is as high as the eye it would
; fill the picture: there, and in the last chains, the corner is cut off, and the
; squares before it reach down to the bottom.
.inside:	move.l	g_d(a6),d0
		cmp.l	g_near(a6),d0
		bge.s	.ret
		moveq	#-1,d1
		cmp.l	g_last(a6),d0
		blt.s	.low
		move.w	g_z(a6),d1
		asr.w	#5,d1
		subq.w	#LOWEST,d1
.low:		moveq	#0,d0
		move.b	10(a3),d0
		cmp.w	d1,d0
		ble.s	.next
		move.w	#HOLE,8(a3)
.next:		lea	16(a3),a3
		cmpa.l	a4,a3
		blo.s	.low
.ret:		rts

KEY		macro				; d5, d6 = highest, lowest of the corners
		move.w	10(\1),d0
		cmp.w	d5,d0
		bls.s	.h\@
		move.w	d0,d5
.h\@:		cmp.w	d6,d0
		bhs.s	.l\@
		move.w	d0,d6
.l\@:
		endm
TOP		macro				; a0 = the cell of the highest corners with the lowest address
		cmp.w	10(\1),d5
		bne.s	.n\@
		move.l	4(\1),d0
		move.l	a0,d1
		beq.s	.t\@
		cmp.l	d1,d0
		bhs.s	.n\@
.t\@:		movea.l	d0,a0
.n\@:
		endm

; ---- draws a square of the map
; in:  a2, a3 = its far and near corner on the side away from the eye's column,
;      a4, a5 = the far and near one on the side towards it; a1 = map record
; out: d0-d7/a0 changed
piece:		tst.b	g_roofs(a6)
		beq.s	.ground
		bsr.w	.least			; the row has a second layer: this square, too?
		move.l	a0,d7
		beq.s	.ground
		moveq	#$3f,d7
		and.b	(a0),d7
		tst.b	g_types(a6,d7.w)
		bpl.s	.ground
		move.l	a0,g_cell0(a6)
		pea	(roof,pc)		; that is drawn after the ground
.ground:	move.w	8(a2),d0
		move.w	8(a4),d1
		move.w	8(a5),d2
		move.w	8(a3),d3
		cmp.w	d0,d1
		bne.s	.lowest
		cmp.w	d0,d2
		bne.s	.lowest
		cmp.w	d0,d3
		bne.s	.lowest
		rts				; all on one line: nothing to see
.lowest:	move.w	d0,d4			; d4 = the lowest corner on the screen
		cmp.w	d1,d4
		bge.s	.b1
		move.w	d1,d4
.b1:		cmp.w	d2,d4
		bge.s	.b2
		move.w	d2,d4
.b2:		cmp.w	d3,d4
		bge.s	.b3
		move.w	d3,d4
.b3:		cmp.w	#HOLE,d4
		bge.s	.seen			; a corner is cut off: the square reaches the bottom of the picture
; Which way round do the corners run on the screen? The sign of
;	far edge to the eye's side * side edge down - near edge away from it * other side edge down
; For most squares the signs of the four differences tell it.
		move.l	g_dir(a6),d5
		move.w	(a5),d7
		sub.w	(a2),d7
		eor.w	d5,d7
		sub.w	d5,d7			; d7 = far edge, to the eye's side
		sub.w	d1,d3			; d3 = side edge away from the eye, down
		move.w	(a3),d6
		sub.w	(a4),d6
		eor.w	d5,d6
		sub.w	d5,d6			; d6 = - near edge
		bpl.s	.product
		tst.w	d7
		bmi.s	.product
		cmp.w	d0,d2			; (the edge on the eye's side, down)
		ble.s	.up
		tst.w	d3
		bge.s	.seen			; no product is negative, one is positive
		bra.s	.product
.up:		tst.w	d3
		ble.s	.below			; none is positive
.product:	muls.w	d3,d7
		move.w	d2,d3
		sub.w	d0,d3
		muls.w	d3,d6
		sub.l	d6,d7
		bgt.s	.seen
.below:
; The other way: seen from below. It is left out if the squares behind it reach
; down to its near edges anyway: its lowest corner is a far one, and the near
; corner on the eye's side is not below the side edge away from it.
		move.w	8(a3),d3
		move.w	d0,d6
		cmp.w	d3,d6
		bge.s	.side
		move.w	d3,d6			; d6 = the lower end of that side edge
.side:		cmp.w	d6,d2
		bgt.s	.seen
		cmp.w	d0,d4
		beq.s	.back			; the lowest is the far corner there
		cmp.w	d1,d4
		bne.s	.seen
		cmp.w	d6,d1			; or the other far corner, not under that side edge
		ble.s	.back
		move.w	(a5),d6
		sub.w	(a2),d6
		eor.w	d5,d6
		sub.w	d5,d6
		bge.s	.back
.seen:		move.w	10(a2),d5		; which cell does it show?
		move.w	d5,d6
		KEY	a3
		KEY	a4
		KEY	a5
		cmp.w	#256,d6
		blo.s	.high			; a hole or the outside among the corners
		move.w	d5,d0
		sub.w	d6,d0
		cmp.w	#STEEP*256,d0
		bhs.s	.top
		bsr.s	.least			; nearly level: the corner with the smallest coordinates
		bra.s	.type
.high:		cmp.w	#256,d5
		bhs.s	.top
.back:		rts				; (nothing but holes)
.least:		move.w	g_fix(a6),d7
		jmp	.corner(pc,d7.w)
.corner:	movea.l	4(a2),a0
		rts
		movea.l	4(a3),a0
		rts
		movea.l	4(a4),a0
		rts
		movea.l	4(a5),a0
		rts
.top:		suba.l	a0,a0			; steep: the highest corner
		TOP	a2
		TOP	a3
		TOP	a4
		TOP	a5
.type:		move.w	(a0),d7
		andi.w	#$3f00,d7
		lsr.w	#3,d7
		subi.w	#3072,d7		; its type record
		tst.l	4(a1,d7.w)
		beq.s	.none			; a type without a picture: four cells of the swamp map
		swap	d7
		move.w	d4,d7			; d7 = type record | bottom
		move.w	8(a2),d1
		tst.b	g_dir(a6)
		bne.s	.fromright
		move.w	(a3),d5			; the side edge and the far edge
		move.w	8(a3),d0
		move.w	8(a4),d2
		cmp.w	d0,d1
		bne.s	.two
		move.w	d1,d3
		sub.w	d2,d3
		subq.w	#1,d3
		bhi.s	.two
		move.w	d0,d1			; on one line, the far edge level or one line up: one strip
		bra.s	.far
.two:		move.w	(a2),d6
		move.w	d1,d2
		move.w	d0,d1
		bsr.w	strip_keep
		move.w	(a2),d5
		move.w	8(a2),d1
		move.w	8(a4),d2
.far:		move.w	(a4),d6
		tst.b	g_third(a6)
		beq.w	strip
		bra.s	.three
.none:		rts
.three:		bsr.w	strip_keep
		move.w	(a4),d5			; the eye's column: the other side edge
		move.w	(a5),d6
		move.w	8(a4),d1
		move.w	8(a5),d2
		bra.w	strip
.fromright:	move.w	(a4),d5
		move.w	8(a4),d0
		move.w	8(a3),d2
		cmp.w	d2,d1
		bne.s	.rtwo
		move.w	d1,d3
		sub.w	d0,d3
		subq.w	#1,d3
		bhi.s	.rtwo
		move.w	d0,d1
		bra.s	.near
.rtwo:		move.w	(a2),d6
		move.w	d1,d2
		move.w	d0,d1
		bsr.w	strip_keep
		move.w	(a2),d5
		move.w	8(a2),d1
		move.w	8(a3),d2
.near:		move.w	(a3),d6
		bra.w	strip

		assert	*<=piece_end

		org	place_faceslab
; ---- draws the part of a face between two x with the engine's routine (draw_roofstrip).
; That routine draws the lines below the upper end of a slanted bottom edge only
; after the full-width lines under its top edge. Without such a line (the lower
; end of the top edge is not above the upper end of the bottom edge) it keeps them
; pending (PEND) and draws them at the end of the next strip, whatever that is, from
; the line that is the upper end then; in the search under the mouse pointer it
; keeps them every time. So such a part is never given to it: a part is halved
; until a line lies between the two edges; one edge is made level where the part
; is thin and the edge hardly slanted, or too narrow to halve (the faces drawn
; later cover what is too much). PEND is cleared after every call.
; in:  d2 < d3 = x, d0, d1 = y of the top edge there, d4, d5 = of the bottom edge;
;      d7 = type record | 0: top or side face, else bottom face; g_rcell, g_cell0, a6
; out: d0-d5/a0/a1 changed
faceslab:	cmp.w	d2,d3
		bgt.s	.wide
.out:		rts
.wide:		cmp.w	d0,d4
		bge.s	.left
		move.w	d0,d4
.left:		cmp.w	d1,d5
		bgt.s	.right
		move.w	d1,d5
		cmp.w	d0,d4
		beq.s	.out			; no height at both ends
.right:		movem.w	d0-d5,-(sp)
		cmp.w	d1,d0
		bge.s	.low
		move.w	d1,d0			; the lower end of the top edge
.low:		cmp.w	d5,d4
		ble.s	.high
		move.w	d5,d4			; the upper end of the bottom edge
.high:		cmp.w	d4,d0
		movem.w	(sp),d0-d5		; (the flags stay)
		blt.s	.one			; a line between them: as it is
		sub.w	d2,d3
		subq.w	#4,d3
		not.w	d3			; d3 >= 0: too narrow to halve
		bpl.s	.edge
		sub.w	d0,d4
		sub.w	d1,d5
		or.w	d4,d5
		subq.w	#4,d5
		bcc.s	.halve			; 4 lines or more at one end
		movem.w	8(sp),d4-d5
; one edge is made level: thin and the edge slanted by 3 lines at most, or too narrow
.edge:		tst.w	d7
		bne.s	.under
		cmp.w	d5,d4			; top or side face: the bottom edge, at its lower end
		bge.s	.lower
		exg	d4,d5
.lower:		sub.w	d4,d5
		addq.w	#3,d5			; < 0: slanted by more
		and.w	d3,d5
		bmi.s	.halve
		move.w	d4,d5
		bra.s	.level
.under:		cmp.w	d1,d0			; bottom face: the top edge, at its upper end
		ble.s	.higher
		exg	d0,d1
.higher:	sub.w	d0,d1
		subq.w	#4,d1
		not.w	d1			; < 0: slanted by more
		and.w	d3,d1
		bmi.s	.halve
		move.w	d0,d1
		bra.s	.level
.halve:		bsr.l	middle
		bsr.w	faceslab		; the left half
		bsr.l	middle
		move.w	d1,d0
		move.w	d3,d2
		move.w	d5,d4
		move.w	2(sp),d1
		move.w	6(sp),d3
		move.w	10(sp),d5
		lea	12(sp),sp
		bra.w	faceslab		; the right half
.level:		move.w	6(sp),d3
.one:		lea	12(sp),sp
		addq.w	#1,d4			; one line more at the bottom: the engine's slanted edges of
		addq.w	#1,d5			; two parts do not always meet
		movea.l	g_rec(a6),a1
		move.w	d2,PREVX(a6)
		move.w	d1,-604(a1)		; top edge: its right end,
		cmp.w	d1,d0
		ble.s	.upper
		exg	d0,d1
.upper:		move.w	d1,-582(a1)		; lower and (d0) upper end
		move.w	d5,L_08(a6)		; bottom edge: its right end,
		cmp.w	d5,d4
		sne	L_CUT(a6)		; slanted?
		ble.s	.below
		exg	d4,d5
.below:		move.w	d4,L_0C(a6)		; upper
		move.w	d5,L_0A(a6)		; and lower end
		sub.w	d0,d5
		ble.s	.gone
		move.l	d7,d1
		move.w	d5,d1			; type record | height
		movem.l	a4-a5,-(sp)
		movea.l	g_cell0(a6),a0		; (for the search under the mouse pointer, see strip)
		bsr.w	cellxy
		movea.l	g_rcell(a6),a0
		suba.l	a4,a4
		suba.l	a5,a5
		bsr.w	STRIP2
		clr.w	PEND(a6)
		movem.l	(sp)+,a4-a5
.gone:		rts

		dcb.b	faceslab_end-*,0	; (an error here means: code too long)

; ---- the original's set-up of the rows: nothing is left to do
		org	ROWS			; set-up of the rows -> second layer, variables
rows_none:	rts
		dc.l	view,tables,sky_x,sky_y	; table of addresses, see main.s

; ---- draws the squares of a row: between the chains in buffer a (far) and b
; (near), from both ends towards the eye's column; where the chains step, the
; corners of a square on the side of that column are in b and c
; in:  a1 = map record
; out: all registers but a1/a6 changed
squares:	movea.l	g_bufa(a6),a2
		movea.l	g_bufb(a6),a3
		movea.l	g_bufc(a6),a0
		move.w	-16(a2),d0		; d0 = first, d1 = last column that all three have
		move.w	d0,d1
		add.w	-14(a2),d1
		move.w	-16(a3),d2
		cmp.w	d2,d0
		bge.s	.b0
		move.w	d2,d0
.b0:		add.w	-14(a3),d2
		cmp.w	d2,d1
		ble.s	.b1
		move.w	d2,d1
.b1:		move.w	-16(a0),d2
		cmp.w	d2,d0
		bge.s	.c0
		move.w	d2,d0
.c0:		add.w	-14(a0),d2
		cmp.w	d2,d1
		ble.s	.c1
		move.w	d2,d1
.c1:		subq.w	#1,d1
		cmp.w	d0,d1
		ble.w	.none
		movem.w	d0-d1,g_lo(a6)
		move.b	-10(a2),d2
		or.b	-10(a3),d2
		or.b	-10(a0),d2
		move.b	d2,g_roofs(a6)		; a second layer in this row?
		move.w	-16(a3),d2
		sub.w	-16(a0),d2
		ext.l	d2
		lsl.l	#4,d2
		add.l	a0,d2
		sub.l	a3,d2
		move.l	d2,g_dc(a6)		; from a corner in b to the one of the same column in c
; left of the eye's column, from the left
		move.w	g_eye(a6),d3
		cmp.w	d1,d3
		ble.s	.l0
		move.w	d1,d3
.l0:		sub.w	d0,d3			; squares
		ble.s	.right
		move.w	d3,g_n(a6)
		move.w	d0,d4
		bsr.w	.at
		clr.l	g_dir(a6)
		move.w	g_fixl(a6),g_fix(a6)
		bsr.l	skip_left
.lcol:		lea	16(a2),a4
		lea	16(a3),a5
		tst.b	12(a3)
		beq.s	.lsq
		movea.l	a5,a4			; a step: one chain nearer
		adda.l	g_dc(a6),a5
.lsq:		bsr.w	piece
		lea	16(a2),a2
		lea	16(a3),a3
		subq.w	#1,g_n(a6)
		bne.s	.lcol
; right of it, from the right
.right:		move.w	g_eye(a6),d3
squares_right	equ	.right
		addq.w	#1,d3
		cmp.w	g_lo(a6),d3
		bge.s	.r0
		move.w	g_lo(a6),d3
.r0:		move.w	g_hi(a6),d4
		move.w	d4,d5
		sub.w	d3,d5			; squares
		ble.s	.mid
		move.w	d5,g_n(a6)
		bsr.s	.at
		moveq	#-1,d0
		move.l	d0,g_dir(a6)
		move.w	g_fixr(a6),g_fix(a6)
		bsr.l	skip_right
.rcol:		lea	-16(a2),a4
		lea	-16(a3),a5
		tst.b	-4(a3)
		beq.s	.rsq
		movea.l	a5,a4
		adda.l	g_dc(a6),a5
.rsq:		bsr.w	piece
		lea	-16(a2),a2
		lea	-16(a3),a3
		subq.w	#1,g_n(a6)
		bne.s	.rcol
; the eye's column: both sides are seen
.mid:		move.w	g_eye(a6),d4
squares_mid	equ	.mid
		cmp.w	g_lo(a6),d4
		blt.s	.none
		cmp.w	g_hi(a6),d4
		bge.s	.none
		bsr.s	.at
		lea	16(a2),a4
		lea	16(a3),a5
		clr.l	g_dir(a6)
		move.w	g_fixl(a6),g_fix(a6)
		st	g_third(a6)
		bsr.w	piece
		sf	g_third(a6)
.none:		rts
; a2, a3 = the corners of column d4 in buffer a and b; d5 changed
.at:		movea.l	g_bufa(a6),a2
		move.w	d4,d5
		sub.w	-16(a2),d5
		ext.l	d5
		lsl.l	#4,d5
		adda.l	d5,a2
		movea.l	g_bufb(a6),a3
		move.w	d4,d5
		sub.w	-16(a3),d5
		ext.l	d5
		lsl.l	#4,d5
		adda.l	d5,a3
		rts


; ---- an edge of a face between two x
; in:  a2 = corners, a0 = the corners of the edges (see roof), d2 < d3 = x, d6 = 4 or 6
; out: d0, d1 = y of the edge at d2, d3; d7.w/a0/a1/a3 changed
seg:		moveq	#0,d0
		move.b	(a0)+,d0
		lea	(a2,d0.w),a1
.scan:		movea.l	a1,a3
		move.b	(a0)+,d0
		lea	(a2,d0.w),a1
		cmp.w	(a1),d3
		bgt.s	.scan			; a3, a1 = the corners left and right of the two x
		move.w	d3,d0
		bsr.s	.at
		move.w	d0,d1
		move.w	d2,d0
.at:		sub.w	(a3),d0
		move.w	(a1,d6.w),d7
		sub.w	(a3,d6.w),d7
		muls.w	d7,d0
		move.w	(a1),d7
		sub.w	(a3),d7
		beq.s	.same
		divs.w	d7,d0
.same:		add.w	(a3,d6.w),d0
		rts

; the camera of the last picture (v_...) and the landscape of this one
		cnop	0,4
view:
g_rec		equ	36
g_tab		equ	40
g_yr		equ	44
g_xr		equ	48
g_max		equ	52
g_slope		equ	56
g_base		equ	60
g_lM		equ	64
g_dM		equ	68
g_lm		equ	72
g_dm		equ	76
g_cl		equ	80
g_cd		equ	84
g_dd		equ	88
g_d		equ	92
g_a		equ	96
g_da		equ	100
g_ll		equ	104
g_sl		equ	108
g_sd		equ	112
g_sp		equ	116
g_pm		equ	120
g_pM		equ	124
g_pu		equ	128
g_cells		equ	132
g_near		equ	136
g_bufa		equ	140
g_bufb		equ	144
g_bufc		equ	148
g_pcarry	equ	152
g_dcarry	equ	156
g_last		equ	160
g_dc		equ	164
g_dir		equ	168
g_cell0		equ	172
g_z		equ	176
g_sm		equ	178
g_fm		equ	180
g_fM		equ	182
g_m0		equ	184
g_M0		equ	186
g_sr		equ	188
g_j		equ	190
g_haze		equ	192
g_side		equ	194
g_eye		equ	196
g_uref		equ	198
g_fixl		equ	200
g_fixr		equ	202
g_fix		equ	204
g_lo		equ	206
g_hi		equ	208
g_n		equ	210
g_edge		equ	212
g_third		equ	214
g_roofs		equ	215
g_types		equ	216			; byte 20 of the 64 type records
g_rcell		equ	280
		dcb.b	284,0

		dcb.b	ROWSEND-*,0		; (an error here means: code too long)

		ADDED
; ---- the vectors of a picture, the eye's column and the steps of the chains; part of ground
; in:  a1 = map record, a2 = window, a6 = view
; out: g_...; d0-d7/a0/a4/a5 changed
vectors:
; l = to the side, d = depth, M = one cell on the axis along the rows,
; m = one cell on the other axis
		moveq	#0,d7
		move.w	-960(a1),d7
		move.l	v_x(a6),d0
		asr.l	d7,d0
		move.l	v_y(a6),d1
		asr.l	d7,d1			; camera in cells
		move.l	v_cos(a6),d2		; lM
		move.l	v_sin(a6),d3
		neg.l	d3			; dM
		moveq	#0,d4
		move.w	-964(a1),d4
		movea.l	d4,a4			; bytes per cell, M
		movea.w	#2,a5			; m
		move.w	-660(a1),d6
		swap	d6
		move.w	-658(a1),d6		; largest coordinate M | m
		move.l	d2,d4
		bpl.s	.c
		neg.l	d4
.c:		move.l	d3,d5
		bpl.s	.s
		neg.l	d5
.s:		cmp.l	d5,d4
		blo.s	.ymajor
		move.l	d3,d4
		neg.l	d4			; lm = sine
		move.l	d2,d5			; dm = cosine
		bra.s	.axes
.ymajor:	exg	d0,d1
		exg	a4,a5
		swap	d6
		neg.l	d3
		exg	d2,d3			; lM = sine, dM = cosine
		move.l	d3,d4			; lm = cosine
		move.l	d2,d5
		neg.l	d5			; dm = - sine
.axes:		move.l	d6,g_max(a6)
		move.l	a4,g_pM(a6)
		move.l	a5,g_pm(a6)
		move.l	d4,d6			; m per column along a row = lm / |lM|, 16 fraction bits
		swap	d6
		clr.w	d6
		tst.l	d2
		bmi.s	.back
		move.w	#1,g_sm(a6)
		move.l	a4,g_pu(a6)
		divs.l	d2,d6
		bra.s	.slope
.back:		move.w	#-1,g_sm(a6)
		move.l	a4,g_pu(a6)
		neg.l	g_pu(a6)
		neg.l	d2
		neg.l	d3
		divs.l	d2,d6
.slope:		move.l	d6,g_slope(a6)		; from here on M = along the row, to the right
		move.w	d1,g_fm(a6)
		swap	d1
		move.w	d1,g_m0(a6)
		move.w	d0,g_fM(a6)
		swap	d0
		move.w	d0,g_M0(a6)
		addq.w	#6,d7			; cell size, 14 -> 20 fraction bits
		asl.l	d7,d2
		asl.l	d7,d3
		asl.l	d7,d4
		asl.l	d7,d5
		movem.l	d2-d5,g_lM(a6)		; lM, dM, lm, dm
		moveq	#-1,d0			; the map line towards the camera
		move.l	d5,d7
		bpl.s	.towards
		moveq	#1,d0
		neg.l	d7
.towards:	move.w	d0,g_sr(a6)
		move.l	d7,g_dd(a6)		; depth from row to row

; position of the camera's cell, relative to the camera
		moveq	#0,d6
		move.w	g_fM(a6),d6
		neg.l	d6
		tst.w	g_sm(a6)		; lM and dM point to the right
		bpl.s	.right
		neg.l	d6
.right:		move.l	d2,d7
		bsr.w	part
		move.l	d7,d0
		move.l	d3,d7
		bsr.w	part
		move.l	d7,d1
		moveq	#0,d6
		move.w	g_fm(a6),d6
		neg.l	d6
		move.l	d4,d7
		bsr.w	part
		add.l	d7,d0
		move.l	d5,d7
		bsr.w	part
		add.l	d7,d1
		movem.l	d0-d1,g_cl(a6)		; cl, cd

; The eye's column: x on the screen is projected from a point behind the camera
; (-940). Seen from there the map's lines along m run to the left on its left and
; to the right on its right.
		move.w	-940(a1),d6
		ext.l	d6
		muls.l	d3,d6
		asr.l	#8,d6
		asr.l	#4,d6			; that point from the camera, in columns, 16 fraction bits
		moveq	#0,d7
		move.w	g_fM(a6),d7
		tst.w	g_sm(a6)
		bpl.s	.eye
		neg.l	d7
.eye:		sub.l	d6,d7
		swap	d7			; d7 = the eye's column, counted from the camera's cell
		move.w	d7,g_eye(a6)
		moveq	#0,d0			; the corner with the smallest coordinates of a square:
		tst.w	g_sr(a6)		; far or near,
		bpl.s	.far
		moveq	#6,d0
.far:		move.w	d0,d1
		tst.w	g_sm(a6)		; on the left or the right
		bpl.s	.lower
		add.w	#12,d0
		bra.s	.fix
.lower:		add.w	#12,d1
.fix:		movem.w	d0-d1,g_fixl(a6)	; for squares left and right of the eye's column

		bra.l	steps

; in:  d6.l, d7.l; |d6| <= 65536, |d7| < 2^27
; out: d7.l = d7 * d6 / 65536
part:		asr.l	#4,d6
		asr.l	#8,d7
		muls.l	d6,d7
		asr.l	#4,d7
		lsl.l	#4,d6
		rts

		mc68000
