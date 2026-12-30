; Control+Q ends the program and gives the machine back as it was found.
;
; The original's code for the end of the program (at_exit; the scripts and a fatal
; error lead there) has two faults:
; - It puts the old vector of the sound interrupt back, usually 0, while the
;   interrupt is enabled in the MFP. If a sound buffer ends in that moment, the
;   processor goes to address 0.
; - It leaves the palette, the vector $60, the MFP mask, some sound registers and
;   TOS's console as they are in the game. The desktop comes back with wrong
;   colours or a garbage picture, or TOS crashes, depending on its video mode.
;
; Here the state of the machine is stored at the start and put back at the end.
; The game's own way out goes through the same routine.
;
; The keyboard interrupt only sets a flag. The main program looks at it before
; every script command and wherever it reads the last key, so it leaves between
; two commands: never inside a file access and never from an interrupt.
;
; The key is the one that gives "q" in the keyboard table of the system: scan
; code $10, or $1e with a French keyboard.
;
; A new change that uses another vector, MFP or hardware register has to put it
; back in q_exit.

; State of the machine at the start, behind the stack (STATE bytes, memory.s)
Q_STATE		equ	TEXT+BSSEND+STACK
q_log		equ	0
q_phys		equ	4
q_vec		equ	8			; 5 longs, see q_vectors
q_mode		equ	28
q_blit		equ	30
q_codec		equ	32			; 7 words: Soundcmd 0-6
q_matrix	equ	46			; 4 words: $ffff8920, 30, 32, 34
q_dma		equ	54			; $ffff8900: which interrupts
q_conterm	equ	55
q_iera		equ	56
q_imra		equ	57
q_aer		equ	58
q_stpal		equ	60			; 16 words
q_pal		equ	92			; 256 longs
Q_SIZE		equ	92+1024
		assert	Q_SIZE<=STATE

Q_MFP		equ	$fffffa00
Q_BITS		equ	$81			; sound and Timer B in IERA, IMRA

		org	at_keyboard		; keyboard interrupt, d0 = scan code
; original:
;		bsr.w	key_matrix		; key matrix
; new:
		bsr.w	q_key

		org	at_command		; interpreter: next script command
; original:
;		clr.w	d0
;		move.b	(a3)+,d0
; new:
		bra.w	q_fetch

		org	at_lastkey		; the routine that returns the last key
; original:
;		move.b	last_key,d0
; new:
		jmp	q_getkey

		org	at_exit			; end of the program
; original:
;		jsr	sound_off
; new:
		jmp	q_exit

; replaced or bypassed routines, to read: original/exit.s

		ADDED

		dc.b	"QUIT"			; table of the routines, see main.s
		dc.w	q_key,q_fetch,q_getkey,q_exit

; Called from the keyboard interrupt, continues in the replaced routine.
; in:  d0.b = scan code, bit 7 set = key released
; out: no register changed
q_key:		move.l	a0,-(sp)
		lea	q_scan(pc),a0
		cmp.b	(a0),d0
		bne.s	.end
		lea	modifiers(pc),a0
		btst	#2,(a0)			; Control
		beq.s	.end
		lea	q_flag(pc),a0
		st	(a0)
.end:		movea.l	(sp)+,a0
		bra.w	key_matrix

; Entered from at_command before every script command, returns behind it.
; in:  a2 = opcodes, as always in the interpreter, a3 = script
; out: d0.w = command, a3 = behind it
q_fetch:	tst.b	q_flag-opcodes(a2)
		bne.s	q_exit
		clr.w	d0
		move.b	(a3)+,d0
		bra.w	next_command

; Entered from at_lastkey: some loops wait for a key without going back to the script.
; out: d0.b = character of the last key
q_getkey:	move.l	a0,-(sp)
		lea	q_flag(pc),a0
		tst.b	(a0)
		bne.s	q_exit
		lea	last_key(pc),a0
		move.b	(a0),d0
		movea.l	(sp)+,a0
		rts

; Entered from at_exit and from the two routines above. Main program, supervisor
; mode; does not return. The sound interrupt has to be off before sound_off.
q_exit:		move.w	sr,d2			; sound_off puts the old vector $13c (0)
		ori.w	#$0700,sr		; back and leaves the interrupt enabled:
		andi.b	#$7f,Q_MFP+$07.w	; one that is pending would go there
		tst.b	Q_MFP+$07.w
		move.w	d2,sr
		bsr.w	sound_off		; effects, sound DMA, vector $13c
		bsr.w	keyboard_off		; vector $118
		bsr.w	timerb_off		; Timer B, vectors $70 and $120
		lea	stinit(pc),a4
		adda.l	#Q_STATE-TEXT-stinit,a4

		lea	Q_MFP.w,a0
		move.w	sr,d2
		ori.w	#$0700,sr
		lea	q_vectors(pc),a1	; again, without Setexc: FreeMiNT's
		lea	q_vec(a4),a2		; takes no 0 and can be locked
		moveq	#5-1,d0
.vector:	movea.w	(a1)+,a3
		move.l	(a2)+,(a3)
		dbf	d0,.vector
		andi.b	#$ff-Q_BITS,$13(a0)	; masked while the edge is changed
		bclr	#7,$03(a0)
		tst.b	q_aer(a4)
		bpl.s	.edge
		bset	#7,$03(a0)
