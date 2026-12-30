; Page scroller: its second screen in ST RAM.
;
; The routine takes 77312 bytes from the heap as a second screen and shows both
; screens in turn. With the heap in TT RAM the VIDEL cannot read that; memory.s
; has a screen in ST RAM for it. At its end the routine gives the memory back to
; the heap, which ignores an address that is not its own.
; No script that could be decoded uses this routine.

		org	at_scroll		; memory for the second screen
; original:
;		jsr	heap_alloc
; new:
		jsr	scroll_alloc

		ADDED

; Called from at_scroll.
; in:  d0 = size
; out: d0 = address
scroll_alloc:	move.l	a0,-(sp)
		move.l	scroll_screen(pc),a0
		cmpa.w	#0,a0
		beq.s	.heap
		move.l	a0,d0
		movea.l	(sp)+,a0
		rts
.heap:		movea.l	(sp)+,a0
		bra.w	heap_alloc
