; Files are opened on every kind of drive.
;
; Before the original opens or creates a file, it calls BIOS Getbpb for the
; current drive until the result is not 0. That waits for a disk, but it never ends
; on a drive that has no BPB, as the drives of some emulators and file servers. The
; result is not used otherwise, so the program goes on with any.
;
; This file is independent of all others: without its line in start.s the original's
; behaviour is back.

		org	at_opendisk		; open a file: is there a disk?
; original:
;		beq.w	ask_open		; no: ask again
; new:
		nop
		nop

		org	at_createdisk		; create a file: is there a disk?
; original:
;		beq.w	ask_create		; no: ask again
; new:
		nop
		nop

		ADDED
