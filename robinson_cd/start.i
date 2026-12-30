; Addresses in the original START.PRG: offsets in the text segment (offset in the
; file = + $1c). start040.i has the same for START040.PRG.
;
; The two programs are the same but for two places, so an address here is the one
; in START040.PRG
;   below $25f2	+ 0
;   from there	- 10	START does not choose the larger films on a fast disk
;   from $10912	+ 8	START gives a film a smaller read buffer (18 bytes more)

BSSEND		equ	$2b6e0			; text + data + BSS
FREE		equ	$968e			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code
HEAPMAX		equ	4000000+86144		; heap the game uses: size set in MAIN.FO and
						; its tables (320 + 660 + 50000 + 35150)

; ---- patched places
at_first	equ	$bb1e			; memory.s: first instruction
at_mshrink	equ	$1ec4
at_malloc	equ	$1ee8			; size of the memory block
at_layout	equ	$1f18			; start of screens and heap
at_visible	equ	$1f76			; visible screen at the end of the block
at_laidout	equ	$1f96			; screens and heap are set up
at_debugger	equ	$1fd2			; debugger.s: flag at the start
at_debugged	equ	$1fea			; start: behind the test for a debugger
at_getpath	equ	$201a			; start: asks for drive and folder
at_disktime	equ	$25cc			; diskspeed.s: the time is measured
set_path	equ	$2f12			; Dsetpath(a0)
at_soundbuf	equ	$8a6e
at_soundclear	equ	$8ab2
at_folders	equ	$2556			; folder.s: "c:\robinson.cd" for saved games and
						; settings, "\robinson" for the game's files
at_open		equ	$2d66
at_opened	equ	$2d7a
at_exists	equ	$2de0
at_create	equ	$2e3c
at_delete	equ	$2e6a
at_c2p		equ	$773a			; c2p.s
at_keyboard	equ	$31aa			; quit.s: keyboard interrupt
at_command	equ	$bc8a			; interpreter: next script command
at_lastkey	equ	$2738
at_exit		equ	$2044
at_screen	equ	$24ce			; supervidel.s
at_filmstart	equ	$7b40			; films.s
at_filmmode	equ	$7b70
at_filmpace	equ	$7d22
at_filmend	equ	$7d9e
at_filmwrap	equ	$7fd6
at_gamemode	equ	$7db8
at_vblank	equ	$22e6
at_filmclear	equ	$808c
at_filmframe	equ	$80ee
at_chunk11	equ	$8124
at_chunk12	equ	$8132
at_chunk13	equ	$8140
at_chunk15	equ	$8150
at_chunk16	equ	$8160
at_filmclose	equ	$7dbc			; filmstop.s
at_release	equ	$12e4a
at_nextfile	equ	$12e08			; music.s: search for the file behind the
at_nofile	equ	$12e32			; released one; there is none
at_rate		equ	$87e6			; mixer.s
at_speech	equ	$89f6
at_speechnext	equ	$8a14
at_mixmusic	equ	$8fbe
at_mixeffects	equ	$8ffe
at_notevolume	equ	$9678			; volume.s: volume of a note
at_startvolume	equ	$8806			; effects.s: start of an effect
at_effectfirst	equ	$9530			; the original's mixer, first voice of a side
at_effectadd	equ	$95b8			; a voice that is added
at_soundson	equ	$10a52			; sounds.s: script command, effects on
at_soundsoff	equ	$10a5c			; script command, effects off
at_speechon	equ	$899e			; start of a block of film speech
at_effecttype	equ	$11090			; script command: start an effect
at_vgagame	equ	$84e8			; vga.s
at_vgafilm	equ	$850a
at_codectable	equ	$8ade			; codec.s
at_codecvalue	equ	$8ae6
at_codecadc	equ	$b57c
at_mouse	equ	$113f0			; click.s: script command, read the mouse
at_scriptmod	equ	$11b04			; divide.s: script function, remainder
at_scriptdiv	equ	$11b12			; script function, division
at_scriptready	equ	$12e56			; scripts.s: called when a script is loaded
free_places	equ	$b748			; unused code, 66 bytes
free_routine	equ	$10186			; unused routine, 48 bytes
at_heights	equ	$18902			; landscape.s: a 3D window is opened: table of heights
at_heightskip	equ	$18908			; the filling of that table
at_skyline	equ	$182f6			; sky: line of the horizon
at_skyscroll	equ	$18310			; sky: scroll position
at_skyodd	equ	$18334
at_skywords	equ	$18432
at_language	equ	$279c			; start: branch behind "language 8"
at_plantcell	equ	$178d0			; sprites.s: a plant, height of its cell
at_objectpos	equ	$141e8			; an object, its place on the screen
at_texslope	equ	$1549e			; textured.s: textured ground strip: slope of the top edge
texslope_end	equ	$154ee
at_texroofslope	equ	$15900			; textured strip of a bridge or roof: slope of the bottom edge
texroofslope_end equ	$1595c
at_flatslope	equ	$15ca0			; flat.s: ground strip in flat colours: slope of the top edge
flatslope_end	equ	$15cf0
at_flatcut1	equ	$15d04			; lines cut off at the top, lower end of the edge at the left
at_flatclip1	equ	$15d1c			; clipped at a side
flatclip1_end	equ	$15d34
at_flatcut2	equ	$15e1c			; the same, lower end at the right
at_flatclip2	equ	$15e34
at_roofslope	equ	$16040			; strip of a bridge or roof in flat colours: slope of the bottom edge
roofslope_end	equ	$1609c
at_roofstart1	equ	$160ac			; counter and slope, lower end at the left
roofstart1_end	equ	$160ce
at_roofclip1	equ	$160da			; clipped at a side
at_roofodd	equ	$1617c			; a line that begins at an odd address
at_roofstart2	equ	$1619c			; lower end at the right
roofstart2_end	equ	$161be
at_roofclip2	equ	$161ca
roofflat_end	equ	$16284			; end of the strip

