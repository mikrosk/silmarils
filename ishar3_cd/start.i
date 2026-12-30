; Addresses in the original START.PRG: offsets in the text segment (offset in the
; file = + $1c). start040.i has the same for START040.PRG.
;
; The two programs are the same but for one place: from $25f2 on, every address is
; 10 less than in START040.PRG (START does not choose the larger films on a fast
; disk).

BSSEND		equ	$2b6ca			; text + data + BSS
FREE		equ	$968a			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code
HEAPMAX		equ	4000000+68544		; heap the game uses: size set in MAIN.FO and
						; its tables (400 + 480 + 35000 + 32650)

main_leave	equ	$3dcb			; places in the unpacked MAIN.FO, for pickup.s:
						; a place is left
main_room	equ	$91f			; rest of a message for the Amiga, behind people.s

; ---- patched places
at_first	equ	$bb1a			; memory.s: first instruction
at_mshrink	equ	$1ec4
at_malloc	equ	$1ee8			; size of the memory block
at_layout	equ	$1f18			; start of screens and heap
at_visible	equ	$1f76			; visible screen at the end of the block
at_laidout	equ	$1f96			; screens and heap are set up
at_soundbuf	equ	$8a6a
at_soundclear	equ	$8aae
at_debugger	equ	$1fd2			; debugger.s
at_debugged	equ	$1fea			; datadir.s
at_getpath	equ	$201a
at_folders	equ	$2556			; folder.s: "c:\ishar3.cd" for saved games and
						; settings, "\ishar3" for the game's files
at_disktime	equ	$25cc			; diskspeed.s: the time is measured
at_open		equ	$2d62
at_opened	equ	$2d76
at_exists	equ	$2ddc
at_create	equ	$2e38
at_delete	equ	$2e66
at_scriptloaded	equ	$12e40			; protect.s: called after each script is loaded
at_mainclose	equ	$1277a			; pickup.s: end of loading MAIN.FO
at_scriptclose	equ	$12904			; scripts_ishar3.s: end of loading a script
at_diskcheck	equ	$b744			; never called
at_c2p		equ	$7736			; c2p.s
at_keyboard	equ	$31a6			; quit.s: keyboard interrupt
at_command	equ	$bc86			; interpreter: next script command
at_lastkey	equ	$2734
at_exit		equ	$2044
at_screen	equ	$24ce			; supervidel.s
at_filmstart	equ	$7b3c			; films.s
at_filmmode	equ	$7b6c
at_filmpace	equ	$7d1e
at_filmend	equ	$7d9a
at_gamemode	equ	$7db4
at_vblank	equ	$22e6
at_filmwrap	equ	$7fd2
at_filmclear	equ	$8088
at_filmframe	equ	$80ea
at_chunk11	equ	$8120
at_chunk12	equ	$812e
at_chunk13	equ	$813c
at_chunk15	equ	$814c
at_chunk16	equ	$815c
at_filmclose	equ	$7db8			; filmstop.s
at_release	equ	$12e34
at_nextfile	equ	$12df2			; music.s: search for the file behind the
at_nofile	equ	$12e1c			; released one; there is none
at_mouse	equ	$113da			; click.s: script command, read the mouse
at_scriptmod	equ	$11aee			; divide.s: script function, remainder
at_scriptdiv	equ	$11afc			; script function, division
at_rate		equ	$87e2			; mixer.s
at_speech	equ	$89f2
at_speechnext	equ	$8a10
at_mixmusic	equ	$8fba
at_mixeffects	equ	$8ffa
at_notevolume	equ	$9674			; volume.s: start of a note of the music
at_startvolume	equ	$8802			; effects.s: start of an effect
at_effectfirst	equ	$952c
at_effectadd	equ	$95b4
at_soundson	equ	$10a3c			; sounds.s: script command, effects on
at_soundsoff	equ	$10a46			; effects off
at_speechon	equ	$899a			; start of a block of film speech
at_effecttype	equ	$1107a			; script command: start an effect
free_places	equ	$b744			; unused code, the same as at_diskcheck
free_routine	equ	$10182			; unused routine, 48 bytes
at_vgagame	equ	$84e4			; vga.s
at_vgafilm	equ	$8506
at_codectable	equ	$8ada			; codec.s
at_codecvalue	equ	$8ae2
at_codecadc	equ	$b578

