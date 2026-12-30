; Films in 8 bitplanes, double buffered.
;
; The films (FLI files, 320 x 200, 256 colours) are shown by the original in
; 16 bits per pixel: it looks every pixel up in a table of RGB565 words and
; writes it into the screen that is being shown. A picture that takes longer than
; a frame to draw is visible half finished.
;
; Here the frames are decoded into a buffer with one byte per pixel (TT RAM if
; the heap is there), which always holds the complete last frame. The lines that
; have changed are converted to bitplanes in the screen that is not shown; then
; the video address and the palette change together.
;
; Both film screens are inside the memory of the original film screen
; (film_screen, 153600 bytes for 320 x 240 at 16 bits per pixel), so a film
; overwrites the same memory as in the original. The game's hidden screen is not touched.
;
; Video address: the VIDEL takes it over at the start of the display, after the
; vertical blank interrupt. It is written while the picture is being shown, and
; the palette is loaded by the next vertical blank interrupt. This is also right
; for hardware that takes the address over at the interrupt.
;
; Every wait ends after F_PASSES passes. Interrupts are off only for the last
; check of the beam position and the two writes of the address.
;
; Without room for the buffer (f_buf = 0) every routine continues in the
; original one, in 16 bits per pixel.
;
; Speed. The scripts give the time of a picture in vertical blanks, usually 6. That is
; 100 ms at the 60 Hz of a VGA monitor, as long as the block of speech that belongs
; to the picture. On an RGB monitor or TV films have 50 Hz whatever the desktop has
; (both register sets are fixed): in the original they take a fifth longer there,
; and there are 20 ms of silence after every block of speech. Here a picture takes 5/6
; of the number of blanks (f_pace). This holds for the original's player, too.
;
; File buffer. The film is read piece by piece into a buffer that is filled again
; from its start when it is full. A frame that does not fit before the end has to
; be moved to the start with the part of it that has been read. The original moves
; it only when the buffer has been filled to its end. If the film gets to this
; frame earlier, it goes on at the start without having moved anything, and old data
; lies there: frames that were shown before, which are then shown again (the
; end of the film is missing), or the middle of a frame. In the second case a piece of
; the picture is taken for the length of a frame, and up to several megabytes of
; the file are read into the buffer and over the memory behind it. Whether it happens
; depends on the lengths of the frames and on the number of bytes read for each picture
; (at_filmwrap). This, too, is independent of the player.

F_LINES		equ	240			; lines in the buffer: 38 above a
						; small film and the 200 of its frame
F_VIS		equ	200			; lines shown
F_SCREEN	equ	320*F_LINES		; from one film screen to the other
F_PAL		equ	F_SCREEN		; palette behind the pixels
F_SIZE		equ	F_SCREEN+1024
F_SMALL		equ	38*320+32		; where small films are drawn
F_PASSES	equ	200000			; bound of the waits, at least 50 ms

VFC		equ	$ffff82a0		; vertical position in half lines
VBB		equ	$ffff82a4
VDB		equ	$ffff82a8

; ---- patched places; d0-d7/a0-a6 are preserved by all new routines that are
; called from the player, unless stated

		org	at_filmstart		; start of a film
; original:
;		jsr	wait_flip			; wait for the page flip
; new:
		jsr	f_start

		org	at_filmmode		; start of a film: video registers
; original:
;		bsr.w	video_set			; load the set at a0
; new:
		bsr.w	f_modeon

		org	at_filmpace		; when the next picture is due
; original:
;		moveq	#0,d0
;		move.w	72(a1),d0		; blanks for each picture
;		add.l	vbl_count,d0
; new:
		bsr.w	f_pace
		nop
		add.l	vbl_count,d0

; a6 = film. File buffer: next frame at 28, end of the file at 32, start of the buffer
; at 40, end at 44, read up to 48; state at 52: 0 = not full yet, 2 = the first part of
; the frame that does not fit has been moved to the start.
		org	at_filmwrap		; does the next frame fit in the buffer?
