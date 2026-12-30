; The original's decoders for the chunks of a film frame, $8216-$848f (see films.s).
; They write 16 bits per pixel into the screen that is being shown.
; in: a5 = data of the chunk, a6 = film (bit 0 of its flags at 0(a6): small film,
; 38 lines and 32 pixels further)
; Labels and comments are added; x... = address in the original.

		mc68020
		org	$8216

; ---- chunk 11: palette; with gains: through the game palette
o_film_palette:
		movem.l	d0-d7/a0-a6,-(sp)
		move.w	(a5)+,d0
		rol.w	#8,d0
		move.w	d0,d1
		lea	game_palette,a1
		move.w	(a6),d2
		andi.w	#1,d2
		beq.w	o_film_palette_plain
		tst.b	gains_used
		beq.w	o_film_palette_plain
x823a:		lea	game_palette,a1
		moveq	#0,d0
		move.b	(a5)+,d0
		moveq	#0,d2
		move.b	(a5)+,d2
		bne.w	x825e
		move.w	#256,d2
		move.w	(a6),d3
		andi.w	#2,d3
		beq.w	x825e
		move.w	#160,d2
x825e:		move.w	d0,d3
		add.w	d3,d3
		add.w	d0,d3
		add.w	d0,d0
		add.w	d0,d0
		adda.w	d0,a1
		movea.l	a5,a0
		move.w	d2,d0
		subq.w	#1,d2
x8270:		move.b	(a0),d4
		add.b	d4,d4
		move.b	d4,(a0)+
		move.b	(a0),d4
		add.b	d4,d4
		move.b	d4,(a0)+
		move.b	(a0),d4
		add.b	d4,d4
		move.b	d4,(a0)+
		dbf	d2,x8270
		movea.l	a5,a0
		jsr	$10356
		subq.w	#1,d1
		bne.s	x823a
		clr.l	game_palette		; colour 0 is black
		lea	film_colours,a1
		lea	game_palette,a0
		move.w	#255,d0
x82a8:		move.b	(a0)+,d1		; 7 bits per gun -> RGB565
		lsr.b	#2,d1
		andi.b	#31,d1
		lsl.w	#6,d1
		move.b	(a0)+,d2
		lsr.b	#1,d2
		andi.b	#63,d2
		or.b	d2,d1
		lsl.w	#5,d1
		addq.w	#1,a0
		move.b	(a0)+,d2
		lsr.b	#2,d2
		andi.b	#31,d2
		or.b	d2,d1
		move.w	d1,(a1)+
		dbf	d0,x82a8
		movem.l	(sp)+,d0-d7/a0-a6
		rts
o_film_palette_plain:
		subq.w	#1,d1			; without gains: directly to RGB565
		lea	film_colours,a1
x82de:		lea	film_colours,a1
		moveq	#0,d0
		move.b	(a5)+,d0
		add.w	d0,d0
		adda.w	d0,a1
		clr.l	d2
		move.b	(a5)+,d2
		bne.s	x82f6
		addi.w	#256,d2
x82f6:		move.w	d2,d4
		subq.w	#1,d2
x82fa:		move.b	(a5)+,d0		; 6 bits per gun
		move.w	d0,d3
		lsr.b	#1,d3
		andi.b	#31,d3
		lsl.w	#6,d3
		move.b	(a5)+,d0
		andi.b	#63,d0
		or.b	d0,d3
		lsl.w	#5,d3
		move.b	(a5)+,d0
		lsr.b	#1,d0
		andi.b	#31,d0
		or.b	d0,d3
		move.w	d3,(a1)+
		dbf	d2,x82fa
		dbf	d1,x82de
		clr.w	film_colours
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- chunk 12: changed lines
o_film_delta:
		movem.l	d0-d7/a0-a6,-(sp)
		lea	film_colours,a0
		moveq	#0,d0
		btst	#0,1(a6)
		beq.s	x834a
		move.l	#$5f40,d0
