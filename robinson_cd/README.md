# Robinson's Requiem: the 3D view

The 3D view is drawn by new code in all five programs (CD: START.PRG, START040.PRG, START060.PRG; disks: START.PRG,
START060.PRG). The files are in `shared/`, `textured.s` in this folder: the disk version draws the ground in flat
colours only. What the original does and what is different here:

| Source | What it does |
|---|---|
| `landscape.s`, `sines.i` | ground, sky, bridges and roofs: every square of the map is drawn from its four corners, each at its exact place; the original draws a square up to a cell beside its place. The search for what is under the mouse pointer finds what the picture shows. After such a search the original can draw a few lines of a bridge or roof outside the picture, also into other memory |
| `sprites.s` | plants, objects and animals get place and size from the exact position of the camera; in the original they jump to and fro by some pixels when the camera moves |
| `flat.s` | ground, bridges and roofs in flat colours: CD with the menu setting "level of detail: low", disks always. The original draws a wrong edge, writes beside the picture or crashes when a strip is wider than 128 pixels, reaches far out of the window or is cut at an odd address |
| `textured.s` | textured strips: a strip of 65 to 128 pixels whose slanted edge goes down by 2 or 3 lines takes its slope from memory beside the engine's table, so that the edge is drawn differently from one start of the game to the next; here the slope is calculated |
| `steps.s` | all programs but START060.PRG: the camera of the 3D view is the one of the scripts, one picture per step |
| `camera.s` | START060.PRG only: the scripts move the camera in steps; here pictures are drawn between them, at even distances in time. The game's speed is unchanged |

In the original a click into the view near a bridge or roof, or the setting "level of detail: low" at some places of the
jungle, can end the game with a bus error or an illegal instruction.

`original/` has the commented disassembly of the routines that are replaced.

## Limits

Distances are in map units: a square of the map has 16, a step of the hero 32.

- The landscape does not look the same as in the original. The original draws the ground beside its exact place when the
  view is not along an axis of the map (about 27 pixels at 30 degrees, up to 155 at 45). It also chooses the texture of a
  square by the direction of view; here a square always has the same one, a wall that of its highest corner.
- Animals and other moving objects move in the steps of their scripts, in the original, too.
- Ground nearer than 16 units is drawn only where it lies at least 4 units below the eye. Higher banks jump at the bottom
  of the picture when the eye is low (in water), as all near ground does in the original.
- Bridges, roofs and rock over the ground (the second layer) are drawn up to the camera, and where the camera's plane
  cuts through them the cut shows their texture: with the eye in the rock the picture is rock. The original draws
  nothing of them nearer than 16 to 32 units. Their faces are textured flat, not in perspective; near ones show that.
  A cliff of the ground itself is missing where it is nearer than 16 units, as in the original.
- The line between ground and sky can lie one line too low.
- Disk version: a picture takes about a third more instructions than the original's (counted in the emulator).
- CD version: level of detail low has the new ground, too. On a 68030 a picture takes about 1.3 to 1.5 times as long as the
  original's with this setting, but still less than half as long as one with level of detail high (calculated, not
  measured on a machine): the work for each square of the map does not get less with flat colours.

START060.PRG only:

- A picture that takes longer than the ones before it comes late: the movement is slower for that one picture and
  catches up over the next steps of the scripts. Where the pictures take 2 and 3 vertical blanks in turn, all are shown
  after 3.
- From 5 vertical blanks per picture on there are no pictures in between, as in the original. The view is one step of
  the scripts behind them then, as it is with faster pictures.
