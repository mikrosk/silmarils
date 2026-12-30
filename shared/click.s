; A click belongs to the film or screen on which it was made.
;
; Scripts read the mouse with one command: position and buttons. If no button is
; pressed at that moment, they get the one that was pressed last (kept_click), so
; that a short click between two readings is not lost. The vertical blank interrupt
; keeps it for 40 blanks, but only while the mouse pointer is visible: when the
; pointer is hidden, the click stays there until the next reading, however late.
; So a mouse button held for about 8 blanks or more on the flag of a language also
; ended the film that follows, and so did the click before the film of the death.
; A button that is kept down ends one film after the other.
;
; Here a button does not count for a film before a reading in this film has found
; it released. click_held is a byte that is $ff at the start of every film; the
; first reading without a button makes it 1. All other readings are the same as in
; the original.
;
; No added code: the calls that store the three values are shorter.

		org	at_mouse		; script command: read the mouse
; original:
;		jsr	read_mouse		; d0 = x, d1 = y, d2 = buttons
;		movem.w	d1-d2,-(sp)
;		move.w	d0,d7
;		bsr.w	store_value		; into the variable of the script
;		movem.w	(sp)+,d7
;		bsr.w	store_value
;		move.w	(sp)+,d7
;		bne.w	*+10			; pressed now
;		move.b	kept_click,d7
;		bsr.w	store_value
;		clr.b	kept_click
;		clr.b	kept_click+1		; blanks left for it
;		rts
; new:
		jsr	read_mouse		; Z = no button
		lea	kept_click(pc),a0
		bne.s	.pressed
		move.b	(a0),d2
.pressed:	clr.w	(a0)
		mc68020
		lea	(click_held-kept_click).l(a0),a0
		mc68000
		tst.b	(a0)
		bpl.s	.store
		tst.w	d2
		bne.s	.held
		neg.b	(a0)			; released: from now on it counts
.held:		clr.w	d2
.store:		movem.w	d1-d2,-(sp)
		move.w	d0,d7
		bsr.s	.value
		move.w	(sp)+,d7
		bsr.s	.value
		move.w	(sp)+,d7
.value:		bra.w	store_value

		ADDED
