; Addresses in the original START.PRG: offsets in the text segment (offset in the
; file = + $1c).

BSSEND		equ	$1b95e			; text + data + BSS
FREE		equ	$a076			; two sound buffers of the original, all zero:
FREESIZE	equ	2*3936			; room for added code

; ---- patched places
at_first	equ	$c50c			; memory.s: first instruction
at_mshrink	equ	$1ec0
at_debugger	equ	$1fc6			; debugger.s: flag at the start
at_debugged	equ	$1fe0			; datadir.s: behind the test for a debugger
at_getpath	equ	$200a			; end of the start code: current drive and folder
at_layout	equ	$1f18			; start of screens and heap
at_laidout	equ	$1f8a			; screens and heap are set up
at_soundbuf	equ	$9410
at_soundclear	equ	$9454
at_scroll	equ	$71fe			; scroll.s: second screen of the page scroller
at_opendisk	equ	$2ede			; getbpb.s: open a file, is there a disk?
at_createdisk	equ	$2fa0			; create a file, the same
at_keyboard	equ	$3366			; quit.s: keyboard interrupt
at_command	equ	$c67a			; interpreter: next script command
at_lastkey	equ	$269e
at_exit		equ	$2034
at_screen	equ	$24f2			; supervidel.s
at_filebuffer	equ	$25ac			; filebuffer.s: the screens have changed places
at_mainloaded	equ	$13076			; protect.s: the main script is loaded
at_diskcheck	equ	$c136			; never called
at_c2p		equ	$79f0			; c2p.s
at_filmshow	equ	$8a88			; films.s: a frame is decoded
at_filmcopy	equ	$8ac4			; copies one line to the visible screen
at_rate		equ	$9238			; mixer.s
at_mixmusic	equ	$99d4
at_mixeffects	equ	$9a14
at_effectstart	equ	$92da			; effects.s: an effect starts
at_effectmix1	equ	$9f12			; mixing of an effect, first voice of a side
at_effectmix2	equ	$9f98			; the same, second voice
at_notevolume	equ	$a060			; volume.s: start of a note, volume
at_effectswitch	equ	$c3d4			; sounds.s: jump table of the script commands: effects on, off
at_vgamode	equ	$24e6			; vga.s: Setscreen has set the mode
at_codectable	equ	$9484			; codec.s
at_codecvalue	equ	$948c
at_codecadc	equ	$bf6a
at_filmopen	equ	$10ff2			; filmclick.s: script command, open a film
at_scriptvolume	equ	$11790			; sounds.s: script command, effect: its volume
at_mouse	equ	$11b38			; click.s: script command, read the mouse
at_scriptmod	equ	$1236c			; divide.s: script function, remainder
at_scriptdiv	equ	$1237a			; script function, division
at_scriptloaded	equ	$13234			; scripts.s: a script is loaded, not the main one
at_unpack	equ	$13240			; pointer.s: a packed file is unpacked
at_nextfile	equ	$1374e			; music.s: search for the file behind the
at_nofile	equ	$1377e			; released one; there is none
at_flagread1	equ	$49c6			; mirror.s: fenclip1
at_flagread2	equ	$49fc			; fenclip2
at_flagread3	equ	$4c1a			; cdestofen
at_flagread4	equ	$4d74			; acdestofen
at_flagread5	equ	$51f4			; cdectofen
at_flagread6	equ	$5308			; acdectofen
at_flagread7	equ	$5642			; sdestofenin
at_flagread8	equ	$57cc			; asdestofen
at_flagread9	equ	$5bc0			; sdectofen
at_flagread10	equ	$5dc2			; ndectofen
at_flagread11	equ	$5ef6			; andectofen
at_flagread12	equ	$6356			; ndestofen
at_flagread13	equ	$6514			; andestofen
at_flagread14	equ	$e37e			; deptopix
at_flagread15	equ	$e41a			; deptopi1
at_flagread16	equ	$eed6			; affidum7
at_flagread17	equ	$f2ee			; fenetre31
at_flagread19	equ	$14bf4			; the same in the 3D view: landtop4
at_flagread18	equ	$14d78			; spritaff3
at_flagread20	equ	$18efa			; zoomtofh
at_flagwrite1	equ	$d7da			; cputmap4
at_flagwrite2	equ	$e088			; putmapin
at_flagwrite3	equ	$ef44			; nouvdump
at_flagwrite4	equ	$efb2			; affichsuit
at_flagwrite5	equ	$f09e			; inouvlink
at_flagwrite8	equ	$14b1c			; the same in the 3D view: nouvsland
at_flagwrite7	equ	$17bf2			; barspr4
at_address1	equ	$48d8			; destofen
at_address2	equ	$e404			; deptopi1
at_address6	equ	$136d8			; shrink12c
at_address7	equ	$136f4			; shrink12d
at_address8	equ	$14b7a			; the same in the 3D view: landtopix
at_address9	equ	$15412			; pointpix
at_address10	equ	$15438			; pointpix
at_address11	equ	$18e70			; zoomtofen
at_moved1	equ	$136e6			; shrink12c
at_moved2	equ	$13702			; shrink12d

