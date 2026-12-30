; Sound mixing at 24585 Hz with interpolation, on a 68040 or 68060.
;
; The original's sound interrupt mixes four music and four effect voices at
; 12292 Hz and takes the nearest sample (original/mixer.s). The engine has a table
; of output rates; this code selects its entry for 24585 Hz and replaces the
; mixing part of the interrupt. A buffer lasts 20 ms at both rates, so tempo and
; pitch are the same. Below a 68040, or without the cookie _CPU, the original's
; rate and mixer are used.
;
; Everything is added up in a buffer next to the code, which can be cached, and
; copied to the DMA buffer at the end. A voice contributes sample * 64 at most
; (128 * 64 = 8192) and there are four per side, so the sum fits into 16 bits.
;
; Between two samples the output runs in a straight line. Such a line cuts off the
; tips of a fast movement, so by itself it is duller and quieter than the samples,
; most of all with recordings of a low rate. For that reason every sample is first
; moved away from its neighbours:
;
;	S = sample + (2 * sample - the one before - the one after) / 8
;
; and the lines run from S to S. Low tones stay as they are, and the highest ones
; that a recording can hold are raised by half. S is limited to the range of a
; sample.
;
; S needs the sample after it, so the output is two samples behind the position. A
; state of 8 bytes for each voice keeps what is needed of the samples before. It
; goes on through loops, pieces and new notes, so the lines have no gaps there. An
; effect starts from 0, and at the end of a voice zeros are read until the output
; has reached 0.
;
; Samples are stored backwards: the position counts down.
;
; Voice of the engine, 32 bytes. Fields marked with * are not used by the original
; (or only cleared at the start) and have a meaning here:
V_PTR		equ	2			; piece that is played
V_POS		equ	6			; position in it
V_VOL		equ	10			; music: volume 0-64, word
V_SPEECH	equ	11			; effects: volume 0-63, played as 1-64 (the
						; original's mixer plays all as 64, see
						; effects.s). * 127 = speech of a film (set
						; by the film player), 126 = the same after
						; the first buffer: full volume
V_LOOP		equ	12			; next piece: pointer
V_LEN		equ	16			; and length
V_BEGUN		equ	20			; * effects: byte, 0 = new
V_REP		equ	24			; effects: number of pieces to play,
						; negative = endless, 0 = voice off
V_FRAC		equ	26			; fraction of the position (music: *)
V_STEP		equ	28			; effects: step, 16.16
VOICE		equ	32

; State of a voice:
ST_OLD		equ	0			; the sample before the last one read
ST_NEW		equ	2			; the last one
ST_S		equ	4			; S of ST_OLD * volume: end of the line
ST_D		equ	6			; start of the line - its end
ST_SIZE		equ	8

HQRATE		equ	6			; 24585 Hz, 492 samples per buffer
HQCOUNT		equ	492
FILMSTEP	equ	$e560			; 2205 samples in 100.10 ms, 16.16
FILMLEFT	equ	900			; samples of speech = 41 ms
HQJAR		equ	$5a0			; _p_cookies


		org	at_rate			; sound set-up: output rate
; original:
;		move.w	#3,sound_rate		; 12292 Hz
; new:
		nop				; (keeps the relocated long in place)
		jsr	hqrate

		org	at_speech		; film player: first block of speech
; original:
;		jsr	effect_start
; new:
		jsr	hqfilm

		org	at_speechnext		; film player: next block of speech is queued
; original:
;		cmpi.w	#2,24(a1)		; (the result is not used)
; new:
		bsr.w	hqblock
		nop

		org	at_mixmusic		; sound interrupt: mix music and effects
; original:
;		lea	volume_table,a5
; new:
		jmp	hqmusic

		org	at_mixeffects		; sound interrupt: mix effects only
; original:
;		clr.w	fx_used
; new:
		jmp	hqfx

; replaced or bypassed routines, to read: original/mixer.s

		ADDED

		dc.b	'HQSN'			; table of the routines, see main.s
						; (offsets from stinit)
		dc.w	hqrate-stinit,hqfilm-stinit,hqblock-stinit
		dc.w	hqmusic-stinit,hqfx-stinit

; Called from at_rate: selects the output rate.
; out: d0-d2/a0 changed
hqrate:		moveq	#3,d0			; the original's 12292 Hz
		move.l	HQJAR.w,d1
		beq.s	.set			; no cookie jar
		movea.l	d1,a0
		moveq	#127,d2			; never more entries than this
.cookie:	move.l	(a0)+,d1
		beq.s	.set			; end of the jar
		cmpi.l	#'_CPU',d1
		beq.s	.cpu
		addq.l	#4,a0
		dbf	d2,.cookie
		bra.s	.set
.cpu:		cmpi.l	#40,(a0)
		blo.s	.set
		moveq	#HQRATE,d0
.set:		lea	sound_rate(pc),a0
		move.w	d0,(a0)
		rts

