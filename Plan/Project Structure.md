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
| Physics rate | 120 per second | thin, fast pens need small steps |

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

- [ ] Create the folders and `project.godot`, with the project name **Pen Fighters**
- [ ] Set renderer, physics engine, physics rate, physics interpolation and stretch mode
- [ ] Set 3D gravity to 98, to match the world scale
- [ ] Name the physics layers: desk, pens, floor, room
- [ ] Add the App screen switcher with one empty screen
- [ ] Add the headless test runner and prove that a broken test makes it fail
- [ ] Add `.gitignore` for `.godot/` and builds
