; Picture records with full 32-bit addresses: a further place in Ishar 1 and Ishar 3.
;
; mirror.s has the explanation, the names of the fields and the places that all games
; have; it is included before this file.

		org	at_flagread18
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		ADDED
