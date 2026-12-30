; The 3D view with the menu setting "level of detail: low": ground, bridges and
; roofs in flat colours.
;
; The engine has one routine for a strip of the ground (draw_strip: slanted top
; edge, level bottom) and one for a strip of a bridge or roof (draw_roofstrip:
; slanted bottom edge as well). Each has a part for textures and a part for flat
; colours; the second is corrected here. A strip is given with its whole width,
; also where it reaches out of the window, and the engine clips it.
;
; A slanted edge is drawn line by line: a counter with 16 fraction bits holds how
; many pixels of the line belong to the strip, and the slope is added per line.
; The original does not keep these values in the range of its fill routines,
; which are reached through jump tables with 256 entries (and 129 below 0):
; - The slope comes from a table of 64 heights times 64 widths. A strip of more
;   than 64 pixels is looked up with a quarter of its height: wrong by up to a
;   quarter, and with a height of 2 or 3 lines the entry lies before the table.
;   The narrow view of this setting has strips of up to 128 pixels.
; - The counter starts below 0 by as many pixels as the strip reaches beyond the
;   clipped edge. Below -129 the jump goes through the code before the table.
; - The lines cut off at the top are multiplied with the slope in 16 bits.
; - A slanted bottom edge that begins at an odd address fills the whole width of
;   the strip, also the part left of the window: into the line above, or before
;   the picture.
; The game then draws wrong edges, writes beside the picture or leaves the
; program.
;
; Here every strip whose values the original draws right takes the original's
; instructions, or the same number of them, and gets the same pixels. Changed:
; - The slope is looked up for up to 64 lines and 64 pixels, and
;   otherwise calculated the way the table is made: half the width through a
;   quarter of the lines, 64 at most. (A strip with a corner that is cut off has
;   thousands of lines and gets a slope all the same; the textured strips use the
;   same table.) The two cases without a table value are exact: 2 or 3 lines with
;   more than 64 pixels, and more than 128 pixels. At most 128 pixels per line.
; - The lines cut off at the top times the slope: 32 bits, at most 16384 pixels.
; - A clipped strip of the ground: the lines before the first one with a pixel
;   are left out, and the counter starts at 256 pixels at most. With 126 lines
;   of 128 pixels the counter stays below 32768.
; - A clipped strip of a bridge or roof whose counter starts below 0 is not
;   drawn, and its count at an odd address is capped like the one at an even
;   address.
; So every count is between 0 and the visible width - 1, which is 255 at most.

		mc68020

; ---- ground strip, the top edge is slanted
		org	at_flatslope			; the slope
; original:
;		movea.l	slope_table,a0
;		move.w	d7,d2
;		cmp.w	#64,d2
;		bls.w	at_flatslope+54
;		lsr.w	#2,d2
;		cmp.w	#64,d2
;		bls.w	at_flatslope+30
;		move.w	#64,d2
;		subq.w	#1,d2
;		lsl.w	#7,d2
;		add.w	strip_width,d2
;		andi.w	#-2,d2
;		move.w	(a0,d2.w),d2
;		asr.w	#1,d2
;		bra.w	flatslope_end
;		cmpi.w	#63,strip_width
;		bhi.s	at_flatslope+16
;		subq.w	#1,d2
;		lsl.w	#6,d2
;		add.w	strip_width,d2
;		add.w	d2,d2
;		move.w	(a0,d2.w),d2
; new:
; d7 = lines from the upper to the lower end of the edge (2 or more)
flat_slope:	movea.l	slope_table(pc),a0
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
		bra.s	flatslope_end
		dcb.b	flatslope_end-10-*,0
.table:		subq.w	#1,d2
		lsl.w	#6,d2
		add.w	d3,d2
		move.w	(a0,d2.w*2),d2
		assert	*=flatslope_end

		org	at_flatcut1			; lower end at the left: lines are cut off at the top
; original:
;		move.w	d0,d3
;		sub.w	d1,d3
;		lsl.l	#8,d3
;		mulu.w	d2,d3
; new:
		bsr.l	flat_cut
		nop

		org	at_flatclip1			; the strip is clipped at a side
; original:
;		swap	d3
;		add.w	strip_left,d3
;		add.w	d6,d3
;		sub.w	strip_from,d3
;		sub.w	strip_width,d3
;		swap	d3
; new:
		swap	d3
		add.w	strip_left(pc),d3
		add.w	d6,d3
		sub.w	strip_from(pc),d3
		sub.w	strip_width(pc),d3
		swap	d3
		bsr.w	flat_first
		nop
		assert	*=flatclip1_end

		org	at_flatcut2			; lower end at the right
; original:
;		move.w	d0,d3
;		sub.w	d1,d3
;		lsl.l	#8,d3
;		mulu.w	d2,d3
; new:
		bsr.l	flat_cut
		nop

		org	at_flatclip2
; original:
;		swap	d3
;		add.w	strip_from,d3
;		sub.w	strip_left,d3
;		swap	d3
; new:
		swap	d3
		add.w	strip_from(pc),d3
		sub.w	strip_left(pc),d3
		swap	d3
		bsr.w	flat_first

; ---- strip of a bridge or roof, the bottom edge is slanted: the counter starts
; at the width and goes down
		org	at_roofslope			; the slope
