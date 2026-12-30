# Ishar 1, 2, 3 and Robinson's Requiem on the Falcon: patches

Changes to the Falcon programs of six games by Silmarils: Ishar 1, 2 and 3 (disks), Ishar 3 (CD), Robinson's Requiem
(disks and CD). No manual needed, TT RAM and SuperVidel are used, better sound on a 68040 and up, a key to quit, many
faults of the originals corrected. This folder has the sources only, no files of the games.

## Build

    ./patch.py FOLDER_WITH_THE_ORIGINALS OUTPUT_FOLDER

The checksums of the originals tell which game it is. The originals are only read; the output folder must be another
one. The same originals always give the same programs. Needs python3 and vasm (`vasmm68k_mot`,
http://sun.hasenbraten.de/vasm, `make CPU=m68k SYNTAX=mot`; tested with 2.0f) in the PATH.

| Game | Originals | md5 | Written |
|---|---|---|---|
| Ishar 1, disks | START.PRG | 6aef2f3d5866e0fadef2b74b986f05fc | START.PRG |
| Ishar 2, disks | START.PRG | fa17dc511faab8b4e78b1f2239375cba | START.PRG |
| Ishar 3, disks | START.PRG | b066b29602d0275492c9454d85c9e5c2 | START.PRG |
| Ishar 3, CD | START.PRG | a7c21c310f898f963729cd2dc5a58145 | START.PRG, START040.PRG, MAIN.FO |
|  | START040.PRG | 199f4c6df1d256f826dd345c3054dfb9 |  |
|  | MAIN.FO | 59a726c7e1215d8f9f37fc0c67a25f05 |  |
| Robinson's Requiem, disks | START.PRG | c21fc219ffde46843df1a8359a41892e | START.PRG, START060.PRG |
| Robinson's Requiem, CD | START.PRG | 39cdbc8832f2de296eba9d6ddd6534d8 | START.PRG, START040.PRG, START060.PRG |
|  | START040.PRG | 9b1172863d6df01fc4c9ed2d65bd576f |  |

Ishar 1 and 2 are packed, patch.py unpacks them. The new programs are not packed.

## Install

    GAME\START.PRG          and START040.PRG, START060.PRG, where the game has them
    GAME\DATA\              all other files of the game; saved games and settings, too

The game's folder can have any name and be on any drive; it must be writable. Without a folder DATA all files are read
beside the program. If there is a folder DATA, files beside the program are not found.

- START.PRG: for every Falcon.
- START040.PRG (CD versions): the same, but it takes the larger films if the disk is fast enough. The originals differ
  in the same way; START.PRG always plays the small films.
- START060.PRG (Robinson's Requiem): the 3D view moves smoothly, for fast machines such as the CT60.

The desktop makes the program's folder the current one; a shell has to do the same.

Saved games of the original CD versions are in `C:\ISHAR3.CD` and `C:\ROBINSON.CD`; move them into DATA, with their list
(BACK.INF, BACKSAVE.INF) and the settings (CONFIG.INF).

## Changes in all games

| Source | What it does |
|---|---|
| `protect.s` | the questions about the manual are not asked, and the checks that come later find nothing wrong; the scripts are changed in memory after loading. Not in Robinson's Requiem on CD, whose own data has the questions switched off |
| `memory.s` | program and heap in TT RAM if there is some, screens and sound buffers in ST RAM; own stack, correct size and start of the heap |
| `datadir.s` | the game's files are in the folder DATA |
| `quit.s` | Control+Q ends the program at any point, without a question; the state of the machine is put back |
| `mixer.s` | 68040 and up: sound at 24585 Hz instead of 12292 Hz, interpolated, as loud and bright as in the original; below that the original mixing stays |
| `volume.s`, `effects.s` | the original halves the volume of the music twice and plays all sound effects at full volume; here the music is halved once (6 dB louder), and an effect has the volume that the scripts give |
| `codec.s` | sound set-up: the original reads most of its values for the codec through a register that XBIOS changes, and gets wrong ones; sound chip instead of microphone as input, at the gain the original gets under TOS |
| `supervidel.s` | if the SuperVidel driver is there: drawing through the card's copy of ST RAM |
| `vga.s` | the 200 lines in the middle of a VGA picture |
| `debugger.s` | FreeMiNT is not taken for a debugger: no garbage picture, no BIOS call from the keyboard interrupt |
| `divide.s` | scripts that divide by 0 get the same result as in the original, but no exception, which can end the program under FreeMiNT |
| `music.s` | the music stops when the memory of its song is released; also no crash with more than 240 MB of TT RAM |

patch.py also sets the program flags to $27 (fastload, TT RAM for program and heap, memory protection "supervisor").

## Changes in some games

| Source | Games | What it does |
|---|---|---|
| `films.s` | Ishar 3, Robinson's Requiem | no half-drawn pictures; CD versions: 8 bitplanes, the right speed at 50 Hz (RGB monitor, TV), so that film speech has no gaps, and a corrected file buffer: at some disk speeds the original shows pictures twice or writes over other memory |
| `filmstop.s` | CD versions | a film broken off leaves no sound behind |
| `click.s`, `filmclick.s` | CD versions, Robinson's Requiem | one press ends at most one film |
| `c2p.s` | CD versions, Robinson's Requiem | conversion of pixels to bitplanes: the c2p by Mikael Kalms (public domain, https://github.com/Kalmalyzer/kalms-c2p) as used in ScummVM |
| `diskspeed.s` | CD versions | the test of the disk speed at the start cannot divide by 0 on a very fast disk |
| `sounds.s` | Ishar 3, Robinson's Requiem (one file for each engine) | the menu option Sound(s): OFF silences all sound effects; in the original they go on, and in Robinson's Requiem CD the click is ignored. A deaf hero uses the same switch |
| `scripts.s` | Robinson's Requiem CD | in Spanish, too, no question for a disk in drive A: when the game is on a hard disk; the click on SOUNDS counts |
| `scripts.s` | Robinson's Requiem, disks | the flu cannot turn into health when its counter runs over; wolves do not run through water and stand still at a steep slope |
| `scripts.s` | Ishar 2 | no "Error 15" when a certain creature on Thorm's Island is seen in the evening or at night; the tavern's background sound does not end; opponents are not purple on entering a dungeon; some German texts |
| `pickup.s` | Ishar 3 | a thing on the mouse pointer when the bank or a talk is left stays visible, the party can go on, no houses vanish |
| `folder.s` | CD versions | no fixed folders `\ISHAR3`, `C:\ISHAR3.CD`, `\ROBINSON`, `C:\ROBINSON.CD` |
| `pointer.s` | disk versions | the mouse pointer does not damage a file that is being loaded: Ishar 2 can stop with "Error 15" on entering a place, Robinson's Requiem can load a garbage landscape at a change of the area |
| `getbpb.s` | disk versions | no endless wait on a drive that the BIOS does not know |
| `mirror*.s`, `scroll.s`, `filebuffer.s` | disk versions | needed for TT RAM and SuperVidel |
| `flags.s`, `language.s` | Ishar 3 | a button held on the choice of language neither hangs the game nor ends the logo |
| `scripts_ishar3.s` | Ishar 3 | two faults of the scripts that the DOS version has corrected: a new member of the party loses one of the first arrows or rations, an opponent with exactly 0 points is not removed |
| `people.s` | Ishar 3 CD | the people in the streets of the towns (written into MAIN.FO; `main_fo.s` lists the parts that change this file) |
| `landscape.s`, `sprites.s`, `flat.s`, `textured.s` | Robinson's Requiem (`textured.s`: CD) | the 3D view: exact places, no holes, nothing drawn outside the picture; no crash after a click near a bridge or roof, none with "level of detail: low" |
| `camera.s` | Robinson's Requiem, START060 | pictures between the steps of the game: smooth walking and turning |
| `steps.s` | Robinson's Requiem, all programs but START060 | one picture per step, as in the original |
| `branches.s` | Robinson's Requiem, disks | two branches for routines too far away from the added code |

The 3D view of Robinson's Requiem, both versions, is described in detail in [robinson_cd/README.md](robinson_cd/README.md).

## Folders

- `shared/`: files used by both engines. `shared/cd/`: the CD versions, `shared/disk/`: the disk versions, which have an
  older engine. A file with the same name in both does the same task for the other engine: a change in one usually
  belongs into the other, too.
- one folder per game: `start*.i` (the addresses in the original program), `start*.s` (what goes into the program),
  `protect.s` and what only this game has. `original/` has the commented disassembly of the longer routines that are
  replaced; it is there to be read and is not part of the build.
- `shared/main.s` explains the form of the sources. In every file, a patched place shows the original's instructions as
  comments and the new ones below.

## Files that are not needed

Named nowhere, meant for other computers, or questions about the manual that the new programs do not load. The original
programs may still need the questions.

| Game | Files |
|---|---|
| Ishar 1 | MONSTRE.FO, TELEP.FO |
| Ishar 2 | OLBAR.FO, SHANDAR.FO, VLINGE.FO |
| Ishar 3 (disks) | - |
| Ishar 3 (CD) | LOGO.FO; START.EXE and all *.IO (DOS version) |
| Robinson's Requiem (disks) | BIGPAGE.FO, SETUP.FO, WHISTLE.FO, LAFINS.FO, SFORET2.FO, SMARAIS2.FO, ROBINSON.FO, ROBINSOU.FO, MONSTRE.FO, MONSTREU.FO |
| Robinson's Requiem (CD) | END01S.DAT, INTRO25D.DAT, INTRO25S.DAT, NINA16.DAT, FILMSND4.FO, LAMORT.FO, LOGO.FO, MONSTRE.FO, MONSTREU.FO, PREFS.FO, PREFSD.FO, PREFSU.FO, ROBINSON.FO, ROBINSOU.FO, SETUP.FO, SFORET2.FO, SMARAIS2.FO; START.EXE, INSTALL.BAT, START.BAT, MAIN.USA, MAIN_MAC.USA and all *.IO except BISOU.IO, which is the state in which a new game starts |

## Tested

In Hatari as a Falcon with TOS 4.04, mostly also with EmuTOS and FreeMiNT 1.19 with memory protection:

- new game, saving and loading in all languages, films and title pictures, lost game, Control+Q at many moments
- no TT RAM up to 64 MB, 4 and 14 MB of ST RAM; VGA and RGB; 68030 and 68040
- the places of the questions, reached by changing variables in memory, not by playing
- SuperVidel: only a simulation of its memory

Not tested: a complete game, real speed, a real SuperVidel, a 68060's caches.

## Known limits

- Films of the CD versions: with little memory (4 MB of ST RAM and up to 4 MB of TT RAM) the original player stays in use.
- A click shorter than about 0.1 seconds can be missed when a film is to be skipped.
- Ishar 3: a member of the party who was recruited before these corrections keeps the wrong counters in the saved game,
  and still loses one piece of the first arrows or rations.
- A full or write-protected disk: saving fails as in the original; Control+Q still works.

Robinson's Requiem:

- The landscape does not look the same as in the original, which draws the ground beside its exact place when the view is
  not along an axis of the map. Animals still move in the steps of their scripts.
- CD: "level of detail: low" has the new ground, too. On a 68030 such a picture takes about 1.3 to 1.5 times as long as the
  original's (calculated), still less than half as long as one with high detail.
- Disks: the new ground takes about a third more instructions per picture than the original's (counted in the emulator).
- After a start with SOUNDS: OFF saved, the logo, the intro and the title still have their sounds: the game reads its
  settings after the intro.
- Most films are quieter than in the original, because their scripts ask for less than full volume; film speech is
  unchanged.
- The explored map is one for all areas, as in the original; the DOS version keeps one for each.
- START060.PRG: from 5 vertical blanks per picture on there are no pictures in between.
