; Addresses in the original START.PRG: offsets in the text segment (offset in the
; file = + $1c).

BSSEND		equ	$1627a			; text + data + BSS
FREE		equ	$986c			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code

; ---- patched places
at_first	equ	$bd02			; memory.s: first instruction
at_mshrink	equ	$1ec0
at_layout	equ	$1f18			; start of screens and heap
at_laidout	equ	$1f8a			; screens and heap are set up
at_soundbuf	equ	$8c06
at_soundclear	equ	$8c4a
at_scroll	equ	$69f4			; scroll.s: second screen of the page scroller
at_keyboard	equ	$3360			; quit.s: keyboard interrupt
at_command	equ	$be70			; interpreter: next script command
at_lastkey	equ	$2698
at_exit		equ	$202e
at_screen	equ	$24ec			; supervidel.s
at_filebuffer	equ	$25a6			; filebuffer.s: the screens have changed places
at_scriptloaded	equ	$12c00			; protect.s: called after each script is loaded
at_scripttype	equ	$1266c			; flags.s: called for each script, too
at_diskcheck	equ	$b92c			; never called
at_filmshow	equ	$827e			; films.s: a frame is decoded
at_filmcopy	equ	$82ba			; copies one line to the visible screen
at_opendisk	equ	$2ed8			; getbpb.s: open a file, is there a disk?
at_createdisk	equ	$2f9a			; create a file, the same
at_debugger	equ	$1fc6			; debugger.s: flag set at the start
at_rate		equ	$8a2e			; mixer.s
at_mixmusic	equ	$91ca
at_mixeffects	equ	$920a
at_vgamode	equ	$24e0			; vga.s: Setscreen has set the mode
at_codectable	equ	$8c7a			; codec.s
at_codecvalue	equ	$8c82
at_codecadc	equ	$b760
at_flagread1	equ	$49c0			; mirror.s: fenclip1
at_flagread2	equ	$49f6			; fenclip2
at_flagread3	equ	$4bfe			; cdestofen
at_flagread4	equ	$4d58			; acdestofen
at_flagread5	equ	$51d8			; cdectofen
at_flagread6	equ	$52ec			; acdectofen
at_flagread7	equ	$5626			; sdestofenin
at_flagread8	equ	$57b0			; asdestofen
at_flagread9	equ	$5ba4			; sdectofen
at_flagread10	equ	$5da6			; ndectofen
at_flagread11	equ	$5eda			; andectofen
at_flagread12	equ	$633a			; ndestofen
at_flagread13	equ	$64f8			; andestofen
at_flagread14	equ	$d542			; deptopix
at_flagread15	equ	$d5de			; deptopi1
at_flagread16	equ	$e0a0			; affidum7
at_flagread17	equ	$e600			; fenetre31
at_flagread18	equ	$e782			; fenback02
at_flagwrite2	equ	$d24c			; putmapin
at_flagwrite3	equ	$e10e			; nouvdump
at_flagwrite4	equ	$e17c			; affichsuit
at_flagwrite5	equ	$e2a8			; inouvlink
at_address1	equ	$48d2			; destofen
at_address2	equ	$d5c8			; deptopi1
at_address6	equ	$12b2c			; shrink12c
at_address7	equ	$12b52			; shrink12d
at_moved1	equ	$12b44			; shrink12c
at_moved2	equ	$12b60			; shrink12d
at_scriptmod	equ	$117c0			; divide.s: remainder in a script
at_scriptdiv	equ	$117ce			; division in a script
at_scriptclose	equ	$12660			; scripts_ishar3.s: a script is loaded, its file is closed
at_notevolume	equ	$9856			; volume.s: start of a note, volume
at_effectstart	equ	$8ad0			; effects.s: an effect starts
at_effectmix1	equ	$9708			; mixing of an effect, first voice of a side
at_effectmix2	equ	$978e			; the same, second voice
at_mainclose	equ	$124c6			; pickup.s: MAIN.FO is loaded, its file is closed
at_effectswitch	equ	$bbca			; sounds.s: jump table of the script commands: effects on, off
at_scriptvolume	equ	$10be4			; script command, effect: its volume

