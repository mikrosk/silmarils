; No sound left over when the user breaks a film off.
;
; The sounds of the intro are effects, started by script objects beside the film.
; When the user breaks the film off, the script stops all effects, closes the
; film and lets one round of the other objects pass before it removes them. An
; effect that is started in that round goes on, some of them without end, while
; the script releases the sound files: the files behind a released one are moved
; down in memory, and the voice plays whatever is at its address then.
;
; So: when a file is released shortly after a film was closed before its end,
; the voices that play from the memory that is released or moved are stopped.
; Between two films of the intro no file is released; sounds that go on into the
; next film are not affected.

A_LEFT		equ	5			; frames left when a film is closed: up
						; to here it was played to its end. The
						; scripts close a few films earlier; no
						; file is released after these, or all
						; effects are stopped before
A_TIME		equ	120			; vertical blanks after the close

		org	at_filmclose		; end of a film
; original:
;		jsr	show_front
; new:
		jsr	a_close

		org	at_release		; a loaded file is released
; original:
;		jsr	move_files		; move the memory behind it down
; new:
		jsr	a_release

		ADDED

		dc.b	"ABRT"			; table of the routines, see main.s
		dc.w	a_close,a_release

; Called from at_filmclose, continues in the replaced routine.
; in:  a1 = film: frames played at 4, frames at 6
; out: d0/a0 changed
a_close:	lea	stinit(pc),a0
		suba.l	#stinit,a0
		tst.b	film_open(a0)
		beq.s	.end
		move.w	6(a1),d0
		sub.w	4(a1),d0
		cmp.w	#A_LEFT,d0
		ble.s	.end
		adda.l	#vbl_count,a0
		move.l	(a0),d0
		add.l	#A_TIME,d0
		lea	a_until(pc),a0
		move.l	d0,(a0)
.end:		bra.w	show_front

; Called from at_release, continues in the replaced routine.
; in:  a0 = released memory; everything behind it is moved
; out: no register changed
a_release:	subq.l	#4,sp
		movem.l	d0-d2/a0-a2,-(sp)
		lea	stinit(pc),a2
		suba.l	#stinit,a2		; start of the text segment
		movea.l	a2,a1
		adda.l	#vbl_count,a1
		move.l	(a1),d0
		cmp.l	a_until(pc),d0
		bhs.s	.end
		movea.l	a2,a1
		adda.l	#files_end,a1
		move.l	(a1),d1
		movea.l	a2,a1
		adda.l	#fx_voices,a1
		moveq	#4-1,d2
.voice:		tst.w	24(a1)
		beq.s	.next
		move.l	2(a1),d0
		cmp.l	a0,d0
		blo.s	.next
		cmp.l	d1,d0
		bhs.s	.next
		bsr.w	effect_stop		; the game's own stop of one voice
.next:		lea	32(a1),a1
		dbf	d2,.voice
.end:		adda.l	#move_files,a2
		move.l	a2,24(sp)
		movem.l	(sp)+,d0-d2/a0-a2
		rts

a_until:	dc.l	0			; stop voices until then
