; The camera of the 3D view in START.PRG and START040.PRG: the script's own.
;
; landscape.s and sprites.s draw the view from a camera that can stand between
; two whole map units and whole degrees. They take it from five fields (x, y, z,
; pitch, yaw) at sm_vars + sm_fld, sm_size bytes apart, each with the value as a
; long with 16 fraction bits at its offset 2. A field whose value, rounded, is
; not what the window record of the view has is not used: then the window's whole
; value counts.
;
; In START060.PRG camera.s fills these fields for every picture, to show the
; movement between two steps of the script. Here nothing does: the five fields
; below hold a value that no window can have, so the view is always drawn from
; the place and the angles that the script has set, one picture per step, as the
; original does it.

sm_fld		equ	0
sm_size		equ	6

		ADDED
sm_vars:	dc.w	0			; x
		dc.l	$80000000
		dc.w	0			; y
		dc.l	$80000000
		dc.w	0			; z
		dc.l	$80000000
		dc.w	0			; pitch
		dc.l	$80000000
		dc.w	0			; yaw
		dc.l	$80000000
