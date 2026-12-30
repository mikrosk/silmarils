; Drawing through the SuperVidel's copy of ST RAM.
;
; The SuperVidel keeps a copy of ST RAM at $a0000000 (every CPU write to ST RAM
; is repeated there) and displays the VIDEL's modes from that copy. Memory at
; $a0000000 + address is on the CT60 bus, so drawing there avoids the slow ST RAM
; bus. A write there does not reach ST RAM, so everything that reads the screens
; has to use the same addresses: the offset goes into the game's two screen
; pointers, through which all accesses are made. The registers for the video
; address take bits 8-23 only and are right without a change. The sound buffers
; keep their ST RAM address, because the sound DMA reads ST RAM.
;
; Not as in the CD versions: there is no screen of the film player (film_screen).
;
; Without the cookie SupV (no card, or its driver is not installed) nothing
; changes.

		org	at_screen		; first screen, after Setscreen and Physbase
; original:
;		move.l	d0,screen_front
; new:
		jsr	svscr

		ADDED

JAR		equ	$5a0			; _p_cookies
SVRAM		equ	$a0000000

; Called from at_screen.
; in:  d0 = Physbase()
; out: d0 = address of the visible screen for the CPU, stored in screen_front;
;      d1-d2/a0-a1 changed (scratch after the XBIOS call)
svscr:		lea	stinit(pc),a0
		suba.l	#stinit,a0		; start of the text segment
		move.l	JAR.w,d1
		beq.s	.store			; no cookie jar
		movea.l	d1,a1
		moveq	#127,d2			; never more entries than this
.cookie:	move.l	(a1),d1
		beq.s	.store			; end of the jar
		cmpi.l	#'SupV',d1
		beq.s	.found
		addq.l	#8,a1
		dbf	d2,.cookie
		bra.s	.store
.found:		move.l	#SVRAM,d1
		or.l	d1,d0
		or.l	d1,screen_back(a0)
.store:		move.l	d0,screen_front(a0)	; the replaced instruction
		rts
