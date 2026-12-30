; The original's mixing routines, $93d2-$9693 (see mixer.s). Each adds one voice to
; one side of the sound buffer with the nearest sample, 16 bits; the first voice of
; a side is stored, the second one added.
; in: a1 = voice, a2 = buffer (+ 2 for the right side), a5 = volume table (music)
; Labels and comments are added; x... = address in the original.

		mc68020
		org	$93d2

; ---- music, first voice of a side
o_music_store:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x93f0
		neg.w	d3			; negative periods do not occur
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x93f8
x93f0:		add.w	d3,d3			; step for this period, 16.16
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x93f8:		movea.l	(a1)+,a0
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
		bgt.s	x9426
		movea.w	#0,a4
		moveq	#0,d3
x9426:		move.w	buffer_count,d7
x942c:		sub.w	d4,d6			; next position; samples are stored backwards
		subx.w	d5,d0
		bcs.s	x944e
x9432:		move.b	(a0,d0.l),d2		; sample * volume from the table
		move.w	(a5,d2.w*2),d1
		asl.w	#6,d1			; scale
		move.w	d1,(a2)+
		addq.l	#2,a2
		dbf	d7,x942c
x9444:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x944e:		move.l	a4,d0			; end of the piece: the loop
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		bne.s	x9432
x945e:		clr.w	(a2)+			; no loop: silence
		addq.l	#2,a2
		dbf	d7,x945e
		bra.s	x9444

; ---- music, second voice of a side
o_music_add:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x9486
		neg.w	d3
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x948e
x9486:		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x948e:		movea.l	(a1)+,a0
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
		bgt.s	x94bc
		movea.w	#0,a4
		moveq	#0,d3
x94bc:		move.w	buffer_count,d7
x94c2:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x94e4
x94c8:		move.b	(a0,d0.l),d2
		move.w	(a5,d2.w*2),d1
		asl.w	#6,d1
		add.w	d1,(a2)+		; (without a check for overflow)
		addq.l	#2,a2
		dbf	d7,x94c2
x94da:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x94e4:		move.l	a4,d0
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		beq.s	x94da
		bra.s	x94c8

; ---- effect, first voice of a side
o_effect_store:
		lea	fx_channels,a0
		cmpa.l	#$b6a8,a1
		beq.s	x952e
		lea	$85ec,a0
		cmpa.l	#$b6c8,a1
		beq.s	x952e
		lea	$862c,a0
		cmpa.l	#$b6e8,a1
		beq.s	x952e
		lea	$866c,a0
		cmpa.l	#$b708,a1
		nop
x952e:		move.b	#2,(a0)			; the channel is playing
		movea.l	2(a1),a0
		move.l	6(a1),d0
		move.w	8(a1),d2
		movea.l	12(a1),a3
		movea.l	16(a1),a4
		subq.l	#1,a4
		move.w	26(a1),d6
		moveq	#0,d5
		move.w	28(a1),d5
		move.w	30(a1),d4
		cmpa.l	#0,a4
		bgt.s	x9564
		movea.w	#0,a4
		moveq	#0,d3
x9564:		move.w	buffer_count,d7
x956a:		sub.w	d4,d6
		subx.l	d5,d0
		bcs.s	x9598
x9570:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2			; scale
		move.w	d2,(a2)+
		addq.w	#2,a2
		dbf	d7,x956a
x9580:		tst.w	24(a1)
		bne.s	x958a
		bsr.w	o_effect_end
x958a:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x9598:		move.l	16(a1),d0		; end of the piece
		movea.l	12(a1),a0
		subq.w	#1,24(a1)		; pieces to play; negative = endless
		beq.w	x95b0
		bpl.s	x9570
		addq.w	#1,24(a1)
		bra.s	x9570
x95b0:		clr.w	(a2)+
		addq.w	#2,a2
		dbf	d7,x95b0
		bra.s	x9580

; ---- effect, added
o_effect_add:
		movea.l	2(a1),a0
		move.l	6(a1),d0
		move.w	10(a1),d2		; volume (not used)
		movea.l	12(a1),a3
		movea.l	16(a1),a4
		subq.l	#1,a4
		move.w	26(a1),d6
		moveq	#0,d5
		move.w	28(a1),d5
		move.w	30(a1),d4
		cmpa.l	#0,a4
		bgt.s	x95ec
		movea.w	#0,a4
		moveq	#0,d3
x95ec:		move.w	buffer_count,d7
x95f2:		sub.w	d4,d6
		subx.l	d5,d0
		bcs.s	x9636
x95f8:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2
		add.w	d2,(a2)+
		bvs.s	x9622
x9604:		addq.w	#2,a2
		dbf	d7,x95f2
x960a:		tst.w	24(a1)
		bne.s	x9614
		bsr.w	o_effect_end
x9614:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x9622:		bpl.w	x962e			; overflow: largest value
		move.w	#$7fff,-2(a2)
		bra.s	x9604
x962e:		move.w	#$8000,-2(a2)
		bra.s	x9604
x9636:		move.l	16(a1),d0		; end of the piece
		movea.l	12(a1),a0
		subq.w	#1,24(a1)
		beq.s	x960a
		bpl.s	x95f8
		addq.w	#1,24(a1)
		bra.s	x95f8

; ---- the effect has ended
o_effect_end:
		jsr	$8c9a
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
		bpl.s	x9690
		moveq	#0,d2
x9690:		lsl.w	#8,d2
		rts
		mc68000
