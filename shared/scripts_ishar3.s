; Two faults in the scripts of the game. The DOS version has both corrected.
;
; FRISE.FO, a new member of the party: the counters of the things in the bag are
; set in a loop, but the value to store is an empty expression. That is the result
; of the last one: 0 for the first counter, and -1, the answer of the test at the
; end of the loop, for all others. A thing that is counted, arrows or food, adds
; its number to that, so the first 20 arrows are 19. Here 0 is stored.
;
; EATT.FO, an opponent hurts another opponent: the place of the other one is
; cleared if he has less than 0 points. With exactly 0 he is dead, too, but keeps
; the place. Here it is cleared with 0 or less.
;
; The files are not changed. The scripts are changed after they are loaded, if
; they have the old bytes.
;
; Script commands used below:
;   $1e,$38,expression,$3a	store the result of an expression
;   $1e,$00,value		store a byte
;   $52, $4e			in an expression: less, less or equal

T_FRISE		equ	$0d			; type of a script: its first word
T_EATT		equ	$10

		org	at_scriptclose		; a script is loaded, a1 = script
; original:
;		bsr.w	close_file
;		bsr.w	at_scriptloaded		; protect.s
; new:
		mc68020
		bsr.l	sc_script
		mc68000
		nop

		ADDED
; in:  a1 = script
; out: no register changed
sc_script:	mc68020
		bsr.l	close_file
		bsr.l	at_scriptloaded
		mc68000
		cmpi.w	#T_FRISE,(a1)
		bne.s	.eatt
		cmpi.l	#$1e383a38,$22f8(a1)	; store ()
		bne.s	.end
		move.l	#$1e000038,$22f8(a1)	; store 0
.end:		rts
.eatt:		cmpi.w	#T_EATT,(a1)
		bne.s	.end
		cmpi.l	#$2820c852,$ea7(a1)	; points < 0
		bne.s	.end
		move.b	#$4e,$eaa(a1)		; points <= 0
		rts