; ---- routines
exit_super	equ	$2078			; leave supervisor mode, Pterm0
timerb_off	equ	$2270			; Timer B off, vectors $70 and $120
speed_test	equ	$258c			; reads s.tst, measures the disk
wait_flip	equ	$2630			; wait until the video address is taken
show_front	equ	$263a			; video address = screen_front
open_done	equ	$2d9c			; ends of the routines "open a file" and
exists_done	equ	$2e0e			; "does a file exist"
keyboard_off	equ	$303c			; vector $118
key_matrix	equ	$31bc
set_colours	equ	$3db8			; palette at a0 -> VIDEL
film_palette	equ	$820c			; the film player's routines for one chunk
film_delta	equ	$8326
film_empty	equ	$83ac
film_clear	equ	$83c8			; palettes and film screen
film_runs	equ	$83f6
film_pixels	equ	$8460
video_set	equ	$8486			; loads the register set at a0
sound_off	equ	$87fa
effect_start	equ	$8bcc
effect_stop	equ	$8c90			; stops the voice at a1
music_stop	equ	$8e54
read_mouse	equ	$26aa			; d0/d1 = position, d2 = buttons
store_value	equ	$bf78			; d7 = value for a variable of the script
script_operand	equ	$1166a			; d6 = d7, d7 = next value of the script
mix_music	equ	$8fc4			; places to go on in the sound interrupt
mix_effects	equ	$9004
mix_silence	equ	$90c4			; no effects: silence if there is no music
mix_done	equ	$9110
effect_end	equ	$9642
next_command	equ	$bc8e
move_files	equ	$12cc6			; closes the gap of a released file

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
save_name	equ	$260f			; "c:\robinson.cd\", the name of a file is
file_name	equ	$261e			; copied behind it: 16 bytes
modifiers	equ	$388d			; Shift, Control, Alt as in Kbshift
last_key	equ	$388e			; character of the last key
row_a0		equ	$7662			; c2p: what to add to a0 at the end of a line
row_a1		equ	$7664			; c2p: the same for a1
c2p_width	equ	$7666			; c2p: width / 16 - 1
film_open	equ	$7930			; byte: a film is open
film_vga	equ	$792e			; byte: 0 = RGB monitor or TV
click_held	equ	film_open		; byte, $ff from the start of a film
film_screen	equ	$7932			; screen of the film player
film_colours	equ	$7936			; 256 words, RGB565
fx_channels	equ	$85a2			; mixer: 4 records of 64 bytes
step_table	equ	$b570			; mixer: pointer, step per output sample for each period
rate_used	equ	$b574			; index of the rate the sound was set up with
zero_sample	equ	$b576			; four zero bytes
codec_values	equ	$b57a			; 7 words for Soundcmd
sound_rate	equ	$b612			; index of the output rate
music_voices	equ	$b61e			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$b69e			; the same
fx_used		equ	$b72a			; bits of the effect voices in use
music_volume	equ	$b72e			; 0-127
fx_priority	equ	$1908f			; start of an effect: byte, not read
fx_volume	equ	$19090			; byte
sounds_on	equ	$18f98			; byte: effects on, for film speech only
free_word	equ	$18f96			; used by unused code only
free_byte	equ	$190a2			; the same
free_long	equ	$190a4			; the same
free_value	equ	$2b2dc			; the same, a number
game_data	equ	$18f76			; pointer to the variables of the main script
fx_repeat	equ	$19092			; start of an effect: word, negative = endless
buffer_count	equ	$b734			; samples per sound buffer - 1
sound_buffer	equ	$b736			; pointer to the sound buffer to fill
opcodes		equ	$b7e2			; jump table of the script commands
files_end	equ	$18f30			; end of the loaded files
song		equ	$1906c			; pointer: the song that plays or played last
kept_click	equ	$18f6a			; byte: buttons, byte: blanks left
vbl_count	equ	$1903a			; long
load_palette	equ	$1903e			; byte: load game_palette at the next vertical blank
volume_table	equ	$1afcc
pending_lines	equ	$13b8e			; lines below a slanted bottom edge that the strip routine has not drawn yet

