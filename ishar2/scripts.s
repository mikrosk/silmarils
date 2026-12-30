; Faults in the scripts of Ishar 2, corrected as in the DOS version unless noted.
;
; - DWOMAN2.FO, a creature like a bird, in the evening and at night: the script has
;   31 palettes, 0 to 30, and asks for numbers 31 and 32 when it gets dark. The
;   engine ends the program with "Error 15" then. DOS and ST have 29 and 30 there.
; - ENT2.FO, the ent: the volume of its first sound is a variable that is 0 to 4 at
;   this moment, in the DOS version, too. Nobody noticed, because every effect was
;   played at full volume; with effects.s the sound would be gone. It gets the full
;   volume, 127.
; - SAUB.FO, the tavern: the sound in the background ended after 100 repeats, about
;   four and a half minutes. Now it is endless.
; - MESSAGED.FO, German: a beggar has one of three texts to say; the script made two
;   of them the parts of a random choice, so sentences came out in pieces. Now the
;   three texts are the three parts of what he says. Five wrong letters.
; - TEXTIND.FO, German: one wrong letter.
; - FDJ1.FO, FDJ2.FO, FDJCAT.FO, the background of dungeons and caves: on entering,
;   they take their palette after EAFF.FO has drawn the opponents, and overwrite the
;   opponents' colours. An opponent in view was a purple shape until the party
;   turned. Now they wake EAFF.FO afterwards, which draws again. The four new
;   commands need 20 bytes. In front of the palette is a branch that is never taken,
;   because its condition is stored just before; the commands behind it move up.
;
; The files are not changed. The scripts are changed after they are loaded, if they
; have the old bytes. The files of the other languages have the same types as the
; German ones, but not the same bytes at these places.
;
; Script commands used below:
;   $be,0,number,variable	change to a palette in some steps
;   $68,0,number		take a palette
;   $9d,0,effect,0,priority,0,volume,0,repeats ...	start an effect, $ff = endless
;   $14,number			a variable, word
;   $1e,$04,text,0,$38,0,number	store a text
;   $08,distance		jump; $0a,0,distance the same, longer
;   $42				wait for the next step
;   $d7,0,number			choose a palette
;   $94,0,type,variable		find an object by the type of its script, -1 = none
;   $1f,$38,expression,$3a	condition
;   $14,0,0,distance		jump if it is false
;   $3e,variable			wake an object

T_MESSAGE	equ	$12			; type of a script: its first word
T_TAVERN	equ	$31
T_TEXT		equ	$35
T_ENT		equ	$71
T_BIRD		equ	$77
T_DUNGEON1	equ	$5c
T_CAVE		equ	$5d
T_DUNGEON2	equ	$60
T_OPPONENTS	equ	$0d			; EAFF.FO

		org	at_scriptclose		; a script is loaded, a1 = script
; original:
;		bsr.w	close_file
;		bsr.w	at_scriptloaded		; does nothing
; new:
		mc68020
		bsr.l	s2_script
		mc68000
		nop

		ADDED
; in:  a1 = script
; out: no register changed
s2_script:	mc68020
		bsr.l	close_file
		bsr.l	at_scriptloaded
		mc68000
		cmpi.w	#T_ENT,(a1)
		bne.s	.bird
		cmpi.l	#$007f1418,$f1(a1)	; priority 127, volume = variable
		bne.s	.end
		move.w	#$007f,$f3(a1)
.end:		rts

.bird:		cmpi.w	#T_BIRD,(a1)
		bne.s	.tavern
		cmpi.l	#$be00201e,$155(a1)	; night, change
		bne.s	.end
		cmpi.l	#$be001f1e,$16c(a1)	; evening, change
		bne.s	.end
		cmpi.l	#$6800200a,$19c(a1)	; night, at the start
		bne.s	.end
		cmpi.l	#$68001f11,$1b0(a1)	; evening, at the start
		bne.s	.end
		move.b	#30,$157(a1)
		move.b	#29,$16e(a1)
		move.b	#30,$19e(a1)
		move.b	#29,$1b2(a1)
		rts

