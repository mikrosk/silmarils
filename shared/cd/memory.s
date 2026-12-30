; Memory: program and heap in TT RAM, start under memory protection.
;
; TT RAM. The original works in ST RAM only: its screens are cut from the memory
; block that holds its heap, its sound buffers are in the text segment. With the
; program flags for TT RAM (written by patch.py) both would be in TT RAM, where
; VIDEL and sound DMA cannot read them. When the heap is in TT RAM, stinit
; allocates one block of ST RAM for the two screens and the sound buffers. When
; the heap is in ST RAM, the screens are right where they are, and the sound
; buffers get its last bytes; the program can be in TT RAM all the same, if there
; is little of it. The original's place of the sound buffers is the free area for all
; added code.
; TOS clears the heap only without the fastload flag, and the game relies on it:
; stinit clears heap and screens itself.
;
; Memory protection. The original
; - gives the memory behind its BSS back with Mshrink, with the stack that TOS
;   has put there. The next push is a bus error. newstack moves the stack to
;   just behind the program, and Mshrink keeps that memory;
; - lets its heap begin at the end of its BSS, not at the address that Malloc has
;   returned;
; - has the visible screen at the end of its memory block, 77056 bytes. The film
;   player uses 153600 bytes there; the rest is behind the block, in memory that
;   is left free for this, but not allocated. Here the block contains all of it.
;
; The program behind the BSS, sizes in bytes:
;   8192   stack
;   1280   state of the machine at the start (quit.s)

TEXT		equ	$100			; basepage -> text segment
v_sound		equ	TEXT+malloc_start	; sound buffers; the original stores the
						; address of its memory block here and
						; never reads it

GUARD		equ	1024			; the original, too, keeps 1024 bytes free
						; below the visible screen
MOVIE		equ	320*240*2		; cleared by the film player
SCREEN		equ	77056			; as in the original
SOUND		equ	2*3936
STACK		equ	8192
STATE		equ	1280			; for quit.s
LEFTFREE	equ	8192			; for the system, one page of FreeMiNT

; ---- patched places

		org	at_first		; first instruction: new stack
; original:
;		move.l	sp,start_sp
; new:
		jsr	newstack

		org	at_mshrink		; Mshrink: size behind text, data and BSS
; original:
;		addi.l	#$100,d0		; the basepage
; new:
		addi.l	#TEXT+STACK+STATE,d0

		org	at_malloc		; size of the memory block: d0 = largest free one
; original:
;		subi.l	#77568,d0
; new:
		subi.l	#LEFTFREE,d0

		org	at_layout		; start of screens and heap
; original:
;		move.l	#BSSEND-$404,d0
; new:
		move.l	malloc_start,d0		; the memory block

		org	at_visible		; visible screen: d0 = end of the memory block
; original:
;		subi.l	#77056,d0		; (then up to a multiple of 256)
; new:
		subi.l	#MOVIE+256,d0

		org	at_laidout		; screens and heap are set up
; original:
;		move.l	d0,heap_top
; new:
		jsr	stinit

		org	at_soundbuf		; sound set-up: address of the buffers
; original:
;		lea	FREE,a0
; new:
		movea.l	malloc_start,a0		; v_sound

		org	at_soundclear		; sound set-up: buffers to clear
; original:
;		lea	FREE,a0
; new:
		movea.l	malloc_start,a0		; v_sound

; ---- added code
		ADDED

; Called from at_laidout, when the game has made its memory layout.
; in:  d0 = end of the engine's heap, a5 = basepage, supervisor mode
; out: d0-d2/a0-a2 changed (the caller loads them again)
stinit:		move.l	d0,TEXT+heap_top(a5)	; the replaced instruction
		bsr.w	q_save			; must be first: nothing is changed yet
		cmp.l	#$01000000,d0
		bhs.s	.ttram
		sub.l	#SOUND,d0		; heap in ST RAM: the original's
		move.l	d0,TEXT+heap_top(a5)	; screens, sound at its end
		bra.s	.sound

.ttram:		clr.w	-(sp)			; ST RAM only
		move.l	#GUARD+255+MOVIE+SCREEN+SOUND,-(sp)
		move.w	#$44,-(sp)		; Mxalloc
		trap	#1
		addq.l	#8,sp
		tst.l	d0
		beq.w	exit_super		; no memory: the game's own Pterm0
		add.l	#GUARD+255,d0
		clr.b	d0			; $ffff8201/03 take bits 8-23 only
		move.l	d0,TEXT+screen_front(a5)
		move.l	d0,TEXT+film_screen(a5)
		add.l	#MOVIE,d0
		move.l	d0,TEXT+screen_back(a5)
		add.l	#SCREEN,d0
.sound:		move.l	d0,v_sound(a5)

		bsr.w	f_mem			; room for the film player
		movea.l	TEXT+screen_front(a5),a0
		bsr.s	.screen			; all of it: 240 lines are shown on a
		movea.l	TEXT+screen_back(a5),a0	; VGA monitor without vga.s, the game
		bsr.s	.screen			; clears and draws 200
		movea.l	TEXT+heap_start(a5),a0
		move.l	TEXT+heap_top(a5),d1
		sub.l	a0,d1
		cmp.l	#HEAPMAX,d1
		blo.s	.loop
		move.l	#HEAPMAX,d1
		bra.s	.loop
.screen:	move.l	#SCREEN,d1
.loop:		clr.l	(a0)+
		subq.l	#4,d1
		bhi.s	.loop
		rts

; Called from the first instruction of the program: sets the stack pointer behind
; the BSS.
; in:  sp = as TOS has set it: return address, 0.l, basepage
; out: sp = new stack; d0/a0-a1 changed
newstack:	movea.l	(sp)+,a1
		movea.l	4(sp),a0		; basepage
		move.l	sp,TEXT+start_sp(a0)	; the replaced instruction
		move.l	$0c(a0),d0		; text, data, BSS
		add.l	$14(a0),d0
		add.l	$1c(a0),d0
		add.l	#TEXT+STACK,d0
		lea	(a0,d0.l),sp
		jmp	(a1)