; original:
;		movea.l	slope_table,a0
;		move.w	roof_lower,d7
;		sub.w	roof_upper,d7
;		move.w	d7,d2
;		cmp.w	#64,d2
;		bls.w	at_roofslope+66
;		lsr.w	#2,d2
;		cmp.w	#64,d2
;		bls.w	at_roofslope+42
;		move.w	#64,d2
;		subq.w	#1,d2
;		lsl.w	#7,d2
;		add.w	strip_width,d2
;		andi.w	#-2,d2
;		move.w	(a0,d2.w),d2
;		asr.w	#1,d2
;		bra.w	roofslope_end
;		cmpi.w	#63,strip_width
;		bhi.s	at_roofslope+28
;		subq.w	#1,d2
;		lsl.w	#6,d2
;		add.w	strip_width,d2
;		add.w	d2,d2
;		move.w	(a0,d2.w),d2
; new:
; the same values, all of them calculated
roof_slope:	move.w	roof_lower(pc),d2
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
		bra.s	roofslope_end

; A clipped strip of the ground: the counter starts below 0 by as many pixels as
; the strip reaches beyond the edge of the window.
; in:  d3 = counter at the line d0 and its flags, d2 = pixels per line, d5 =
;      lines of the slanted part - 1
; out: the lines without a pixel are left out (d0, d5: -1 = none is left); d3 at
;      most 256 pixels, which is more than a line has; d1 changed
flat_first:	bpl.s	.from
		addq.w	#1,d0
		add.l	d2,d3				; (the flags for the next turn)
		dbf	d5,flat_first
		moveq	#0,d3
.from:		moveq	#1,d1
		ror.l	#8,d1
		cmp.l	d1,d3
		bls.s	.small
		move.l	d1,d3
.small:		rts
		assert	*<=roofslope_end

		org	at_roofstart1			; counter and slope, lower end at the left
; original:
;		clr.l	d3
;		cmp.w	d1,d0
;		ble.w	at_roofstart1+16
;		move.w	d0,d3
;		sub.w	d1,d3
;		lsl.l	#8,d3
;		mulu.w	d2,d3
;		neg.l	d3
;		swap	d3
;		add.w	strip_width,d3
;		swap	d3
;		ext.l	d2
;		lsl.l	#8,d2
;		neg.l	d2
; new:
		clr.l	d3
		cmp.w	d1,d0
		ble.s	.whole1
		bsr.l	flat_cut
.whole1:	neg.l	d3
		swap	d3
		add.w	strip_width(pc),d3
		swap	d3
		bmi.w	roofflat_end			; the edge is above the first line: nothing
		ext.l	d2
		lsl.l	#8,d2
		neg.l	d2
		nop
		assert	*=roofstart1_end

		org	at_roofclip1			; the strip is clipped at a side
; original:
;		swap	d3
;		add.w	strip_left,d3
;		add.w	d6,d3
;		sub.w	strip_from,d3
;		sub.w	strip_width,d3
;		swap	d3
; new:
		swap	d3
		add.w	strip_left(pc),d3
		add.w	d6,d3
		sub.w	strip_from(pc),d3
		sub.w	strip_width(pc),d3
		swap	d3
		bmi.w	roofflat_end			; the edge is outside the window: nothing
		nop

		org	at_roofodd			; a line that begins at an odd address
; original:
;		add.w	d7,d7
;		move.w	-2(a6,d7.w),d7
;		move.b	d4,-(a0)
;		jmp	(a6,d7.w)
; new:
		bra.l	flat_cap

		org	at_roofstart2			; counter and slope, lower end at the right
; original:
;		clr.l	d3
;		cmp.w	d1,d0
;		ble.w	at_roofstart2+16
;		move.w	d0,d3
;		sub.w	d1,d3
;		lsl.l	#8,d3
;		mulu.w	d2,d3
;		neg.l	d3
;		swap	d3
;		add.w	strip_width,d3
;		swap	d3
;		ext.l	d2
;		lsl.l	#8,d2
;		neg.l	d2
; new:
		clr.l	d3
		cmp.w	d1,d0
		ble.s	.whole2
		bsr.l	flat_cut
.whole2:	neg.l	d3
		swap	d3
		add.w	strip_width(pc),d3
		swap	d3
		bmi.w	roofflat_end			; the edge is above the first line: nothing
		ext.l	d2
		lsl.l	#8,d2
		neg.l	d2
		nop
		assert	*=roofstart2_end

		org	at_roofclip2
; original:
;		swap	d3
;		add.w	strip_from,d3
;		sub.w	strip_left,d3
;		swap	d3
; new:
		swap	d3
		add.w	strip_from(pc),d3
		sub.w	strip_left(pc),d3
		swap	d3
		bmi.w	roofflat_end

		ADDED
; ---- lines are cut off at the top: where the counter is at the first line
; in:  d0 = first line that is drawn, d1 = line of the upper end of the edge,
;      d2 = pixels per line, 8 fraction bits
; out: d3 = pixels, 16 fraction bits, at most 16384; d1 changed
flat_cut:	move.w	d0,d3
		sub.w	d1,d3
		mulu.w	d2,d3
		moveq	#$40,d1
		swap	d1
		cmp.l	d1,d3
		bcs.s	.fits
		move.l	d1,d3
.fits:		lsl.l	#8,d3
		rts

; ---- the count of a line of a slanted bottom edge that begins at an odd address
; in:  d7 = count, d6 = visible width - 1, a6 = jump table, a5 = where to go on
flat_cap:	cmp.w	d6,d7
		ble.s	.count
		move.w	d6,d7
.count:		add.w	d7,d7
		move.w	-2(a6,d7.w),d7
		move.b	d4,-(a0)
		jmp	(a6,d7.w)
		mc68000
