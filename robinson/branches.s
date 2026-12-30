; Two routines that are too far away for a branch from the free area.
;
; exit_super and timerb_off are used by files that are the same in the patches of
; other games, with branches of 16 bits. Here the free area begins 12 bytes too far
; behind them. The branches lead to these two, which are nearer. They lie in the
; original's c2p routine: c2p.s has a jump at its beginning, so the rest is free.

		org	at_c2p+6
; original:
;		swap	d7
;		move.w	c2p_width,d6
; new:
exit_super:	bra.w	exit_routine
timerb_off:	bra.w	timerb_routine

		ADDED
