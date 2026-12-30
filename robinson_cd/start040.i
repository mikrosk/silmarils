; Addresses in the original START040.PRG: offsets in the text segment (offset in
; the file = + $1c). start.i has the same for START.PRG.

BSSEND		equ	$2b6d8			; text + data + BSS
FREE		equ	$9698			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code
HEAPMAX		equ	4000000+86144		; heap the game uses: size set in MAIN.FO and
						; its tables (320 + 660 + 50000 + 35150)

; ---- patched places
at_first	equ	$bb28			; memory.s: first instruction
at_mshrink	equ	$1ec4
at_malloc	equ	$1ee8			; size of the memory block
at_layout	equ	$1f18			; start of screens and heap
at_visible	equ	$1f76			; visible screen at the end of the block
at_laidout	equ	$1f96			; screens and heap are set up
at_debugger	equ	$1fd2			; debugger.s: flag at the start
at_debugged	equ	$1fea			; start: behind the test for a debugger
at_getpath	equ	$201a			; start: asks for drive and folder
at_disktime	equ	$25cc			; diskspeed.s: the time is measured
set_path	equ	$2f1c			; Dsetpath(a0)
at_soundbuf	equ	$8a78
at_soundclear	equ	$8abc
at_folders	equ	$2556			; folder.s: "c:\robinson.cd" for saved games and
						; settings, "\robinson" for the game's files
at_open		equ	$2d70
at_opened	equ	$2d84
at_exists	equ	$2dea
at_create	equ	$2e46
at_delete	equ	$2e74
at_c2p		equ	$7744			; c2p.s
at_keyboard	equ	$31b4			; quit.s: keyboard interrupt
at_command	equ	$bc94			; interpreter: next script command
at_lastkey	equ	$2742
at_exit		equ	$2044
at_screen	equ	$24ce			; supervidel.s
at_filmstart	equ	$7b4a			; films.s
at_filmmode	equ	$7b7a
at_filmpace	equ	$7d2c
at_filmend	equ	$7da8
at_filmwrap	equ	$7fe0
at_gamemode	equ	$7dc2
at_vblank	equ	$22e6
at_filmclear	equ	$8096
at_filmframe	equ	$80f8
at_chunk11	equ	$812e
at_chunk12	equ	$813c
at_chunk13	equ	$814a
at_chunk15	equ	$815a
at_chunk16	equ	$816a
at_filmclose	equ	$7dc6			; filmstop.s
at_release	equ	$12e42
at_nextfile	equ	$12e00			; music.s: search for the file behind the
at_nofile	equ	$12e2a			; released one; there is none
at_rate		equ	$87f0			; mixer.s
at_speech	equ	$8a00
at_speechnext	equ	$8a1e
at_mixmusic	equ	$8fc8
at_mixeffects	equ	$9008
at_notevolume	equ	$9682			; volume.s: volume of a note
at_startvolume	equ	$8810			; effects.s: start of an effect
at_effectfirst	equ	$953a			; the original's mixer, first voice of a side
at_effectadd	equ	$95c2			; a voice that is added
at_soundson	equ	$10a4a			; sounds.s: script command, effects on
at_soundsoff	equ	$10a54			; script command, effects off
at_speechon	equ	$89a8			; start of a block of film speech
at_effecttype	equ	$11088			; script command: start an effect
at_vgagame	equ	$84f2			; vga.s
at_vgafilm	equ	$8514
at_codectable	equ	$8ae8			; codec.s
at_codecvalue	equ	$8af0
at_codecadc	equ	$b586
at_mouse	equ	$113e8			; click.s: script command, read the mouse
at_scriptmod	equ	$11afc			; divide.s: script function, remainder
at_scriptdiv	equ	$11b0a			; script function, division
at_scriptready	equ	$12e4e			; scripts.s: called when a script is loaded
free_places	equ	$b752			; unused code, 66 bytes
free_routine	equ	$10190			; unused routine, 48 bytes
at_heights	equ	$188fa			; landscape.s: a 3D window is opened: table of heights
at_heightskip	equ	$18900			; the filling of that table
at_skyline	equ	$182ee			; sky: line of the horizon
at_skyscroll	equ	$18308			; sky: scroll position
at_skyodd	equ	$1832c
at_skywords	equ	$1842a
at_language	equ	$27a6			; start: branch behind "language 8"
at_plantcell	equ	$178c8			; sprites.s: a plant, height of its cell
at_objectpos	equ	$141e0			; an object, its place on the screen
at_texslope	equ	$15496			; textured.s: textured ground strip: slope of the top edge
texslope_end	equ	$154e6
at_texroofslope	equ	$158f8			; textured strip of a bridge or roof: slope of the bottom edge
texroofslope_end equ	$15954
at_flatslope	equ	$15c98			; flat.s: ground strip in flat colours: slope of the top edge
flatslope_end	equ	$15ce8
at_flatcut1	equ	$15cfc			; lines cut off at the top, lower end of the edge at the left
at_flatclip1	equ	$15d14			; clipped at a side
flatclip1_end	equ	$15d2c
at_flatcut2	equ	$15e14			; the same, lower end at the right
at_flatclip2	equ	$15e2c
at_roofslope	equ	$16038			; strip of a bridge or roof in flat colours: slope of the bottom edge
roofslope_end	equ	$16094
at_roofstart1	equ	$160a4			; counter and slope, lower end at the left
roofstart1_end	equ	$160c6
at_roofclip1	equ	$160d2			; clipped at a side
at_roofodd	equ	$16174			; a line that begins at an odd address
at_roofstart2	equ	$16194			; lower end at the right
roofstart2_end	equ	$161b6
at_roofclip2	equ	$161c2
roofflat_end	equ	$1627c			; end of the strip