; ---- routines
exit_super	equ	$2078			; leave supervisor mode, Pterm0
timerb_off	equ	$2270			; Timer B off, vectors $70 and $120
speed_test	equ	$258c			; reads s.tst, measures the disk
wait_flip	equ	$262c			; wait until the video address is taken
show_front	equ	$2636			; video address = screen_front
open_done	equ	$2d98			; ends of the routines "open a file" and
exists_done	equ	$2e0a			; "does a file exist"
read_mouse	equ	$26a6			; d0/d1 = position, d2 = buttons
set_path	equ	$2f0e			; Dsetpath(a0)
keyboard_off	equ	$3038			; vector $118
key_matrix	equ	$31b8
set_colours	equ	$3db4			; palette at a0 -> VIDEL
film_palette	equ	$8208			; the film player's routines for one chunk
film_delta	equ	$8322
film_empty	equ	$83a8
film_clear	equ	$83c4			; palettes and film screen
film_runs	equ	$83f2
film_pixels	equ	$845c
video_set	equ	$8482			; loads the register set at a0
sound_off	equ	$87f6
effect_start	equ	$8bc8
effect_stop	equ	$8c8c			; stops the voice at a1
music_stop	equ	$8e50
mix_music	equ	$8fc0			; places to go on in the sound interrupt
mix_effects	equ	$9000
mix_silence	equ	$90c0			; no effects: silence if there is no music
mix_done	equ	$910c
effect_end	equ	$963e
store_value	equ	$bf74			; d7 = value for a variable of the script
next_command	equ	$bc8a
script_operand	equ	$11654			; d6 = d7, d7 = next value of the script
move_files	equ	$12cb0			; closes the gap of a released file
close_file	equ	$132c2			; closes the file of a script
enter_script	equ	$12ef6			; enters a loaded script in the list

; ---- variables
start_sp	equ	$0a			; stack pointer at the start of the program
malloc_start	equ	$26			; memory block of the game; written once, never read
screen_front	equ	$32			; visible screen, swapped with screen_back
screen_back	equ	$36			; screen that is drawn
debugger	equ	$63			; byte: the trace vector is not TOS's
gains_used	equ	$80			; byte: the palette is changed by gains
heap_start	equ	$82
heap_top	equ	$86			; end of the engine's heap
game_palette	equ	$f2			; 256 longs, 7 bits per gun
save_name	equ	$260d			; "c:\ishar3.cd\", the name of a file is
file_name	equ	$261a			; copied behind it
modifiers	equ	$3889			; Shift, Control, Alt as in Kbshift
last_key	equ	$388a			; character of the last key
row_a0		equ	$765e			; c2p: what to add to a0 at the end of a line
row_a1		equ	$7660			; c2p: the same for a1
c2p_width	equ	$7662			; c2p: width / 16 - 1
film_vga	equ	$792a			; byte: 0 = RGB monitor or TV
film_open	equ	$792c			; byte: a film is open
click_held	equ	film_open		; byte, $ff from the start of a film
film_screen	equ	$792e			; screen of the film player
film_colours	equ	$7932			; 256 words, RGB565
fx_channels	equ	$859e			; mixer: 4 records of 64 bytes
step_table	equ	$b56c			; mixer: pointer, step per output sample for each period
rate_used	equ	$b570			; index of the rate the sound was set up with
zero_sample	equ	$b572			; four zero bytes
codec_values	equ	$b576			; 7 words for Soundcmd
sound_rate	equ	$b60e			; index of the output rate
music_voices	equ	$b61a			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$b69a			; the same
fx_used		equ	$b726			; bits of the effect voices in use
music_volume	equ	$b72a			; 0-127
buffer_count	equ	$b730			; samples per sound buffer - 1
sound_buffer	equ	$b732			; pointer to the sound buffer to fill
opcodes		equ	$b7de			; jump table of the script commands
files_end	equ	$18f1a			; end of the loaded files
kept_click	equ	$18f54			; byte: buttons, byte: blanks left
vbl_count	equ	$19024			; long
load_palette	equ	$19028			; byte: load game_palette at the next vertical blank
song		equ	$19056			; pointer: the song that plays or played last
fx_priority	equ	$19079			; bytes: effect to start
fx_volume	equ	$1907a
game_data	equ	$18f60			; pointer to the variables of the main script
sounds_on	equ	$18f82			; byte: the flag of the original, only read by the
						; film speech
fx_repeat	equ	$1907c			; start of an effect: word, negative = endless
free_word	equ	$18f80			; used by unused code only
free_byte	equ	$1908c			; the same
free_long	equ	$1908e			; the same
free_value	equ	$2b2c6			; the same, a number
volume_table	equ	$1afb6