; ---- routines
exit_routine	equ	$206a			; leave supervisor mode, Pterm0
timerb_routine	equ	$2280			; Timer B off, vectors $70 and $120
wait_flip	equ	$257c			; wait until the video address is taken
show_front	equ	$2588			; video address = screen_front
read_mouse	equ	$2610			; d0/d1 = position, d2 = buttons
heap_alloc	equ	$2b4a			; the engine's allocator, d0 = size
ask_open	equ	$2eca			; BIOS Getbpb for the current drive
ask_create	equ	$2f8c			; the same
set_path	equ	$3068			; Dsetpath, a0 = path
keyboard_off	equ	$31e8			; vector $118
key_matrix	equ	$3378
sound_off	equ	$924c
music_stop	equ	$986a
mix_music	equ	$99da			; places to go on in the sound interrupt
mix_effects	equ	$9a1a
mix_done	equ	$9b2a
effect_end	equ	$a02a
next_command	equ	$c67e
store_value	equ	$c96a			; d7 = value for a variable of the script
effects_on	equ	$1110e			; (only in a comment of sounds.s) script commands
effects_off	equ	$11118
script_operand	equ	$11dbe			; d6 = d7, d7 = next value of the script
script_value	equ	$11dc0			; d7 = next value of the script
set_script	equ	$13862			; enters a loaded script into the list

; ---- variables
script_volume	equ	$192bc			; byte: volume of an effect in the script
effect_volume	equ	$192f4			; byte: the same, for the voice
effect_flag	equ	$192f2
start_sp	equ	$a			; stack pointer at the start of the program
malloc_start	equ	$26			; memory block of the game; written once, never read
screen_front	equ	$32			; visible screen, swapped with screen_back
screen_back	equ	$36			; screen that is drawn
unpack_buffer	equ	$42			; files are read to here before they are unpacked
debugger	equ	$63			; byte: the trace vector is not TOS's
vbl_count	equ	$78			; word
heap_start	equ	$7c
heap_top	equ	$80			; end of the engine's heap
modifiers	equ	$3a4d			; Shift, Control, Alt as in Kbshift
last_key	equ	$3a4e			; character of the last key
row_a0		equ	$7922			; c2p: what to add to a0 at the end of a line
row_a1		equ	$7924			; c2p: the same for a1
c2p_width	equ	$7926			; c2p: width / 16 - 1
film_newcolours	equ	$7bde			; byte: the frame has a new palette
film_lines	equ	$7d24			; 200 pointers into screen_back, 0 = not changed
step_table	equ	$bf58			; mixer: pointer, step per output sample for each period
rate_used	equ	$bf5c			; index of the rate the sound was set up with
volume_table	equ	$bf5e			; pointer, 64 rows of 256 bytes
zero_sample	equ	$bf64			; four zero bytes
codec_values	equ	$bf68			; 7 words for Soundcmd
sound_rate	equ	$c000			; index of the output rate
music_voices	equ	$c00c			; 4 of 32 bytes: left, right, left, right
fx_voices	equ	$c08c			; the same
fx_used		equ	$c118			; bits of the effect voices in use
music_volume	equ	$c11c			; 0-127
buffer_count	equ	$c122			; samples per sound buffer - 1
sound_buffer	equ	$c124			; pointer to the sound buffer to fill
opcodes		equ	$c1d2			; jump table of the script commands
pending_lines	equ	$145cc			; lines below a slanted bottom edge that the strip routine has not drawn yet
script_list	equ	$1918a			; (only in a comment of protect.s)
files_end	equ	$19192			; end of the loaded files
pointer_state	equ	$191c9			; byte: negative = the mouse pointer is off
pointer_lock	equ	$191ca			; byte: -1 = free
pointer_late	equ	$191cb			; byte: to be removed from the hidden screen
kept_click	equ	$191cc			; byte: buttons, byte: blanks left
pointer_old	equ	$191d0			; long: last position
main_object	equ	$191da			; pointer: variables of the main script
film_main	equ	main_object		; filmclick.s
check_wanted	equ	$191fa			; (only in a comment of protect.s)
copy_screen	equ	$19202			; byte: 1 = copy the visible screen to the hidden one
mirror_put	equ	$19204			; byte: flag of the picture that is being put
mirror_new	equ	$19266			; byte: flag of the picture that is being shown
load_palette	equ	$192a2			; byte: load the palette at the next vertical blank
song		equ	$192d0			; pointer: the song that plays or played last

