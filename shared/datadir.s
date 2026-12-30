; The game's files are in the folder DATA beside the program.
;
; At the start "data" becomes the current folder, relative to the one the program was
; started from (the desktop makes the program's folder the current one). All file
; names are used as they are, so everything is read and written there, saved games and
; settings, too. The result is ignored: without a folder DATA the files are beside the
; program. This has to happen before the first file is opened.
;
; GEMDOS keeps the current folder for each process, so the folder of the desktop stays
; as it is.
;
; No added code: the first place was a test for a debugger, see debugger.s. The second
; one asked for the current drive and folder. The drive was never used, the folder only
; by a script command that no script contains (load another game).

		org	at_debugger+8		; start: behind the flag
; original:
;		move.b	$25,d7			; trace vector: TOS's?
;		tst.b	d7
;		bpl.w	at_debugged
;		clr.b	debugger
; new:
		lea	at_getpath+2(pc),a0	; "data"
		bsr.w	set_path		; Dsetpath(a0)
		bra.s	at_debugged

		org	at_getpath		; end of the start code
; original:
;		movem.l	d0-a6,-(sp)
;		move.w	#$19,-(sp)		; Dgetdrv ... Dgetpath
; new:
		rts
		dc.b	"data",0
		even