; ---- routines
exit_super	equ	$2078			; leave supervisor mode, Pterm0
timerb_off	equ	$2270			; Timer B off, vectors $70 and $120
speed_test	equ	$258c			; reads s.tst, measures the disk
wait_flip	equ	$263a			; wait until the video address is taken
show_front	equ	$2644			; video address = screen_front
open_done	equ	$2da6			; ends of the routines "open a file" and
exists_done	equ	$2e18			; "does a file exist"
keyboard_off	equ	$3046			; vector $118
key_matrix	equ	$31c6
set_colours	equ	$3dc2			; palette at a0 -> VIDEL
film_palette	equ	$8216			; the film player's routines for one chunk
film_delta	equ	$8330
film_empty	equ	$83b6
film_clear	equ	$83d2			; palettes and film screen
film_runs	equ	$8400
film_pixels	equ	$846a
video_set	equ	$8490			; loads the register set at a0
sound_off	equ	$8804
effect_start	equ	$8bd6
effect_stop	equ	$8c9a			; stops the voice at a1
music_stop	equ	$8e5e
read_mouse	equ	$26b4			; d0/d1 = position, d2 = buttons
store_value	equ	$bf82			; d7 = value for a variable of the script
script_operand	equ	$11662			; d6 = d7, d7 = next value of the script
mix_music	equ	$8fce			; places to go on in the sound interrupt
mix_effects	equ	$900e
mix_silence	equ	$90ce			; no effects: silence if there is no music
mix_done	equ	$911a
effect_end	equ	$964c
next_command	equ	$bc98
move_files	equ	$12cbe			; closes the gap of a released file