; ---- routines
exit_super	equ	$2064			; leave supervisor mode, Pterm0
timerb_off	equ	$227a			; Timer B off, vectors $70 and $120
wait_flip	equ	$2576			; wait until the video address is taken
show_front	equ	$2582			; video address = screen_front
heap_alloc	equ	$2b44			; the engine's allocator, d0 = size
ask_open	equ	$2ec4			; BIOS Getbpb for the current drive
ask_create	equ	$2f86			; the same
keyboard_off	equ	$31e2			; vector $118
key_matrix	equ	$3372
sound_off	equ	$8a42
mix_music	equ	$91d0			; places to go on in the sound interrupt
mix_effects	equ	$9210
mix_done	equ	$9320
effect_end	equ	$9820
next_command	equ	$be74
script_operand	equ	$11212			; d6 = d7, d7 = next value of a script
close_file	equ	$130ba
enter_script	equ	$12cc0			; puts a loaded script into the list
script_value	equ	$11214			; d7 = next value of a script
effects_on	equ	$10562			; (only in a comment of sounds.s) script commands
effects_off	equ	$1056c

; ---- variables
script_volume	equ	$13bd8			; byte: volume of an effect in the script
effect_volume	equ	$13c10			; byte: the same, for the voice
effect_flag	equ	$13c0e
start_sp	equ	$a			; stack pointer at the start of the program
debugger	equ	$63			; byte: a debugger is there
malloc_start	equ	$26			; memory block of the game; written once, never read
screen_front	equ	$32			; visible screen, swapped with screen_back
screen_back	equ	$36			; screen that is drawn
unpack_buffer	equ	$42			; files are read to here before they are unpacked
vbl_count	equ	$78			; word
heap_start	equ	$7c
heap_top	equ	$80			; end of the engine's heap
modifiers	equ	$3a47			; Shift, Control, Alt as in Kbshift
last_key	equ	$3a48			; character of the last key
film_newcolours	equ	$73d4			; byte: the frame has a new palette
film_lines	equ	$751a			; 200 pointers into screen_back, 0 = not changed
step_table	equ	$b74e			; mixer: pointer, step per output sample for each period
rate_used	equ	$b752			; index of the rate the sound was set up with
volume_table	equ	$b754			; pointer, 64 rows of 256 bytes
wanted_type	equ	$13ba4			; word: type of the script to load
zero_sample	equ	$b75a			; four zero bytes
codec_values	equ	$b75e			; 7 words for Soundcmd
sound_rate	equ	$b7f6			; index of the output rate
music_voices	equ	$b802			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$b882			; the same
fx_used		equ	$b90e			; bits of the effect voices in use
music_volume	equ	$b912			; 1-64
buffer_count	equ	$b918			; samples per sound buffer - 1
sound_buffer	equ	$b91a			; pointer to the sound buffer to fill
opcodes		equ	$b9c8			; jump table of the script commands
files_end	equ	$13aae			; end of the loaded files
pointer_state	equ	$13ae5			; byte, negative: mouse pointer hidden
mirror_put	equ	$13b20			; byte: flag of the picture that is being put
mirror_new	equ	$13b82			; byte: flag of the picture that is being shown
load_palette	equ	$13bbe			; byte: load the palette at the next vertical blank

; ---- other values
mix_shift	equ	3			; mixer.s: a voice at full volume = sample * 64

; ---- music.s
at_nextfile	equ	$12bac			; music.s: release of a file: search for the next one
at_nofile	equ	$12bdc			; no file behind it
music_stop	equ	$9060			; routine: stops the music, changes no register
song	equ	$13bec			; long: the song that is played, a file in memory

; ---- pointer.s
at_unpack	equ	$12694			; pointer.s: a packed file is unpacked
copy_screen	equ	$13b1e			; byte: 1 = copy the visible screen to the hidden one
pointer_lock	equ	$13ae6			; byte: -1 = free
pointer_late	equ	$13ae7			; byte: to be removed from the hidden screen
pointer_old	equ	$13aec			; long: last position

; ---- datadir.s
at_debugged	equ	$1fe0			; datadir.s: behind the test for a debugger
at_getpath	equ	$2004			; end of the start code: asks for drive and folder
set_path	equ	$3062			; routine: Dsetpath(a0)

; ---- pickup.s: places in the script MAIN.FO
main_leave	equ	$37c3			; a place is left
main_room	equ	$8f0			; message for an Amiga
