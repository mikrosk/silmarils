; The original's mixing routines, $95d8-$9867 (see mixer.s). Each adds one voice to
; one side of the sound buffer with the nearest sample, 16 bits; the first voice of
; a side is stored, the second one added.
; in: a1 = voice, a2 = buffer (+ 2 for the right side), a5 = volume table (music)
; Labels and comments are added; x... = address in the original.

		org	$95d8

; ---- music, first voice of a side
o_music_store:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x95f6
		neg.w	d3			; negative periods do not occur
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x95fe
x95f6:		add.w	d3,d3			; step for this period, 16.16
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x95fe:		movea.l	(a1)+,a0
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
		bgt.s	x962e
		movea.l	#0,a4
		moveq	#0,d3
x962e:		move.w	buffer_count,d7
x9634:		sub.w	d4,d6			; next position; samples are stored backwards
		subx.w	d5,d0
		bcs.s	x9658
x963a:		move.b	(a0,d0.l),d2		; sample * volume from the table
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#6,d1			; scale
		move.w	d1,(a2)+
		addq.l	#2,a2
		dbf	d7,x9634
x964e:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x9658:		move.l	a4,d0			; end of the piece: the loop
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		bne.s	x963a
x9668:		clr.w	(a2)+			; no loop: silence
		addq.l	#2,a2
		dbf	d7,x9668
		bra.w	x964e

; ---- music, second voice of a side
o_music_add:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x9692
		neg.w	d3
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x969a
x9692:		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x969a:		movea.l	(a1)+,a0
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
		bgt.s	x96ca
		movea.l	#0,a4
		moveq	#0,d3
x96ca:		move.w	buffer_count,d7
x96d0:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x96f4
x96d6:		move.b	(a0,d0.l),d2
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#6,d1
		add.w	d1,(a2)+		; (without a check for overflow)
		addq.l	#2,a2
		dbf	d7,x96d0
x96ea:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x96f4:		move.l	a4,d0
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		beq.w	x96ea
		bra.s	x96d6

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
		bgt.s	x973a
		movea.l	#0,a4
		moveq	#0,d3
x973a:		move.w	buffer_count,d7
x9740:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x976e
x9746:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2			; scale
		move.w	d2,(a2)+
		addq.w	#2,a2
		dbf	d7,x9740
x9756:		tst.w	24(a1)
		bne.s	x9760
		bsr.w	o_effect_end
x9760:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x976e:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)		; pieces to play; negative = endless
		beq.w	x9784
		bpl.w	x9746
		addq.w	#1,24(a1)
		bra.s	x9746
x9784:		clr.w	(a2)+
		addq.w	#2,a2
		dbf	d7,x9784
		bra.s	x9756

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
		bgt.s	x97c0
		movea.l	#0,a4
		moveq	#0,d3
x97c0:		move.w	buffer_count,d7
x97c6:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x980a
x97cc:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2
		add.w	d2,(a2)+
		bvs.s	x97f6
x97d8:		addq.w	#2,a2
		dbf	d7,x97c6
x97de:		tst.w	24(a1)
		bne.s	x97e8
		bsr.w	o_effect_end
x97e8:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x97f6:		bpl.w	x9802			; overflow: largest value
		move.w	#$7fff,-2(a2)
		bra.s	x97d8
x9802:		move.w	#$8000,-2(a2)
		bra.s	x97d8
x980a:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)
		beq.w	x97de
		bpl.w	x97cc
		addq.w	#1,24(a1)
		bra.s	x97cc

; ---- the effect has ended
o_effect_end:
		jsr	$8e94			; the channel is free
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
		bpl.s	x9864
		moveq	#0,d2
x9864:		lsl.w	#8,d2
		rts
