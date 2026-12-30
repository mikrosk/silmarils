; Sound set-up: the values for the codec.
;
; The original sets the codec with Soundcmd(6, x) to Soundcmd(0, x) in a loop
; and reads the seven values through a0. XBIOS does not preserve a0, so all
; values after the first come from wherever a0 points after the trap:
; - TOS 4.04 leaves a0 on its own code. The values are $302f: attenuation 3 dB,
;   adder input ADC + matrix. The sound is there, but 3 dB too low.
; - FreeMiNT returns the address of its process structure. The values are the
;   upper word of a kernel address: up to 22.5 dB attenuation, and no input from
;   the matrix at the adder if bit 1 is clear, which is silence.
; TOS and FreeMiNT preserve a3; the loop uses that.
;
; The table has attenuation 0, gain $80, adder input ADC + matrix, and for the ADC
; input the microphone (0). That becomes 3, the PSG, as after a reset.
;
; The gain is the one of the ADC input, so it belongs to the PSG only; the samples
; do not pass it. In the original under TOS it is $20 (bits 4 to 7 of $302f). With
; $80 the sounds of the PSG would be four times as loud, louder than all others.

		org	at_codectable		; codec: pointer to the values
; original:
;		lea	codec_values,a0
; new:
		lea	codec_values,a3

		org	at_codecvalue		; codec: next value for Soundcmd
; original:
;		move.w	(a0)+,-(sp)
; new:
		move.w	(a3)+,-(sp)

		org	at_codecadc		; codec: ADC input
; original:
;		dc.w	0			; microphone
; new:
		dc.w	3			; PSG

		org	at_codecadc+4		; codec: gain left, right
; original:
;		dc.w	$80,$80
; new:
		dc.w	$20,$20

		ADDED