.edge:		move.b	#$ff-Q_BITS,$0b(a0)	; nothing pending
		move.b	#$ff-Q_BITS,$0f(a0)
		andi.b	#$ff-Q_BITS,$07(a0)
		move.b	q_iera(a4),d0
		andi.b	#Q_BITS,d0
		or.b	d0,$07(a0)
		move.b	q_imra(a4),d0
		andi.b	#Q_BITS,d0
		or.b	d0,$13(a0)
		move.w	d2,sr

		move.w	q_mode(a4),-(sp)	; mode, both addresses, Line-A
		move.w	#3,-(sp)		; and console for that mode
		move.l	q_phys(a4),-(sp)
		move.l	q_log(a4),-(sp)
		move.w	#5,-(sp)		; Setscreen
		trap	#14
		lea	14(sp),sp
		move.w	q_blit(a4),d0
		andi.w	#1,d0
		move.w	d0,-(sp)
		move.w	#64,-(sp)		; Blitmode
		trap	#14
		addq.l	#4,sp
		lea	q_stpal(a4),a0
		lea	$ffff8240.w,a1
		moveq	#8-1,d0
.stpal:		move.l	(a0)+,(a1)+
		dbf	d0,.stpal
		lea	$ffff9800.w,a1
		move.w	#256-1,d0
.pal:		move.l	(a0)+,(a1)+
		dbf	d0,.pal
		dc.w	$a009			; show the mouse

		lea	q_codec(a4),a3
		moveq	#0,d3
.codec:		move.w	(a3)+,-(sp)
		move.w	d3,-(sp)
		move.w	#130,-(sp)		; Soundcmd
		trap	#14
		addq.l	#6,sp
		addq.w	#1,d3
		cmpi.w	#7,d3
		bne.s	.codec
		move.w	(a3)+,$ffff8920.w
		move.w	(a3)+,$ffff8930.w
		move.w	(a3)+,$ffff8932.w
		move.w	(a3)+,$ffff8934.w
		moveq	#0,d0
		move.b	q_dma(a4),d0
		lsl.w	#8,d0
		move.w	d0,$ffff8900.w		; DMA off

		moveq	#64-1,d3		; keys left in the console buffer
.flush:		move.w	#$ff,-(sp)
		move.w	#6,-(sp)		; Crawio
		trap	#1
		addq.l	#4,sp
		tst.l	d0
		dbeq	d3,.flush
		move.b	q_conterm(a4),$484.w
		bra.w	exit_super		; Super, Pterm0

; Called from stinit in supervisor mode, before the program changes anything.
; in:  a5 = basepage
; out: no register changed
q_save:		movem.l	d0-d3/a0-a4,-(sp)
		movea.l	a5,a4
		adda.l	#Q_STATE,a4
		move.b	$484.w,q_conterm(a4)
		lea	q_vectors(pc),a1
		lea	q_vec(a4),a2
		moveq	#5-1,d0
.vector:	movea.w	(a1)+,a3
		move.l	(a3),(a2)+
		dbf	d0,.vector
		lea	Q_MFP.w,a0
		move.b	$03(a0),q_aer(a4)
		move.b	$07(a0),q_iera(a4)
		move.b	$13(a0),q_imra(a4)
		move.w	#3,-(sp)		; Logbase
		trap	#14
		move.l	d0,q_log(a4)
		move.w	#2,(sp)			; Physbase
		trap	#14
		addq.l	#2,sp
		move.l	d0,q_phys(a4)
		move.w	#-1,-(sp)
		move.w	#88,-(sp)		; VsetMode
		trap	#14
		addq.l	#4,sp
		move.w	d0,q_mode(a4)
		move.w	#-1,-(sp)
		move.w	#64,-(sp)		; Blitmode
		trap	#14
		addq.l	#4,sp
		move.w	d0,q_blit(a4)
		lea	q_codec(a4),a3
		moveq	#0,d3
.codec:		move.w	#-1,-(sp)
		move.w	d3,-(sp)
		move.w	#130,-(sp)		; Soundcmd
		trap	#14
		addq.l	#6,sp
		move.w	d0,(a3)+
		addq.w	#1,d3
		cmpi.w	#7,d3
		bne.s	.codec
		move.w	$ffff8920.w,(a3)+
		move.w	$ffff8930.w,(a3)+
		move.w	$ffff8932.w,(a3)+
		move.w	$ffff8934.w,(a3)+
		move.b	$ffff8900.w,q_dma(a4)
		lea	q_stpal(a4),a0
		lea	$ffff8240.w,a1
		moveq	#8-1,d0
.stpal:		move.l	(a1)+,(a0)+
		dbf	d0,.stpal
		lea	$ffff9800.w,a1
		move.w	#256-1,d0
.pal:		move.l	(a1)+,(a0)+
		dbf	d0,.pal

		moveq	#-1,d0
		move.l	d0,-(sp)
		move.l	d0,-(sp)
		move.l	d0,-(sp)
		move.w	#16,-(sp)		; Keytbl
		trap	#14
		lea	14(sp),sp
		movea.l	d0,a0
		movea.l	(a0),a0			; without Shift
		moveq	#1,d0
.scan:		cmpi.b	#'q',(a0,d0.w)
		beq.s	.found
		addq.w	#1,d0
		cmpi.w	#$73,d0
		bne.s	.scan
		moveq	#$10,d0
.found:		lea	q_scan(pc),a0
		move.b	d0,(a0)
		movem.l	(sp)+,d0-d3/a0-a4
		rts

q_vectors:	dc.w	$60,$70,$118,$120,$13c	; those the program changes
q_flag:		dc.b	0			; Control+Q was pressed
q_scan:		dc.b	$10