; original:
;		movea.l	28(a6),a0
;		cmpa.l	44(a6),a0
;		bge.w	at_filmwrap+$1e
;		move.l	(a0),d0			; length of the frame, bytes reversed
;		rol.w	#8,d0
;		swap	d0
;		rol.w	#8,d0
;		adda.l	d0,a0
;		cmpa.l	44(a6),a0
;		ble.w	at_filmwrap+$34
;		move.l	28(a6),d1		; it does not: go on at the start
;		move.l	40(a6),d2
;		sub.l	d2,d1
;		move.l	d2,28(a6)
;		sub.l	d1,32(a6)
;		clr.l	52(a6)
; new:
		movea.l	28(a6),a0
		cmpa.l	44(a6),a0
		bge.s	.start
		move.l	(a0),d0
		rol.w	#8,d0
		swap	d0
		rol.w	#8,d0
		adda.l	d0,a0
		cmpa.l	44(a6),a0
		ble.s	.fits
.start:		tst.l	52(a6)
		beq.s	at_filmwrap+$5a		; the original's code that moves the part of a
						; frame that is there and reads the rest
		move.l	40(a6),d1
		sub.l	28(a6),d1
		add.l	d1,28(a6)
		add.l	d1,32(a6)
		clr.l	52(a6)
.fits:

		org	at_filmend		; end of a film
; original:
;		jsr	film_clear			; clear palettes and screen
; new:
		jsr	f_end

		org	at_gamemode		; end of a film: video registers
; original:
;		bsr.w	video_set			; load the set at a0
; new:
		bsr.w	f_modeoff

		org	at_vblank		; vertical blank: load the palette?
; original:
;		tst.b	load_palette
; new:
		jsr	f_vbl

		org	at_filmclear		; the film asks for a black screen
; original:
;		bsr.w	film_clear
; new:
		bsr.w	f_clear

		org	at_filmframe		; a frame is decoded; d0 = next one
; original:
;		move.l	d0,$1c(a6)		; rest of the routine: addq.w #1,4(a6); rts
; new:
		bra.w	f_frame

		org	at_chunk11		; chunk 11: palette
; original:
;		bsr.w	film_palette
; new:
		bsr.w	f_palette

		org	at_chunk12		; chunk 12: changed lines
; original:
;		bsr.w	film_delta
; new:
		bsr.w	f_delta

		org	at_chunk13		; chunk 13: empty picture
; original:
;		bsr.w	film_empty
; new:
		bsr.w	f_empty

		org	at_chunk15		; chunk 15: whole picture, runs
; original:
;		bsr.w	film_runs
; new:
		bsr.w	f_runs

		org	at_chunk16		; chunk 16: whole picture, pixels
; original:
;		bsr.w	film_pixels
; new:
		bsr.w	f_pixels

; replaced or bypassed routines, to read: original/films.s

		ADDED

		dc.b	"FILM"			; table of the routines, see main.s
		dc.w	f_start,f_modeon,f_end,f_modeoff,f_vbl,f_palette
		dc.w	f_delta,f_empty,f_runs,f_pixels,f_clear,f_frame

; ---- memory, called from stinit
; in:  a5 = basepage
; out: d0-d1/a0 changed
f_mem:		move.l	TEXT+heap_top(a5),d0
		move.l	d0,d1
		sub.l	TEXT+heap_start(a5),d1
		cmp.l	#HEAPMAX+F_SIZE+256,d1
		blo.s	.no			; the game needs it
		sub.l	#F_SIZE,d0
		clr.b	d0
		move.l	d0,TEXT+heap_top(a5)
		lea	f_buf(pc),a0
		move.l	d0,(a0)
.no:		rts

; ---- start of a film. Goes black before the player writes the video address. The
; scripts do not see the time of the waits, see f_end.
f_start:	bsr.w	wait_flip
		movem.l	d0-d7/a0-a6,-(sp)
		lea	f_vars(pc),a4
		move.l	(a4),d0
		beq.s	.old
		lea	stinit(pc),a5
		adda.l	#vbl_count-stinit,a5
		move.l	(a5),d6
		bsr.w	f_wait
		bsr.w	f_black
		move.l	#F_SCREEN,f_next(a4)	; the first screen is shown, both
		move.l	#F_VIS<<16,f_y0(a4)	; are cleared: nothing to convert
		move.l	#F_VIS<<16,f_p0(a4)
		st	f_on(a4)
		st	f_flip(a4)
		sf	f_newpal(a4)
		bsr.w	f_wait
		move.l	d6,(a5)
