; The picture in the middle of a VGA monitor.
;
; The original shows 240 lines on a VGA monitor, but it draws only 200: the
; picture sits at the top and the 40 lines below it are never used. Here its two
; register sets for VGA (game: 8 bitplanes, films: 16 bits per pixel) show the 200
; lines, with 20 blank lines above and below. The sets for RGB and TV show 200
; lines in the original, too.
;
; The words are VBB, VBE, VDB, VDE ($ffff82a4-$ffff82aa): begin and end of the
; vertical border, begin and end of the display, in half lines.

		org	at_vgagame		; VGA, game: vertical position of the picture
; original:
;		dc.w	$3ff,$3f,$3f,$3ff
; new:
		dc.w	$3af,$8f,$8f,$3af

		org	at_vgafilm		; VGA, films: vertical position of the picture
; original:
;		dc.w	$3ff,$3f,$3f,$3ff
; new:
		dc.w	$3af,$8f,$8f,$3af

		ADDED
