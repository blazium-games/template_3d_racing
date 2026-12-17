# Review: Racing starter (phase 2)

## What was missing or weak

- Art: the track was 24 grey box slabs, the cars were a red box and a blue box, and the world was a flat green plane under a flat blue background. It read as a prototype, not a racing game.
- Readability: no kerbs, so the edge of the road was a jagged polygon. The stripes were thick boxes that floated above the road.
- Feedback: a lap, a rejected lap, and passing the mid stripe changed only the board text. No sound, no motion, no pause screen (Escape froze the game with nothing on screen to say so).
- HUD: default engine font with a black outline, no panel, no hint of the controls in the game itself.
- Finish scene: a yellow cube on a small green box against a flat sky.
- Media: the phase-1 screenshot and preview showed the box version. There was no header image.

## What changed

- Cars: KayKit City Builder sedan (yours) and police car (the rival), turned to face their direction of travel. `OvalCar` is now a `Node3D` holding the model (`Body`) and a dust emitter. The rival moved from a code-built box to the `RivalCar` node in the scene.
- Track: one ring mesh built with `SurfaceTool`, red and white kerbs on both edges in one `MultiMesh`, flat glowing start and mid stripes. Lap geometry (radius 6, stripe angles) is unchanged, so the rules and the demo timings still hold.
- Scenery: KayKit Forest trees and rocks around the oval (fixed seed, so the layout never changes), bushes in the infield, two street lamps at the start line, four KayKit buildings on the far side.
- Lighting: procedural sky, sun with shadows, filmic tonemap with a little saturation, light glow and fog.
- Feedback: mid stripe passed = tick sound and a stripe pulse; lap counted = confetti at the start stripe, chime, board pop, light shake; no lap = error tone, red board flash, stronger shake; Escape = "Paused / Esc to resume" veil and a soft tone. Dust trails the car while it moves.
- HUD: m5x7 pixel font, lap board on a dark panel (#231C37) with a purple accent bar (#AD41DE), a control hint at the top right, "Made with Blazium" at the bottom right.
- Finish scene: your car on a purple podium, trees, falling confetti, a win chime, a "Race complete" banner. Node names `Follow`, `Deck`, `FinishWord` are kept.
- Capture tool: captions use the same font; `DEMO_NO_CAPTIONS=1` hides captions and the HUD for clean header frames.
- Docs: README header, screenshot and video use absolute URLs, plus "Publish on Blazium Games" and "Credits". `assets/CREDITS.md` lists every copied file. `docs/.gdignore` keeps docs out of the import.
- Media: new header, screenshot, and a 19 s preview with sound.

## Still left

- Driving is still one-dimensional: W and S move along a fixed circle. There is no steering, speed, or collision with the rival. That is the next step for anyone extending the starter (see docs/engineer.md).
- The rival does not race you: it has no lap count and cannot win.
- No music loop; only short interface tones. There is no engine sound.
- The first headless import of the KayKit `.gltf` files prints `ERROR: Parameter "t" is null.` once per model during "Saving". A second import is clean and the models load and render correctly; the message comes from the engine's importer, not from this project.
- The engine still crashes on shutdown (exit 127 under Git Bash, 139 for the headless console). This is a known engine issue, not specific to this starter.
