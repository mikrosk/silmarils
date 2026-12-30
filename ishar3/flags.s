; The click on a language flag does not end the logo.
;
; The script of the flags (FLAGS.FO) stores the language and reports the choice as
; soon as the button is pressed. The logo comes next and is ended by any button. If
; the button is still down when the choice has been read, the engine keeps this click
; until the next script asks, and the logo is gone after a moment.
;
; Here the flags wait until the button is up before they report the choice. Every
; reading takes the kept click away, so nothing is left for the logo. A new click
; ends the logo as before.
;
; The file is not changed. The script is changed after it is loaded, if it has the
; old bytes; the jumps to the end behind the three languages make the room.
;
; Script commands used below:
;   $42			wait for the next step
;   $1f,$14,variable	condition: a word of the script (here: the buttons)
;   $15,distance	jump if it is true
;   $08,distance	jump
;   $1e,$00,99,$12,$4d	store 99 = the choice is made
;   $11			return

T_FLAGS		equ	$c4			; type of a script: its first word

		org	at_scripttype		; a script is loaded, a1 = script, d2 = type
; original:
;		cmp.w	wanted_type,d2
; new:
		jsr	fl_script		; relocated, like the original's address

		ADDED
fl_script:	cmpi.w	#T_FLAGS,d2
		bne.s	.end
		cmpi.l	#$1e006312,$ab(a1)	; first language: store 99, jump
		bne.s	.end
		move.l	#$421f1454,$ab(a1)	; wait: next step, buttons,
		move.l	#$15fa082f,$af(a1)	; again if one is down; to done
		move.l	#$08c91e00,$e0(a1)	; second language: to wait
		move.l	#$63124d11,$e4(a1)	; done ($e2): store 99, return
		move.w	#$0893,$116(a1)		; third language: to wait
.end:		move.l	a0,-(sp)
		lea	stinit(pc),a0
		adda.l	#wanted_type-stinit,a0
		cmp.w	(a0),d2
		movea.l	(sp)+,a0		; keeps the result
		rts