; ---- variables
start_sp	equ	$0a			; stack pointer at the start of the program
malloc_start	equ	$26			; memory block of the game; written once, never read
screen_front	equ	$32			; visible screen, swapped with screen_back
screen_back	equ	$36			; screen that is drawn
debugger	equ	$63			; byte: a debugger is there
gains_used	equ	$80			; byte: the palette is changed by gains
heap_start	equ	$82
heap_top	equ	$86			; end of the engine's heap
game_palette	equ	$f2			; 256 longs, 7 bits per gun
save_name	equ	$2619			; "c:\robinson.cd\", the name of a file is
file_name	equ	$2628			; copied behind it: 16 bytes
modifiers	equ	$3897			; Shift, Control, Alt as in Kbshift
last_key	equ	$3898			; character of the last key
row_a0		equ	$766c			; c2p: what to add to a0 at the end of a line
row_a1		equ	$766e			; c2p: the same for a1
c2p_width	equ	$7670			; c2p: width / 16 - 1
film_open	equ	$793a			; byte: a film is open
film_vga	equ	$7938			; byte: 0 = RGB monitor or TV
click_held	equ	film_open		; byte, $ff from the start of a film
film_screen	equ	$793c			; screen of the film player
film_colours	equ	$7940			; 256 words, RGB565
fx_channels	equ	$85ac			; mixer: 4 records of 64 bytes
step_table	equ	$b57a			; mixer: pointer, step per output sample for each period
rate_used	equ	$b57e			; index of the rate the sound was set up with
zero_sample	equ	$b580			; four zero bytes
codec_values	equ	$b584			; 7 words for Soundcmd
sound_rate	equ	$b61c			; index of the output rate
music_voices	equ	$b628			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$b6a8			; the same
fx_used		equ	$b734			; bits of the effect voices in use
music_volume	equ	$b738			; 0-127
fx_priority	equ	$19087			; start of an effect: byte, not read
fx_volume	equ	$19088			; byte
sounds_on	equ	$18f90			; byte: effects on, for film speech only
free_word	equ	$18f8e			; used by unused code only
free_byte	equ	$1909a			; the same
free_long	equ	$1909c			; the same
free_value	equ	$2b2d4			; the same, a number
game_data	equ	$18f6e			; pointer to the variables of the main script
fx_repeat	equ	$1908a			; start of an effect: word, negative = endless
buffer_count	equ	$b73e			; samples per sound buffer - 1
sound_buffer	equ	$b740			; pointer to the sound buffer to fill
opcodes		equ	$b7ec			; jump table of the script commands
files_end	equ	$18f28			; end of the loaded files
song		equ	$19064			; pointer: the song that plays or played last
kept_click	equ	$18f62			; byte: buttons, byte: blanks left
vbl_count	equ	$19032			; long
load_palette	equ	$19036			; byte: load game_palette at the next vertical blank
volume_table	equ	$1afc4
pending_lines	equ	$13b86			; lines below a slanted bottom edge that the strip routine has not drawn yet

; ---- 3D view: routines of the original that landscape.s replaces (first address,
; address behind the last one)
corners_code	equ	$143c4			; corners of the view (original/corners.s)
corners_end	equ	$146ea
rowstart_code	equ	$14824			; start of a row on the screen (original/rowstart.s)
rowstart_end	equ	$14898
rows_code	equ	$17a14			; the rows (original/rows.s)
rows_end	equ	$182b2
rowsetup_code	equ	$185fe			; set-up of the rows (original/rowsetup.s)
rowsetup_end	equ	$188ce
heights_code	equ	$18904			; filling of the table of heights (original/heights.s)
heights_rest	equ	$1897e			; what the original does behind it
c2p_loop	equ	$774a			; the loop of the conversion to bitplanes (original/c2p.s)
c2p_end		equ	$792a

; ---- places of landscape.s inside the areas above: a group of routines each
camera_end	equ	$145b6			; end of camera and sine
place_tables	equ	$145b6
tables_end	equ	$14632
place_plants	equ	$14632			; plants to typerec
plants_end	equ	$146ea
piece_end	equ	$181b0			; end of ground, row and piece
place_faceslab	equ	$181b0
faceslab_end	equ	$182b2

; ---- code of the original that the original itself never reaches (first address,
; address behind the last one); landscape.s says at each what it is
free_language	equ	$27aa			; choice of a language, video mode for it
language_done	equ	$28d0			; end of that routine
free_values	equ	$3e64
free_values_end	equ	$3e9c
free_copy	equ	$44fa			; copy of a rectangle of the screen
free_copy_end	equ	$46c2
free_command1	equ	$ca54			; script commands that no table names
free_command1_end equ	$caa4
free_command2	equ	$debc
free_command2_end equ	$def6
free_branch1	equ	$e740			; code between two unconditional branches
free_branch1_end equ	$e77e
free_fade	equ	$13534			; fading volume of a sound
free_fade_end	equ	$135ec
free_search	equ	$14364			; search through the cells of the map
free_search_end	equ	$143b8
free_branch2	equ	$14fb6
free_branch2_end equ	$14ff2