; ---- 3D view: routines of the original that landscape.s replaces (first address,
; address behind the last one)
corners_code	equ	$143cc			; corners of the view (original/corners.s)
corners_end	equ	$146f2
rowstart_code	equ	$1482c			; start of a row on the screen (original/rowstart.s)
rowstart_end	equ	$148a0
rows_code	equ	$17a1c			; the rows (original/rows.s)
rows_end	equ	$182ba
rowsetup_code	equ	$18606			; set-up of the rows (original/rowsetup.s)
rowsetup_end	equ	$188d6
heights_code	equ	$1890c			; filling of the table of heights (original/heights.s)
heights_rest	equ	$18986			; what the original does behind it
c2p_loop	equ	$7740			; the loop of the conversion to bitplanes (original/c2p.s)
c2p_end		equ	$7920

; ---- places of landscape.s inside the areas above: a group of routines each
camera_end	equ	$145be			; end of camera and sine
place_tables	equ	$145be
tables_end	equ	$1463a
place_plants	equ	$1463a			; plants to typerec
plants_end	equ	$146f2
piece_end	equ	$181b8			; end of ground, row and piece
place_faceslab	equ	$181b8
faceslab_end	equ	$182ba

; ---- code of the original that the original itself never reaches (first address,
; address behind the last one); landscape.s says at each what it is
free_language	equ	$27a0			; choice of a language, video mode for it
language_done	equ	$28c6			; end of that routine
free_values	equ	$3e5a
free_values_end	equ	$3e92
free_copy	equ	$44f0			; copy of a rectangle of the screen
free_copy_end	equ	$46b8
free_command1	equ	$ca4a			; script commands that no table names
free_command1_end equ	$ca9a
free_command2	equ	$deb2
free_command2_end equ	$deec
free_branch1	equ	$e736			; code between two unconditional branches
free_branch1_end equ	$e774
free_fade	equ	$1353c			; fading volume of a sound
free_fade_end	equ	$135f4
free_search	equ	$1436c			; search through the cells of the map
free_search_end	equ	$143c0
free_branch2	equ	$14fbe
free_branch2_end equ	$14ffa