.tavern:	cmpi.w	#T_TAVERN,(a1)
		bne.s	.text
		cmpi.l	#$007f0064,$29(a1)	; volume 127, 100 repeats
		bne.s	.end
		move.b	#$ff,$2c(a1)
		rts

.text:		cmpi.w	#T_TEXT,(a1)
		bne.s	.message
		cmpi.l	#$20572025,$2671(a1)	; " W %lf"
		bne.s	.end
		move.b	#'o',$2674(a1)
		rts

.message:	cmpi.w	#T_MESSAGE,(a1)
		bne.w	.dungeon
		cmpi.l	#$04532026,$221e(a1)	; "S &ldner"
		bne.s	.out
		cmpi.l	#$1f380003,$167b(a1)	; condition: one of 3 is 0
		bne.s	.out
		cmpi.l	#$1e046569,$16e9(a1)	; "ei"
		bne.s	.out
		move.b	#'B',$62e(a1)		; "B eweglichkeit"
		move.b	#'B',$a76(a1)
		move.b	#'%',$2221(a1)		; "S %ldner", % = o umlaut
		move.b	#'%',$2243(a1)
		move.b	#'%',$22af(a1)
		movem.l	d0/a2-a3,-(sp)
		lea	$167b(a1),a2		; the three commands that store a text
		lea	$1688(a1),a3		; one behind the other, without the
		moveq	#43-1,d0		; conditions
		bsr.s	.copy
		lea	$16c4(a1),a3
		moveq	#33-1,d0
		bsr.s	.copy
		move.b	#1,-4(a2)		; number of the text
		lea	$16e9(a1),a3
		moveq	#34-1,d0
		bsr.s	.copy
		move.b	#2,-4(a2)
		move.w	#$0820,(a2)		; on behind the old end
		movem.l	(sp)+,d0/a2-a3
		rts
.copy:		move.b	(a3)+,(a2)+
		dbf	d0,.copy
.out:		rts

.dungeon:	movem.l	d0-d1/a2-a3,-(sp)
		lea	$73(a1),a2		; behind the palette
		cmpi.w	#T_DUNGEON1,(a1)
		beq.s	.palette
		cmpi.w	#T_DUNGEON2,(a1)
		beq.s	.palette
		cmpi.w	#T_CAVE,(a1)
		bne.s	.same
		lea	$99(a1),a2
		cmpi.l	#$0a000023,$6b(a1)	; jump over the branch, to $92
		bne.s	.same
.palette:	cmpi.l	#$42d70000,-7(a2)	; wait, choose palette 0
		bne.s	.same
		cmpi.w	#$6800,-3(a2)		; take palette, number
		bne.s	.same
		cmpi.w	#T_CAVE,(a1)
		bne.s	.wake
		move.b	#$0f,$6e(a1)		; jump to $7e
.wake:		move.b	-1(a2),d0		; number of the palette
		lea	-s2_wakesize(a2),a2
		move.l	a2,-(sp)
		lea	s2_wake(pc),a3
		moveq	#s2_wakesize-1,d1
.byte:		move.b	(a3)+,(a2)+
		dbf	d1,.byte
		movea.l	(sp)+,a2
		move.b	d0,6(a2)
.same:		movem.l	(sp)+,d0-d1/a2-a3
		rts

s2_wake:	dc.b	$42			; wait
		dc.b	$d7,0,0			; choose palette 0
		dc.b	$68,0,0			; take a palette: number of the script
		dc.b	$94,0,T_OPPONENTS,$14,$16	; w[16] = the object of EAFF.FO
		dc.b	$1f,$38,$14,$16,$4c,0,$ff,$3a	; is there one?
		dc.b	$14,0,0,3
		dc.b	$3e,$14,$16		; wake it
s2_wakesize	equ	*-s2_wake
		even