; ---- other values
mix_shift	equ	3			; mixer.s: a voice at full volume = sample * 64

; ---- 3D view: landscape.s, sprites.s, flat.s, camera.s (the same files as for the CD version)
at_heights	equ	$18b52			; landscape.s: a 3D window is opened: table of heights
at_heightskip	equ	$18b58			; the filling of that table
at_skyline	equ	$18544			; sky: line of the horizon
at_skyscroll	equ	$1855e			; sky: scroll position
at_skyodd	equ	$18582
at_skywords	equ	$18680
at_language	equ	$2706			; start: branch behind "language 8"
at_plantcell	equ	$17b4c			; sprites.s: a plant, height of its cell
at_objectpos	equ	$14c32			; an object, its place on the screen
at_flatslope	equ	$15f00			; flat.s: ground strip in flat colours: slope of the top edge
flatslope_end	equ	$15f52
at_flatcut1	equ	$15f66			; lines cut off at the top, lower end of the edge at the left
at_flatclip1	equ	$15f7e			; clipped at a side
flatclip1_end	equ	$15f96
at_flatcut2	equ	$16082			; the same, lower end at the right
at_flatclip2	equ	$1609a
at_roofslope	equ	$162ac			; strip of a bridge or roof in flat colours: slope of the bottom edge
roofslope_end	equ	$1630a
at_roofstart1	equ	$1631a			; counter and slope, lower end at the left
roofstart1_end	equ	$1633c
at_roofclip1	equ	$16348			; clipped at a side
at_roofodd	equ	$163ea			; a line that begins at an odd address
at_roofstart2	equ	$1640a			; lower end at the right
roofstart2_end	equ	$1642c
at_roofclip2	equ	$16438
roofflat_end	equ	$164f2			; end of the strip
corners_code	equ	$14e24			; corners of the view (original/corners.s)
corners_end	equ	$1514a
rowstart_code	equ	$15298			; start of a row on the screen (original/rowstart.s)
rowstart_end	equ	$1530c
rows_code	equ	$17c9a			; the rows (original/rows.s)
rows_end	equ	$18504
rowsetup_code	equ	$18856			; set-up of the rows (original/rowsetup.s)
rowsetup_end	equ	$18b26
heights_code	equ	$18b60			; filling of the table of heights (original/heights.s)
heights_rest	equ	$18bdc			; what the original does behind it
c2p_loop	equ	$79fe			; the loop of the conversion to bitplanes (original/c2p.s)
c2p_end		equ	$7bd6
camera_end	equ	$15016			; end of camera and sine
place_tables	equ	$18436
tables_end	equ	$18504
place_plants	equ	$15d70			; plants to typerec
plants_end	equ	$15e60
piece_end	equ	$18436			; end of ground, row and piece
place_faceslab	equ	$15016
faceslab_end	equ	$1514a
free_language	equ	$270a			; choice of a language, video mode for it
language_done	equ	$2834			; end of that routine
free_values	equ	$4050
free_values_end	equ	$4088
free_copy	equ	$46d6			; copy of a rectangle of the screen
free_copy_end	equ	$48a0
free_command1	equ	$d44c			; script commands that no table names
free_command1_end	equ	$d49e
free_command2	equ	$e75e
free_command2_end	equ	$e798
free_branch1	equ	$3f92			; code between two unconditional branches
free_branch1_end	equ	$3fd4
free_fade	equ	$13f96			; fading volume of a sound
free_fade_end	equ	$1404e
free_search	equ	$14dc2			; search through the cells of the map
free_search_end	equ	$14e18
free_branch2	equ	$15a5e
free_branch2_end	equ	$15a9a
draw_objects	equ	$14d44			; objects of the window farther than d0 (original/object.s)
object_next	equ	$14c38			; in it: behind the instruction at at_objectpos,
object_drawn	equ	$14d0c			; the end for one object
draw_strip	equ	$15ad2			; a strip of the ground
draw_roofstrip	equ	$15bb6			; a strip with a slanted bottom edge (second layer)
draw_plant	equ	$17b1e			; the plant of a cell (original/plant.s)
plant_next	equ	$17b52			; in it: behind the instruction at at_plantcell,
plant_draw	equ	$17c72			; the call of the drawing routine,
plant_drawn	equ	$17c76			; behind that call
draw_sky	equ	$18504			; (original/sky.s)
map_columns	equ	$14570			; pointer: address of each map column
height_table	equ	$14580			; pointer: y of 256 heights at 50 distances
right_edge	equ	$145a0			; last column of the window
cell_height	equ	$145b2			; height of the cell being drawn
strip_left	equ	$145b8			; left edge of the strip being drawn
slope_table	equ	$14588			; pointer: pixels per line for 64 heights and 64 widths
strip_width	equ	$145ce			; width of the strip being drawn - 1, not clipped
strip_from	equ	$145d0			; its left edge, not clipped
shade		equ	$145c2			; haze of the row
view_window	equ	$145c4			; pointer: window record of the view
search_on	equ	$145da			; byte: the cell under the mouse pointer is searched, nothing is drawn
search_x	equ	$145dc			; x of the pointer
head_depth	equ	$14ac4			; depth of the next object of the window
head_object	equ	$14ac6
texture_step	equ	$15e60			; long: step in the texture per pixel, integer | fraction swapped
roof_slanted	equ	$17c7e			; byte: the bottom edge of a strip of the second layer is slanted
roof_right	equ	$17c8e			; that edge: y at its right end,
roof_lower	equ	$17c90			; its lower
roof_upper	equ	$17c92			; and its upper end
no_hotspot	equ	$18e60			; default hot spot: centre of the picture
objects		equ	$191b8			; pointer
view_left	equ	$19228			; the window on the screen
view_bottom	equ	$1922e
pic_address	equ	$1925c			; an object on the screen
at_drawall	equ	$c59e			; main loop: all windows are drawn
at_passtime	equ	$c610			; scheduler of the scripts: time
at_waittime	equ	$106da			; script command "wait": time
at_windowstart	equ	$ecce			; drawing, start of a window
at_windowend	equ	$edca			; drawing, end of a window
at_swap		equ	$ec40			; all windows are drawn; next, the screens are swapped
at_pointer	equ	$153e0			; mouse: what is under the pointer
follow_process	equ	$e9fa			; the camera of a window follows a process
draw_windows	equ	$eb08			; draws all windows
draw_view	equ	$14738			; draws the 3D view of a window
two_screens	equ	$19235			; byte, <> 0 = two screens, shown in turn
drawn_once	equ	$14590			; byte, 0 = nothing drawn since the 3D view was set up
program_blocks	equ	$1919e			; long, table of the program blocks
time_clock	equ	$1929e			; long, counted by the game's VBL routine
pic_left	equ	$19260
