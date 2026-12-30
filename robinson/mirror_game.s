; Picture records with full 32-bit addresses: further places in Robinson's Requiem,
; disk version, most of them in the 3D view.
;
; mirror.s has the explanation, the names of the fields and the places that all games
; have; it is included before this file.

		org	at_flagread18
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread19		; 3D view: the picture of an object
; original:
;		move.b	r_next(a0),d0
; new:
		move.b	r_next_mir(a0),d0

		org	at_flagread20
; original:
;		move.b	r_shown(a0),d3
; new:
		move.b	r_shown_mir(a0),d3

		org	at_flagwrite1
; original:
;		clr.b	r_next(a1,d1.w)
; new:
		clr.b	r_next_mir(a1,d1.w)

		org	at_flagwrite7
; original:
;		move.b	d0,r_shown(a0)
; new:
		move.b	d0,r_shown_mir(a0)

		org	at_flagwrite8		; 3D view
; original:
;		move.b	mirror_new,r_shown(a1,d1.w)
; new:
		move.b	mirror_new,r_shown_mir(a1,d1.w)

		org	at_address8		; 3D view
; original:
;		andi.l	#$00ffffff,d3
; new:
		andi.l	#ALLBITS,d3

		org	at_address9
; original:
;		andi.l	#$00ffffff,d0
; new:
		andi.l	#ALLBITS,d0

		org	at_address10
; original:
;		andi.l	#$00ffffff,d0
; new:
		andi.l	#ALLBITS,d0

		org	at_address11
; original:
;		andi.l	#$00ffffff,d0
; new:
		andi.l	#ALLBITS,d0

		ADDED
