; Addresses in the original START.PRG, unpacked: offsets in the text segment (offset
; in the file that patch.py writes = + $1c).

BSSEND		equ	$11b78			; text + data + BSS
FREE		equ	$7496			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code

; ---- patched places
at_first	equ	$98ca			; memory.s: first instruction
at_mshrink	equ	$10aa
at_layout	equ	$1102			; start of screens and heap
at_laidout	equ	$1168			; screens and heap are set up
at_soundbuf	equ	$6892
at_soundclear	equ	$68d6
at_scroll	equ	$5f22			; scroll.s: second screen of the page scroller
at_keyboard	equ	$258a			; quit.s: keyboard interrupt
at_command	equ	$9a20			; interpreter: next script command
at_lastkey	equ	$184a
at_exit		equ	$120c
at_screen	equ	$16b0			; supervidel.s
at_filebuffer	equ	$1758			; filebuffer.s: the screens have changed places
at_mainloaded	equ	$f4b4			; protect.s: MAIN.FO is in memory
at_fileloaded	equ	$f62c			; another file is in memory
at_scriptloaded	equ	$fa92			; called after each file, does nothing
at_opendisk	equ	$2102			; getbpb.s: open a file, is there a disk?
at_createdisk	equ	$21c4			; create a file, the same
at_debugger	equ	$11a4			; debugger.s: flag set at the start
at_rate		equ	$66be			; mixer.s
at_mixmusic	equ	$6e44
at_mixeffects	equ	$6e84
at_vgamode	equ	$16a4			; vga.s: Setscreen has set the mode
at_codectable	equ	$6906			; codec.s
at_codecvalue	equ	$690e
at_codecadc	equ	$9368
at_flagread1	equ	$3b22			; mirror.s: fenclip0
at_flagread2	equ	$3b58			; fenclip2
at_flagread3	equ	$3d70			; cdestofen
at_flagread4	equ	$3eca			; acdestofen
at_flagread5	equ	$434a			; cdectofen
at_flagread6	equ	$445e			; acdectofen
at_flagread7	equ	$4798			; sdestofenin
at_flagread8	equ	$4922			; asdestofen
at_flagread9	equ	$4d16			; sdectofen
at_flagread10	equ	$4f18			; ndectofen
at_flagread11	equ	$504c			; andectofen
at_flagread12	equ	$54ac			; ndestofen
at_flagread13	equ	$566a			; andestofen
at_flagread14	equ	$aec6			; chsprit91
at_flagread15	equ	$af62			; deptopi1
at_flagread16	equ	$b714			; affidum7
at_flagread17	equ	$bbfc			; fenetre31
at_flagread18	equ	$bd7e			; fenback1
at_flagwrite1	equ	$a748			; callocta1
at_flagwrite2	equ	$abf4			; putmapin
at_flagwrite3	equ	$b782			; affidum9
at_flagwrite4	equ	$b7d0			; effdump
at_flagwrite5	equ	$b8dc			; effdump
at_flagwrite6	equ	$e114			; cboxf
at_address1	equ	$3a3a			; destofen
at_address2	equ	$af4c			; deptopi1
at_address3	equ	$b9da			; addlink
at_address4	equ	$bf62			; tstjoints
at_address5	equ	$c066			; calcfen
at_address6	equ	$f9be			; shrink12c
at_address7	equ	$f9e4			; shrink12d
at_moved1	equ	$f9d6			; shrink12c
at_moved2	equ	$f9f2			; shrink12d
at_scriptmod	equ	$e7a8			; divide.s: remainder in a script
at_scriptdiv	equ	$e7b6			; division in a script
at_notevolume	equ	$7480			; volume.s: start of a note, volume
at_effectstart	equ	$6760			; effects.s: an effect starts
at_effectmix1	equ	$7348			; mixing of an effect, first voice of a side
at_effectmix2	equ	$73ce			; the same, second voice

; ---- routines
exit_super	equ	$1242			; leave supervisor mode, Pterm0
timerb_off	equ	$1458			; Timer B off, vectors $70 and $120
heap_alloc	equ	$1cea			; the engine's allocator, d0 = size
ask_open	equ	$20ee			; BIOS Getbpb for the current drive
ask_create	equ	$21b0			; the same
keyboard_off	equ	$240c			; vector $118
key_matrix	equ	$259c
sound_off	equ	$66d2
mix_music	equ	$6e4a			; places to go on in the sound interrupt
mix_effects	equ	$6e8a
mix_done	equ	$6f9a
effect_end	equ	$744a
next_command	equ	$9a24
script_checked	equ	$fb52			; the loader goes on behind at_mainloaded
script_operand	equ	$e3d0			; d6 = d7, d7 = next value of a script

; ---- variables
script_volume	equ	$108c0			; byte: volume of an effect in the script
effect_volume	equ	$108f8			; byte: the same, for the voice
effect_flag	equ	$108f6
start_sp	equ	$a			; stack pointer at the start of the program
debugger	equ	$63			; byte: a debugger is there
malloc_start	equ	$26			; memory block of the game; written once, never read
screen_front	equ	$32			; visible screen, swapped with screen_back
screen_back	equ	$36			; screen that is drawn
unpack_buffer	equ	$42			; files are read to here before they are unpacked
modifiers	equ	$2c71			; Shift, Control, Alt as in Kbshift
last_key	equ	$2c72			; character of the last key
step_table	equ	$9356			; mixer: pointer, step per output sample for each period
rate_used	equ	$935a			; index of the rate the sound was set up with
volume_table	equ	$935c			; pointer, 64 rows of 256 bytes
zero_sample	equ	$9362			; four zero bytes
codec_values	equ	$9366			; 7 words for Soundcmd
sound_rate	equ	$93fe			; index of the output rate
music_voices	equ	$940a			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$948a			; the same
fx_used		equ	$9516			; bits of the effect voices in use
music_volume	equ	$951a			; 1-64
buffer_count	equ	$9520			; samples per sound buffer - 1
sound_buffer	equ	$9522			; pointer to the sound buffer to fill
disk_check	equ	$9534			; code of a disk check, never called
opcodes		equ	$95d0			; jump table of the script commands
heap_start	equ	$10778
heap_top	equ	$1077c			; end of the engine's heap
mirror_put	equ	$1081a			; byte: flag of the picture that is being put
mirror_new	equ	$10876			; byte: flag of the picture that is being shown

; ---- other values
mix_shift	equ	5			; mixer.s: a voice at full volume = sample * 16

; ---- music.s
at_nextfile	equ	$fa3e			; music.s: release of a file: search for the next one
at_nofile	equ	$fa6e			; no file behind it
music_stop	equ	$6cda			; routine: stops the music, changes no register
song	equ	$108d4			; long: the song that is played, a file in memory
files_end	equ	$107b6			; long: end of all loaded files

; ---- pointer.s
at_unpack	equ	$f65c			; pointer.s: a packed file is unpacked
copy_screen	equ	$10818			; byte: 1 = copy the visible screen to the hidden one
pointer_state	equ	$107e9			; byte: 1 = shown, 0 = to be removed, -1 = off
pointer_lock	equ	$107ea			; byte: -1 = free
pointer_late	equ	$107eb			; byte: to be removed from the hidden screen
pointer_old	equ	$107f0			; long: last position

; ---- datadir.s
at_debugged	equ	$11be			; datadir.s: behind the test for a debugger
at_getpath	equ	$11e2			; end of the start code: asks for drive and folder
set_path	equ	$228c			; routine: Dsetpath(a0)
