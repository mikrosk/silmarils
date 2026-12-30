; Two faults in the scripts of the game. The CD version has both corrected.
;
; TIME.FO, the flu: a counter grows as long as the hero freezes. It is a word without a
; limit: behind 32767 it is negative, and the hero is taken for healthy. Now it becomes
; 31000 in that case, as in the CD version.
;
; LOUP.FO, the wolf: it runs towards the hero, also through water where the hero has to
; swim. At a precipice it stops, but its legs go on. Now it does not go into water, and
; it stands still where the ground goes up or down by more than 7. That is what the CD
; version does; there are fewer commands here, because they have to fit into the old
; place.
;
; The files are not changed. A script is changed after it has been loaded and unpacked,
; and only if it has the old commands at these places.
;
; Not as in the CD version: there the game's data is that way already.
;
; Script commands used below; the distance of a jump counts from the end of the command:
;   $08, $09, $0a		jump, distance in 1, 2, 3 bytes
;   $11				end of a subroutine
;   $12				jump if the last condition is false, 1 byte
;   $15				jump if it is true, 1 byte
;   $1e,expression,variable	store a value; $20 adds one
;   $1f,expression		a condition
;   $42				the end for this step of the game
;   $48,expression		number of the picture to show
;   $f7,map,h,0,0,variable	go one step if the ground there is not more than h higher or
;				lower; gives the difference in height
;   $f8,map,x,y,z,variable	flags and type of the ground there, a word
; In an expression: $00, $02 a byte, a word; $12, $14 a byte, a word of the script's
; variables, $1e, $20 of the main script's; $38 ... $3a brackets; $42 and, $4a equal,
; $4c not equal, $52 less, $54 greater, $56 plus, $62 absolute value.

T_TIME		equ	$09			; type of a script: its first word
T_LOUP		equ	$2e

		org	at_scriptloaded		; a script is loaded; a1 = script, d1 = length
; original:
;		bsr.w	set_script
;		rts
; new:
		mc68020
		bra.l	sc_script
		mc68000

		ADDED

; Called from at_scriptloaded, continues in the replaced routine.
; in:  a1 = script
; out: no register changed
sc_script:	movem.l	d0-d3/a0/a2-a4,-(sp)
		lea	sc_list(pc),a0
.next:		movem.w	(a0)+,d0-d2		; type, place, bytes - 1
		lea	1(a0,d2.w),a2		; new commands
		lea	1(a2,d2.w),a3		; next place
		cmp.w	(a1),d0
		bne.s	.other
		lea	(a1,d1.w),a4
		move.w	d2,d3
.compare:	cmpm.b	(a0)+,(a4)+
		dbne	d3,.compare
		bne.s	.end			; another script: nothing more is changed
		lea	(a1,d1.w),a4
.copy:		move.b	(a2)+,(a4)+
		dbf	d2,.copy
.other:		movea.l	a3,a0
		tst.w	d0
		bne.s	.next
.end:		movem.l	(sp)+,d0-d3/a0/a2-a4
		mc68020
		bra.l	set_script
		mc68000

; Type of the script, place in it, number of bytes - 1; old bytes, new bytes.
; The places of a script are changed in this order.

; The later check of protect.s, never reached: the room for the new commands.
sc_list:	dc.w	T_TIME,$538,sc_flunew-sc_fluold-1
sc_fluold:	dc.b	$1f,$38,$1e,$38,$75,$4a,$00,$00,$3a	; $3875 = 0 ?
		dc.b	$14,$00,$00,$1f
		dc.b	$1e,$00,1,$1e,$38,$75
		dc.b	$1f,$38,$1e,$38,$74,$4c,$00,'E',$40	; (part of it)
sc_flunew:	dc.b	$11				; the check: nothing to do
		dc.b	$1f,$38,$00,10,$28,$0e,$c0,$52,$00,0,$3a ; counter 10 < 0 ?
		dc.b	$12,.not-*-1
		dc.b	$1e,$02,31000>>8,31000&255		; yes: 31000
		dc.b	$38,$00,10,$3a,$28,$0e,$c0
.not:		dc.b	$09,$10,$97			; jump to $15eb
; The counter has grown.
		dc.w	T_TIME,$15ac,4-1
		dc.b	$0a,$00,$00,$3b			; jump to $15eb
		dc.b	$0a,$ff,$ef,$89			; jump to $539

		dc.w	T_LOUP,$2df,sc_wolfnew-sc_wolfold-1
sc_wolfold:	dc.b	$0a,$00,$00,$3e			; jump to .wait
		dc.b	$f7,$00,$00,$0e,$5e,$00,4,$00,0,$00,0,$20,$1a,$92
		dc.b	$1f,$38,$20,$1a,$92,$50,$00,4,$3a	; 4 or more higher ?
		dc.b	$14,$00,$00,$05
		dc.b	$42				; yes: stand still
		dc.b	$0a,$00,$00,$1e
		dc.b	$48,$38,$00,36,$56,$12,$60,$3a	; no: next picture
		dc.b	$20,$00,1,$12,$60
		dc.b	$1f,$38,$12,$60,$54,$00,7,$3a
		dc.b	$14,$00,$00,$05
		dc.b	$1e,$00,0,$12,$60
.wait:		dc.b	$42
		dc.b	$1f,$00,0,$13,$fe,$ea		; jump to $212
		dc.b	$11				; never reached
sc_wolfnew:	dc.b	$42				; .wait
		dc.b	$09,$ff,$2f			; jump to $212
; Ground at the next step. The types are in bits 8 to 13; 20 and 28 differ in bit 11.
		dc.b	$f8,$00,$00,$0e,$5e,$12,$34,$12,$38,$12,$3c,$14,$54
		dc.b	$1f,$38,$12,$54,$42,$00,$37,$4c,$00,$14,$3a ; not water ?
		dc.b	$12,sc_wolfnew-*-1
		dc.b	$f7,$00,$00,$0e,$5e,$00,4,$00,0,$00,0,$20,$1a,$92
		dc.b	$1f,$38,$20,$1a,$92,$62,$54,$00,7,$3a	; more than 7 ?
		dc.b	$15,sc_wolfnew-*-2		; yes: one step of the game more
		dc.b	$48,$38,$12,$60,$42,$00,7,$56,$00,36,$3a ; no: next picture
		dc.b	$20,$00,1,$12,$60
		dc.b	$08,sc_wolfnew-*-1
		dc.w	0,0,0
