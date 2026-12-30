; Two changes in the scripts of the game. The files are not changed: the scripts are
; changed in memory, after they have been loaded and unpacked.
;
; Spanish: no question for a disk when the game is on a hard disk. Before saving, before
; loading and after "new game" in the hero's computer the game asks for a disk in
; drive A: and waits for Return. The scripts of the other languages do that only if
; the current drive is A: or B:. The Spanish one (BARATINE.FO) lacks this test and
; always asks. At each of the three places a condition begins with
;
;	$1e,$0e,$71,$4a,$00,$00		variable $e71 = 0, which is always true here
;
; and it is replaced by the test of the other languages, which has the same length:
;
;	$00,$3f,$a0,$52,$00,$43		letter of the current drive < "C"
;
; Options, SOUNDS: ON/OFF: the click counts. The scripts of the four languages
; (NEWPREF.FO French, NEWPREFU English, NEWPREFD German, NEWPREFS Spanish) ignore it
; on a Falcon: they test
;
;	$1e,$3c,$a7,$4a,$00,$00		variable $3ca7 = 0; it is 1 on every Falcon
;
; and the 0 becomes a 1. sounds.s makes the option silence all effects.
;
; The first four bytes are compared at each place before it is changed. Only these
; five scripts have them there, so every other script stays as it is.
;
; No added code: this is the place of a routine that is called for every script and does
; nothing, and of code that nothing reaches.

		org	at_scriptready		; a script is loaded and unpacked
; original:
;		movem.l	d0-d1/a0-a1,-(sp)
;		bra.w	at_scriptready+32
;		lea	sound_buffer+16,a1
;		lea	sound_buffer+84,a0
;		move.w	sound_buffer+86,d0
;		sub.w	d0,(a1)+
;		cmpa.l	a0,a1
;		ble.s	*-4
;		bra.w	at_scriptready+48
;		lea	sound_buffer+16,a1
;		add.w	d0,(a1)+
;		cmpa.l	a0,a1
;		ble.s	*-4
;		movem.l	(sp)+,d0-d1/a0-a1
;		rts
; new:
; in:  a1 = script
; out: d0/d2/a0 changed (the caller loads them again)
		lea	free_places(pc),a0
		moveq	#7-1,d0
.place:		move.w	(a0)+,d2
		cmpi.l	#$1e0e714a,(a1,d2.w)
		bne.s	.sounds
		move.l	#$003fa052,(a1,d2.w)
		move.w	#$0043,4(a1,d2.w)
.sounds:	cmpi.l	#$1e3ca74a,(a1,d2.w)
		bne.s	.next
		move.b	#1,5(a1,d2.w)
.next:		dbf	d0,.place
		rts

		org	free_places		; unused code -> the places in the scripts
; original:
;		lea	free_word,a0		; (nothing leads here)
;		move.w	(a0),d0
;		beq.w	free_places+$24
;		bmi.w	free_places+$24
; new:
		dc.w	$3956,$3ab8,$4b8e	; BARATINE: save, load, new game
		dc.w	$0915,$08e5,$092f,$0903	; NEWPREF, NEWPREFU, NEWPREFD, NEWPREFS

		ADDED
