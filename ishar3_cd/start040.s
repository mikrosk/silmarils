; START040.PRG: START.PRG with the larger films on a fast disk

		include	"start040.i"
		include	"main.s"

		include	"memory.s"		; must be the first
		include	"c2p.s"
		include	"quit.s"		; has short branches to exit_super and
						; timerb_off: near the start of FREE
		include	"supervidel.s"
		include	"films.s"
		include	"filmstop.s"
		include	"mixer.s"		; the last with code: ends with its buffer
		include	"folder.s"
		include	"protect.s"
		include	"vga.s"
		include	"codec.s"
		include	"debugger.s"
		include	"datadir.s"
		include	"diskspeed.s"
		include	"divide.s"
		include	"scripts_ishar3.s"
		include	"pickup.s"
		include	"music.s"
		include	"click.s"
		include	"volume.s"
		include	"effects.s"
		include	"sounds.s"

		assert	*<=FREE+FREESIZE	; the added code fits
