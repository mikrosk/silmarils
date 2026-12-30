; The original's mixing routines, $7218-$7491 (see mixer.s). Each adds one voice to
; one side of the sound buffer with the nearest sample, 16 bits; the first voice of
; a side is stored, the second one added.
; in: a1 = voice, a2 = buffer (+ 2 for the right side), a5 = volume table (music)
; Labels and comments are added; x... = address in the original.

		org	$7218

; ---- music, first voice of a side
o_music_store:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x7236
		neg.w	d3			; negative periods do not occur
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x723e
x7236:		add.w	d3,d3			; step for this period, 16.16
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x723e:		movea.l	(a1)+,a0
		move.l	(a1)+,d0
		move.w	(a1)+,d2
		movea.l	(a1)+,a3
		movea.l	(a1)+,a4
		subq.l	#1,a4
		bsr.w	o_music_volume
		moveq	#0,d1			; (the fraction starts at 0 in every buffer)
		moveq	#0,d4
		moveq	#0,d5
		moveq	#0,d6
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		cmpa.l	#0,a4
		bgt.s	x726e
		movea.l	#0,a4
		moveq	#0,d3
x726e:		move.w	buffer_count,d7
x7274:		sub.w	d4,d6			; next position; samples are stored backwards
		subx.w	d5,d0
		bcs.s	x7298
x727a:		move.b	(a0,d0.l),d2		; sample * volume from the table
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#4,d1			; scale
		move.w	d1,(a2)+
		addq.l	#2,a2
		dbf	d7,x7274
x728e:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x7298:		move.l	a4,d0			; end of the piece: the loop
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		bne.s	x727a
x72a8:		clr.w	(a2)+			; no loop: silence
		addq.l	#2,a2
		dbf	d7,x72a8
		bra.w	x728e

; ---- music, second voice of a side
o_music_add:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x72d2
		neg.w	d3
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x72da
x72d2:		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x72da:		movea.l	(a1)+,a0
		move.l	(a1)+,d0
		move.w	(a1)+,d2
		movea.l	(a1)+,a3
		movea.l	(a1)+,a4
		subq.l	#1,a4
		bsr.w	o_music_volume
		moveq	#0,d1
		moveq	#0,d4
		moveq	#0,d5
		moveq	#0,d6
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		cmpa.l	#0,a4
		bgt.s	x730a
		movea.l	#0,a4
		moveq	#0,d3
x730a:		move.w	buffer_count,d7
x7310:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x7334
x7316:		move.b	(a0,d0.l),d2
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#4,d1
		add.w	d1,(a2)+		; (without a check for overflow)
		addq.l	#2,a2
		dbf	d7,x7310
x732a:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x7334:		move.l	a4,d0
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		beq.w	x732a
		bra.s	x7316

; ---- effect, first voice of a side
o_effect_store:
		movea.l	2(a1),a0
		move.l	6(a1),d0
		move.w	8(a1),d2
		movea.l	12(a1),a3
		movea.l	16(a1),a4
		subq.l	#1,a4
		move.w	26(a1),d6
		move.w	28(a1),d5
		move.w	30(a1),d4
		cmpa.l	#0,a4
		bgt.s	x737a
		movea.l	#0,a4
		moveq	#0,d3
x737a:		move.w	buffer_count,d7
x7380:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x73ae
x7386:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#4,d2			; scale
		move.w	d2,(a2)+
		addq.w	#2,a2
		dbf	d7,x7380
x7396:		tst.w	24(a1)
		bne.s	x73a0
		bsr.w	o_effect_end
x73a0:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x73ae:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)		; pieces to play; negative = endless
		beq.w	x73c4
		bpl.w	x7386
		addq.w	#1,24(a1)
		bra.s	x7386
x73c4:		clr.w	(a2)+
		addq.w	#2,a2
		dbf	d7,x73c4
		bra.s	x7396

; ---- effect, added
o_effect_add:
		movea.l	2(a1),a0
		move.l	6(a1),d0
		move.w	10(a1),d2		; volume (not used)
		movea.l	12(a1),a3
		movea.l	16(a1),a4
		subq.l	#1,a4
		move.w	26(a1),d6
		move.w	28(a1),d5
		move.w	30(a1),d4
		cmpa.l	#0,a4
		bgt.s	x7400
		movea.l	#0,a4
		moveq	#0,d3
x7400:		move.w	buffer_count,d7
x7406:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x7434
x740c:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#4,d2
		add.w	d2,(a2)+
x7416:		addq.w	#2,a2
		dbf	d7,x7406
x741c:		tst.w	24(a1)
		bne.s	x7426
		bsr.w	o_effect_end
x7426:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x7434:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)
		beq.w	x741c
		bpl.w	x740c
		addq.w	#1,24(a1)
		bra.s	x740c

; ---- the effect has ended
o_effect_end:
		jsr	$6b20			; the channel is free
		lea	zero_sample,a0
		move.l	a0,2(a1)
		clr.l	6(a1)
		clr.w	10(a1)
		move.l	a2,12(a1)
		clr.l	16(a1)
		clr.l	20(a1)
		clr.w	24(a1)
		moveq	#0,d0
		clr.w	d3
		rts

; ---- d2.w = row of the volume table: voice * music volume
o_music_volume:
		moveq	#0,d1
		move.w	music_volume,d1
		addq.w	#1,d1
		lsr.w	#1,d1
		mulu.w	d1,d2
		lsr.w	#6,d2
		subq.w	#1,d2
		bpl.s	x748e
		moveq	#0,d2
x748e:		lsl.w	#8,d2
		rts
