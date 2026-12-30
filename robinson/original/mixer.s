; The original's mixing routines, $9de2-$a071 (see mixer.s). Each adds one voice to
; one side of the sound buffer with the nearest sample, 16 bits; the first voice of
; a side is stored, the second one added.
; in: a1 = voice, a2 = buffer (+ 2 for the right side), a5 = volume table (music)
; Labels and comments are added; x... = address in the original.

		org	$9de2

; ---- music, first voice of a side
o_music_store:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x9e00
		neg.w	d3			; negative periods do not occur
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x9e08
x9e00:		add.w	d3,d3			; step for this period, 16.16
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x9e08:		movea.l	(a1)+,a0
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
		bgt.s	x9e38
		movea.l	#0,a4
		moveq	#0,d3
x9e38:		move.w	buffer_count,d7
x9e3e:		sub.w	d4,d6			; next position; samples are stored backwards
		subx.w	d5,d0
		bcs.s	x9e62
x9e44:		move.b	(a0,d0.l),d2		; sample * volume from the table
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#6,d1			; scale
		move.w	d1,(a2)+
		addq.l	#2,a2
		dbf	d7,x9e3e
x9e58:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x9e62:		move.l	a4,d0			; end of the piece: the loop
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		bne.s	x9e44
x9e72:		clr.w	(a2)+			; no loop: silence
		addq.l	#2,a2
		dbf	d7,x9e72
		bra.w	x9e58

; ---- music, second voice of a side
o_music_add:
		movea.l	step_table,a4
		move.w	(a1)+,d3
		bpl.w	x9e9c
		neg.w	d3
		lsr.w	#2,d3
		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
		lsr.l	#2,d3
		bra.w	x9ea4
x9e9c:		add.w	d3,d3
		add.w	d3,d3
		move.l	(a4,d3.w),d3
x9ea4:		movea.l	(a1)+,a0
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
		bgt.s	x9ed4
		movea.l	#0,a4
		moveq	#0,d3
x9ed4:		move.w	buffer_count,d7
x9eda:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x9efe
x9ee0:		move.b	(a0,d0.l),d2
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#6,d1
		add.w	d1,(a2)+		; (without a check for overflow)
		addq.l	#2,a2
		dbf	d7,x9eda
x9ef4:		move.l	d0,-14(a1)
		move.l	a0,-18(a1)
		rts
x9efe:		move.l	a4,d0
		move.w	d3,d4
		swap	d3
		move.w	d3,d5
		swap	d3
		movea.l	a3,a0
		tst.l	d0
		beq.w	x9ef4
		bra.s	x9ee0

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
		bgt.s	x9f44
		movea.l	#0,a4
		moveq	#0,d3
x9f44:		move.w	buffer_count,d7
x9f4a:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	x9f78
x9f50:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2			; scale
		move.w	d2,(a2)+
		addq.w	#2,a2
		dbf	d7,x9f4a
x9f60:		tst.w	24(a1)
		bne.s	x9f6a
		bsr.w	o_effect_end
x9f6a:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
x9f78:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)		; pieces to play; negative = endless
		beq.w	x9f8e
		bpl.w	x9f50
		addq.w	#1,24(a1)
		bra.s	x9f50
x9f8e:		clr.w	(a2)+
		addq.w	#2,a2
		dbf	d7,x9f8e
		bra.s	x9f60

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
		bgt.s	x9fca
		movea.l	#0,a4
		moveq	#0,d3
x9fca:		move.w	buffer_count,d7
x9fd0:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	xa014
x9fd6:		move.b	(a0,d0.l),d2
		ext.w	d2
		asl.w	#6,d2
		add.w	d2,(a2)+
		bvs.s	xa000
x9fe2:		addq.w	#2,a2
		dbf	d7,x9fd0
x9fe8:		tst.w	24(a1)
		bne.s	x9ff2
		bsr.w	o_effect_end
x9ff2:		move.l	d0,6(a1)
		move.l	a0,2(a1)
		move.w	d6,26(a1)
		rts
xa000:		bpl.w	xa00c			; overflow: largest value
		move.w	#$7fff,-2(a2)
		bra.s	x9fe2
xa00c:		move.w	#$8000,-2(a2)
		bra.s	x9fe2
xa014:		move.l	a4,d0			; end of the piece
		movea.l	a3,a0
		subq.w	#1,24(a1)
		beq.w	x9fe8
		bpl.w	x9fd6
		addq.w	#1,24(a1)
		bra.s	x9fd6

; ---- the effect has ended
o_effect_end:
		jsr	$969e			; the channel is free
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
		bpl.s	xa06e
		moveq	#0,d2
xa06e:		lsl.w	#8,d2
		rts
