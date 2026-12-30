; No question for a word from the manual.
;
; Two script files hold the questions: $91 (OLBAR.FO) and $92 (SHANDAR.FO). The
; scripts load the file, start it as an object and call the question. Script
; command $45 ("load a file", number and name behind it) leaves these two files out
; and goes on behind the two commands that follow: 5 bytes "start object" and 4
; bytes "call".
;
; The files are not changed. The code takes the place of the handler of a script
; command that no table refers to.

		org	at_loadcommand		; script command $45, d2 = file number
; original:
;		tst.w	d2
;		beq.w	load_main
;		movea.l	a3,a0
;		bsr.w	load_script
; new:
		bra.w	file_wanted
		nop
		movea.l	a3,a0
		bsr.w	load_script

		org	at_unusedcommand	; handler that no table refers to
; original:
;		move.w	-22(a6),d0
;		beq.w	at_unusedcommand+$3a
;		move.w	d7,d3
;		move.w	(sp)+,d2
;		move.w	(sp)+,d1
;		move.b	$20(a0,d0.w),d4
;		ext.w	d4
;		move.b	$21(a0,d0.w),d5
;		ext.w	d5
;		move.b	$22(a0,d0.w),d6
;		ext.w	d6
; new:
file_wanted:	tst.w	d2
		beq.w	load_main
		cmpi.w	#$91,d2
		beq.s	.skip
		cmpi.w	#$92,d2
		beq.s	.skip
		bra.w	load_file
.skip:		tst.b	(a3)+			; file name
		bne.s	.skip
		lea	5+4(a3),a3		; the two commands
		rts

		ADDED
