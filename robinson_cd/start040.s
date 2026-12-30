; START040.PRG, the program for the 68040 and 68060

		include	"start040.i"
		include	"main.s"

		include	"memory.s"		; must be the first
		include	"c2p.s"
		include	"quit.s"		; has short branches to exit_super and
						; timerb_off: near the start of FREE
		include	"supervidel.s"
		include	"films.s"
		include	"filmstop.s"
		include	"steps.s"
		include	"sprites.s"
		include	"landscape.s"
		include	"flat.s"
		include	"textured.s"
		include	"mixer.s"		; the last with code: ends with its buffer
		include	"folder.s"
		include	"vga.s"
		include	"codec.s"
		include	"debugger.s"
		include	"datadir.s"
		include	"diskspeed.s"
		include	"divide.s"
		include	"music.s"
		include	"click.s"
		include	"scripts.s"
		include	"volume.s"
		include	"effects.s"
		include	"sounds.s"

		assert	*<=FREE+FREESIZE	; the added code fits
