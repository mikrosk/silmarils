; Marks the start of a film for click.s.
;
; click.s needs a byte that is $ff at the start of every film: click_held. The
; engine of the CD versions sets such a byte itself ("a film is open"). The older
; engine of the disk versions has none, so the script command that opens a film
; does it here. This command runs once per film, before the first frame.

		org	at_filmopen		; script command: open a film
; original:
;		movea.l	film_main,a0
;		add.w	-22(a6),d0		; no effect: d0 is not read any more
;		move.l	a0,46(a1)
; new:
		move.l	film_main,46(a1)
		lea	click_held(pc),a0
		st	(a0)

		ADDED
click_held:	dc.b	0,0
