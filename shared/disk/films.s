; Films, double buffered.
;
; The films (FLI data inside of script files, 320 x 200, 256 colours) are decoded by
; the original into a buffer with one byte per pixel; the lines that have changed
; are converted to bitplanes in the hidden screen. Then it waits for a vertical
; blank and copies these lines to the visible screen. The copy takes longer than
; the vertical blank, so the beam can meet a picture that is half old, half new.
;
; Here the two screens change places instead, and the changed lines are copied
; afterwards, to the screen that has just been hidden. Both hold the same picture
; then, as in the original.
;
; Video address: the VIDEL takes it over at the start of the display, after the
; vertical blank interrupt. It is written while the picture is being shown, and a
; new palette is loaded by the next vertical blank interrupt, so both belong to the
; same picture. The wait for the beam ends after F_PASSES passes.
;
; When the mouse pointer is on, the interrupt draws it into the visible screen and
; keeps what is below it. Then a frame is shown in the original way.

F_PASSES	equ	200000			; bound of the wait, at least 50 ms

VFC		equ	$ffff82a0		; vertical position in half lines
VBB		equ	$ffff82a4
VDB		equ	$ffff82a8

		org	at_filmshow		; a frame is decoded: show it
; original:
;		tst.b	film_newcolours
;		beq.w	at_filmshow+$18
;		move.b	#-1,load_palette
;		clr.b	film_newcolours
;		move.w	vbl_count,d0
;		cmp.w	vbl_count,d0
;		beq.w	at_filmshow+$1e
; new:
		bsr.w	f_show			; d3 = distance to the other screen
		nop
		bra.s	f_copy
		dcb.w	16,$4e71		; nop

f_copy		equ	at_filmshow+$28		; the original's loop that copies the lines

		org	at_filmcopy		; one line: a5 = from, a6 = to
; original:
;		movea.l	a5,a6
;		suba.l	screen_back,a6
;		adda.l	screen_front,a6
; new:
		lea	(a5,d3.l),a6
		bra.s	.pixels
		dcb.w	4,$4e71			; nop
.pixels:

		ADDED

; Called from at_filmshow; the caller has stored all registers.
; out: screen_front = the decoded frame, d3 = what to add to an address in it to get
;      to the other screen; d0-d5/a0-a1 changed
f_show:		lea	stinit(pc),a0
		suba.l	#stinit,a0		; start of the text segment
		movea.l	a0,a1
		adda.l	#pointer_state,a1
		move.l	screen_front(a0),d3
		sub.l	screen_back(a0),d3
		tst.b	(a1)
		bmi.s	.change

		tst.b	film_newcolours(a0)	; mouse pointer: as in the original
		beq.s	.nopal
		st	load_palette-pointer_state(a1)
		clr.b	film_newcolours(a0)
.nopal:		move.w	vbl_count(a0),d0
.vbl:		cmp.w	vbl_count(a0),d0
		beq.s	.vbl
		rts

.change:	move.w	VDB.w,d1
		addq.w	#8,d1			; the display has started
		move.w	VBB.w,d2
		subi.w	#64,d2			; at least 1 ms before its end
		move.l	#F_PASSES,d5
.wait:		move.w	VFC.w,d0
		cmp.w	d1,d0
		blo.s	.next
		cmp.w	d2,d0
		bhs.s	.next
		move.w	sr,d4
		ori.w	#$0700,sr
		move.w	VFC.w,d0		; nothing came in between?
		cmp.w	d1,d0
		blo.s	.missed
		cmp.w	d2,d0
		blo.s	.write
.missed:	move.w	d4,sr
.next:		subq.l	#1,d5
		bne.s	.wait
		move.w	sr,d4
		ori.w	#$0700,sr
.write:		move.l	screen_front(a0),d0
		move.l	screen_back(a0),screen_front(a0)
		move.l	d0,screen_back(a0)
		tst.b	film_newcolours(a0)
		beq.s	.show
		st	load_palette-pointer_state(a1)
		clr.b	film_newcolours(a0)
.show:		bsr.w	show_front
		move.w	d4,sr
		bra.w	wait_flip