x834a:		movea.l	film_screen,a6
		adda.l	d0,a6
		moveq	#0,d0			; lines to skip
		move.w	(a5)+,d0
		rol.w	#8,d0
		mulu.w	#640,d0
		adda.l	d0,a6
		move.w	(a5)+,d0		; lines
		rol.w	#8,d0
		move.w	d0,d4
		subq.w	#1,d4
		move.l	a6,d3
x8368:		move.b	(a5)+,d1		; packets in this line
x836a:		tst.b	d1
		beq.s	x83a4
		moveq	#0,d0
		move.b	(a5)+,d0		; pixels to skip
		add.w	d0,d0
		adda.w	d0,a6
		move.b	(a5)+,d2		; > 0 pixels, < 0 one colour
		ext.w	d2
		bpl.s	x8392
		neg.w	d2
		subq.w	#1,d2
		moveq	#0,d0
		move.b	(a5)+,d0
		move.w	(a0,d0.w*2),d0
x8388:		move.w	d0,(a6)+
		dbf	d2,x8388
		subq.w	#1,d1
		bra.s	x836a
x8392:		subq.w	#1,d2			; (0 becomes 65536 pixels)
		moveq	#0,d0
x8396:		move.b	(a5)+,d0
		move.w	(a0,d0.w*2),(a6)+
		dbf	d2,x8396
		dbf	d1,x836a
x83a4:		addi.l	#640,d3			; next line
		movea.l	d3,a6
		dbf	d4,x8368
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- chunk 13: empty picture
o_film_empty:
		movem.l	d0-d7/a0-a6,-(sp)
o_film_clear_screen:
		movea.l	film_screen,a6
		move.l	#$95ff,d2
x83c6:		clr.l	(a6)+
		dbf	d2,x83c6
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- palettes and screen black
o_film_clear:
		movem.l	d0-d7/a0-a6,-(sp)
		lea	game_palette,a0
		move.w	#255,d1
x83e0:		clr.l	(a0)+
		dbf	d1,x83e0
		move.b	#255,load_palette
		lea	film_colours,a0
		move.w	#127,d1
x83f8:		clr.l	(a0)+
		dbf	d1,x83f8
		bra.s	o_film_clear_screen

; ---- chunk 15: whole picture, run-length coded
o_film_runs:
		movem.l	d0-d7/a0-a6,-(sp)
		lea	film_colours,a0
		moveq	#0,d0
		btst	#0,1(a6)
		beq.s	x841a
		move.l	#$5f40,d0
x841a:		movea.l	film_screen,a6
		adda.l	d0,a6
		move.w	#199,d4
x8426:		moveq	#0,d1
		move.b	(a5)+,d1
		subq.w	#1,d1
x842c:		move.b	(a5)+,d2
		ext.w	d2
		bmi.s	x844c
		subq.w	#1,d2
		moveq	#0,d0
		move.b	(a5)+,d0
		move.w	(a0,d0.w*2),d0
x843c:		move.w	d0,(a6)+
		dbf	d2,x843c
		dbf	d1,x842c
		dbf	d4,x8426
		bra.s	x8464
x844c:		neg.w	d2
		subq.w	#1,d2
x8450:		moveq	#0,d0
		move.b	(a5)+,d0
		move.w	(a0,d0.w*2),(a6)+
		dbf	d2,x8450
		dbf	d1,x842c
		dbf	d4,x8426
x8464:		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- chunk 16: whole picture, plain pixels
o_film_pixels:
		movem.l	d0-d7/a0-a6,-(sp)
		lea	film_colours,a0
		movea.l	film_screen,a6
		move.w	#$f9ff,d2		; 64000 pixels
x847e:		moveq	#0,d0
		move.b	(a5)+,d0
		move.w	(a0,d0.w*2),(a6)+
		dbf	d2,x847e
		movem.l	(sp)+,d0-d7/a0-a6
		rts
		mc68000
