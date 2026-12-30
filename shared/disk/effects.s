; Sound effects at the volume that the scripts give them.
;
; A script starts an effect with a volume of 0 to 127. The original reads it and
; then plays every effect at full volume: 63 goes into the voice, and the mixing
; does not look at it. The DOS versions of Ishar 3 and Robinson's Requiem use the
; value; those of Ishar 1 and 2 use it for AdLib only, not for a Sound Blaster.
;
; Now the voice gets volume / 2, a signed byte, 63 = full. That plus 1 are the
; 64ths of the volume that are played, the engine's own rule for the music. A volume
; below 0 is silence; no script gives one.
;
; Here are the start of an effect and the original's mixing, which is used below a
; 68040; mixer.s has its own. The two mixing routines, the first voice of a side and
; the second one, have a loop that plays a sample at full volume. It stays as it is.
; Effects with less go to the loops below, which take the samples from the volume
; table, as the original does for the music.

		org	at_effectstart		; an effect starts; all registers are saved
; original:
;		move.b	#1,effect_flag		; never read
;		move.b	#63,effect_volume
; new:
		nop
		move.b	script_volume.l,d1	; both addresses are where the original
		asr.b	#1,d1			; has one, too
		move.b	d1,effect_volume.l

		org	at_effectmix1+$8	; first voice of a side
; original:
;		move.w	8(a1),d2		; not used
; new:
		move.w	V_VOL(a1),d3		; high byte 0

		org	at_effectmix1+$22
; original:
;		cmpa.l	#0,a4			; length of the piece that follows - 1
;		bgt.s	at_effectmix1+$32
;		movea.l	#0,a4
;		moveq	#0,d3
; new:
		cmpi.w	#63,d3
		bne.w	ef_first
		move.l	a4,d2
		bgt.s	at_effectmix1+$32
		suba.l	a4,a4
		nop

		org	at_effectmix2+$8	; second voice of a side, the same
; original:
;		move.w	10(a1),d2		; not used
; new:
		move.w	V_VOL(a1),d3

		org	at_effectmix2+$22
; original:
;		cmpa.l	#0,a4
;		bgt.s	at_effectmix2+$32
;		movea.l	#0,a4
;		moveq	#0,d3
; new:
		cmpi.w	#63,d3
		bne.w	ef_second
		move.l	a4,d2
		bgt.s	at_effectmix2+$32
		suba.l	a4,a4
		nop

		ADDED
; Below a 68040: an effect that is not at full volume.
; in:  a1 = voice, a2 = sound buffer, d3.w = volume - 1, a0/d0 = sample and position,
;      a3/a4 = piece that follows and its length - 1, d4-d6 = step and fraction
; out: a5, d0-d7/a0/a2-a4 changed; a6 is the sound buffer of the caller
ef_first:	bsr.s	ef_volume
.next:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	.piece
.sample:	move.b	(a0,d0.l),d2
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#9-mix_shift,d1
		move.w	d1,(a2)+
		addq.w	#2,a2
		dbf	d7,.next
		bra.s	ef_store
.piece:		move.l	a4,d0
		movea.l	a3,a0
		subq.w	#1,V_REP(a1)		; pieces to play, negative = endless
		beq.s	.zero
		bpl.s	.sample
		addq.w	#1,V_REP(a1)
		bra.s	.sample
.zero:		clr.w	(a2)+			; the last one is over
		addq.w	#2,a2
		dbf	d7,.zero

ef_store:	tst.w	V_REP(a1)
		bne.s	.goes_on
		bsr.w	effect_end
.goes_on:	move.l	d0,V_POS(a1)
		move.l	a0,V_PTR(a1)
		move.w	d6,V_FRAC(a1)
		rts

ef_second:	bsr.s	ef_volume
.next:		sub.w	d4,d6
		subx.w	d5,d0
		bcs.s	.piece
.sample:	move.b	(a0,d0.l),d2
		move.b	(a5,d2.w),d1
		ext.w	d1
		asl.w	#9-mix_shift,d1
		add.w	d1,(a2)+		; four voices fit into 16 bits
		addq.w	#2,a2
		dbf	d7,.next
		bra.s	ef_store
.piece:		move.l	a4,d0
		movea.l	a3,a0
		subq.w	#1,V_REP(a1)
		beq.s	ef_store
		bpl.s	.sample
		addq.w	#1,V_REP(a1)
		bra.s	.sample

; out: a5 = row of the volume table, d7 = number of samples - 1, d2 = 0, a4 not below 0
ef_volume:	move.l	a4,d2
		bgt.s	.length
		suba.l	a4,a4
.length:	moveq	#0,d2
		move.w	buffer_count(pc),d7
		tst.b	d3
		bmi.s	.silent
		movea.l	volume_table(pc),a5
		lsl.w	#8,d3			; 64 rows of 256 bytes
		adda.w	d3,a5
		rts
.silent:	lea	hqbuf(pc),a5		; mixer.s: all zero below a 68040
		rts
