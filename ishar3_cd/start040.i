; Addresses in the original START040.PRG: offsets in the text segment (offset in
; the file = + $1c). start.i has the same for START.PRG.

BSSEND		equ	$2b6d4			; text + data + BSS
FREE		equ	$9694			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code
HEAPMAX		equ	4000000+68544		; heap the game uses: size set in MAIN.FO and
						; its tables (400 + 480 + 35000 + 32650)

main_leave	equ	$3dcb			; places in the unpacked MAIN.FO, for pickup.s:
						; a place is left
main_room	equ	$91f			; rest of a message for the Amiga, behind people.s

; ---- patched places
at_first	equ	$bb24			; memory.s: first instruction
at_mshrink	equ	$1ec4
at_malloc	equ	$1ee8			; size of the memory block
at_layout	equ	$1f18			; start of screens and heap
at_visible	equ	$1f76			; visible screen at the end of the block
at_laidout	equ	$1f96			; screens and heap are set up
at_soundbuf	equ	$8a74
at_soundclear	equ	$8ab8
at_debugger	equ	$1fd2			; debugger.s
at_debugged	equ	$1fea			; datadir.s
at_getpath	equ	$201a
at_folders	equ	$2556			; folder.s: "c:\ishar3.cd" for saved games and
						; settings, "\ishar3" for the game's files
at_disktime	equ	$25cc			; diskspeed.s: the time is measured
at_open		equ	$2d6c
at_opened	equ	$2d80
at_exists	equ	$2de6
at_create	equ	$2e42
at_delete	equ	$2e70
at_scriptloaded	equ	$12e4a			; protect.s: called after each script is loaded
at_mainclose	equ	$12784			; pickup.s: end of loading MAIN.FO
at_scriptclose	equ	$1290e			; scripts_ishar3.s: end of loading a script
at_diskcheck	equ	$b74e			; never called
at_c2p		equ	$7740			; c2p.s
at_keyboard	equ	$31b0			; quit.s: keyboard interrupt
at_command	equ	$bc90			; interpreter: next script command
at_lastkey	equ	$273e
at_exit		equ	$2044
at_screen	equ	$24ce			; supervidel.s
at_filmstart	equ	$7b46			; films.s
at_filmmode	equ	$7b76
at_filmpace	equ	$7d28
at_filmend	equ	$7da4
at_gamemode	equ	$7dbe
at_vblank	equ	$22e6
at_filmwrap	equ	$7fdc
at_filmclear	equ	$8092
at_filmframe	equ	$80f4
at_chunk11	equ	$812a
at_chunk12	equ	$8138
at_chunk13	equ	$8146
at_chunk15	equ	$8156
at_chunk16	equ	$8166
at_filmclose	equ	$7dc2			; filmstop.s
at_release	equ	$12e3e
at_nextfile	equ	$12dfc			; music.s: search for the file behind the
at_nofile	equ	$12e26			; released one; there is none
at_mouse	equ	$113e4			; click.s: script command, read the mouse
at_scriptmod	equ	$11af8			; divide.s: script function, remainder
at_scriptdiv	equ	$11b06			; script function, division
at_rate		equ	$87ec			; mixer.s
at_speech	equ	$89fc
at_speechnext	equ	$8a1a
at_mixmusic	equ	$8fc4
at_mixeffects	equ	$9004
at_notevolume	equ	$967e			; volume.s: start of a note of the music
at_startvolume	equ	$880c			; effects.s: start of an effect
at_effectfirst	equ	$9536
at_effectadd	equ	$95be
at_soundson	equ	$10a46			; sounds.s: script command, effects on
at_soundsoff	equ	$10a50			; effects off
at_speechon	equ	$89a4			; start of a block of film speech
at_effecttype	equ	$11084			; script command: start an effect
free_places	equ	$b74e			; unused code, the same as at_diskcheck
free_routine	equ	$1018c			; unused routine, 48 bytes
at_vgagame	equ	$84ee			; vga.s
at_vgafilm	equ	$8510
at_codectable	equ	$8ae4			; codec.s
at_codecvalue	equ	$8aec
at_codecadc	equ	$b582

