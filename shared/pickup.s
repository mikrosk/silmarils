; Leaving a place with a thing on the mouse pointer.
;
; The player can leave the bank with a thing from the safe in his hand, or end a talk
; with a gift in it. The thing was invisible then, the party could not walk, and
; after a click on a character houses of the town vanished.
;
; When a place is left, the script MAIN.FO ends all objects that have the mark 37.
; A thing taken in such a place has the mark, too, so its picture is ended while the
; game still counts it as held. Now the mark is taken away from the held thing
; before that. The DOS version does not let the player leave with a full hand.
;
; The new commands need 18 bytes. They go to a message about too little CHIP memory,
; which the script shows only on an Amiga. The file is not changed; the script is
; changed after it is loaded, if it has the old bytes.
;
; Script commands:
;   $85				no mouse pointer
;   $96,0,0			end the music
;   $a1				end the sound effects
;   $06,distance		call, distance from the next command
;   $1f,$08,variable		condition: a word of the script
;   $12,distance		jump if it is false (short)
;   $1e,$00,value,$2a,object,field	store a byte in a variable of an object
;   $11				return

HELD_THING	equ	$168e			; variables of MAIN.FO: thing in the hand
HELD_OBJECT	equ	$19c8			; and its object
MARK		equ	$34			; field of an object

		org	at_mainclose		; MAIN.FO is loaded, a1 = script
; original:
;		bsr.w	close_file
;		bsr.w	enter_script
; new:
		mc68020
		bsr.l	pk_main
		mc68000
		nop

		ADDED
; in:  a1 = script
pk_main:	mc68020
		bsr.l	close_file
		mc68000
		cmpi.l	#$85960000,main_leave(a1)
		bne.s	.end
		cmpi.w	#$a142,main_leave+4(a1)
		bne.s	.end
		move.l	#$85060000+((main_room-main_leave-4)&$ffff),main_leave(a1)
		move.l	#$9600001f,main_room(a1)
		move.l	#$08000012+HELD_THING<<8,main_room+4(a1)
		move.l	#$081e0000,main_room+8(a1)
		move.l	#$2a000000+HELD_OBJECT<<8,main_room+12(a1)
		move.w	#MARK<<8+$11,main_room+16(a1)
.end:		mc68020
		bra.l	enter_script
		mc68000
