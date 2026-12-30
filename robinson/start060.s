; START060.PRG: START.PRG with pictures of the 3D view between the steps of the scripts

		include	"start.i"
		include	"main.s"
		include	"branches.s"

		include	"memory.s"		; must be the first
		include	"vga.s"			; these two have branches to or from the
		include	"films.s"		; beginning of the program: near the start of
						; the free area
		include	"quit.s"
		include	"c2p.s"
		include	"scroll.s"
		include	"supervidel.s"
		include	"filebuffer.s"
		include	"pointer.s"
		include	"protect.s"
		include	"debugger.s"
		include	"datadir.s"
		include	"music.s"
		include	"getbpb.s"
		include	"camera.s"
		include	"sprites.s"
		include	"landscape.s"
		include	"flat.s"
		include	"click.s"
		include	"filmclick.s"
		include	"divide.s"
		include	"volume.s"
		include	"effects.s"
		include	"scripts.s"
		include	"sounds.s"
		include	"mixer.s"		; the last with code: ends with its buffer
		include	"mirror.s"
		include	"mirror_game.s"
		include	"codec.s"

		assert	*<=FREE+FREESIZE	; the added code fits