; Speech of films. It comes in blocks of 2205 samples, one for each picture, that
; is every 6 vertical blanks (100.1 ms at 60 Hz). In the original a block is
; over just before the next one arrives, so the voice ends and starts again for
; each of them, with a gap of two samples. Here the voice starts one buffer later,
; and each time a block arrives the step is set according to what is left of the
; current one (two buffers = 900 samples are wanted), so that it lasts until the
; next one arrives. That changes the pitch by up to 1.5 %, mostly under 1 %.
;
; Called from at_speech.
; in:  a1 = voice
; out: d0 changed
hqfilm:		jsr	effect_start(pc)
		move.w	rate_used(pc),d0
		subq.w	#HQRATE,d0
		bne.s	hqrts
		move.l	#FILMSTEP,V_STEP(a1)
hqrts:		rts

; Called from at_speechnext, when a block has been put behind the one that is played.
; in:  a1 = voice
; out: d0 changed
hqblock:	move.w	rate_used(pc),d0
		subq.w	#HQRATE,d0
		bne.s	hqrts
		cmpi.b	#126,V_SPEECH(a1)
		blo.s	hqrts			; an effect has taken the voice
		move.l	V_POS(a1),d0		; 0 ... 2205
		addi.l	#FILMSTEP-FILMLEFT,d0
		move.l	d0,V_STEP(a1)
		rts

; Entered from at_mixmusic in the sound interrupt: music and effects. All registers are
; saved by the handler; continues at mix_done, or at mix_music with the
; original mixer.
hqmusic:	move.w	rate_used(pc),d0
		subq.w	#HQRATE,d0
		beq.s	.new
		lea	hqmusic(pc),a5		; the replaced instruction
		adda.l	#volume_table-hqmusic,a5
		bra.w	mix_music
.new:		move.w	#HQCOUNT-1,d1
		bsr.w	hqclear
		lea	music_voices(pc),a1
		lea	hqbuf(pc),a2
		lea	musnext(pc),a6
.voice:		move.w	(a1),d1			; period
		beq.s	.next			; no note so far
		lsl.w	#2,d1
		movea.l	step_table(pc),a4
		movem.w	(a4,d1.w),d4-d5
		moveq	#0,d7
		move.w	music_volume(pc),d7	; 0-64, applied once, as the DOS versions do;
						; the original halves it again before that
						; (for its own mixer: volume.s)
		mulu.w	V_VOL(a1),d7
		lsr.w	#6,d7
		bsr.w	hqplay
.next:		lea	VOICE(a1),a1
		bsr.w	hqside
		bne.s	.voice
		bra.s	hqeffects

; Entered from at_mixeffects in the sound interrupt: no music, effects only. With the
; original mixer both ways lead here.
hqfx:		move.w	rate_used(pc),d0
		subq.w	#HQRATE,d0
		beq.s	.new
		lea	fx_used(pc),a0		; the replaced instruction
		clr.w	(a0)
		movea.l	sound_buffer(pc),a6
		mc68020
		tst.b	fx_on(pc)
		mc68000
		beq.w	mix_silence
		bra.w	mix_effects
.new:		move.w	#HQCOUNT+4*ST_SIZE/4-1,d1 ; and the states of the music voices
		bsr.w	hqclear			; behind the buffer: music starts from 0

hqeffects:	mc68020
		tst.b	fx_on(pc)
		mc68000
		beq.s	.off
		lea	fx_voices(pc),a1
		lea	hqbuf(pc),a2
		lea	fxnext(pc),a6
.voice:		tst.w	V_REP(a1)
		beq.s	.next
		moveq	#1,d7
		add.b	V_SPEECH(a1),d7
		bmi.s	.wait			; 127: speech, starts one buffer later
		cmpi.b	#64,d7
		bls.s	.volume
		moveq	#64,d7
.volume:	movem.w	V_STEP(a1),d4-d5
		tst.b	V_BEGUN(a1)
		bne.s	.play
		tst.l	V_POS(a1)		; new: the position is the length
		ble.s	.empty
		st	V_BEGUN(a1)
		bsr.s	hqstate
		clr.l	(a3)
		clr.l	ST_S(a3)
.play:		bsr.s	hqplay
.next:		lea	VOICE(a1),a1
		bsr.s	hqside
		bne.s	.voice
.off:		bra.w	hqout
.empty:		bsr.w	effect_end
		bra.s	.next
.wait:		subq.b	#1,V_SPEECH(a1)
		bra.s	.next

; a1 = next voice. a2 = its side in the buffer: left for voices 0 and 2, right
; for 1 and 3. Z is set after the fourth voice.
hqside:		lea	music_voices(pc),a2
		move.l	a1,d1
		sub.l	a2,d1			; 32, 64 ... 256
		lsr.w	#4,d1
		moveq	#2,d2
		and.w	d1,d2
		lea	hqbuf(pc),a2
		adda.w	d2,a2
		andi.w	#7,d1
		rts

