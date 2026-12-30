; People in the streets of the town. This part changes the script MAIN.FO, not a
; program; the addresses are offsets in the unpacked script.
;
; The main script loads AFFPV.FO, the script that shows the people in the
; streets, but on the CD it is started only when the computer is an Amiga
; without enough CHIP memory. On all others the streets stay empty.
;
; The commands that start the other three scripts of the town end with a jump.
; It goes to the place of the message for that Amiga now, where the new commands
; start AFFPV.FO, as the version on floppy disks does. The Falcon never comes to
; the message.
;
; The commands of the scripts are bytes, so are they here.

		org	$090d			; "Not enough CHIP memory": screen
; original:
;		dc.b	$4e,$01,$52		; opensc 152
;		dc.b	$47,$01,$52		; screen 152
;		dc.b	$49,0,0,0,$64,0,0,0,$11,$00,$f6	; putnat 0, 100, 0, 17, -10
;		dc.b	$42			; stop
; new:
		dc.b	$40,$00,$9f,$08,$3d,$ce	; live: start script $9f, AFFPV.FO;
						; variable $3dce = its number
		dc.b	$1e,$00,$21,$2a,$3d,$ce,$00,$4c	; store $21 in its variable $4c
		dc.b	$0a,$00,$14,$a8		; jump to $1dc7

		org	$1d3a			; the scripts of the town are started
; original:
;		dc.b	$0a,$00,$00,$89		; jump to $1dc7
; new:
		dc.b	$0a,$ff,$eb,$cf		; jump to $90d
