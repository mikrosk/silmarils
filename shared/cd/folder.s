; All files in the folder the program is started from.
;
; The original was made for a CD in the drive. At the start it creates a folder
; for saved games and settings on drive C and changes to the folder of the CD on
; the current drive; start.i and start040.i have both names. Saved games and
; settings are written to the folder on drive C; every file that is opened is
; looked for there first, then in the current folder.
;
; Here the program stays in the current folder, reads and writes everything there
; and creates no folder. The desktop makes the program's folder the current one.
;
; The original copies the name of a file behind the path of the folder on drive C
; (save_name) and gives the whole to GEMDOS. The patched places give it the copy
; of the name only (file_name).

		org	at_folders		; start: folders for saves and data
; original:
;		pea	save_name		; Dcreate(folder on drive C)
;						; ... Dsetpath(folder of the CD); both
;						; results are ignored
; new:
		jmp	speed_test		; what follows the two calls

		org	at_open			; open a file for reading: first try
; original:
;		pea	save_name
; new:
		pea	file_name

		org	at_opened		; there is no second one
; original:
;		bpl.s	open_done		; (else: Fopen of the name alone)
; new:
		bra.s	open_done		; d0 = handle or error

		org	at_exists		; does a file exist: not in this folder
; original:
;		movem.l	a0-a1,-(sp)		; (now Fopen in the folder on drive C)
; new:
		bra.s	exists_done		; N set, Z clear = no
		nop

		org	at_create		; create a file
; original:
;		pea	save_name
; new:
		pea	file_name

		org	at_delete		; delete a file
; original:
;		pea	save_name
; new:
		pea	file_name

		ADDED
