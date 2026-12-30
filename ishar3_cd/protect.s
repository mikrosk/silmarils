; No question from the manual.
;
; The game asks for a word of the manual at two points: when a certain place is
; clicked (script SOURIS.FO) and in the house of Gulnar Dahilin (PPTH.FO). Before
; it asks, the script stores 40 and -1 in two game variables; a right answer puts
; other values there. When the place is left, the main script looks at the two
; and ruins the game if they are wrong. A wrong answer also changes three guard
; bytes (10, 20, 30) that are looked at in every place.
;
; Here both scripts jump over the question and over the two stores, so all these
; variables keep the harmless values they are set to on entering a place.
;
; IO.FO imports a saved game of Ishar 1 and copies one of its bytes into the first
; guard byte. In Ishar 1 that is the length of the word typed there, and any value
; but 10 fails the check here. The byte is read into a scratch variable instead,
; like its neighbours in the file.
;
; The files are not changed. The program has a routine that is called after each
; script is loaded: it was to decrypt and encrypt the code of a disk check, but
; the loops are skipped, and the check is never called. The new code takes the
; place of both. It compares the old bytes first and changes nothing if they
; differ.
;
; Script commands used below:
;   $0a,0,distance	jump
;   $14,0,distance	jump if the last condition is false
;   $1e,$00,value ...	store a byte
;   $74,variable	read a byte from a file

T_SOURIS	equ	$06			; type of a script: its first word
T_IO		equ	$13
T_PPTH		equ	$64

		org	at_scriptloaded		; a script is loaded, a1 = script
; original:
;		movem.l	d0-d1/a0-a1,-(sp)
;		bra.w	.second			; skips the first loop
;		lea	at_diskcheck-2,a1
;		lea	at_diskcheck+$42,a0
;		move.w	at_diskcheck+$44,d0
;.loop1:	sub.w	d0,(a1)+
;		cmpa.l	a0,a1
;		ble.s	.loop1
;.second:	bra.w	.end			; skips the second loop
;		lea	at_diskcheck-2,a1
;.loop2:	add.w	d0,(a1)+
;		cmpa.l	a0,a1
;		ble.s	.loop2
;.end:		movem.l	(sp)+,d0-d1/a0-a1
;		rts
; new:
		cmpi.w	#T_SOURIS,(a1)
		bne.s	.ppth
		cmpi.l	#$14000063,$546(a1)	; ask or not?
		bne.s	.end
		move.b	#$0a,$546(a1)		; never
.end:		rts
.ppth:		cmpi.w	#T_PPTH,(a1)
		bne.s	.other
		cmpi.l	#$1e002838,$5f(a1)	; store 40, before the question
		bne.s	.end2
		move.l	#$0a000063,$5f(a1)	; go on behind the question
.end2:		rts
.other:		bra.w	p_import

		org	at_diskcheck		; never called; the middle is in sounds.s
; original:
;		lea	files_end+$66,a0
;		move.w	(a0),d0
;		beq.w	at_diskcheck+$24
;		bmi.w	at_diskcheck+$24
; new:
p_read:		move.l	#$74060262,$c9e(a1)	; read into the scratch byte
		rts
		nop
		nop
		nop

		org	at_diskcheck+$30
; original:
;		dc.l	game_data		; (end of a lea)
;		move.l	files_end-8,(a0)
;		bra.s	at_diskcheck+$24
;		move.w	#1,d0
;		rts
; new:
p_import:	cmpi.w	#T_IO,(a1)
		bne.s	.end
		cmpi.l	#$741e3b35,$c9e(a1)	; read into the guard byte
		beq.s	p_read
.end:		rts

		ADDED
