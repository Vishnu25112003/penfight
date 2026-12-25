---
type: register
---
# File Register

Every file in the project. Back to [[Start Here]]. Add a row whenever a file is created, renamed or removed.

## Plan files

| File | Folder |
|---|---|
| [[Decisions and Doubts]] | Plan |
| [[File Register]] | Plan |
| [[Game Rules]] | Plan |
| [[Look and Feel]] | Plan |
| [[Project Structure]] | Plan |
| [[Record]] | Plan |
| [[Rules for the Team]] | Plan |
| [[Setup]] | Plan |
| [[Site Reference Guide]] | Plan |
| [[Start Here]] | Plan |
| [[Status]] | Plan |
| [[Classroom]] | Art |
| [[Desk]] | Art |
| [[Faces]] | Art |
| [[Paper and Icons]] | Art |
| [[Pen Box Model]] | Art |
| [[Pens]] | Art |
| [[Android Release]] | Release |
| [[Phone Performance]] | Release |
| [[Test Plan]] | Release |
| [[iPhone Release]] | Release |
| [[Class Ranking]] | Screens |
| [[Corridor Rooms]] | Screens |
| [[Friend Desk]] | Screens |
| [[Home Menu]] | Screens |
| [[Home Screen]] | Screens |
| [[Info Pages]] | Screens |
| [[Instant Match]] | Screens |
| [[League Pages]] | Screens |
| [[Loading Screen]] | Screens |
| [[Local Players]] | Screens |
| [[Match Desk]] | Screens |
| [[Match Moments]] | Screens |
| [[Match Review]] | Screens |
| [[Pause Menu]] | Screens |
| [[Pen Box]] | Screens |
| [[Pen Picker]] | Screens |
| [[Player Card]] | Screens |
| [[Result Screen]] | Screens |
| [[Sign In]] | Screens |
| [[Solo Championship]] | Screens |
| [[Solo Entry]] | Screens |
| [[Tournaments]] | Screens |
| [[Backend]] | Systems |
| [[Camera]] | Systems |
| [[Flick and Aim]] | Systems |
| [[Online Play]] | Systems |
| [[Pen Physics]] | Systems |
| [[Rivals]] | Systems |
| [[Save]] | Systems |
| [[Sound]] | Systems |
| [[Turn and Round Flow]] | Systems |

## Reference images

For looking at only. Never copy these into the game.

- [[aiming.jpg]]
- [[class ranking.jpg]]
- [[community tournament.jpg]]
- [[empty desk.jpg]]
- [[friend desk.jpg]]
- [[home menu.jpg]]
- [[home phone.jpg]]
- [[home saved match.jpg]]
- [[instant desk.jpg]]
- [[loading.jpg]]
- [[local players.jpg]]
- [[match point.jpg]]
- [[match review.jpg]]
- [[past season.jpg]]
- [[pause menu.jpg]]
- [[pen box.jpg]]
- [[pen picker.jpg]]
- [[player card.jpg]]
- [[playoffs.jpg]]
- [[result.jpg]]
- [[scores.jpg]]
- [[solo entry.jpg]]
- [[standings.jpg]]
- [[tournaments phone.jpg]]
- [[tournaments.jpg]]

## Game files

| File | What it does | Page | Added by | Date |
|---|---|---|---|---|
| `.gitattributes` | Git LFS tracking for art, sound and fonts (not the Plan images) | [[Setup]] | Claude | 25 Dec 2026 |
| `game/project.godot` | project settings: name, Mobile renderer, Jolt (contact cache off), 240 Hz, gravity 98, layers, stretch | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/main.tscn` | start scene: holds the 3D `Room` and opens the first screen | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/main.gd` | opens the first screen | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/autoload/app.gd` | App autoload: screen switcher on a layer above the classroom | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/screens/empty_screen.tscn` | placeholder first screen | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/tests/test_runner.gd` | headless test runner; also runs every `test_*` in `tests/suites/` (240 checks in all); exits 1 when any test fails | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/*/.gitkeep`, `blender/.gitkeep` | keep empty folders in Git (removed from `match/` and `data/pens/`, which now have files) | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/match/pen_data.gd` | PenData resource: one pen's size, shape and physics | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/pen.gd`, `pen.tscn` | a pen: builds shapes from PenData; flick, roll damp, settling, limits | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/pen_physics.gd` | shared physics numbers: desk, stopped and out limits, flick strength | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/pen_watch.gd` | decides when pens have stopped and which are out | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/desk_body.tscn` | physics desk (5.5 x 8) and floor, with a plain placeholder look | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/physics_lab.gd`, `physics_lab.tscn` | Pen Physics lab: two pens, flick through FlickAim, sliders, save | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/data/pens/*.tres` | one file per pen: first_bench, needle, rubber_raja, top_heavy, gel_gundu, steel_sir, triangle_crown | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/game_rules.gd` | the Game Rules as plain code: round end, replay, turn order, match length, rotation, opener setting | [[Game Rules]] | Claude | 25 Dec 2026 |
| `game/match/match_rules.gd` | MatchRules: match states, turns, rounds, records and saving, with no 3D | [[Turn and Round Flow]] | Claude | 25 Dec 2026 |
| `game/tests/suites/test_match_rules.gd` | match flow tests, including the recorded 3-2 match with saves (58 checks) | [[Turn and Round Flow]] | Claude | 25 Dec 2026 |
| `game/match/flick_aim.gd` | FlickAim: pick, pull line, power limit, cancel, vibration, push; reach check for the camera | [[Flick and Aim]] | Claude | 25 Dec 2026 |
| `game/tests/suites/test_flick_aim.gd` | Flick and Aim tests (40 checks) | [[Flick and Aim]] | Claude | 25 Dec 2026 |
| `game/tests/suites/test_game_rules.gd` | a test for every rule in Game Rules (56 checks) | [[Game Rules]] | Claude | 25 Dec 2026 |
| `game/tests/shot_sim.gd` | random shots with pass-through and rest checks | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/tests/pen_stress.gd` | the 1,000-shot test | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/tests/tools/measure_pens.gd` | prints slide, turn and rest time for each pen | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/tests/tools/replay_shot.gd` | replays one stress-test shot frame by frame | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/.gitignore` | ignores `.godot/` and builds | [[Setup]] | Claude | 25 Dec 2026 |
| `game/CREDITS.md` | source and licence of outside files | [[Setup]] | Claude | 25 Dec 2026 |

## Blender files

| File | Exported to | Page | Added by | Date |
|---|---|---|---|---|