.old:		movem.l	(sp)+,d0-d7/a0-a6
		rts

; clear the pixels and the film palette; a4 = f_vars, d0/d1/a0 changed
f_black:	movea.l	(a4),a0
		move.w	#F_SIZE/16-1,d1
		moveq	#0,d0
.clear:		move.l	d0,(a0)+
		move.l	d0,(a0)+
		move.l	d0,(a0)+
		move.l	d0,(a0)+
		dbf	d1,.clear
		rts

; ---- video registers. The set for 8 bitplanes has the same picture position as
; the one for 16 bits and is the game's own, so it is loaded once and stays.
; in:  a0 = f_modeon: the 16-bit set, f_modeoff: the 8-bit set
; out: d0/a0 changed
f_modeon:	move.l	f_buf(pc),d0
		beq.w	video_set
		lea	-$22(a0),a0		; the 8-bit set is before it
f_modeoff:	move.l	f_buf(pc),d0
		beq.w	video_set
		move.b	f_vars+f_mode(pc),d0
		bne.s	.set
		move.l	a1,-(sp)
		lea	f_vars(pc),a1
		st	f_mode(a1)
		movea.l	(sp)+,a1
		bra.w	video_set
.set:		rts

; ---- blanks for a picture. 5/6 of a number that 6 does not divide leaves a remainder,
; which counts for the next picture, so the length of the film is right.
; in:  a1 = film: blanks at 60 Hz at 72
; out: d0.l = blanks; a0 changed
f_pace:		moveq	#0,d0
		move.w	72(a1),d0
		mc68020
		tst.b	film_vga(pc)
		mc68000
		bne.s	.end
		mulu.w	#5,d0
		lea	f_rest(pc),a0
		add.w	(a0),d0
		divu.w	#6,d0
		swap	d0
		move.w	d0,(a0)
		clr.w	d0
		swap	d0
.end:		rts

; ---- end of a film. Goes black, shows the first screen as the original does,
; then clears with the original's routine.
;
; This waits for three vertical blanks, the original for none. The scripts must not
; see that time: they run other objects beside a film, each of them again when
; vbl_count has reached a certain value. The script that ends a film stops all
; sounds and removes these objects in its next round. An object that becomes due
; during the waits gets one more turn before that, and a sound without end that it
; starts then is never stopped. So vbl_count is put back after the last wait. All
; code that reads it belongs to the main program, which is here in the meantime:
; for every reader the count still only goes up.
f_end:		movem.l	d0-d7/a0-a6,-(sp)
		lea	f_vars(pc),a4
		tst.b	f_on(a4)
		beq.s	.old
		lea	stinit(pc),a5
		adda.l	#vbl_count-stinit,a5
		move.l	(a5),d6
		bsr.w	f_wait
		bsr.w	f_black
		st	f_flip(a4)
		bsr.w	f_wait
		moveq	#0,d1
		bsr.w	f_show
		bsr.w	f_wait
		move.l	d6,(a5)
		sf	f_on(a4)
.old:		movem.l	(sp)+,d0-d7/a0-a6
		bra.w	film_clear

; ---- vertical blank interrupt; all registers are saved by the handler. While a
; film runs, only the film's palette is loaded.
; out: Z clear = load the game's palette
f_vbl:		lea	f_vars(pc),a4
		lea	stinit(pc),a1
		suba.l	#stinit-load_palette,a1
		tst.b	f_on(a4)
		bne.s	.film
		tst.b	(a1)
		rts
.film:		sf	(a1)
		tst.b	f_flip(a4)
		beq.s	.none
		bpl.s	.nopal
		movea.l	(a4),a0
		adda.l	#F_PAL,a0
		bsr.w	set_colours
.nopal:		sf	f_flip(a4)
.none:		cmp.b	d0,d0			; Z set
		rts

; ---- wait until the last change is taken; a4 = f_vars, d0/d1 changed
f_wait:		move.l	#F_PASSES,d1
.wait:		tst.b	f_flip(a4)
		beq.s	.done
		move.w	VFC.w,d0		; slow access, makes the bound a time
		subq.l	#1,d1
		bne.s	.wait
		sf	f_flip(a4)
.done:		rts

