# Racing

![Racing](https://raw.githubusercontent.com/blazium-games/template_3d_racing/master/docs/media/header.png)

![Racing screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_racing/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_racing/blob/master/docs/media/preview.mp4)

Drive one oval. Hold stride north. A lap counts only when the car crosses the start stripe.

Follow-on scene: `scenes/finish.tscn`.

## What you get

- An oval track seen from above, with red and white kerbs, trees, rocks, and a row of buildings. You drive the blue sedan; a police car laps on its own. A white start stripe and a yellow mid stripe mark the lap.
- A lap board in the corner (m5x7 pixel font, Hub colours). Two laps open `scenes/finish.tscn`, where your car stands on a podium under confetti.
- One reject rule: a lap counts only if you drove forward past the yellow mid stripe before crossing the white stripe. Backing over the white stripe shows "No lap" on the board, flashes it red, shakes the camera, and plays an error tone.
- Feedback for each rule: a tick and a stripe pulse when you pass the mid stripe, confetti, a chime, and a board pop when a lap counts, dust behind the car while it moves, and a "Paused" veil on Escape.
- CC0 art and sound from KayKit, obsydianx, and managore. See Credits.
- Pause on Escape, Autowork tests for the lap rules, and a scripted demo in `tools/capture/`.

## How to play

- Hold W (or d-pad up) to drive forward around the oval.
- Hold S (or d-pad down) to back up. Backing up never counts toward a lap.
- Escape (or Start) pauses and resumes.
- A, D, Space, and F are mapped in the input map but this starter does not use them yet.

## Where to start editing

- `scripts/rules.gd`: lap counting and the mid-stripe reject. Autowork tests it in `tests/gdscript/test_loop.gd`.
- `scripts/presenter.gd`: input, car and rival movement, the road ring, kerbs, scenery, the lap board, and the feedback (sounds, confetti, shake, pause veil).
- `scenes/opener.tscn`: camera, sky, stripes, both cars, sounds (`Chimes`), and the HUD (`Board`).
- `scenes/finish.tscn`: the scene you reach after two laps.
- `tools/capture/capture.tscn`: open it and press F6 to watch the scripted demo. It prints `demo: PASS` when the loop and reject both work. Set `DEMO_NO_CAPTIONS=1` to hide its captions and the HUD for clean frames.
- `assets/`: the CC0 models, textures, sounds, and font. Swap a car by changing the `Body` instance under `OvalCar` or `RivalCar`.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

The shared input map: WASD or the d-pad moves (stride actions). Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action. This starter reads stride north, stride south, and pause. See How to play above.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_race, wipe_oval, set_halt, exercise_race`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, installed from the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## Credits

Models, textures, sounds, and the font are CC0. The list of packs, authors, and files is in [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