; ---- 3D view: routines of the engine
draw_objects	equ	$142f0			; objects of the window farther than d0 (original/object.s)
object_next	equ	$141e6			; in it: behind the instruction at at_objectpos,
object_drawn	equ	$142b8			; the end for one object
draw_strip	equ	$1502a			; a strip of the ground
draw_roofstrip	equ	$15114			; a strip with a slanted bottom edge (second layer)
draw_plant	equ	$1789a			; the plant of a cell (original/plant.s)
plant_next	equ	$178ce			; in it: behind the instruction at at_plantcell,
plant_draw	equ	$179ec			; the call of the drawing routine,
plant_drawn	equ	$179f0			; behind that call
draw_sky	equ	$182b2			; (original/sky.s)

; ---- 3D view: variables
map_columns	equ	$13b2a			; pointer: address of each map column
line_table	equ	$13b32			; pointer: address of each line of the view
height_table	equ	$13b3a			; pointer: y of 256 heights at 50 distances
right_edge	equ	$13b5a			; last column of the window
cell_y		equ	$13b6a
cell_height	equ	$13b6c			; height of the cell being drawn
roof_y		equ	$13b6e			; second layer
roof_height	equ	$13b70
strip_left	equ	$13b72			; left edge of the strip being drawn
slope_table	equ	$13b42			; pointer: pixels per line for 64 heights and 64 widths
strip_width	equ	$13b88			; width of the strip being drawn - 1, not clipped
strip_from	equ	$13b8a			; its left edge, not clipped
shade		equ	$13b7c			; haze of the row
view_window	equ	$13b7e			; pointer: window record of the view
sky_offset	equ	$13b8e
sky_line	equ	$13b90
search_on	equ	$13b94			; byte: the cell under the mouse pointer is searched, nothing is drawn
search_x	equ	$13b96			; x of the pointer
head_depth	equ	$14080			; depth of the next object of the window
head_object	equ	$14082
texture_step	equ	$153d8			; long: step in the texture per pixel, integer | fraction swapped
roof_slanted	equ	$179f8			; byte: the bottom edge of a strip of the second layer is slanted
roof_right	equ	$17a08			; that edge: y at its right end,
roof_lower	equ	$17a0a			; its lower
roof_upper	equ	$17a0c			; and its upper end
no_hotspot	equ	$18bfe			; default hot spot: centre of the picture
objects		equ	$18f4e			; pointer
plant_record	equ	$18f5a			; pointer
view_left	equ	$18fbc			; the window on the screen
view_top	equ	$18fbe
view_bottom	equ	$18fc2
view_width	equ	$18fc4
view_height	equ	$18fc6
pic_address	equ	$18ff0			; an object on the screen
pic_left	equ	$18ff4
pic_top		equ	$18ff6
pic_depth	equ	$18ff8
pic_mirror	equ	$18ffa
pic_height	equ	$18ffc
pic_width	equ	$18ffe
pic_scale_x	equ	$19000
pic_scale_y	equ	$19002
sine_table	equ	$19828			; words, sine * 512, one per degree, -720 to 809
cosine_table	equ	$198dc			; = sine_table + 90 words

; ---- camera.s (START060.PRG): patched places, routines and variables of the engine
at_drawall	equ	$bbba			; main loop: all windows are drawn
at_passtime	equ	$bc2a			; scheduler of the scripts: time
at_waittime	equ	$ff98			; script command "wait": time
at_windowstart	equ	$e408			; drawing, start of a window
at_windowend	equ	$e500			; drawing, end of a window
at_swap		equ	$e374			; all windows are drawn; next, the screens are swapped
at_pointer	equ	$1496a			; mouse: what is under the pointer
follow_process	equ	$e14c			; the camera of a window follows a process
draw_windows	equ	$e246			; draws all windows
draw_view	equ	$13cf2			; draws the 3D view of a window
two_screens	equ	$18fc9			; byte, <> 0 = two screens, shown in turn
drawn_once	equ	$13b4a			; byte, 0 = nothing drawn since the 3D view was set up
program_blocks	equ	$18f34			; long, table of the program blocks
time_clock	equ	$19032			; long, counted by the game's VBL routine
