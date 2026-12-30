; Files are read to an ST RAM address, with a SuperVidel, too.
;
; The game reads files into the hidden screen before it unpacks them. That pointer
; keeps the ST RAM address when supervidel.s has changed the one of the screen: a
; disk driver can use DMA, which knows ST RAM only. The unpacker reads and writes
; there through the same pointer.

		org	at_filebuffer		; the hidden screen is the buffer for files
; original:
;		move.l	screen_back,unpack_buffer
; new:
		jsr	svunpack
		nop
		nop

		ADDED

; Called from at_filebuffer; the caller has stored d0.
; out: unpack_buffer = ST RAM address of the hidden screen; d0 changed
svunpack:	move.l	a0,-(sp)
		lea	stinit(pc),a0
		suba.l	#stinit,a0
		move.l	screen_back(a0),d0
		andi.l	#$00ffffff,d0		; the screens are always in ST RAM
		move.l	d0,unpack_buffer(a0)
		movea.l	(sp)+,a0
		rts
