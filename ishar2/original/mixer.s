; The original's mixing routines, $7a44-$7cd3 (see mixer.s). Each adds one voice to
; one side of the sound buffer with the nearest sample, 16 bits; the first voice of
; a side is stored, the second one added.
; in: a1 = voice, a2 = buffer (+ 2 for the right side), a5 = volume table (music)
; Labels and comments are added; x... = address in the original.

		org	$7a44

; ---- music, first voice of a side
o_music_store:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x7a62
		neg.w	d3			; negative periods do not occur
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x7a6a
x7a62:		add.w	d3,d3			; step for this period, 16.16
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x7a6a:		movea.l	(a1)+,a0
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
		bgt.s	x7a9a
		movea.l	#0,a4
		moveq	#0,d3
x7a9a:		move.w	buffer_count,d7
x7aa0:		sub.w	d4,d6			; next position; samples are stored backwards
		subx.w	d5,d0
		bcs.s	x7ac4
x7aa6:		move.b	(a0,d0.l),d2		; sample * volume from the table
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#6,d1			; scale
		move.w	d1,(a2)+
		addq.l	#2,a2
		dbf	d7,x7aa0
x7aba:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x7ac4:		move.l	a4,d0			; end of the piece: the loop
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		bne.s	x7aa6
x7ad4:		clr.w	(a2)+			; no loop: silence
		addq.l	#2,a2
		dbf	d7,x7ad4
		bra.w	x7aba

; ---- music, second voice of a side
o_music_add:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x7afe
		neg.w	d3
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x7b06
x7afe:		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x7b06:		movea.l	(a1)+,a0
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
		bgt.s	x7b36
		movea.l	#0,a4
		moveq	#0,d3
x7b36:		move.w	buffer_count,d7
x7b3c:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x7b60
x7b42:		move.b	(a0,d0.l),d2
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#6,d1
		add.w	d1,(a2)+		; (without a check for overflow)
		addq.l	#2,a2
		dbf	d7,x7b3c
x7b56:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x7b60:		move.l	a4,d0
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		beq.w	x7b56
		bra.s	x7b42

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
		bgt.s	x7ba6
		movea.l	#0,a4
		moveq	#0,d3
x7ba6:		move.w	buffer_count,d7
x7bac:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x7bda
x7bb2:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2			; scale
		move.w	d2,(a2)+
		addq.w	#2,a2
		dbf	d7,x7bac
x7bc2:		tst.w	24(a1)
		bne.s	x7bcc
		bsr.w	o_effect_end
x7bcc:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x7bda:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)		; pieces to play; negative = endless
		beq.w	x7bf0
		bpl.w	x7bb2
		addq.w	#1,24(a1)
		bra.s	x7bb2
x7bf0:		clr.w	(a2)+
		addq.w	#2,a2
		dbf	d7,x7bf0
		bra.s	x7bc2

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
		bgt.s	x7c2c
		movea.l	#0,a4
		moveq	#0,d3
x7c2c:		move.w	buffer_count,d7
x7c32:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x7c76
x7c38:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2
		add.w	d2,(a2)+
		bvs.s	x7c62
x7c44:		addq.w	#2,a2
		dbf	d7,x7c32
x7c4a:		tst.w	24(a1)
		bne.s	x7c54
		bsr.w	o_effect_end
x7c54:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x7c62:		bpl.w	x7c6e			; overflow: largest value
		move.w	#$7fff,-2(a2)
		bra.s	x7c44
x7c6e:		move.w	#$8000,-2(a2)
		bra.s	x7c44
x7c76:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)
		beq.w	x7c4a
		bpl.w	x7c38
		addq.w	#1,24(a1)
		bra.s	x7c38

; ---- the effect has ended
o_effect_end:
		jsr	$734c			; the channel is free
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
		bpl.s	x7cd0
		moveq	#0,d2
x7cd0:		lsl.w	#8,d2
		rts
