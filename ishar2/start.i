; Addresses in the original START.PRG, unpacked: offsets in the text segment (offset
; in the file that patch.py writes = + $1c).

BSSEND		equ	$1201c			; text + data + BSS
FREE		equ	$7cd8			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code

; ---- patched places
at_first	equ	$a10e			; memory.s: first instruction
at_mshrink	equ	$18ba
at_layout	equ	$1912			; start of screens and heap
at_laidout	equ	$1984			; screens and heap are set up
at_soundbuf	equ	$70be
at_soundclear	equ	$7102
at_scroll	equ	$674e			; scroll.s: second screen of the page scroller
at_keyboard	equ	$2db6			; quit.s: keyboard interrupt
at_command	equ	$a264			; interpreter: next script command
at_lastkey	equ	$2076
at_exit		equ	$1a28
at_screen	equ	$1edc			; supervidel.s
at_filebuffer	equ	$1f84			; filebuffer.s: the screens have changed places
at_loadcommand	equ	$aafa			; protect.s: script command $45, load a file
at_unusedcommand	equ	$ad82			; handler of a command that no table refers to
at_opendisk	equ	$292e			; getbpb.s: open a file, is there a disk?
at_createdisk	equ	$29f0			; create a file, the same
at_debugger	equ	$19c0			; debugger.s: flag set at the start
at_rate		equ	$6eea			; mixer.s
at_mixmusic	equ	$7670
at_mixeffects	equ	$76b0
at_vgamode	equ	$1ed0			; vga.s: Setscreen has set the mode
at_codectable	equ	$7132			; codec.s
at_codecvalue	equ	$713a
at_codecadc	equ	$9baa
at_flagread1	equ	$434e			; mirror.s: fenclip0
at_flagread2	equ	$4384			; fenclip2
at_flagread3	equ	$459c			; cdestofen
at_flagread4	equ	$46f6			; acdestofen
at_flagread5	equ	$4b76			; cdectofen
at_flagread6	equ	$4c8a			; acdectofen
at_flagread7	equ	$4fc4			; sdestofenin
at_flagread8	equ	$514e			; asdestofen
at_flagread9	equ	$5542			; sdectofen
at_flagread10	equ	$5744			; ndectofen
at_flagread11	equ	$5878			; andectofen
at_flagread12	equ	$5cd8			; ndestofen
at_flagread13	equ	$5e96			; andestofen
at_flagread14	equ	$b616			; chsprit91
at_flagread15	equ	$b6b2			; deptopi1
at_flagread16	equ	$be5e			; affidum7
at_flagread17	equ	$c1fe			; fenetre6
at_flagwrite1	equ	$af8c			; callocta1
at_flagwrite2	equ	$b344			; putmapin
at_flagwrite3	equ	$becc			; affidum9
at_flagwrite4	equ	$bf1a			; effdump
at_flagwrite5	equ	$bfe6			; effdump
at_flagwrite6	equ	$e5a2			; cboxf
at_address1	equ	$4266			; destofen
at_address2	equ	$b69c			; deptopi1
at_address3	equ	$c0a4			; addlink
at_address4	equ	$c422			; tstjoints
at_address5	equ	$c526			; calcfen
at_address6	equ	$fe70			; shrink12c
at_address7	equ	$fe8c			; shrink12d
at_moved1	equ	$fe7e			; shrink12c
at_moved2	equ	$fe9a			; shrink12d
at_scriptmod	equ	$ec36			; divide.s: remainder in a script
at_scriptdiv	equ	$ec44			; division in a script
at_notevolume	equ	$7cc2			; volume.s: start of a note, volume
at_effectstart	equ	$6f8c			; effects.s: an effect starts
at_effectmix1	equ	$7b74			; mixing of an effect, first voice of a side
at_effectmix2	equ	$7bfa			; the same, second voice
at_scriptclose	equ	$fada			; scripts.s: a script is loaded, its file is closed
at_scriptloaded	equ	$ff3a			; called after each script is loaded, does nothing

