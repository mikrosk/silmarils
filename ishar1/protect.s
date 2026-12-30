; No question for a word from the manual.
;
; The main script (MAIN.FO) asks for a word in three places: on entering a cave,
; some villages, and one map from another. Each of them is preceded by a
; conditional jump over the question (script command $14, "jump if false"). A
; fourth place, reached much later, looks at the length of the typed word and
; removes the user interface if it was too short; it is preceded by the same jump.
;
; The files are not changed. When MAIN.FO has been loaded, the four commands
; become unconditional jumps ($0a), if all four are found as expected. The code
; takes the place of a routine that is called after every file load and does
; nothing: it jumps over its own body.

		org	at_mainloaded		; loader, MAIN.FO is in memory at a1
; original:
;		bsr.w	script_checked
; new:
		bsr.w	no_questions

		org	at_fileloaded		; loader, another file is in memory
; original:
;		bsr.w	at_scriptloaded		; the routine that does nothing
; new:
		nop
		nop

		org	at_scriptloaded		; called after each file
; original:
;		movem.l	d0-d1/a0-a1,-(sp)
;		bra.w	at_scriptloaded+$22
;		lea	disk_check-2,a1
;		lea	disk_check+$44,a0
;		move.w	disk_check+$46,d0
;		sub.w	d0,(a1)+
;		cmpa.l	a0,a1
;		ble.w	at_scriptloaded+$1a
;		bra.w	at_scriptloaded+$34
;		lea	disk_check-2,a1
;		add.w	d0,(a1)+
;		cmpa.l	a0,a1
;		ble.w	at_scriptloaded+$2c
;		movem.l	(sp)+,d0-d1/a0-a1
;		rts
; new:
no_questions:	move.l	d0,-(sp)		; a1 = MAIN.FO without its 22 byte header
		moveq	#$14,d0			; "jump if false"
		cmp.b	$191b(a1),d0		; before the first question
		bne.s	.end
		cmp.b	$1ade(a1),d0		; second
		bne.s	.end
		cmp.b	$1bfc(a1),d0		; third
		bne.s	.end
		cmp.b	$2591(a1),d0		; before the test of the length
		bne.s	.end
		moveq	#$0a,d0			; "jump"
		move.b	d0,$191b(a1)
		move.b	d0,$1ade(a1)
		move.b	d0,$1bfc(a1)
		move.b	d0,$2591(a1)
.end:		move.l	(sp)+,d0
		bra.w	script_checked
		nop
		nop
		nop

		ADDED