; ---- show the film screen at offset d1 from the next frame on and load the
; palette if it is new; a4 = f_vars, d0-d5/a0 changed
f_show:		lea	stinit(pc),a0
		suba.l	#stinit-film_screen,a0
		add.l	(a0),d1
		lsr.l	#8,d1			; d1.b = $ffff8203
		move.w	d1,d2
		lsr.w	#8,d2			; d2.b = $ffff8201
		move.w	VDB.w,d3
		addq.w	#8,d3			; the display has started
		move.w	VBB.w,d4
		subi.w	#64,d4			; at least 1 ms before its end
		move.l	#F_PASSES,d5
.wait:		move.w	VFC.w,d0
		cmp.w	d3,d0
		blo.s	.next
		cmp.w	d4,d0
		bhs.s	.next
		move.w	sr,-(sp)
		ori.w	#$0700,sr
		move.w	VFC.w,d0		; nothing came in between?
		cmp.w	d3,d0
		blo.s	.missed
		cmp.w	d4,d0
		blo.s	.write
.missed:	move.w	(sp)+,sr
.next:		subq.l	#1,d5
		bne.s	.wait
		move.w	sr,-(sp)
		ori.w	#$0700,sr
.write:		move.b	d1,$ffff8203.w
		move.b	d2,$ffff8201.w
		moveq	#1,d0
		tst.b	f_newpal(a4)
		beq.s	.flag
		moveq	#-1,d0
.flag:		move.b	d0,f_flip(a4)
		sf	f_newpal(a4)
		move.w	(sp)+,sr
		rts

; ---- a frame is decoded: convert it into the hidden screen and show that. Entered
; from at_filmframe with bra, returns to the caller of the routine there.
; in:  d0 = next frame, a6 = film
f_frame:	move.l	d0,$1c(a6)		; the replaced instructions
		addq.w	#1,4(a6)
f_present:	movem.l	d0-d7/a0-a6,-(sp)
		lea	f_vars(pc),a4
		tst.l	(a4)
		beq.w	.out
		movem.w	f_y0(a4),d2-d5		; changed lines of this frame and
		cmp.w	#F_VIS,d3		; of the one before
		bls.s	.clip
		move.w	#F_VIS,d3
.clip:		cmp.w	d3,d2
		bhs.s	.nopic
		movem.w	d2-d3,f_p0(a4)
		move.l	#F_VIS<<16,f_y0(a4)
		cmp.w	d2,d4			; the other screen needs both
		bhs.s	.first
		move.w	d4,d2
.first:		cmp.w	d3,d5
		bls.s	.last
		move.w	d5,d3
.last:		move.w	d2,d6
		mulu.w	#320,d6
		movea.l	(a4),a0
		adda.l	d6,a0
		lea	stinit(pc),a1
		suba.l	#stinit-film_screen,a1
		movea.l	(a1),a1
		adda.l	f_next(a4),a1
		adda.l	d6,a1
		move.w	d3,d7
		sub.w	d2,d7
		subq.w	#1,d7
		moveq	#320/16-1,d6
		bsr.w	f_wait			; still shown until then
		move.l	a4,-(sp)
		suba.l	a3,a3
		suba.l	a4,a4
		bsr.w	c2p_lines
		movea.l	(sp)+,a4
		move.l	f_next(a4),d1
		move.l	#F_SCREEN,d0
		sub.l	d1,d0
		move.l	d0,f_next(a4)
		bsr.w	f_show
		bra.s	.out
.nopic:		tst.b	f_newpal(a4)
		beq.s	.out
		sf	f_newpal(a4)
		st	f_flip(a4)
.out:		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- the film's own request to clear everything
f_clear:	move.l	f_buf(pc),d0
		beq.w	film_clear
		movem.l	d0-d7/a0-a6,-(sp)
		lea	f_vars(pc),a4
		move.w	f_y0(a4),d0
		cmp.w	f_y1(a4),d0
		blo.s	.do
		move.w	f_p0(a4),d0
		cmp.w	f_p1(a4),d0
		bhs.s	.out			; still black
.do:		bsr.w	f_wait
		lea	stinit(pc),a0
		suba.l	#stinit-game_palette,a0
		move.w	#255,d1
.pal:		clr.l	(a0)+
		dbf	d1,.pal
		bsr.w	f_black
		st	f_newpal(a4)
		move.l	#F_VIS,f_y0(a4)
		bsr.w	f_present
