; Smooth camera: pictures between the steps of the game's scripts.
;
; The scripts move the camera in steps, usually 8 vertical blanks (VBLs) apart:
; walking 32 or 64 units, turning 3 to 9 degrees, looking up and down 3 degrees.
; The engine draws the view once after each step, however fast the machine is.
; These routines let it draw positions between two steps while there is time for
; more than one picture per step.
;
; Time plan. All times are VBL counts. A pass of the main loop starts at a VBL,
; and its picture is seen at a later VBL. The script of the followed process
; makes a step and then waits (walking: 7 VBLs), so its next step cannot be known
; before one period (8 VBLs) after this one. The shown value therefore moves
; along a line that ends at the script's value one period after the picture of
; the pass in which the step was made: the step that follows is known in time,
; and the speed is the same from step to step. When the step was made is taken
; from the process (the time it waits until, minus the time it waits), because
; the pass that sees the step can be some VBLs late.
; Every picture gets the point of that line that belongs to the VBL at which it
; will be seen: start of the pass + plan. The plan is the second largest of the
; times that the last four pictures took: one slow picture does not change it, a
; view whose pictures take 2 and 3 VBLs in turn is shown at 3, and a lasting
; change is followed after two pictures. A picture of a movement that is ready
; sooner is held back until its VBL (smooth_flip); one that is ready later is
; seen late, and the lines in progress move by the difference. The line of a new
; step ends at the earliest one period less one VBL after the line before it:
; what was lost is caught up by one VBL per step, not at once.
; From MAXCOST VBLs per picture on the time is not enough for more than one
; picture per step, and additional pictures would delay the scripts' steps: then a
; shown value stays for a step. It is still a point of the same line, so nothing
; jumps when the picture time passes that limit.
; No interrupt level is changed.
;
; Shown at once, without intermediate positions, are
; - a new or different window,
; - the first pass after more than PAUSE VBLs without one (film, map, menu,
;   loading),
; - changes larger than sm_lim (teleports, scripted cuts),
; - everything before two pictures have been measured.
;
; Time of the scripts. They run once per pass of the main loop, and some count
; passes as time (the game's clock does). A picture that takes several VBLs costs
; them passes. For the engine's own pictures that stays as it is; for the
; additional ones the passes are made up for (smooth_pass, smooth_time3/0). Code
; that needs the real time has to read time_clock itself.
;
; Shown values have 16 fraction bits. The window record takes whole units and
; degrees; sprites.s and landscape.s use the fractions from sm_vars.
;
; Window record (a2): 0 bit 7 = draw, 1 bit 1 = 3D window, 22 x, 24 y, 26 z,
; 42-46 scroll speed, 52 pitch, 54 roll, 56 yaw, 64, 66 scene, 132 what follows a
; process.

TRACK		equ	follow_process
RENDER		equ	draw_windows
DRAW3D		equ	draw_view
TWO		equ	two_screens		; byte, <> 0 = two screens, shown in turn
VBLCOUNT	equ	time_clock		; long, counted by the game's VBL routine
DRAWNONCE	equ	drawn_once		; byte, 0 = nothing drawn since the 3D view was set up
BLOCKS		equ	program_blocks		; long, table of the program blocks
STEP		equ	8			; VBLs between two steps of the hero
MAXCOST		equ	5			; VBLs per picture from which no additional pictures are drawn
PAUSE		equ	2*STEP			; VBLs without a pass after which nothing is interpolated
LONGEST		equ	15			; the longest picture time that is told from longer ones
NF		equ	5

; ---- patched places

		org	at_drawall		; main loop: draw
; original:
;		bsr.w	draw_windows
; new:
		bsr.w	smooth_pass

		org	at_passtime		; scheduler of the scripts: time
; original:
;		movea.l	time_clock,a3
; new:
		jsr	smooth_time3

		org	at_waittime		; script command "wait": time
; original:
;		movea.l	time_clock,a0
; new:
		jsr	smooth_time0

		org	at_windowstart		; drawing, start of a window
; original:
;		bsr.w	follow_process		; camera follows a process
; new:
		bsr.w	smooth_begin

		org	at_windowend		; drawing, end of a window
; original:
;		bclr	#7,(a2)			; is drawn
; new:
		bra.w	smooth_end

		org	at_swap			; drawing: all windows are drawn; next, the screens are swapped
; original:
;		tst.b	two_screens		; if there are two
; new:
		jsr	smooth_flip

		org	at_pointer		; mouse: what is under the pointer
; original:
;		jsr	draw_view		; draw the view, without output
; new:
		jsr	smooth_pick

		ADDED

		dc.b	"SMO1"			; table of the routines, see main.s
		dc.w	smooth_begin		; (the others follow in the order of this file)

; Called from at_windowstart at the start of a window, for windows whose camera follows a
; process. Calls the replaced routine, which copies the position of the process
; into the window record, then puts the position to be shown into the record and
; sets or clears its "draw" bit. The engine does the rest as always: objects,
; view, windows on top, page flip, mouse pointer.
; in:  a2 = window record
; out: no register changed; until smooth_end the record holds shown values
smooth_begin:	movem.l	d0-d7/a0-a6,-(sp)
		lea	sm_vars(pc),a5
		move.b	(a2),d5			; d5 bit 7 = draw; here: another part wants it
		move.w	54(a2),d4
		bsr.w	TRACK
		btst	#1,1(a2)
		beq.w	.ret
		move.b	(a2),d2			; the same bit after TRACK: set when the camera moved
		cmp.w	54(a2),d4
		beq.s	.roll
		st	d5			; roll is not interpolated: draw
.roll:		moveq	#0,d3
		move.b	d5,d3
		add.w	d3,d3			; bit 8 = draw
		clr.b	d3
		bsr.w	sm_clock
		move.l	(a0),d7			; d7 = now
		move.l	d7,d6
		sub.l	sm_last(a5),d6		; d6 = VBLs since the previous pass
		move.l	d7,sm_last(a5)
; d3 bits 0-7 <> 0: show the script's values at once; bit 8: the engine would draw, too
		cmpa.l	sm_win(a5),a2
		bne.s	.snap
		moveq	#PAUSE,d0
		cmp.l	d0,d6
		bhi.s	.snap
		tst.w	sm_plan(a5)		; (0 = not measured yet)
		beq.s	.snap
		lea	stinit(pc),a0
		adda.l	#DRAWNONCE-stinit,a0
		tst.b	(a0)
		beq.s	.snap
		move.w	42(a2),d0
		or.w	44(a2),d0
		or.w	46(a2),d0
		beq.s	.steps
.snap:		move.w	#$101,d3
		or.b	d2,d5			; draw as the engine would
.steps:		move.l	a2,sm_win(a5)

; A step that is seen now was made when the script of the followed process ran
; last, if that was since the previous pass; its next step comes one period later.
		move.w	d7,d4			; d4 = time of the step
		movea.w	#STEP,a4		; a4 = time to the next one
		move.w	96(a2),d0
		bmi.s	.times
		bsr.w	sm_blocks
		move.l	(a0,d0.w),d0
		beq.s	.times
		movea.l	d0,a0
		move.w	-58(a0),d1		; the time its script waits
		cmpi.w	#2*STEP,d1
		bhs.s	.times
		move.w	-60(a0),d0		; the time until which it waits (low word)
		sub.w	d1,d0			; when it ran
		move.w	d7,d2
		sub.w	d0,d2
		cmp.w	d6,d2
		bhi.s	.times
		move.w	d0,d4
		addq.w	#1,d1
		movea.w	d1,a4
.times:		move.w	sm_plan(a5),d0
		add.w	d0,d4			; when the picture of the pass of the step is seen
		add.w	d7,d0
		move.w	d0,sm_show(a5)		; when the picture of this pass will be seen
		movea.w	d0,a1

; new script values?
		lea	sm_offs(pc),a0
		lea	sm_fld(a5),a3
		moveq	#NF-1,d6
.new:		move.w	sm_slip(a5),d0		; the last picture was seen later than planned:
		add.w	d0,sm_from(a3)		; so is all that follows
		add.w	d0,sm_endt(a3)
		move.w	(a0)+,d0
		move.w	(a2,d0.w),d1
		move.w	sm_tgt(a3),d0
		cmp.w	d0,d1
		beq.s	.same
		move.w	d1,sm_tgt(a3)
		bset	#8,d3
		or.b	sm_stay(a5),d3		; the view has waited before a ridge: the step's place at once
		swap	d0
		clr.w	d0
		cmp.l	sm_cur(a3),d0
		bne.s	.going
		move.w	d7,sm_from(a3)		; it was at rest: the movement begins now
		bra.s	.nominal
.going:		move.w	sm_endt(a3),d0		; in motion: not sooner than one period less one VBL
		subq.w	#1,d0			; after the end of the line before
		sub.w	d4,d0
		bgt.s	.later
.nominal:	moveq	#0,d0
.later:		add.w	d4,d0
		add.w	a4,d0
		move.w	d0,sm_endt(a3)		; the line ends one period after the picture of the step
		bsr.w	sm_way
		tst.l	d2
		bpl.s	.pos
		neg.l	d2
.pos:		swap	d2
		cmp.w	sm_lim-sm_offs-2(a0),d2
		bls.s	.same
		st	d3
.same:		lea	sm_size(a3),a3
		dbf	d6,.new
		clr.w	sm_slip(a5)
		moveq	#1,d7			; d7 = the least age of a shown value before another one is shown:
		cmpi.w	#MAXCOST,sm_plan(a5)
		blo.s	.dense
		moveq	#STEP,d7		; slow pictures: one per step
.dense:

; values to show in this pass
		lea	sm_offs(pc),a0
		lea	sm_fld(a5),a3
		moveq	#NF-1,d6
.show:		move.w	sm_tgt(a3),d1
		swap	d1
		clr.w	d1
		cmp.l	sm_cur(a3),d1
		beq.s	.new_d1
		tst.b	d3
		bne.s	.set
		st	sm_hold(a5)		; a picture of a movement: seen at its planned time
		move.w	a1,d4
		move.w	sm_endt(a3),d0
		sub.w	d4,d0			; (the counts wrap: the sign of the difference counts, not ble)
		beq.s	.set
		bmi.s	.set
		sub.w	sm_from(a3),d4		; time since the shown value
		cmp.w	d7,d4
		blt.s	.stay
		add.w	d4,d0			; and up to the end of the step
		bsr.w	sm_way
		ext.l	d4
		ext.l	d0
		mc68020
		muls.l	d4,d2			; (< 131 << 16) * (< 2 * STEP + 2 * LONGEST)
		divs.l	d0,d2
		mc68000
		move.l	sm_cur(a3),d1
		add.l	d1,d2
		cmp.l	d1,d2
		beq.s	.part			; not moved
		st	d5
.part:		move.l	d2,d1
		bra.s	.new_d1
.stay:		move.l	sm_cur(a3),d1
		bra.s	.new_d1
.set:		st	d5
.new_d1:	move.l	d1,sm_new(a3)
		lea	sm_size(a3),a3
		dbf	d6,.show

		lea	sm_fld(a5),a3
		move.l	sm_cur(a3),-(sp)
		move.l	sm_size+sm_cur(a3),-(sp)
		move.l	2*sm_size+sm_cur(a3),-(sp)
		moveq	#NF-1,d6
.put:		tst.b	d5
		bpl.s	.keep			; no picture: nothing moves
		move.l	sm_new(a3),sm_cur(a3)
		move.w	a1,sm_from(a3)
.keep:		tst.w	d6
		bne.s	.in
		move.w	sm_cur(a3),d1		; yaw between two steps: inside the sine table,
		cmp.w	sm_tgt(a3),d1
		beq.s	.in
		ext.l	d1
		divs.w	#360,d1			; -359 to 359
		swap	d1
		move.w	d1,sm_cur(a3)
.in:		bsr.w	sm_whole
		move.w	(a0)+,d0
		move.w	d1,(a2,d0.w)
		lea	sm_size(a3),a3
		dbf	d6,.put

; A position between two of the script's can be inside a ridge that the step
; passes over: stay where the view is then. The next step of the script ends
; that (.new): its place is shown at once.
		sf	sm_stay(a5)
		tst.b	d3
		bne.s	.above
		lea	sm_fld(a5),a3
		movem.w	22(a2),d0-d2
		cmp.w	sm_tgt(a3),d0
		bne.s	.between
		cmp.w	sm_size+sm_tgt(a3),d1
		bne.s	.between
		cmp.w	2*sm_size+sm_tgt(a3),d2
		beq.s	.above
.between:	bsr.s	sm_ground
		cmp.w	d2,d0
		blt.s	.above
		st	sm_stay(a5)
		lea	2*sm_size(a3),a3
		lea	28(a2),a0
		movea.l	sp,a1			; the last shown z, y, x
		moveq	#2,d6
.last:		move.l	(a1)+,sm_cur(a3)
		bsr.s	sm_whole
		move.w	d1,-(a0)
		lea	-sm_size(a3),a3
		dbf	d6,.last
.above:		lea	12(sp),sp
		st	sm_on(a5)
		bclr	#7,(a2)			; the picture on the screen is still right
		tst.b	d5
		bmi.s	.draw
		sf	sm_hold(a5)
		bra.s	.ret
.draw:		bset	#7,(a2)
		bset	#0,sm_hold(a5)		; for smooth_flip: the view is drawn
		btst	#8,d3
		bne.s	.ret
		st	sm_more(a5)
.ret:		movem.l	(sp)+,d0-d7/a0-a6
		rts

; a0 = table of the program blocks
sm_blocks:	lea	stinit(pc),a0
		adda.l	#BLOCKS-stinit,a0
		movea.l	(a0),a0
		rts

; d1.w = shown value of field a3 in whole units, rounded to nearest
sm_whole:	move.l	sm_cur(a3),d1
		addi.l	#$8000,d1
		swap	d1
		rts

; d0.w = height of the ground at x = d0.w, y = d1.w of the map of window a2,
; -1 outside the map; d1, d4, d6, a0, a1 changed
sm_ground:	bsr.s	sm_blocks
		move.w	64(a2),d4
		movea.l	(a0,d4.w),a1
		adda.w	66(a2),a1		; the scene
		movea.l	a1,a0			; its map follows, or a pointer to it
		tst.b	-1(a1)
		bpl.s	.map
		movea.l	(a1),a0
		movea.l	(a0),a0
.map:		move.w	-960(a1),d6		; cell size
		asr.w	d6,d0
		asr.w	d6,d1
		cmp.w	-660(a1),d0		; number of cells - 1
		bhi.s	.out
		cmp.w	-658(a1),d1
		bhi.s	.out
		mulu	-964(a1),d0		; bytes per x
		adda.l	d0,a0
		add.w	d1,d1
		moveq	#0,d0
		move.b	1(a0,d1.w),d0		; type.b, height.b
		rts
.out:		moveq	#-1,d0
		rts

; d2.l = way from the shown to the script's value, 16 fraction bits; a3 =
; field, d6 = 0: yaw, an angle in degrees: the shorter way round, sm_cur is
; moved by full circles so that it lies next to the target.
sm_way:		move.w	sm_tgt(a3),d2
		swap	d2
		clr.w	d2
		sub.l	sm_cur(a3),d2
		tst.w	d6
		bne.s	.ok
.high:		cmpi.l	#180<<16,d2
		ble.s	.low
		addi.w	#360,sm_cur(a3)
		subi.l	#360<<16,d2
		bra.s	.high
.low:		cmpi.l	#-(180<<16),d2
		bge.s	.ok
		subi.w	#360,sm_cur(a3)
		addi.l	#360<<16,d2
		bra.s	.low
.ok:		rts

; Entered from at_windowend at the end of a window: puts the script's position back into
; the record, so that scripts never see an interpolated value.
; in:  a2 = window record, sp = saved registers of the engine's routine, which
;      ends here
smooth_end:	lea	sm_vars(pc),a5
		tst.b	sm_on(a5)
		beq.s	.off
		sf	sm_on(a5)
		lea	sm_offs(pc),a0
		lea	sm_fld(a5),a3
		moveq	#NF-1,d6
.put:		move.w	(a0)+,d0
		move.w	sm_tgt(a3),(a2,d0.w)
		lea	sm_size(a3),a3
		dbf	d6,.put
.off:		bclr	#7,(a2)			; the replaced instructions
		movem.l	(sp)+,d0-d7/a0-a6
		rts

; Called from at_pointer, which finds out what is under the mouse pointer by running
; the drawing routine: uses the position of the picture on the screen.
; in:  a2 = window record
; out: no register changed
smooth_pick:	movem.l	d0-d7/a0-a6,-(sp)
		lea	sm_vars(pc),a5
		tst.b	132(a2)			; same condition as for smooth_begin
		beq.s	.plain
		cmpa.l	sm_win(a5),a2
		bne.s	.plain
		lea	sm_offs(pc),a0
		lea	sm_fld(a5),a3
		moveq	#NF-1,d6
.in:		move.w	(a0)+,d0
		move.w	(a2,d0.w),-(sp)
		bsr.w	sm_whole
		move.w	d1,(a2,d0.w)
		lea	sm_size(a3),a3
		dbf	d6,.in
		mc68020
		bsr.l	DRAW3D			; changes no registers
		moveq	#NF-1,d6
.out:		move.w	-(a0),d0
		move.w	(sp)+,(a2,d0.w)
		dbf	d6,.out
		bra.s	.done
.plain:		bsr.l	DRAW3D
		mc68000
.done:		movem.l	(sp)+,d0-d7/a0-a6
		rts

; Called from at_drawall, once per pass of the main loop. After an additional picture it
; returns at once for as many passes as were lost, so that the scripts catch up
; before the next one.
; out: no register changed
smooth_pass:	movem.l	d0-d1/a0/a5,-(sp)
		lea	sm_vars(pc),a5
		tst.w	sm_lost(a5)
		beq.s	.render
		subq.w	#1,sm_lost(a5)
		bra.s	.ret
.render:	clr.w	sm_more(a5)		; and sm_hold
		bsr.w	RENDER			; changes d0
		bsr.s	sm_clock
		move.l	(a0),d0
		move.l	d0,d1
		sub.l	sm_prev(a5),d1
		move.l	d0,sm_prev(a5)
		tst.b	sm_more(a5)
		beq.s	.ret
		subq.l	#1,d1			; passes that would have fitted in
		cmpi.l	#STEP-1,d1		; (more: something else took the time)
		bhi.s	.ret
		move.w	d1,sm_lost(a5)
.ret:		movem.l	(sp)+,d0-d1/a0/a5
		rts

; a0 = address of the VBL count
sm_clock:	lea	stinit(pc),a0
		adda.l	#VBLCOUNT-stinit,a0
		rts

; Called from at_swap when the windows are drawn, before the engine swaps the
; screens for the next VBL. A picture of a movement waits here for the VBL before
; the one it was calculated for. Measures how many VBLs the picture took and
; makes the plan for the next ones: the second largest of the last four.
; out: flags of the replaced instruction, no register changed
smooth_flip:	movem.l	d0-d4/a0/a5,-(sp)
		lea	sm_vars(pc),a5
		bsr.s	sm_clock
		move.w	2(a0),d1
		addq.w	#1,d1
		sub.w	sm_last+2(a5),d1	; d1 = VBLs from the start of the pass until it can be seen
		move.b	sm_hold(a5),d0
		beq.s	.flip			; the view was not drawn
		bpl.s	.cost
.wait:		move.w	sm_show(a5),d0
		sub.w	2(a0),d0
		subq.w	#2,d0			; >= 0: the VBL before the planned one has not come
		cmpi.w	#LONGEST+1,d0		; (the plan is not larger than LONGEST)
		blo.s	.wait
.cost:		move.w	d1,d0
		sub.w	sm_plan(a5),d0
		ble.s	.intime
		move.w	d0,sm_slip(a5)		; seen later than planned, by so much
.intime:	moveq	#LONGEST,d0
		cmp.w	d0,d1
		bls.s	.took
		move.w	d0,d1
.took:		move.w	sm_hist(a5),d0		; the times of the last four pictures, 4 bits each
		lsl.w	#4,d0
		or.w	d1,d0
		move.w	d0,sm_hist(a5)
		moveq	#0,d1			; d1 = the largest,
		moveq	#0,d2			; d2 = the second largest of them
		moveq	#3,d4
.four:		moveq	#15,d3
		and.w	d0,d3
		lsr.w	#4,d0
		cmp.w	d1,d3
		bls.s	.small
		exg	d1,d3
.small:		cmp.w	d2,d3
		bls.s	.next
		move.w	d3,d2
.next:		dbf	d4,.four
		move.w	d2,sm_plan(a5)
.flip:		movem.l	(sp)+,d0-d4/a0/a5
		mc68020
		tst.b	(TWO.l,pc)		; the replaced instruction
		mc68000
		rts

; called from at_passtime and at_waittime in the scheduler of the scripts: the VBL count that
; a pass which is made up for would have seen: count - sm_lost
; out: a3 or a0
		mc68020
smooth_time3:	movea.l	(VBLCOUNT.l,pc),a3
		suba.w	sm_vars+sm_lost(pc),a3
		rts
smooth_time0:	movea.l	(VBLCOUNT.l,pc),a0
		suba.w	sm_vars+sm_lost(pc),a0
		rts
		mc68000

sm_offs:	dc.w	22,24,26,52,56		; fields of the window record; yaw must be the last
sm_lim:		dc.w	130,130,130,40,30	; largest change that is interpolated

sm_tgt		equ	0			; the script's value
sm_cur		equ	2			; the shown value, 16 fraction bits
sm_hist		equ	sm_fld+6		; (in the free word of the first field:) picture times, see smooth_flip
sm_endt		equ	8			; the VBL at which the shown value arrives
sm_new		equ	10			; the next shown value
sm_from		equ	14			; the VBL that sm_cur belongs to
sm_size		equ	16

sm_win		equ	0			; window the values belong to
sm_last		equ	4			; VBL count at the start of the last pass
sm_plan		equ	8			; VBLs from the start of a pass until its picture is seen
sm_stay		equ	10			; the view waits before a ridge
sm_on		equ	11			; the record holds shown values
sm_slip		equ	12			; VBLs that the last picture was late
sm_lost		equ	14			; passes of the scripts still to be made up for
sm_prev		equ	16			; end of the previous render pass
sm_more		equ	20			; an additional picture was drawn
sm_hold		equ	21			; this pass: <> 0 the view is drawn, < 0 and seen at sm_show
sm_fld		equ	22
sm_show		equ	sm_fld+NF*sm_size	; the VBL at which the picture of this pass is seen
sm_vars:	dcb.b	sm_show+2,0
