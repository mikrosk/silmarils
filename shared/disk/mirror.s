; Picture records with full 32-bit addresses, for TT RAM.
;
; The engine keeps a table of the pictures on the screen, records of 40 or 48 bytes.
; Two longs in a record are addresses of picture data, and their top byte is used as
; a flag: the picture is mirrored. That works with the 24 address bits of ST RAM
; only; TT RAM begins at $01000000.
;
;    8  address of the picture that is shown, top byte = mirrored
;   18  address of the picture to be shown next, top byte = mirrored
;
; Here the flags have bytes of their own, in a part of the record that the program
; does not use, and the addresses are used with all bits. Below is every place that
; reads or writes a flag or removes it from an address, as far as all games have it.
; The places that only some games have are in files of their own, mirror_*.s, which
; start.s includes after this one. The length of the instructions does not change.

r_shown		equ	8
r_next		equ	18
r_shown_mir	equ	38			; new place of the flags
r_next_mir	equ	39
ALLBITS		equ	$ffffffff

; ---- the flag is read

		org	at_flagread1
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread2
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread3
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread4
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread5
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread6
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread7
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread8
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread9
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread10
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread11
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread12
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread13
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread14
; original:
;		move.b	r_next(a1,d1.w),mirror_new
; new:
		move.b	r_next_mir(a1,d1.w),mirror_new

		org	at_flagread15
; original:
;		tst.b	r_next(a1,d1.w)
; new:
		tst.b	r_next_mir(a1,d1.w)

		org	at_flagread16
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

		org	at_flagread17
; original:
;		tst.b	r_shown(a0)
; new:
		tst.b	r_shown_mir(a0)

; ---- the flag is written

		org	at_flagwrite2
; original:
;		move.b	mirror_put,r_next(a1,d1.w)
; new:
		move.b	mirror_put,r_next_mir(a1,d1.w)

		org	at_flagwrite3
; original:
;		move.b	mirror_new,r_shown(a1,d1.w)
; new:
		move.b	mirror_new,r_shown_mir(a1,d1.w)

		org	at_flagwrite4
; original:
;		move.b	mirror_new,r_shown(a1,d1.w)
; new:
		move.b	mirror_new,r_shown_mir(a1,d1.w)

		org	at_flagwrite5
; original:
;		move.b	mirror_new,r_shown(a1,d1.w)
; new:
		move.b	mirror_new,r_shown_mir(a1,d1.w)

; ---- an address is read: remove no bits from it

		org	at_address1
; original:
;		andi.l	#$00ffffff,d2
; new:
		andi.l	#ALLBITS,d2

		org	at_address2
; original:
;		andi.l	#$00ffffff,d2
; new:
		andi.l	#ALLBITS,d2

		org	at_address6
; original:
;		andi.l	#$00ffffff,d2
; new:
		andi.l	#ALLBITS,d2

		org	at_address7
; original:
;		andi.l	#$00ffffff,d2
; new:
		andi.l	#ALLBITS,d2

; ---- a file was released: move the addresses behind it (d2 = new address)

		org	at_moved1
; original:
;		move.w	d2,r_shown+2(a1,d0.w)
;		swap	d2
;		move.b	d2,r_shown+1(a1,d0.w)
; new:
		move.l	d2,r_shown(a1,d0.w)
		nop
		nop
		nop

		org	at_moved2
; original:
;		move.w	d2,r_next+2(a1,d0.w)
;		swap	d2
;		move.b	d2,r_next+1(a1,d0.w)
; new:
		move.l	d2,r_next(a1,d0.w)
		nop
		nop
		nop

		ADDED
