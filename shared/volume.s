; Music as loud as the game means it, against the sound effects.
;
; The scripts set the volume of the music, 0 to 127; the engine makes 1 to 64 of
; it. The volume of each note is multiplied by that and divided by 64. Before that
; the original halves the volume of the music a second time, so all notes play at
; half their level, 6 dB too quiet. The DOS versions of the games halve it once.
;
; There are two places where the volume of a note is calculated: this one belongs to
; the original's mixer, which plays below a 68040. mixer.s, which takes over from a
; 68040 on, has its own (at hqmusic), without the second halving.
;
; Now a voice of the music can reach the volume of an effect, 64 at most. Both mixers
; are made for that: four voices per side fit into 16 bits.

; d1 = volume of the music (0-64), d2 = volume of the note (0-64)
		org	at_notevolume		; volume of a note in the original's mixer
; original:
;		addq.w	#1,d1
;		lsr.w	#1,d1
; new:
		nop
		nop

		ADDED
