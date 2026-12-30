; Scripts: no division by zero.
;
; The script language has "/" and "remainder of /" for words, and the original
; divides without looking at the divisor. Scripts do divide by 0: the one with the
; notes that are found in the game (PUPUCE.FO) once in every round while their film
; is shown. The exception goes to the operating system; TOS ignores it, and the
; script gets the dividend as the result (the remainder: its sign, 0 or -1). Here it
; gets the same without the exception.
;
; No added code: both routines use the same division.

		org	at_scriptmod		; script: remainder
; original:
;		bsr.w	script_operand		; d6 = value so far, d7 = the next one
;		ext.l	d6
;		divs.w	d7,d6
;		move.l	d6,d7
;		swap	d7
;		rts
; new:
		bsr.s	script_div
		swap	d7
		rts
script_divs:	divs.w	d7,d6
script_quot:	move.l	d6,d7			; quotient, remainder in the upper half
		rts

		org	at_scriptdiv		; script: division
; original:
;		bsr.w	script_operand
;		ext.l	d6
;		divs.w	d7,d6
;		move.w	d6,d7
;		rts
; new:
script_div:	bsr.w	script_operand
		ext.l	d6
		tst.w	d7
		bne.s	script_divs
		bra.s	script_quot

		ADDED
