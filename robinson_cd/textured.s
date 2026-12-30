; The 3D view with textures: the slope of a slanted edge of a strip.
;
; The engine's routines for textured strips (ground: slanted top edge; bridge or
; roof: slanted bottom edge as well) take the slope of an edge from the same
; table of 64 heights times 64 widths as the ones for flat colours, with the same
; instructions (see flat.s). A strip of 65 to 128 pixels whose edge goes down by
; only 2 or 3 lines is looked up before the table, in memory that nothing fills:
; its edge is drawn with a slope that changes from one start of the game to the
; next. A strip of more than 128 pixels gets the entry of another one. Such
; strips are common in the narrow view of the small 3D window.
;
; The counts of these routines are capped at the visible width, and a negative
; one draws nothing, so the wrong slope draws wrong pixels of the strip but writes
; nowhere else. Here the slope is calculated as in flat.s: the table's own value
; where it has one, the exact one for the cases above, at most 128 pixels per
; line.

		mc68020

; ---- ground strip, the top edge is slanted
		org	at_texslope
; original:
;		movea.l	slope_table,a0
;		move.w	d7,d2
;		cmp.w	#64,d2
;		bls.w	at_texslope+54
;		lsr.w	#2,d2
;		cmp.w	#64,d2
;		bls.w	at_texslope+30
;		move.w	#64,d2
;		subq.w	#1,d2
;		lsl.w	#7,d2
;		add.w	strip_width,d2
;		andi.w	#-2,d2
;		move.w	(a0,d2.w),d2
;		asr.w	#1,d2
;		bra.w	texslope_end
;		cmpi.w	#63,strip_width
;		bhi.s	at_texslope+16
;		subq.w	#1,d2
;		lsl.w	#6,d2
;		add.w	strip_width,d2
;		add.w	d2,d2
;		move.w	(a0,d2.w),d2
; new:
; d7 = lines from the upper to the lower end of the edge (2 or more)
tex_slope:	movea.l	slope_table(pc),a0
		move.w	strip_width(pc),d3
		move.w	d7,d2
		cmp.w	#64,d2
		bhi.s	.coarse
		cmp.w	#63,d3
		bls.s	.table
.coarse:	ext.l	d3
		cmp.w	#4,d2
		bcc.s	.quarter
		add.l	d3,d3				; 2 or 3 lines: width * 256 / lines
		bra.s	.shift
.quarter:	lsr.w	#2,d2
		cmp.w	#64,d2
		bls.s	.half
		moveq	#64,d2
.half:		lsr.w	#1,d3
.shift:		lsl.l	#8,d3
		divu.w	d2,d3
		bvc.s	.fits
		moveq	#-1,d3
.fits:		lsr.w	#1,d3
		move.w	d3,d2
		bra.s	texslope_end
		dcb.b	texslope_end-10-*,0
.table:		subq.w	#1,d2
		lsl.w	#6,d2
		add.w	d3,d2
		move.w	(a0,d2.w*2),d2
		assert	*=texslope_end

; ---- strip of a bridge or roof, the bottom edge is slanted
		org	at_texroofslope
; original:
;		movea.l	slope_table,a0
;		move.w	roof_lower,d7
;		sub.w	roof_upper,d7
;		move.w	d7,d2
;		cmp.w	#64,d2
;		bls.w	at_texroofslope+66
;		lsr.w	#2,d2
;		cmp.w	#64,d2
;		bls.w	at_texroofslope+42
;		move.w	#64,d2
;		subq.w	#1,d2
;		lsl.w	#7,d2
;		add.w	strip_width,d2
;		andi.w	#-2,d2
;		move.w	(a0,d2.w),d2
;		asr.w	#1,d2
;		bra.w	texroofslope_end
;		cmpi.w	#63,strip_width
;		bhi.s	at_texroofslope+28
;		subq.w	#1,d2
;		lsl.w	#6,d2
;		add.w	strip_width,d2
;		add.w	d2,d2
;		move.w	(a0,d2.w),d2
; new:
; the same values, all of them calculated
tex_roofslope:	move.w	roof_lower(pc),d2
		sub.w	roof_upper(pc),d2
		bgt.s	.lines
		moveq	#1,d2
.lines:		move.w	strip_width(pc),d3
		ext.l	d3
		cmp.w	#4,d2
		bcs.s	.exact
		cmp.w	#64,d2
		bhi.s	.quarter
		cmp.w	#63,d3
		bhi.s	.quarter
.exact:		add.l	d3,d3				; width * 256 / lines
		bra.s	.shift
.quarter:	lsr.w	#2,d2
		cmp.w	#64,d2
		bls.s	.half
		moveq	#64,d2
.half:		lsr.w	#1,d3
.shift:		lsl.l	#8,d3
		divu.w	d2,d3
		bvc.s	.fits
		moveq	#-1,d3
.fits:		lsr.w	#1,d3
		move.w	d3,d2
		bra.s	texroofslope_end
		assert	*<=texroofslope_end

		mc68000
		ADDED
