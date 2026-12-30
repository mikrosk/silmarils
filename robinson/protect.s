; No questions from the manual.
;
; The game asks for a word of the manual ("SAFETY CHECK") at two points: in the
; jungle, when the player gets west of x = 400 (scripts ROBINSON.FO, ROBINSOU.FO),
; and on entering map 10, sometimes also map 8 (MONSTRE.FO, MONSTREU.FO). Three
; wrong words delete the exits of the jungle or make the player ill. Later, on map 6,
; the script TIME.FO looks at the last letter that was typed at the first question; if
; it is not an E, it deletes the script with the player's controls. That hits also a
; player who never came to the first question.
;
; Three variables belong to this: "the question was asked", the last letter, "the
; later check is done". They are part of a saved game, and 0 at the start.
;
; The CD version has the same scripts, but its main script does not load those with
; the questions, does not start them, and sets the three variables to 1, "E" and 1
; each time a map is entered or a saved game is loaded. The changes below make
; the main script of the disk version do the same, so new and old saved games
; are both right, and a game saved here has the right values for the original, too.
; The commands that load the questions leave the room for the new ones.
;
; Not as in the CD version: there the game's data is that way already.
;
; MAIN.FO itself is not changed: p_main changes the script in memory after it has been
; loaded and unpacked. It compares the old commands at all four places first and
; changes nothing if one differs.
;
; Script commands used below, distances from the end of the command:
;   $0a,distance		jump
;   $14,distance		jump if the last condition is false
;   $1e,$00,value,$06,variable	store a byte
;   $1f				a condition follows

		org	at_mainloaded		; a1 = main script, d1 = its length
; original:
;		bsr.w	set_script
; new:
		bsr.w	p_main

; Called from at_mainloaded, continues in the replaced routine.
; in:  a1 = script
; out: no register changed
		org	at_diskcheck		; disk check, never called
; original:
;		lea	check_wanted,a0
;		move.w	(a0),d0
;		beq.w	.good			; the value is never set
;		bmi.w	.good
;		move.l	#BSSEND-$404,$68
;		bsr.w	.test
;		tst.w	d0
;		beq.w	.bad
;.good:		lea	check_wanted,a0
;		clr.w	(a0)
;		rts
;.bad:		lea	main_object,a0
;		move.l	script_list,(a0)
;		bra.w	.good
;.test:		move.w	#1,d0			; the disk is right
;		rts
; new:
p_main:		movem.l	d0-d2/a0/a2,-(sp)
		lea	p_places(pc),a0
		movea.l	a0,a2
		moveq	#P_PLACES-1,d0
.compare:	move.w	(a2)+,d1
		move.l	(a2)+,d2
		addq.l	#4,a2
		cmp.l	(a1,d1.w),d2
		dbne	d0,.compare
		bne.s	.end
		moveq	#P_PLACES-1,d0
.change:	move.w	(a0)+,d1
		addq.l	#4,a0
		move.l	(a0)+,(a1,d1.w)
		dbf	d0,.change
		lea	P_ROOM(a1),a2
		moveq	#P_LONGS-1,d0
.copy:		move.l	(a0)+,(a2)+
		dbf	d0,.copy
.end:		movem.l	(sp)+,d0-d2/a0/a2
		bra.w	set_script
		assert	*<=at_diskcheck+$44

		ADDED

P_PLACES	equ	4
P_ROOM		equ	$5f4			; behind the first jump

; place in the script, old command, new command
p_places:	dc.w	$5f0			; load the question scripts
		dc.b	$1f,$38,$06,$0e		; (language)
		dc.b	$0a,$00,$00,$48		; never: jump to $63c
		dc.w	$85f			; a map is entered or a game was loaded
		dc.b	$1e,$00,$00,$06		; store 0 in $3891
		dc.b	$0a,$ff,$fd,$91		; jump to P_ROOM
		dc.w	$1501			; map 8: start the question or not
		dc.b	$14,$00,$00,$18
		dc.b	$0a,$00,$00,$18		; never
		dc.w	$17fa			; map 10: the same
		dc.b	$14,$00,$00,$18
		dc.b	$0a,$00,$00,$18
; new commands at P_ROOM
p_preset:	dc.b	$1e,$00,0,$06,$38,$91	; the command that was at $85f
		dc.b	$1e,$00,1,$06,$38,$73	; the question was asked
		dc.b	$1e,$00,'E',$06,$38,$74	; last letter
		dc.b	$1e,$00,1,$06,$38,$75	; the later check is done
		dc.b	$0a,$00,$02,$55		; jump to $865
P_LONGS		equ	(*-p_preset)/4
