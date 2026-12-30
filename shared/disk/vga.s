; The picture in the middle of a VGA monitor.
;
; The original shows 240 lines on a VGA monitor, but it draws only 200: the
; picture sits at the top and the 40 lines below it are never used. Here the VIDEL
; shows the 200 lines, with 20 blank lines above and below. The modes for RGB and TV
; have 200 lines in the original, too.
;
; Not as in the CD versions: the mode is set by XBIOS ($113), not from register sets
; in the program, so the registers are changed afterwards.
;
; The words are VBB, VBE, VDB, VDE ($ffff82a4-$ffff82aa): begin and end of the
; vertical border, begin and end of the display, in half lines.

		org	at_vgamode		; Setscreen has set the mode
; original:
;		adda.w	#14,sp			; its arguments
; new:
		bsr.w	vga_centre

		ADDED

; Called from at_vgamode.
; out: the 14 bytes of arguments are off the stack, d0-d1/a0-a1 changed
vga_centre:	movea.l	(sp)+,a1
		lea	14(sp),sp
		lea	$ffff82a4.w,a0
		cmpi.l	#$03ff003f,(a0)		; 240 lines on VGA, as XBIOS sets them
		bne.s	.end
		cmpi.l	#$003f03ff,4(a0)
		bne.s	.end
		move.l	#$03af008f,(a0)
		move.l	#$008f03af,4(a0)
.end:		jmp	(a1)
