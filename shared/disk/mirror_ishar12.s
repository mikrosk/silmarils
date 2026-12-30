; Picture records with full 32-bit addresses: further places in Ishar 1 and Ishar 2.
;
; mirror.s has the explanation, the names of the fields and the places that all games
; have; it is included before this file.

		org	at_flagwrite1
; original:
;		clr.b	r_next(a1,d1.w)
; new:
		clr.b	r_next_mir(a1,d1.w)

		org	at_flagwrite6
; original:
;		move.b	mirror_put,r_shown(a1,d1.w)
; new:
		move.b	mirror_put,r_shown_mir(a1,d1.w)

		org	at_address3
; original:
;		andi.l	#$00ffffff,d0
; new:
		andi.l	#ALLBITS,d0

		org	at_address4
; original:
;		andi.l	#$00ffffff,d0
; new:
		andi.l	#ALLBITS,d0

		org	at_address5
; original:
;		andi.l	#$00ffffff,d0
; new:
		andi.l	#ALLBITS,d0

		ADDED
