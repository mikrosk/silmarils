; The beginning of all programs. Every program has a source file with its name,
; which includes the addresses of its original (start.i or start040.i), this file
; and the parts.
;
; patch.py assembles these source files and copies every piece of code to its
; address in the original program. All addresses are offsets in the text segment
; (offset in the file = + $1c); their names are in start.i and start040.i. A
; patched place looks like this:
;
;		org	NAME			; what is done there
; original:
;		...				; the original's instructions
; new:
;		...				; the new ones, same length
;
; The folder original/ of a game has the longer routines of the original, to be
; read. Where a game has two programs, the addresses there are those of
; START040.PRG.
;
; Code without an original counterpart goes to the free area, two sound buffers
; of the original (7872 bytes, all zero); memory.s puts the buffers elsewhere.
; ADDED goes back there after a patched place.
;
; Rules for new code:
; - It is position independent. The relocation table of the program is not
;   extended, so an absolute address is possible only in a patched place, at
;   the position where the original has one, too.
; - Addresses in the text segment are made from the address of stinit:
;   lea stinit(pc),a0; adda.l #ADDRESS-stinit,a0.
; - Some parts begin with a table: four letters and the offsets of the part's
;   routines. The program does not use it; it is there to find the routines in
;   memory with a debugger or a test script.

		mc68000

ADDED		macro				; go on in the free area
		popsection
		pushsection
		endm

		org	FREE
		pushsection