.out:		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- palette (chunk type 11)
; in:  a5 = data, a6 = film (as in all chunk decoders)
f_palette:	move.l	f_buf(pc),d0
		beq.w	film_palette
		movem.l	d0-d7/a0-a6,-(sp)
		lea	f_vars(pc),a4
		bsr.w	f_wait			; the last palette is loaded
		st	f_newpal(a4)
		movea.l	(a4),a3
		adda.l	#F_PAL,a3
		btst	#0,1(a6)
		beq.s	.plain
		lea	stinit(pc),a2
		suba.l	#stinit-gains_used,a2
		tst.b	(a2)
		beq.s	.plain
		bsr.w	film_palette			; the game's palette with its gains
		lea	game_palette-gains_used(a2),a2
		move.w	#255,d1
.copy:		move.l	(a2)+,(a3)+
		dbf	d1,.copy
		bra.s	.done

.plain:		move.b	(a5),d1			; packets, low byte first
		addq.l	#2,a5
		ext.w	d1
		bra.s	.nextpacket
.packet:	moveq	#0,d0
		move.b	(a5)+,d0		; first colour, as in the original
		add.w	d0,d0
		add.w	d0,d0
		lea	(a3,d0.w),a0
		moveq	#0,d2
		move.b	(a5)+,d2		; colours, 0 = 256
		subq.b	#1,d2
.colour:	bsr.s	.gun
		bsr.s	.gun
		clr.b	(a0)+
		bsr.s	.gun
		dbf	d2,.colour
.nextpacket:	dbf	d1,.packet
		clr.l	(a3)			; colour 0 is black
.done:		movem.l	(sp)+,d0-d7/a0-a6
		rts
.gun:		move.b	(a5)+,d0		; 6 bits
		andi.b	#63,d0
		add.b	d0,d0
		move.b	d0,(a0)+
		rts

; ---- where a frame goes: a0 = first pixel, a2 = end of the buffer, d3 = lines
; above a small film; a4 = f_vars, a6 = film; d0 changed
f_target:	lea	f_vars(pc),a4
		movea.l	(a4),a0
		movea.l	a0,a2
		adda.l	#F_SCREEN,a2
		moveq	#0,d3
		btst	#0,1(a6)
		beq.s	.full
		lea	F_SMALL(a0),a0
		moveq	#38,d3
.full:		rts

; ---- changed lines (chunk type 12)
f_delta:	move.l	f_buf(pc),d0
		beq.w	film_delta
		movem.l	d0-d7/a0-a6,-(sp)
		bsr.s	f_target
		move.w	(a5)+,d0		; lines to skip
		rol.w	#8,d0
		move.w	(a5)+,d4		; lines
		rol.w	#8,d4
		add.w	d0,d3			; changed lines on the screen
		cmp.w	f_y0(a4),d3
		bhs.s	.y0
		move.w	d3,f_y0(a4)
.y0:		add.w	d4,d3
		addq.w	#1,d3			; a small film starts in column 32
		cmp.w	f_y1(a4),d3
		bls.s	.y1
		move.w	d3,f_y1(a4)
.y1:		mulu.w	#320,d0
		adda.l	d0,a0
		movea.l	a0,a1			; start of the line
		bra.s	.nextline

.line:		cmpa.l	a2,a1
		bhs.s	.out			; everything else is outside
		movea.l	a1,a0
		moveq	#0,d1
		move.b	(a5)+,d1		; packets
		bra.s	.nextpacket
.packet:	moveq	#0,d0
		move.b	(a5)+,d0		; pixels to skip
		adda.l	d0,a0
		move.b	(a5)+,d2
		ext.w	d2
		bpl.s	.pixels
		neg.w	d2			; one colour
		move.b	(a5)+,d0
		lea	(a0,d2.w),a3
		cmpa.l	a2,a3
		bhi.s	.runout
		subq.w	#1,d2
.fill:		move.b	d0,(a0)+
		dbf	d2,.fill
.nextpacket:	dbf	d1,.packet
.linedone:	lea	320(a1),a1
.nextline:	dbf	d4,.line
.out:		movem.l	(sp)+,d0-d7/a0-a6
		rts
