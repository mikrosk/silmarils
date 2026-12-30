; START.PRG

		include	"start.i"
		include	"main.s"

		include	"memory.s"		; must be the first
		include	"quit.s"		; has short branches to exit_super and
						; timerb_off: near the start of FREE
		include	"films.s"
		include	"scroll.s"
		include	"vga.s"
		include	"supervidel.s"
		include	"filebuffer.s"
		include	"pointer.s"
		include	"flags.s"
		include	"mixer.s"		; the last with code: ends with its buffer
		include	"mirror.s"
		include	"mirror_ishar13.s"
		include	"codec.s"
		include	"protect.s"
		include	"debugger.s"
		include	"datadir.s"
		include	"music.s"
		include	"divide.s"
		include	"volume.s"
		include	"effects.s"
		include	"sounds.s"
		include	"scripts_ishar3.s"
		include	"pickup.s"
		include	"getbpb.s"

		assert	*<=FREE+FREESIZE	; the added code fits
