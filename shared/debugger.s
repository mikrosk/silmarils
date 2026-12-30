; No debugger mode.
;
; At the start the original looks at the trace vector ($24). If it does not point
; into the ROM, the original takes it for the vector of a debugger and sets a flag.
; FreeMiNT has a vector of its own there, so the flag is set without any debugger.
; With the flag set
; - the keyboard interrupt calls the BIOS (Kbshift) and puts the keys into TOS's
;   buffer, too. The BIOS must not be called from an interrupt: under FreeMiNT a
;   key pressed during a file access can crash the game;
; - Some disk versions do not set their video mode and show a garbage picture.
; Here the flag is never set.

		org	at_debugger		; start: the flag before the test
; original:
;		move.b	#1,debugger
; new:
		move.b	#0,debugger

		ADDED
