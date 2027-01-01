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
| [[New Player Test]] | Release |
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
| `game/project.godot` | project settings: name, Mobile renderer, Jolt (contact cache off), 240 Hz, gravity 98, layers, stretch, room shader globals (sun, ambient, desk edges for pen shadows); phones capped at 60 fps with frame pacing mode 0; starts on `loading.tscn`; boot splash in the loading colour with no image; 1 worker thread | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/export_presets.cfg` | Android debug export (arm64, temporary package ID `com.penfighters.dev`, leaves out `tests/`); builds go to `game/builds/` (not in Git) | [[Setup]] | Claude | 26 Dec 2026 |
| `game/main.tscn` | start scene: the classroom, the placeholder desk, and the first screen | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/main.gd` | opens the home screen; in phone debug builds logs fps, frame times and slow frames every 5 s (`PERF` lines in logcat), the first drawn frame (`FIRST_FRAME`), and starts the performance probe when `user://probe.cfg` exists | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/autoload/app.gd` | App autoload: screen switcher on a layer above the classroom; applies ScreenFit on resize; carries the next match's players (`next_match`) and a kept match to carry on (`resume_match`); caps still screens at 30 fps (`STILL_FPS`, screens say `is_still()`); Android back button (`go_back`: the screen's `back()`, else home) | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/screens/empty_screen.tscn` | placeholder screen (no longer the first screen) | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/tests/test_runner.gd` | headless test runner; also runs every `test_*` in `tests/suites/` (349 checks in all); exits 1 when any test fails or a suite does not load | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/*/.gitkeep`, `blender/.gitkeep` | keep empty folders in Git (removed from `match/`, `data/pens/`, `fonts/`, `ui/`, `room/` and `blender/`, which now have files) | [[Project Structure]] | Claude | 25 Dec 2026 |
| `game/match/pen_data.gd` | PenData resource: one pen's size, shape and physics, plus its model and menu picture | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/pen.gd`, `pen.tscn` | a pen: builds shapes from PenData; flick, roll damp, settling, limits; shows the pen's model, its band colour and its flat shadow | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/pen_physics.gd` | shared physics numbers: desk, stopped and out limits, flick strength | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/pen_watch.gd` | decides when pens have stopped and which are out | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/desk_body.tscn` | the Desk plus the physics floor; used by the lab, tests and main scene | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/physics_lab.gd`, `physics_lab.tscn` | Pen Physics lab: two pens, flick through FlickAim, sliders, save | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/data/pens/*.tres` | one file per pen: first_bench, needle, rubber_dada, top_heavy, gel_gundu, steel_sir, triangle_crown | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/match/game_rules.gd` | the Game Rules as plain code: round end, replay, turn order, match length, rotation, opener setting | [[Game Rules]] | Claude | 25 Dec 2026 |
| `game/match/match_rules.gd` | MatchRules: match states, turns, rounds, records and saving, with no 3D | [[Turn and Round Flow]] | Claude | 25 Dec 2026 |
| `game/tests/suites/test_match_rules.gd` | match flow tests, including the recorded 3-2 match with saves (58 checks) | [[Turn and Round Flow]] | Claude | 25 Dec 2026 |
| `game/match/flick_aim.gd` | FlickAim: pick, pull line, power limit, cancel, vibration, push; reach check for the camera (any desk size) | [[Flick and Aim]] | Claude | 25 Dec 2026 |
| `game/tests/suites/test_flick_aim.gd` | Flick and Aim tests (40 checks) | [[Flick and Aim]] | Claude | 25 Dec 2026 |
| `game/tests/suites/test_game_rules.gd` | a test for every rule in Game Rules (56 checks) | [[Game Rules]] | Claude | 25 Dec 2026 |
| `game/tests/shot_sim.gd` | random shots with pass-through and rest checks | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/tests/pen_stress.gd` | the 1,000-shot test | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/tests/tools/measure_pens.gd` | prints slide, turn and rest time for each pen | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/screens/pen_picker_screen.gd`, `pen_picker.tscn` | everybody's pens, and the pens for one player | [[Pen Picker]] | Claude | 31 Dec 2026 |
| `game/screens/card_screen.gd` | the white card in the darkened room, shared by the local set-up pages | [[Local Players]] | Claude | 31 Dec 2026 |
| `game/ui/pen_tile.gd` | a pen as a button, with weight, grip and slide | [[Pen Picker]] | Claude | 31 Dec 2026 |
| `game/tests/suites/test_pen_picker.gd` | pens from the files, remembered pens, picking, sizes | [[Pen Picker]] | Claude | 31 Dec 2026 |
| `game/screens/local_players_screen.gd`, `local_players.tscn` | who is playing: seats, add, change, take off | [[Local Players]] | Claude | 31 Dec 2026 |
| `game/match/local_group.gd` | the remembered group, and the match it plays | [[Local Players]] | Claude | 31 Dec 2026 |
| `game/ui/player_tile.gd` | a portrait as a button, and the dashed add card | [[Local Players]] | Claude | 31 Dec 2026 |
| `game/tests/suites/test_local_players.gd` | group, setup, screen, sizes, colours for colour-blind players | [[Local Players]] | Claude | 31 Dec 2026 |
| `game/screens/player_card.gd` | the name and face card for one player; opened by Local Players | [[Player Card]] | Claude | 31 Dec 2026 |
| `game/ui/faces.gd`, `game/ui/face_button.gd` | the faces a player can pick, and one face in the strip | [[Player Card]] | Claude | 31 Dec 2026 |
| `game/tests/suites/test_player_card.gd` | names, faces and the keyboard for Player Card | [[Player Card]] | Claude | 31 Dec 2026 |
| `game/tests/tools/beginner_shots.gd` | pretend beginners: how many move the rival's pen within three tries, for a given aiming error and pull | [[Flick and Aim]] | Claude | 31 Dec 2026 |
| `game/tests/tools/replay_shot.gd` | replays one stress-test shot frame by frame | [[Pen Physics]] | Claude | 25 Dec 2026 |
| `game/fonts/anton_regular.ttf`, `patrick_hand_regular.ttf`, `archivo_variable.ttf` | the three fonts, from the Google Fonts repository | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/fonts/*_ofl.txt` | the fonts' licences; they must ship with the game | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/palette.gd` | Palette: every colour and text size in one place | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/theme.tres` | the shared theme (made by `build_theme.gd`; do not edit by hand) | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/tools/build_theme.gd` | builds `theme.tres` from the Palette: `godot --headless --script res://ui/tools/build_theme.gd` | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/double_outline_style.gd` | style box with two outlines, for the second button | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/torn_paper.gd` | draws torn paper edges | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/notebook_page.gd` | NotebookPage: torn lined page that grows to fit its content | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/chit.gd` | Chit: small torn strip for turn messages | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/paper_button.gd` | PaperButton: main, second or small button, 48 dp tall, with press motion | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/motion.gd` | Motion: press, pop, slide, stamp, shake, fade, tilt, and the reduce-motion switch | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/screen_fit.gd` | ScreenFit: 2D base size for portrait and landscape, safe area, 48 dp size | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/ui/gallery.gd`, `gallery.tscn` | gallery of every component: `godot res://ui/gallery.tscn` | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/tests/suites/test_look.gd` | Look and Feel tests (109 checks) | [[Look and Feel]] | Claude | 25 Dec 2026 |
| `game/room/classroom.glb` | the classroom model, exported by `blender/build_classroom.py` (do not edit by hand) | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/classroom_*.png` | textures Godot takes out of the GLB on import | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/textures/*.png` | the Blender script's texture output (ignored by Godot through `.gdignore`) | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/classroom_import.gd` | import step: gives every room surface the baked-light shader and its lightmap, and turns off live shadow casting | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/classroom.tscn` | the room: model, sun, fill light, camera, chalkboard | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/desk_camera.gd` | DeskCamera: reference framing kept on every screen shape, touch reach, walk-round, knockout push, wide desk | [[Camera]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_camera.gd` | Camera tests (63 checks) | [[Camera]] | Claude | 26 Dec 2026 |
| `game/room/classroom.gd` | Classroom: copies the Sun and Environment values into the room shader; swaps the floor lightmap for the wide desk (`wide_desk`) | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/room_baked.gdshader` | unshaded room shader: sun x angle x baked shadow, plus ambient x baked occlusion | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/lightmaps/light_floor.png`, `light_floor_wide.png`, `light_wall.png`, `light_props.png`, `light_sides.png` | baked lightmaps on UV2 (red occlusion, green sun), made by `blender/build_classroom.py`; one floor map per desk size | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/chalkboard.gd`, `chalkboard.tscn` | chalkboard writing: date, thought for the day, homework, score; match mode with names, big chalk scores and one line | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_classroom.gd` | Classroom tests (24 checks) | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/room/desk.gd`, `desk.tscn` | Desk: wooden top with marks, frame, and a collision box the size of the drawn top; standard or wide; tells the pen shadows its edges (`desk_rect`) | [[Desk]] | Claude | 26 Dec 2026 |
| `game/room/desk/desk.glb`, `desk_wide.glb` | desk models, exported by `blender/build_desk.py` | [[Desk]] | Claude | 26 Dec 2026 |
| `game/room/desk/wood_albedo.png`, `wood_rough.png`, `wood_normal.png` | desk wood textures (2048) | [[Desk]] | Claude | 26 Dec 2026 |
| `game/room/desk/marks_standard_1.png`, `marks_standard_2.png`, `marks_wide_1.png` | desk marks layouts (with alpha) | [[Desk]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_desk.gd` | Desk tests (29 checks) | [[Desk]] | Claude | 26 Dec 2026 |
| `blender/build_pens.py` | builds all seven pens (shapes, printed patterns, materials), exports their models and menu pictures; run with `blender -b --python blender/build_pens.py` | [[Pens]] | Claude | 26 Dec 2026 |
| `blender/pens.blend` | the pens scene saved by the build script (edit the script, not this) | [[Pens]] | Claude | 26 Dec 2026 |
| `game/art/pens/<id>.glb`, `<id>_print.png`, `<id>_icon.png` | each pen's model, printed pattern and menu picture (made by `build_pens.py`); `<id>_<id>_print.png` are copies Godot extracts from the models on import | [[Pens]] | Claude | 26 Dec 2026 |
| `game/match/pen_shadow.gdshader` | a pen's flat shadow: the pen flattened on the desk along the sun, cut at the desk's edges | [[Pens]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_pens.gd` | Pens tests (68 checks): names, models fit the physics, band, shadow, phone frame rate | [[Pens]] | Claude | 26 Dec 2026 |
| `game/tests/run_tests.sh` | one command for all automatic tests: import, every suite, a scan of the log for script errors, and `--stress` for the 1,000-shot test | [[Test Plan]] | Claude | 26 Dec 2026 |
| `game/match/match_setup.gd` | MatchSetup: the players' names, colours and pens, who opens round 1, and whether the match is online; to and from JSON | [[Match Desk]] | Claude | 26 Dec 2026 |
| `game/match/match_desk.gd` | MatchDesk: runs a local match on the 3D desk (start spots, whose pen can be flicked, watching the shot, MatchRules, knockout push, wide desk; play this round again; keeping and carrying on a match) | [[Match Desk]] | Claude | 26 Dec 2026 |
| `game/screens/match_desk.tscn`, `match_desk_screen.gd` | the match desk screen: portraits, menu and camera buttons, turn chit, flick label, chalk score, first-flick card, take-it-back tip, small menu and match-won cards | [[Match Desk]] | Claude | 26 Dec 2026 |
| `game/ui/portrait.gd` | Portrait: a player's card in their colour, bright on their turn and dim otherwise, with or without the name strip (outline face until [[Faces]]) | [[Match Desk]] | Claude | 26 Dec 2026 |
| `game/ui/icon_button.gd` | IconButton: dark square button with a drawn menu or camera icon (until [[Paper and Icons]]) | [[Match Desk]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_match_desk.gd` | Match Desk tests (start spots, turns, knockout, full match, cards, camera button, 3 to 6 players, layout on six screen shapes) | [[Match Desk]] | Claude | 26 Dec 2026 |
| `game/match/match_save.gd` | MatchSave: keeps one unfinished match in `user://saved_match.json` (write then rename) | [[Pause Menu]] | Claude | 26 Dec 2026 |
| `game/screens/pause_menu.gd` | PauseMenu: the pause card (round, player tiles with score and round marks, back, play this round again, sound, leave) | [[Pause Menu]] | Claude | 26 Dec 2026 |
| `game/screens/saved_match.tscn`, `saved_match_screen.gd` | "Not over yet": score, whose flick, Carry on and new match (stand-in until Local Players and Home Screen) | [[Pause Menu]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_pause_menu.gd` | Pause Menu tests (card, freeze and resume, play this round again, sound, leave and carry on, mid-shot leave, losing focus, online, saved card, broken file) | [[Pause Menu]] | Claude | 26 Dec 2026 |
| `sound_src/make_sounds.py` | makes every game sound (numpy and scipy, fixed seed) into `game/sound/` | [[Sound]] | Claude | 26 Dec 2026 |
| `game/debug/perf_probe.gd` | phone performance probe (debug builds only): switches parts of the scene off in turn and logs graphics time and slow frames per phase | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `game/ui/logo.gd` | shows the logo everywhere; `PICTURE` swaps it | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `game/screens/legal_screen.gd`, `privacy.tscn`, `terms.tscn`, `game/legal/privacy.txt`, `terms.txt` | the privacy policy and terms inside the game; the words come from Store Listing through `make_pages.py` | [[Info Pages]] | Claude | 31 Dec 2026 |
| `tools/release/make_pages.py` | makes the privacy and terms web pages from the drafts on Store Listing; needs `--email` and `--date` | [[Info Pages]] | Claude | 31 Dec 2026 |
| `game/art/logo/logo.png`, `tools/logo/make_logo.py` | the logo and the script that draws it: `uv run --with fonttools tools/logo/make_logo.py` | [[Paper and Icons]] | Claude | 31 Dec 2026 |
| `game/ui/icons.gd` | every menu icon drawn in code (modes, menu, camera, arrows, crown, podium, trophy) | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `game/ui/icon_view.gd` | one icon as a Control | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `game/ui/stamp.gd` | rubber stamp drawing (tilted word in a box) | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `game/ui/tape.gd` | see-through tape strip with torn ends | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `tools/icon/make_icon.py` | draws the app icon (all Android sizes, adaptive, themed) and the store feature graphic | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `game/art/icon/*.png` | app icon 512 and 192, adaptive foreground, background and monochrome 432 | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `store/feature_graphic.png` | store feature graphic 1024 x 500, first draft | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_paper_icons.gd` | logo in one place, icons draw, tape and torn edges stretch, app icon sizes | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `Plan/Reference Images/app icon.png` | the app icon at several sizes and as an adaptive circle | [[Paper and Icons]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_full_match.gd` | whole local matches with 2, 3 and 6 players, and with reduce motion on and sound off, played to the result sheet with real physics | [[Test Plan]] | Claude | 29 Dec 2026 |
| `game/tests/suites/test_screen_sizes.gd` | every menu screen at five phone and tablet sizes: nothing off screen, something focused | [[Test Plan]] | Claude | 29 Dec 2026 |
| `Plan/Reference Images/store/` (5 pictures) | Google Play screenshots taken on the test phone, 1080 x 2160 | [[Store Listing]] | Claude | 29 Dec 2026 |
| `game/platform/pipeline_cache_fix.gd` | PipelineCacheFix: trims the spare bytes Godot leaves at the end of the saved Vulkan pipeline cache on some phones, so the next start can use it | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_pipeline_cache_fix.gd` | PipelineCacheFix tests (long file trimmed, right, short and strange files left alone) | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `game/match/solo_progress.gd` | SoloProgress: the Solo Championship's saved state (beaten, points, title, defences, the match at stake) and its rules; results written so a pen is never copied or lost | [[Solo Championship]] | Claude | 28 Dec 2026 |
| `game/match/solo_rules.gd`, `game/data/solo/solo_rules.tres` | SoloRules: points per rival, what a loss costs, defence pay and challengers, in one file | [[Solo Championship]] | Claude | 28 Dec 2026 |
| `game/screens/solo_ladder.tscn`, `solo_ladder_screen.gd` | the ladder: eleven rivals, rival card with the stake and its warning, carry on or give up a kept match, challenger and certificate link for champions | [[Solo Championship]] | Claude | 28 Dec 2026 |
| `game/screens/certificate.tscn`, `certificate_screen.gd` | the champion's certificate and Save picture | [[Solo Championship]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_solo_championship.gd` | Solo Championship tests (points file, stakes, pens and points moving, closing the app at each step, title and defences, ladder screen, card fits, certificate) | [[Solo Championship]] | Claude | 28 Dec 2026 |
| `Plan/Reference Images/solo ladder ours.png`, `certificate ours.png` | our ladder with the first rival's card, and the certificate on screen and as the saved picture | [[Solo Championship]] | Claude | 28 Dec 2026 |
| `game/match/name_check.gd` | NameCheck: is a player's name fine (length, characters of any script, links, rude words) and the tidy form to keep | [[Solo Entry]] | Claude | 28 Dec 2026 |
| `game/match/player_profile.gd` | PlayerProfile: the player's own name, saved in `user://profile.json` | [[Solo Entry]] | Claude | 28 Dec 2026 |
| `game/screens/solo_entry.tscn`, `solo_entry_screen.gd` | the Solo Entry sheet: prize pen, name line, I'M IN to the first rival, the tin to the Pen Box; skipped once there is a name | [[Solo Entry]] | Claude | 28 Dec 2026 |
| `game/screens/solo_card.gd` | SoloCard: the home screen's solo card (prize pen, beaten stamp, dots and trophy, Start solo) | [[Home Screen]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_solo_entry.gd` | Solo Entry tests (name check, saved name, five screen shapes, our words, two taps to the first rival, skip with a name, tin and back) | [[Solo Entry]] | Claude | 28 Dec 2026 |
| `Plan/Reference Images/solo entry ours.png` | our home screen with the solo card and our sign-up sheet at phone shape, to compare with `solo entry.jpg` | [[Solo Entry]] | Claude | 28 Dec 2026 |
| `game/match/pen_collection.gd` | PenCollection: the player's pens and chosen pen, saved in `user://pens.json`; how to win each pen; card lines | [[Pen Box]] | Claude | 28 Dec 2026 |
| `game/screens/pen_box.tscn`, `pen_box_screen.gd` | the Pen Box screen: the tin in its own 3D view, pens bright or dark, tap to see and choose, card and buttons, phone and wide layouts | [[Pen Box]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_pen_box.gd` | Pen Box tests (collection and saving, how to win, taps, choosing reaches the next match, shut and back, five screen shapes) | [[Pen Box]] | Claude | 28 Dec 2026 |
| `Plan/Reference Images/pen box screen ours.png` | our Pen Box screen at 1280 x 800, to compare with `pen box.jpg` | [[Pen Box]] | Claude | 28 Dec 2026 |
| `game/room/pen_box/pen_box.glb` | the tin: Base, Foam, Lid (with LidLogo) and Slot1 to Slot7 (from `blender/build_pen_box.py`) | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `game/room/pen_box/tin_base_color.png`, `tin_lid_color.png`, `tin_base_rough.png`, `tin_lid_rough.png` | the tin's baked paint, wear, rust and shading, and roughness | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `game/room/pen_box/lid_logo.png` | the print inside the lid; replace it (1024 x 704) for another print | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `game/room/pen_box/pen_box_closed.png` | the small closed tin for the home screen corner (512, cut out) | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `game/room/pen_box/pen_box.tscn`, `pen_box_model.gd` | PenBoxModel: our materials on the tin, lid open and close, slot positions | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `tools/pen_box/make_lid_logo.py` | draws `lid_logo.png` (our logo and picture, two inks, a little worn): `uv run --with pillow --with numpy --with fonttools tools/pen_box/make_lid_logo.py` | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_pen_box_model.gd` | pen box tests (parts and materials, pens fit the slots, lid opens and shuts, reduce motion, pictures) | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `Plan/Reference Images/pen box ours.png` | our tin open on the desk with the seven pens, half open, and the small closed tin, to compare with `pen box.jpg` | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `game/match/rival_model.gd` | RivalModel: quick guess of what a flick does (slide table per pen measured on the real physics, push, glancing hits, close-range jumps) | [[Rivals]] | Claude | 28 Dec 2026 |
| `game/match/rival_brain.gd` | RivalBrain: lists a rival's shots, scores them a few a frame with the rival's wobble, picks one and adds aim error | [[Rivals]] | Claude | 28 Dec 2026 |
| `game/match/rival_data.gd` | RivalData resource: a rival's name, line, pen, rank, aim and pull error, risk, shots considered, habit, points | [[Rivals]] | Claude | 28 Dec 2026 |
| `game/data/rivals/*.tres` | the 11 rivals, Lunchbox Lata (1) to Champion Chitra (11); replaced `data/rivals/.gitkeep` | [[Rivals]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_rivals.gd` | rival tests (11 rivals, slide table against the physics, knock-off guesses, choices, no freezing, a rival's turn, saving) | [[Rivals]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_rival_ladder.gd` | the champion beats the first rival; with `PF_LADDER=n`, every rival against a middling reference player to measure the ladder | [[Rivals]] | Claude | 28 Dec 2026 |
| `tools/faces/make_faces.py` | draws the silhouette; also the old style test, which the lead turned down (preview only) | [[Faces]] | Claude | 28 Dec 2026 |
| `game/art/faces/player_01` to `player_12`, and one per rival id, each `_normal`, `_happy`, `_upset` `.png` | the 23 cut-paper faces in 3 moods (69 pictures); they replaced the two style-test faces | [[Faces]] | Codex | 31 Dec 2026 |
| `tools/faces/style_options/` | the three styles the lead chose from (A cut paper, B ink doodle, C pixel), `draw.py`, and `cut_paper/` with the full set and its script `roster.py` | [[Faces]] | Codex | 31 Dec 2026 |
| `game/ui/touch_scroll.gd` | TouchScroll: a scrolling list a finger can swipe from anywhere, also from on top of a button; use it instead of ScrollContainer | [[Player Card]] | Claude | 31 Dec 2026 |
| `game/tests/suites/test_faces.gd` | every face in every mood, rivals' own faces, moods on the desk and at the end | [[Faces]] | Claude | 31 Dec 2026 |
| `game/art/faces/silhouette.png` | no-face silhouette with a question mark, tinted per player | [[Faces]] | Claude | 28 Dec 2026 |
| `Plan/Reference Images/faces style test.png` | the style test sheet for the lead (expressions, 60 px, silhouette) | [[Faces]] | Claude | 28 Dec 2026 |
| `game/autoload/save_file.gd` | every save goes through here: JSON with a version, write then rename, one backup, fallback, value-check helpers | [[Save]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_save.gd` | save tests (backup, killed at each step, broken files, damaged values refused, kept match after a turn, settings JSON) | [[Save]] | Claude | 28 Dec 2026 |
| `game/screens/info_screen.gd` | shared base for the info pages: page over the room, heading, "‹ back", scrolling, back goes home | [[Info Pages]] | Claude | 28 Dec 2026 |
| `game/screens/how_to_play.tscn` | How to Play screen | [[Info Pages]] | Claude | 28 Dec 2026 |
| `game/screens/how_to_play.gd` | How to Play: four picture cards drawn in code (goal, flick, turns, out), Next/Back, swipe | [[Info Pages]] | Claude | 28 Dec 2026 |
| `game/screens/credits.tscn` | Credits screen | [[Info Pages]] | Claude | 28 Dec 2026 |
| `game/screens/credits.gd` | Credits read from CREDITS.md, with each font licence on request | [[Info Pages]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_info_pages.gd` | info page tests (cards, swipe, offline, fit on four screens, credits from the file, footer links) | [[Info Pages]] | Claude | 28 Dec 2026 |
| `game/screens/match_review.tscn` | Match Review (its existence shows the result sheet's button) | [[Match Review]] | Claude | 28 Dec 2026 |
| `game/screens/match_review.gd` | Match Review sheet: each player's knocked off, went off and flicks; round by round with time and what happened; long lines cut and shown in full on tap | [[Match Review]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_match_review.gd` | Match Review tests (opens and goes back, totals equal the rounds, cut and full text, five screen shapes, names) | [[Match Review]] | Claude | 28 Dec 2026 |
| `game/autoload/settings.gd` | the player's switches (room, game, crowd, all sound, reduce motion, vibration), kept in `user://settings.json` (through SaveFile) and put to work at start | [[Home Menu]] | Claude | 28 Dec 2026 |
| `game/screens/home_menu.gd` | the ≡ drop-down on the home screen: torn paper with sound, reduce motion and vibration switches; links to pages once built | [[Home Menu]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_home_menu.gd` | home menu and settings tests (kept after restart, each switch only its own bus, open and close, fits the screen) | [[Home Menu]] | Claude | 28 Dec 2026 |
| `game/screens/home_screen.tscn` | the home screen | [[Home Screen]] | Claude | 28 Dec 2026 |
| `game/screens/home_screen.gd` | home screen: notebook page over the darkened room, logo, heading, the ways to play (rows show once their screens exist), kept match on Local, leave-the-game question on Android back | [[Home Screen]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_home_screen.gd` | home screen tests (our words, rows, kept match, six screen shapes, row size, back button, opens first) | [[Home Screen]] | Claude | 28 Dec 2026 |
| `game/loading.tscn` | the game's main scene: the loading screen | [[Loading Screen]] | Claude | 28 Dec 2026 |
| `game/screens/loading_screen.gd` | loading screen: torn strip, pen as progress bar, loads `main.tscn` in the background, Try again, fades into the game | [[Loading Screen]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_loading_screen.gd` | loading screen tests (words, layout, pen follows loading, error and Try again, boot splash colour, main scene) | [[Loading Screen]] | Claude | 28 Dec 2026 |
| `game/platform/display_rate.gd` | asks Android for the screen rate that matches the frame cap (60 Hz), through Godot's AndroidRuntime bridge | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `game/platform/auto_resolution.gd` | draws the 3D room at 70 % on phones that stay slow, kept and remembered only when it helps | [[Phone Performance]] | Claude | 1 Jan 2027 |
| `game/tests/suites/test_auto_resolution.gd` | automatic resolution tests (fast phone, short slow spell, helps, does not help, remembered) | [[Phone Performance]] | Claude | 1 Jan 2027 |
| `game/debug/auto_play.gd` | plays the game by itself for the heat check (debug builds only, started by `user://autoplay.cfg`) | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `game/tests/suites/test_perf_probe.gd` | probe tests (config read, no probe without the file), 60 Hz mode choice, worker threads | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `tools/phone/common.sh` | shared phone settings: finds the phone by `adb mdns services`, starts the game | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `tools/phone/run.sh` | exports, installs and starts the debug build, takes a screenshot | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `tools/release/build_aab.sh` | builds the signed Google Play bundle from the "Android release" preset; the key comes from the environment, never the project | [[Android Release]] | Claude | 29 Dec 2026 |
| `Plan/Release/Store Listing.md` | drafts of the store text, privacy policy, data safety and age rating answers | [[Android Release]] | Claude | 29 Dec 2026 |
| `tools/phone/probe.sh` | runs the probe and prints graphics clock, busy and clock x busy per phase | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `tools/phone/start_time.sh` | three cold starts, time from launch to the first drawn frame | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `tools/phone/heat.sh` | lets the game play itself (auto_play) for 20 minutes and logs thermal status, temperatures and fps each minute, then counts slow frames | [[Phone Performance]] | Claude | 28 Dec 2026 |
| `game/sound/*.wav` | the 49 sounds: flick, pen_hit_soft, pen_hit_hard, desk_tap, floor_fall, paper (4 each); chalk, stamp, tin, cheer, groan, ooh, whispers (3 each); slide_loop, fan_loop, voices_loop, school_bell | [[Sound]] | Claude | 26 Dec 2026 |
| `game/default_bus_layout.tres` | sound buses Room, Game and Crowd | [[Sound]] | Claude | 26 Dec 2026 |
| `game/autoload/sound.gd` | autoload Sound: plays sounds without repeats, loudness from strength, loops, bus switches | [[Sound]] | Claude | 26 Dec 2026 |
| `game/match/match_sounds.gd` | MatchSounds: hits, slide, flick and crowd during a match | [[Sound]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_sound.gd` | Sound tests (buses, files, repeats, loudness, switches, hits, slide, crowd, chalk, close calls, bell, paper, room) | [[Sound]] | Claude | 26 Dec 2026 |
| `game/screens/match_moments.gd` | MatchMoments: knockout slow motion, round score, match point, match won (pen lift, paper planes, banner) | [[Match Moments]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_match_moments.gd` | Match Moments tests (timings, slow motion, OUT, round score, board marks, tap to skip, match point, match won, reduce motion) | [[Match Moments]] | Claude | 26 Dec 2026 |
| `game/screens/result_sheet.gd` | ResultSheet: the paper sheet after a match (badge, players and rounds, round squares, links, Match Review, Rematch) | [[Result Screen]] | Claude | 26 Dec 2026 |
| `game/tests/suites/test_result_screen.gd` | Result Screen tests (badges, the recorded 3-2 match, rematch, links, 2 to 6 players on six screen shapes) | [[Result Screen]] | Claude | 26 Dec 2026 |
| `.gitignore` | ignores Blender backup files (`*.blend1`) | [[Classroom]] | Claude | 26 Dec 2026 |
| `game/.gitignore` | ignores `.godot/` and builds | [[Setup]] | Claude | 25 Dec 2026 |
| `game/CREDITS.md` | source and licence of outside files | [[Setup]] | Claude | 25 Dec 2026 |

## Blender files

| File | Exported to | Page | Added by | Date |
|---|---|---|---|---|
| `blender/build_classroom.py` | builds `classroom.blend` and `game/room/classroom.glb`: `blender -b --python blender/build_classroom.py` | [[Classroom]] | Claude | 26 Dec 2026 |
| `blender/build_desk.py` | builds `desk.blend`, both desk models and their textures: `blender -b --python blender/build_desk.py` | [[Desk]] | Claude | 26 Dec 2026 |
| `blender/desk.blend` | `game/room/desk/desk.glb`, `desk_wide.glb` | [[Desk]] | Claude | 26 Dec 2026 |
| `blender/classroom.blend` | `game/room/classroom.glb` (backups `*.blend1` are ignored by Git) | [[Classroom]] | Claude | 26 Dec 2026 |
| `blender/build_pen_box.py` | builds `pen_box.blend`, `game/room/pen_box/pen_box.glb`, its textures and the closed picture: `blender -b --python blender/build_pen_box.py` (add `-- --preview DIR` for open and half-open renders) | [[Pen Box Model]] | Claude | 28 Dec 2026 |
| `blender/pen_box.blend` | `game/room/pen_box/pen_box.glb` | [[Pen Box Model]] | Claude | 28 Dec 2026 |
