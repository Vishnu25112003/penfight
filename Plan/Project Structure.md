---
type: technical
---
# Project Structure

Back to [[Start Here]].

## Engine choices

| Choice | Value | Why |
|---|---|---|
| Language | GDScript | matches the installed skills and tools |
| Renderer | Mobile | main target is phones |
| 3D physics | Jolt | Godot's current default for new 3D projects |
| World scale | 1 unit = 10 cm | real pen sizes are too small for stable physics |
| Physics rate | 240 per second (was 120) | thin, fast pens need small steps. 120 let a full-power pen pass through the Needle; see [[Pen Physics]] |

## Folders

```text
pen_fighters/        project folder
  Plan/                this Obsidian vault (ignored by Godot)
  blender/             .blend source files
  game/
    project.godot
    CREDITS.md
    autoload/          app.gd, save.gd, sound.gd
    data/pens/         one .tres per pen
    data/rivals/       one .tres per rival
    match/             match_desk.tscn, pen.tscn, aim.gd, match_rules.gd
    room/              classroom.tscn, chalkboard.tscn
    screens/           one scene per page in Screens
    ui/                theme.tres and shared parts
    art/  sound/  fonts/
    tests/             test_runner.gd
```

## Main parts

- **App** switches screens. The classroom stays loaded behind every menu.
- **Match rules** is plain code with no 3D nodes, so tests can run it quickly. It works for local, solo and online.
- **Pen data** is a Resource: name, model, mass, friction, bounce, balance point, shape.
- **Match desk** runs the 3D part and reports "pens stopped" and "pen fell" to the rules.

## To-do

- [x] Create the folders and `project.godot`, with the project name **Pen Fighters**
- [x] Set renderer, physics engine, physics rate, physics interpolation and stretch mode
- [x] Set 3D gravity to 98, to match the world scale
- [x] Name the physics layers: desk, pens, floor, room
- [x] Add the App screen switcher with one empty screen
- [x] Add the headless test runner and prove that a broken test makes it fail
- [x] Add `.gitignore` for `.godot/` and builds

## How it was built

- **Screens:** the `App` autoload (`game/autoload/app.gd`) owns a CanvasLayer. `App.show_screen(&"name")` loads `res://screens/name.tscn`, frees the old screen and emits `screen_changed`. `main.tscn` holds the 3D `Room` node, which stays loaded, and opens `empty_screen` first.
- **Settings:** set in `game/project.godot`. Window override is 540 x 960 on desktop, base 1080 x 1920. Orientation is "sensor", so landscape also works. ETC2/ASTC texture import is on for phones. Up to 12 physics steps per frame are allowed. Jolt settings were added on [[Pen Physics]].
- **Jolt:** Godot cannot report which physics engine is running. The test checks the setting, and Jolt is also the 4.8 default.
- **Empty folders** hold a `.gitkeep`, so Git keeps them.

## Run the tests

```bash
cd game
godot --headless --import          # after a fresh checkout
godot --headless --fixed-fps 240 --script res://tests/test_runner.gd ; echo $?   # 0 = all passed
```

The `ERROR: App: no screen at res://screens/no_such_screen.tscn` line is expected. One test asks for a missing screen on purpose.