.pixels:	beq.s	.damaged
		lea	(a0,d2.w),a3
		cmpa.l	a2,a3
		bhi.s	.pixelsout
		subq.w	#1,d2
.copy:		move.b	(a5)+,(a0)+
		dbf	d2,.copy
		dbf	d1,.packet
		bra.s	.linedone

; Damaged data: a count of 0 means 65536 pixels to the original, which writes on
; behind its screen. Here: the same pixels up to the end of the buffer.
.damaged:	move.l	#65536,d2
		bra.s	.toend
.pixelsout:	ext.l	d2
.toend:		move.w	#F_VIS,f_y1(a4)
.skip:		move.b	(a5)+,d0
		cmpa.l	a2,a0
		bhs.s	.outside
		move.b	d0,(a0)
.outside:	addq.l	#1,a0
		subq.l	#1,d2
		bne.s	.skip
		bra.s	.nextpacket
.runout:	cmpa.l	a2,a0
		bhs.s	.runoutside
		move.b	d0,(a0)
.runoutside:	addq.l	#1,a0
		subq.w	#1,d2
		bne.s	.runout
		bra.s	.nextpacket

; ---- whole picture, run-length coded (chunk type 15)
f_runs:		move.l	f_buf(pc),d0
		beq.w	film_runs
		movem.l	d0-d7/a0-a6,-(sp)
		bsr.w	f_target
		move.l	#F_VIS,f_y0(a4)
		move.w	#200-1,d4
.line:		moveq	#0,d1
		move.b	(a5)+,d1		; packets
		bra.s	.nextpacket
.packet:	move.b	(a5)+,d2
		ext.w	d2
		bmi.s	.pixels
		lea	(a0,d2.w),a3
		cmpa.l	a2,a3
		bhi.s	.out
		move.b	(a5)+,d0		; one colour
		bra.s	.nextfill
.fill:		move.b	d0,(a0)+
.nextfill:	dbf	d2,.fill
.nextpacket:	dbf	d1,.packet
		dbf	d4,.line
.out:		movem.l	(sp)+,d0-d7/a0-a6
		rts
.pixels:	neg.w	d2
		lea	(a0,d2.w),a3
		cmpa.l	a2,a3
		bhi.s	.out
		subq.w	#1,d2
.copy:		move.b	(a5)+,(a0)+
		dbf	d2,.copy
		bra.s	.nextpacket

; ---- whole picture, plain pixels (chunk type 16)
f_pixels:	move.l	f_buf(pc),d0
		beq.w	film_pixels
		movem.l	d0-d7/a0-a6,-(sp)
		lea	f_vars(pc),a4
		move.l	#F_VIS,f_y0(a4)
		movea.l	(a4),a0
		move.w	#64000/4-1,d1
.copy:		move.l	(a5)+,(a0)+
		dbf	d1,.copy
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- empty picture (chunk type 13)
f_empty:	move.l	f_buf(pc),d0
		beq.w	film_empty
		movem.l	d0-d7/a0-a6,-(sp)
		lea	f_vars(pc),a4
		move.l	#F_VIS,f_y0(a4)
		movea.l	(a4),a0
		move.w	#F_SCREEN/4-1,d1
.clear:		clr.l	(a0)+
		dbf	d1,.clear
		movem.l	(sp)+,d0-d7/a0-a6
		rts

f_vars:
f_buf:		dc.l	0			; pixels, F_SIZE bytes; 0 = original player
f_next		equ	*-f_vars
		dc.l	0			; film screen to draw next: 0 or F_SCREEN
f_y0		equ	*-f_vars
		dc.w	0			; changed lines of this frame: first,
f_y1		equ	*-f_vars
		dc.w	0			; behind the last
f_p0		equ	*-f_vars
		dc.w	0			; the same of the frame before
f_p1		equ	*-f_vars
		dc.w	0
f_rest:		dc.w	0			; sixths of a blank left over, see f_pace
f_on		equ	*-f_vars
		dc.b	0			; a film is running
f_flip		equ	*-f_vars
		dc.b	0			; for the vertical blank: 1 = new
						; address, -1 = with a new palette
f_newpal	equ	*-f_vars
		dc.b	0			; the palette is new since the last flip
f_mode		equ	*-f_vars
		dc.b	0			; the 8-bit register set is loaded
