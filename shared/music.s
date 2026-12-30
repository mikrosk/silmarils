; No music from memory that is released.
;
; A song is a loaded file like all others. When a file is released, the files behind
; it are moved down in memory. The scripts stop the music before they release its
; song, with one exception: when a script is broken off (ESC) in the moment in which
; another one starts the music, the song is released while it plays. The player then
; reads whatever is moved to its address: noise, or addresses outside the memory and
; a bus error in the sound interrupt.
;
; So: if the song lies at or above the start of the released file, the game's own
; routine stops the music. It does nothing if no music is on.
;
; No added code: the original looks for the start of the file behind the released one
; (d1, the lowest address above a0) with an impossible address to begin with and
; puts the end of all files there afterwards if it is still the same. Beginning with
; the end of all files gives the same result, and the place of the second step is
; free. The variables are addressed relative to the program counter because there is
; only one relocation entry, which the call needs.

		org	at_nextfile		; a0 = released file, d0 = its index * 4
; original:
;		move.l	#$fffffff,d1
; new:
		move.l	files_end(pc),d1
		nop

		org	at_nofile		; d1 = start of the file behind it
; original:
;		cmp.l	#$fffffff,d1		; is there none?
;		bne.w	*+10
;		move.l	files_end,d1
; new:
		cmpa.l	song(pc),a0
		bhi.s	*+12			; the song is below it
		nop
		nop
		jsr	music_stop		; changes no register

		ADDED
