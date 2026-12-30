; A button held down on the choice of language. This part changes the script
; MAIN.FO, not a program; the addresses are offsets in the unpacked script.
;
; When a flag has been chosen, the main script waits until no button and no key
; is pressed, so that the click does not also skip the first film:
;
;	$b56	mouse	$252,$254,$256		; read the mouse; $256 = buttons
;	$b60	stop				; let the other scripts run
;	$b61	eval	($256 = 0) and (inkey = 0)
;	$b71	bz	$b60			; not yet: again
;
; The jump goes behind the command that reads the mouse, so the key is read again
; every time, the button is not. The first look sees a button that is still down,
; or a click that the program has kept: one that was still held when the mouse
; pointer was switched off, about 0.2 seconds after it began. In both cases $256
; never changes and the game stops here for ever.
;
; The jump goes to the command that reads the mouse now.

		org	$0b71			; button or key still down: again
; original:
;		dc.b	$12,$ed			; bz $b60
; new:
		dc.b	$12,$e3			; bz $b56