; ---- routines
exit_super	equ	$1a5e			; leave supervisor mode, Pterm0
timerb_off	equ	$1c74			; Timer B off, vectors $70 and $120
heap_alloc	equ	$2516			; the engine's allocator, d0 = size
ask_open	equ	$291a			; BIOS Getbpb for the current drive
ask_create	equ	$29dc			; the same
keyboard_off	equ	$2c38			; vector $118
key_matrix	equ	$2dc8
sound_off	equ	$6efe
mix_music	equ	$7676			; places to go on in the sound interrupt
mix_effects	equ	$76b6
mix_done	equ	$77c6
effect_end	equ	$7c8c
next_command	equ	$a268
load_file	equ	$ab00			; script command $45: any file but 0
load_main	equ	$ab0e			; file 0, another main script
load_script	equ	$fa00
script_operand	equ	$e85e			; d6 = d7, d7 = next value of a script
close_file	equ	$10368

; ---- variables
script_volume	equ	$10d64			; byte: volume of an effect in the script
effect_volume	equ	$10d9c			; byte: the same, for the voice
effect_flag	equ	$10d9a
start_sp	equ	$a			; stack pointer at the start of the program
debugger	equ	$63			; byte: a debugger is there
malloc_start	equ	$26			; memory block of the game; written once, never read
screen_front	equ	$32			; visible screen, swapped with screen_back
screen_back	equ	$36			; screen that is drawn
unpack_buffer	equ	$42			; files are read to here before they are unpacked
heap_start	equ	$76
heap_top	equ	$7a			; end of the engine's heap
modifiers	equ	$349d			; Shift, Control, Alt as in Kbshift
last_key	equ	$349e			; character of the last key
step_table	equ	$9b98			; mixer: pointer, step per output sample for each period
rate_used	equ	$9b9c			; index of the rate the sound was set up with
volume_table	equ	$9b9e			; pointer, 64 rows of 256 bytes
zero_sample	equ	$9ba4			; four zero bytes
codec_values	equ	$9ba8			; 7 words for Soundcmd
sound_rate	equ	$9c40			; index of the output rate
music_voices	equ	$9c4c			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$9ccc			; the same
fx_used		equ	$9d58			; bits of the effect voices in use
music_volume	equ	$9d5c			; 1-64
buffer_count	equ	$9d62			; samples per sound buffer - 1
sound_buffer	equ	$9d64			; pointer to the sound buffer to fill
opcodes		equ	$9e12			; jump table of the script commands
mirror_put	equ	$10cbe			; byte: flag of the picture that is being put
mirror_new	equ	$10d1a			; byte: flag of the picture that is being shown

; ---- other values
mix_shift	equ	3			; mixer.s: a voice at full volume = sample * 64

; ---- music.s
at_nextfile	equ	$fee6			; music.s: release of a file: search for the next one
at_nofile	equ	$ff16			; no file behind it
music_stop	equ	$7506			; routine: stops the music, changes no register
song	equ	$10d78			; long: the song that is played, a file in memory
files_end	equ	$10c5a			; long: end of all loaded files

; ---- pointer.s
at_unpack	equ	$fb0e			; pointer.s: a packed file is unpacked
copy_screen	equ	$10cbc			; byte: 1 = copy the visible screen to the hidden one
pointer_state	equ	$10c8d			; byte: 1 = shown, 0 = to be removed, -1 = off
pointer_lock	equ	$10c8e			; byte: -1 = free
pointer_late	equ	$10c8f			; byte: to be removed from the hidden screen
pointer_old	equ	$10c94			; long: last position

; ---- datadir.s
at_debugged	equ	$19da			; datadir.s: behind the test for a debugger
at_getpath	equ	$19fe			; end of the start code: asks for drive and folder
set_path	equ	$2ab8			; routine: Dsetpath(a0)
