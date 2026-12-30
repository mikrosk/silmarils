; The mouse pointer does not damage a file that is being loaded.
;
; Packed files are read into the hidden screen, 32000 bytes at a time, and unpacked
; from there. After a change of the screens the pointer is still in the screen that
; is hidden now, and the next vertical blank puts the background back there. If a
; script loads a file right after the change and the read is over before that blank,
; the blank writes into the packed data, and the file is unpacked to garbage.
;
; Nobody needs that background: the engine copies the whole visible screen to the
; hidden one after it has unpacked a file. So when unpacking starts and the pointer is
; still to be removed, it is taken as removed: the state becomes the one in which
; there is nothing to remove. The blank then only draws the pointer in the visible
; screen, as always. Nothing waits here.
;
; pointer_state:  1 = shown, 2 = shown, but not drawn so far, 0 = to be removed,
;                 -1 = off
; pointer_lock:   -1 = free; the blank leaves the pointer alone if it is not
; pointer_late:   not 0 = the pointer is to be removed from the hidden screen
; pointer_old:    its last position, -1 = draw it in any case

		org	at_unpack		; a packed file: d1 = length, a1 = where to
; original:
;		move.b	#1,copy_screen		; the hidden screen is lost
; new:
		nop
		jsr	pt_unpack

		ADDED

; Called from at_unpack. No register changed.
pt_unpack:	move.l	a0,-(sp)
		lea	stinit(pc),a0
		adda.l	#pointer_state-stinit,a0
		move.b	#1,copy_screen-pointer_state(a0) ; the replaced instruction
		addq.b	#1,pointer_lock-pointer_state(a0)
		tst.b	pointer_late-pointer_state(a0)
		beq.s	.free
		move.l	#-1,pointer_old-pointer_state(a0)
		tst.b	(a0)
		bmi.s	.free
		beq.s	.off
		move.b	#2,(a0)
		bra.s	.free
.off:		st	(a0)
.free:		st	pointer_lock-pointer_state(a0)	; not subq: the blank removes a pointer in
						; state 0 without the lock and frees it
		movea.l	(sp)+,a0
		rts
