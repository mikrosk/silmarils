; The original's set-up of a picture, $143c4-$146e9 (replaced by landscape.s):
; sines of the camera's angles, the corners of the visible part of the map in map
; units and in cells, and their projection. in: a2 = window, a3 = map record
; Labels and comments are added; x... = address in the original.

		org	$143c4
o_corners:
		movem.l	d0-d7/a0-a6,-(sp)
		move.w	108(a2),d0		; largest depth, a little more for the corners
		add.w	-1010(a3),d0
		add.w	-1010(a3),d0
		move.w	d0,148(a2)
		move.w	10(a2),-620(a3)		; copies of centre and camera in the map record
		move.w	12(a2),-618(a3)
		move.w	22(a2),-616(a3)
		move.w	24(a2),-614(a3)
		move.w	26(a2),-612(a3)
		move.w	52(a2),d6		; sines of pitch and yaw
		add.w	d6,d6
		move.w	56(a2),d7
		add.w	d7,d7
		lea	cosine_table,a0
		move.w	(a0,d6.w),-654(a3)
		move.w	(a0,d7.w),-650(a3)
		lea	sine_table,a0
		move.w	(a0,d6.w),-656(a3)
		move.w	(a0,d7.w),-652(a3)
		move.w	22(a2),-864(a3)
		move.w	24(a2),-862(a3)
		move.w	26(a2),-860(a3)
		move.w	106(a2),d0		; far left corner
		asr.w	#1,d0
		neg.w	d0
		sub.w	-1012(a3),d0
		sub.w	-1012(a3),d0
		move.w	108(a2),d1
		move.w	#0,d2
		bsr.w	o_corner
		move.w	d0,-894(a3)
		move.w	d1,-892(a3)
		move.w	d3,-930(a3)
		move.w	d4,-928(a3)
		move.w	106(a2),d0		; far right corner
		asr.w	#1,d0
		sub.w	-1012(a3),d0
		sub.w	-1012(a3),d0
		move.w	108(a2),d1
		move.w	#0,d2
		bsr.w	o_corner
		move.w	d0,-888(a3)
		move.w	d1,-886(a3)
		move.w	d3,-924(a3)
		move.w	d4,-922(a3)
		move.w	100(a2),d0		; near left corner
		asr.w	#1,d0
		neg.w	d0
		sub.w	-1012(a3),d0
		sub.w	-1012(a3),d0
		move.w	102(a2),d1
		move.w	#0,d2
		bsr.w	o_corner
		move.w	d0,-882(a3)
		move.w	d1,-880(a3)
		move.w	d3,-918(a3)
		move.w	d4,-916(a3)
		move.w	100(a2),d0		; near right corner
		asr.w	#1,d0
		sub.w	-1012(a3),d0
		sub.w	-1012(a3),d0
		move.w	102(a2),d1
		move.w	#0,d2
		bsr.w	o_corner
		move.w	d0,-876(a3)
		move.w	d1,-874(a3)
		move.w	d3,-912(a3)
		move.w	d4,-910(a3)
		clr.w	d0			; far middle
		sub.w	-1012(a3),d0
		move.w	108(a2),d1
		move.w	#0,d2
		bsr.w	o_corner
		move.w	d0,-870(a3)
		move.w	d1,-868(a3)
		move.w	d3,-906(a3)
		move.w	d4,-904(a3)
		clr.w	d0			; near middle
		sub.w	-1012(a3),d0
		move.w	102(a2),d1
		move.w	#0,d2
		bsr.w	o_corner
		move.w	d0,-858(a3)
		move.w	d1,-856(a3)
		move.w	d3,-900(a3)
		move.w	d4,-898(a3)
		move.w	-960(a3),d7		; their positions on the screen: far left
		move.w	-930(a3),d0
		move.w	-928(a3),d1
		asl.w	d7,d0
		asl.w	d7,d1
		clr.w	d2
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		sub.w	26(a2),d2
		bsr.w	$146ea
		move.l	d0,-816(a3)
		move.l	d1,-812(a3)
		move.l	d2,-808(a3)
		move.w	d3,-852(a3)
		move.w	d4,-850(a3)
		move.w	d5,-848(a3)
		move.w	-924(a3),d0		; far right
		move.w	-922(a3),d1
		asl.w	d7,d0
		asl.w	d7,d1
		clr.w	d2
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		sub.w	26(a2),d2
		bsr.w	$146ea
		move.l	d0,-804(a3)
		move.l	d1,-800(a3)
		move.l	d2,-796(a3)
		move.w	d3,-846(a3)
		move.w	d4,-844(a3)
		move.w	d5,-842(a3)
		move.w	-918(a3),d0		; near left
		move.w	-916(a3),d1
		asl.w	d7,d0
		asl.w	d7,d1
		clr.w	d2
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		sub.w	26(a2),d2
		bsr.w	$146ea
		move.l	d0,-792(a3)
		move.l	d1,-788(a3)
		move.l	d2,-784(a3)
		move.w	d3,-840(a3)
		move.w	d4,-838(a3)
		move.w	d5,-836(a3)
		move.w	-912(a3),d0		; near right
		move.w	-910(a3),d1
		asl.w	d7,d0
		asl.w	d7,d1
		clr.w	d2
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		sub.w	26(a2),d2
		bsr.w	$146ea
		move.l	d0,-780(a3)
		move.l	d1,-776(a3)
		move.l	d2,-772(a3)
		move.w	d3,-834(a3)
		move.w	d4,-832(a3)
		move.w	d5,-830(a3)
		move.w	-930(a3),d0		; far middle: horizon
		add.w	-924(a3),d0
		asl.w	d7,d0
		asr.w	#1,d0
		move.w	-928(a3),d1
		add.w	-922(a3),d1
		asl.w	d7,d1
		asr.w	#1,d1
		move.w	-870(a3),d0
		move.w	-868(a3),d1
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		move.w	#256,d2
		neg.w	d2
		bsr.w	$146ea
		move.l	d0,-768(a3)
		move.l	d1,-764(a3)
		move.l	d2,-760(a3)
		move.w	d3,-828(a3)
		move.w	d4,-826(a3)
		move.w	d5,-824(a3)
		move.w	-858(a3),d0		; near middle
		move.w	-856(a3),d1
		sub.w	22(a2),d0
		sub.w	24(a2),d1
		move.w	#256,d2
		neg.w	d2
		bsr.w	$146ea
		move.l	d0,-756(a3)
		move.l	d1,-752(a3)
		move.l	d2,-748(a3)
		move.w	d3,-822(a3)
		move.w	d4,-820(a3)
		move.w	d5,-818(a3)
		move.w	108(a2),d0		; the real largest depth
		sub.w	-1010(a3),d0
		move.w	d0,148(a2)
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; ---- d0, d1 = to the side, depth -> d0, d1 = map position, d3, d4 = cell
o_corner:
		movem.l	d6-d7/a0,-(sp)
		move.w	56(a2),d7
		add.w	d7,d7
		lea	cosine_table,a0
		move.w	(a0,d7.w),d3
		lea	sine_table,a0
		move.w	(a0,d7.w),d4
		move.w	d0,d5
		muls.w	d3,d5
		move.w	d1,d6
		muls.w	d4,d6
		sub.l	d6,d5
		muls.w	d4,d0
		muls.w	d3,d1
		add.l	d0,d1
		moveq	#9,d6
		move.l	d5,d0
		asr.l	d6,d0
		asr.l	d6,d1
		add.w	22(a2),d0
		add.w	24(a2),d1
		move.w	d0,d3
		move.w	d1,d4
		move.w	-960(a3),d6
		asr.w	d6,d3
		asr.w	d6,d4
		add.w	26(a2),d2
		ext.l	d2
		move.w	d2,d5
		movem.l	(sp)+,d6-d7/a0
		rts