; a3 = state of the voice a1; d1 changed
hqstate:	lea	music_voices(pc),a3
		move.l	a1,d1
		sub.l	a3,d1
		lsr.w	#2,d1			; VOICE / ST_SIZE
		lea	hqstates(pc),a3
		adda.w	d1,a3
		rts

; Adds one voice to the buffer.
; in:  a1 = voice, a2 = buffer, a6 = what to do at the end of a piece,
;      d4.w/d5.w = step and its fraction, d7.w = volume 0-64
; out: a0, a2-a5, d0-d3, d6 changed
hqplay:		movea.l	V_PTR(a1),a0
		move.l	V_POS(a1),d0
		move.w	V_FRAC(a1),d6
		bsr.s	hqstate
		lea	hqbuf+HQCOUNT*4(pc),a4
		movea.w	ST_NEW(a3),a5
		movem.w	ST_S(a3),d1-d2
.next:		sub.w	d5,d6
		subx.w	d3,d3			; -1 = below 0
		sub.w	d4,d3
		bne.s	hqread
hqmix:		move.w	d6,d3			; what is left of the line
		lsr.w	#1,d3
		muls.w	d2,d3
		add.l	d3,d3
		swap	d3
		add.w	d1,d3
		add.w	d3,(a2)+
		addq.l	#2,a2
		cmpa.l	a4,a2
		blo.s	hqplay\.next
hqstore:	move.w	a5,ST_NEW(a3)
		movem.w	d1-d2,ST_S(a3)
		move.l	a0,V_PTR(a1)
		move.l	d0,V_POS(a1)
		move.w	d6,V_FRAC(a1)
		rts

; Reads the samples up to the position, one after the other.
hqread:		move.w	d3,-(sp)		; - their number
.next:		subq.l	#1,d0
		bmi.s	.end
.sample:	move.b	(a0,d0.l),d3
		ext.w	d3
		move.w	a5,d2			; the last one: S can be calculated now
		lsl.w	#2,d2
		add.w	a5,d2
		add.w	d2,d2
		sub.w	(a3),d2
		sub.w	d3,d2			; S * 8 = 10 * sample - before - after
		move.w	a5,(a3)
		movea.w	d3,a5
		cmpi.w	#1023,d2
		bgt.s	.high
		cmpi.w	#-1024,d2
		blt.s	.low
.limited:	muls.w	d7,d2
		asr.l	#3,d2			; S * 64 at full volume
		exg	d1,d2
		sub.w	d1,d2
		addq.w	#1,(sp)
		bne.s	.next
		addq.l	#2,sp
		bra.s	hqmix
.high:		move.w	#1023,d2
		bra.s	.limited
.low:		move.w	#-1024,d2
		bra.s	.limited
.end:		jmp	(a6)

; The position is below 0: go on with the next piece of an effect.
fxnext:		subq.w	#1,V_REP(a1)
		beq.s	.last
		bpl.s	.piece
		addq.w	#1,V_REP(a1)		; endless
.piece:		movea.l	V_LOOP(a1),a0
		move.l	V_LEN(a1),d0
		subq.l	#1,d0
		bpl.s	hqread\.sample
.off:		addq.l	#2,sp
		bra.w	effect_end		; changes a0, d0, d3; ends hqplay, too
.last:		addq.w	#1,V_REP(a1)
		bsr.s	hqzero
		bne.s	hqread\.sample
		bra.s	.off

; The same for music: the loop of the instrument, for ever.
musnext:	movea.l	V_LOOP(a1),a0
		move.l	V_LEN(a1),d0
		subq.l	#1,d0
		bgt.s	hqread\.sample
		bsr.s	hqzero			; no loop
		bne.s	hqread\.sample
		addq.l	#2,sp
		moveq	#0,d2
		bra.w	hqstore

; a0/d0 = a zero to go on with. Z is set if the output has reached 0.
hqzero:		lea	zero_sample(pc),a0
		moveq	#0,d0
		move.w	a5,d3
		or.w	(a3),d3
		or.w	d1,d3
		rts

; d1 = number of longs - 1 from the start of hqbuf
hqclear:	lea	hqbuf(pc),a2
.loop:		clr.l	(a2)+
		dbf	d1,.loop
		rts

; Copies the result to the DMA buffer and goes on in the original handler.
hqout:		lea	hqbuf(pc),a2
		movea.l	sound_buffer(pc),a0
		move.w	#HQCOUNT-1,d7
.loop:		move.l	(a2)+,(a0)+
		dbf	d7,.loop
		bra.w	mix_done

fx_on:		dc.b	1			; 0 = effects off: they stand still and go on
						; when they are switched on again

		cnop	0,16
hqbuf:		dcb.b	HQCOUNT*4,0
hqstates:	dcb.b	4*ST_SIZE,0		; music: cleared together with hqbuf
		dcb.b	4*ST_SIZE,0		; effects