; ---- 3D view: routines of the engine
draw_objects	equ	$142f8			; objects of the window farther than d0 (original/object.s)
object_next	equ	$141ee			; in it: behind the instruction at at_objectpos,
object_drawn	equ	$142c0			; the end for one object
draw_strip	equ	$15032			; a strip of the ground
draw_roofstrip	equ	$1511c			; a strip with a slanted bottom edge (second layer)
draw_plant	equ	$178a2			; the plant of a cell (original/plant.s)
plant_next	equ	$178d6			; in it: behind the instruction at at_plantcell,
plant_draw	equ	$179f4			; the call of the drawing routine,
plant_drawn	equ	$179f8			; behind that call
draw_sky	equ	$182ba			; (original/sky.s)

; ---- 3D view: variables
map_columns	equ	$13b32			; pointer: address of each map column
line_table	equ	$13b3a			; pointer: address of each line of the view
height_table	equ	$13b42			; pointer: y of 256 heights at 50 distances
right_edge	equ	$13b62			; last column of the window
cell_y		equ	$13b72
cell_height	equ	$13b74			; height of the cell being drawn
roof_y		equ	$13b76			; second layer
roof_height	equ	$13b78
strip_left	equ	$13b7a			; left edge of the strip being drawn
slope_table	equ	$13b4a			; pointer: pixels per line for 64 heights and 64 widths
strip_width	equ	$13b90			; width of the strip being drawn - 1, not clipped
strip_from	equ	$13b92			; its left edge, not clipped
shade		equ	$13b84			; haze of the row
view_window	equ	$13b86			; pointer: window record of the view
sky_offset	equ	$13b96
sky_line	equ	$13b98
search_on	equ	$13b9c			; byte: the cell under the mouse pointer is searched, nothing is drawn
search_x	equ	$13b9e			; x of the pointer
head_depth	equ	$14088			; depth of the next object of the window
head_object	equ	$1408a
texture_step	equ	$153e0			; long: step in the texture per pixel, integer | fraction swapped
roof_slanted	equ	$17a00			; byte: the bottom edge of a strip of the second layer is slanted
roof_right	equ	$17a10			; that edge: y at its right end,
roof_lower	equ	$17a12			; its lower
roof_upper	equ	$17a14			; and its upper end
no_hotspot	equ	$18c06			; default hot spot: centre of the picture
objects		equ	$18f56			; pointer
plant_record	equ	$18f62			; pointer
view_left	equ	$18fc4			; the window on the screen
view_top	equ	$18fc6
view_bottom	equ	$18fca
view_width	equ	$18fcc
view_height	equ	$18fce
pic_address	equ	$18ff8			; an object on the screen
pic_left	equ	$18ffc
pic_top		equ	$18ffe
pic_depth	equ	$19000
pic_mirror	equ	$19002
pic_height	equ	$19004
pic_width	equ	$19006
pic_scale_x	equ	$19008
pic_scale_y	equ	$1900a
sine_table	equ	$19830			; words, sine * 512, one per degree, -720 to 809
cosine_table	equ	$198e4			; = sine_table + 90 words

; ---- camera.s (START060.PRG): patched places, routines and variables of the engine
at_drawall	equ	$bbb0			; main loop: all windows are drawn
at_passtime	equ	$bc20			; scheduler of the scripts: time
at_waittime	equ	$ff8e			; script command "wait": time
at_windowstart	equ	$e3fe			; drawing, start of a window
at_windowend	equ	$e4f6			; drawing, end of a window
at_swap		equ	$e36a			; all windows are drawn; next, the screens are swapped
at_pointer	equ	$14972			; mouse: what is under the pointer
follow_process	equ	$e142			; the camera of a window follows a process
draw_windows	equ	$e23c			; draws all windows
draw_view	equ	$13cfa			; draws the 3D view of a window
two_screens	equ	$18fd1			; byte, <> 0 = two screens, shown in turn
drawn_once	equ	$13b52			; byte, 0 = nothing drawn since the 3D view was set up
program_blocks	equ	$18f3c			; long, table of the program blocks
time_clock	equ	$1903a			; long, counted by the game's VBL routine