; ---- routines
exit_super	equ	$2078			; leave supervisor mode, Pterm0
timerb_off	equ	$2270			; Timer B off, vectors $70 and $120
speed_test	equ	$258c			; reads s.tst, measures the disk
wait_flip	equ	$2636			; wait until the video address is taken
show_front	equ	$2640			; video address = screen_front
open_done	equ	$2da2			; ends of the routines "open a file" and
exists_done	equ	$2e14			; "does a file exist"
read_mouse	equ	$26b0			; d0/d1 = position, d2 = buttons
set_path	equ	$2f18			; Dsetpath(a0)
keyboard_off	equ	$3042			; vector $118
key_matrix	equ	$31c2
set_colours	equ	$3dbe			; palette at a0 -> VIDEL
film_palette	equ	$8212			; the film player's routines for one chunk
film_delta	equ	$832c
film_empty	equ	$83b2
film_clear	equ	$83ce			; palettes and film screen
film_runs	equ	$83fc
film_pixels	equ	$8466
video_set	equ	$848c			; loads the register set at a0
sound_off	equ	$8800
effect_start	equ	$8bd2
effect_stop	equ	$8c96			; stops the voice at a1
music_stop	equ	$8e5a
mix_music	equ	$8fca			; places to go on in the sound interrupt
mix_effects	equ	$900a
mix_silence	equ	$90ca			; no effects: silence if there is no music
mix_done	equ	$9116
effect_end	equ	$9648
store_value	equ	$bf7e			; d7 = value for a variable of the script
next_command	equ	$bc94
script_operand	equ	$1165e			; d6 = d7, d7 = next value of the script
move_files	equ	$12cba			; closes the gap of a released file
close_file	equ	$132cc			; closes the file of a script
enter_script	equ	$12f00			; enters a loaded script in the list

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
save_name	equ	$2617			; "c:\ishar3.cd\", the name of a file is
file_name	equ	$2624			; copied behind it
modifiers	equ	$3893			; Shift, Control, Alt as in Kbshift
last_key	equ	$3894			; character of the last key
row_a0		equ	$7668			; c2p: what to add to a0 at the end of a line
row_a1		equ	$766a			; c2p: the same for a1
c2p_width	equ	$766c			; c2p: width / 16 - 1
film_vga	equ	$7934			; byte: 0 = RGB monitor or TV
film_open	equ	$7936			; byte: a film is open
click_held	equ	film_open		; byte, $ff from the start of a film
film_screen	equ	$7938			; screen of the film player
film_colours	equ	$793c			; 256 words, RGB565
fx_channels	equ	$85a8			; mixer: 4 records of 64 bytes
step_table	equ	$b576			; mixer: pointer, step per output sample for each period
rate_used	equ	$b57a			; index of the rate the sound was set up with
zero_sample	equ	$b57c			; four zero bytes
codec_values	equ	$b580			; 7 words for Soundcmd
sound_rate	equ	$b618			; index of the output rate
music_voices	equ	$b624			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$b6a4			; the same
fx_used		equ	$b730			; bits of the effect voices in use
music_volume	equ	$b734			; 0-127
buffer_count	equ	$b73a			; samples per sound buffer - 1
sound_buffer	equ	$b73c			; pointer to the sound buffer to fill
opcodes		equ	$b7e8			; jump table of the script commands
files_end	equ	$18f24			; end of the loaded files
kept_click	equ	$18f5e			; byte: buttons, byte: blanks left
vbl_count	equ	$1902e			; long
load_palette	equ	$19032			; byte: load game_palette at the next vertical blank
song		equ	$19060			; pointer: the song that plays or played last
fx_priority	equ	$19083			; bytes: effect to start
fx_volume	equ	$19084
game_data	equ	$18f6a			; pointer to the variables of the main script
sounds_on	equ	$18f8c			; byte: the flag of the original, only read by the
						; film speech
fx_repeat	equ	$19086			; start of an effect: word, negative = endless
free_word	equ	$18f8a			; used by unused code only
free_byte	equ	$19096			; the same
free_long	equ	$19098			; the same
free_value	equ	$2b2d0			; the same, a number
volume_table	equ	$1afc0
