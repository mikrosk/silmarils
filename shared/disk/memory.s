; Memory: program and heap in TT RAM, start under memory protection.
;
; TT RAM. The original works in ST RAM only: its screens are cut from the memory
; block that holds its heap, its sound buffers are in the text segment. With the
; program flags for TT RAM (written by patch.py) both would be in TT RAM, where
; VIDEL and sound DMA cannot read them. stinit allocates one block of ST RAM for
; the screens and the sound buffers when the heap is in TT RAM. The old place of
; the sound buffers is the free area for all added code.
; TOS clears the heap only without the fastload flag, and the game relies on it:
; stinit clears heap and screens itself.
; Two more places depend on it: the page scroller shows memory from the heap
; (scroll.s), the picture records keep a flag in the top byte of an address
; (mirror.s).
;
; Not as in the CD versions: the page scroller has a screen of its own here, the films
; need no larger one, and the game leaves enough memory to the system.
;
; Memory protection. The original
; - gives the memory behind its BSS back with Mshrink, with the stack that TOS
;   has put there. The next push is a bus error. newstack moves the stack to
;   just behind the program, and Mshrink keeps that memory;
; - lets its heap begin near the end of its BSS, not at the address that Malloc has
;   returned.
;
; The program behind the BSS, sizes in bytes:
;   8192   stack
;   1280   state of the machine at the start (quit.s)
;
; The memory block, heap in ST RAM:
;   screen, table, heap, sound buffers, 1024 bytes free, screen
; The block of ST RAM, heap in TT RAM:
;   1024 bytes free, screen, screen, screen of the page scroller, sound buffers

TEXT		equ	$100			; basepage -> text segment
v_sound		equ	TEXT+malloc_start	; from stinit on: sound buffers. The
						; original stores the address of its
						; memory block here and never reads it
		assert	heap_top=heap_start+4

GUARD		equ	1024			; the original, too, keeps 1024 bytes free
						; below the visible screen
SCREEN		equ	77056			; as in the original
LINES240	equ	320*240			; of it in use. The visible screen is cut
						; from the end of the memory block and
						; rounded up: it can be 256 bytes shorter
SCROLL		equ	77312			; as in the original
SOUND		equ	2*3936
STACK		equ	8192
STATE		equ	1280			; for quit.s
CLEARMAX	equ	4200000			; the engine uses 4000000 bytes (set in
						; MAIN.FO) and its tables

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

		org	at_layout		; start of screens and heap
; original:
;		move.l	#BSSEND-$404,d0
; new:
		move.l	malloc_start,d0		; the memory block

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
stinit:		move.l	a3,-(sp)
		bsr.w	q_save			; must be first: nothing is changed yet
		movea.l	a5,a3
		adda.l	#TEXT+heap_start,a3	; (a3) = start, 4(a3) = end of the heap
		cmp.l	#$01000000,d0
		bhs.s	.ttram
		sub.l	#SOUND,d0		; heap in ST RAM: the buffers are cut
		move.l	d0,v_sound(a5)		; from its end, also when the program
		move.l	d0,4(a3)		; itself is in TT RAM
		bra.s	.clear

.ttram:		move.l	d0,4(a3)
		clr.w	-(sp)			; ST RAM only
		move.l	#GUARD+255+2*SCREEN+SCROLL+SOUND,-(sp)
		move.w	#$44,-(sp)		; Mxalloc
		trap	#1
		addq.l	#8,sp
		tst.l	d0
		beq.w	exit_super		; no memory: the game's own Pterm0
		add.l	#GUARD+255,d0
		clr.b	d0			; $ffff8201/03 take bits 8-23 only
		move.l	d0,TEXT+screen_front(a5)
		add.l	#SCREEN,d0
		move.l	d0,TEXT+screen_back(a5)
		move.l	d0,TEXT+unpack_buffer(a5)
		add.l	#SCREEN,d0
		lea	scroll_screen(pc),a0
		move.l	d0,(a0)
		movea.l	d0,a0
		bsr.s	.screen
		add.l	#SCROLL,d0
		move.l	d0,v_sound(a5)

.clear:		movea.l	TEXT+screen_front(a5),a0
		bsr.s	.screen
		movea.l	TEXT+screen_back(a5),a0
		bsr.s	.screen
		movea.l	(a3),a0
		move.l	4(a3),d1
		sub.l	a0,d1
		cmp.l	#CLEARMAX,d1
		blo.s	.heap
		move.l	#CLEARMAX,d1
.heap:		bsr.s	.loop
		movea.l	(sp)+,a3
		rts
.screen:	move.l	#LINES240,d1
.loop:		clr.l	(a0)+
		subq.l	#4,d1
		bhi.s	.loop
		rts

scroll_screen:	dc.l	0			; screen in ST RAM for the page scroller,
						; 0 = heap is in ST RAM

; Called from the first instruction of the program: sets the stack pointer
; behind the BSS.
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
