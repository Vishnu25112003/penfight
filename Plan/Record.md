---
type: record
---
# Record

What was done, newest first. Back to [[Start Here]]. Add one entry each time a page is finished or work stops.

## Copy this for a new entry

```text
### Page name, date
- By:
- Finished:
- Files added or changed:
- Tested on:
- Compared with reference: yes / no, differences:
- Left to do or known problems:
```

## Entries

### Vivo speed and the Windows machine, 1 January 2027
- By: Claude
- Finished: the Vivo plays at about 60 fps instead of 38 (automatic 70 % 3D resolution); a rival's thinking never takes more than a few ms a frame; privacy and terms keep their paragraphs in a build made on Windows; phone and release scripts run on Windows; new signing key
- Files added or changed: `auto_resolution.gd`, `main.gd`, `settings.gd`, `match_desk.gd`, `rival_brain.gd`, `legal_screen.gd`, tests, `tools/phone/`, `tools/release/build_aab.sh`, `.gitattributes`, plan pages
- Tested on: this Windows machine (all 35 suites pass, run in parts) and the Vivo V2355 (5 minutes of self-play on a hot phone: 57.8 fps on average after the change)
- Compared with reference: no, nothing new to see
- Left to do or known problems: a check on the Galaxy with this build; short dips at the end of a round or match on the Vivo; a bundle signed with the new key. Whole 6-player matches played by the test took 120 to 477 flicks, as the last pens often fall together and the round is replayed: long for real players, worth watching with the new players

### Privacy and terms in the game, 31 December 2026
- By: Claude
- Finished: both pages inside the game, offline, from the drafts; a sheet for the five new players ([[New Player Test]]); two sentences in the terms reworded
- Files added or changed: `legal_screen.gd`, `privacy.tscn`, `terms.tscn`, `game/legal/`, `home_menu.gd`, `make_pages.py`, `build_aab.sh`, `export_presets.cfg`, three test files, plan pages
- Tested on: this computer (all suites, pictures at 390x844, and once filled in with an example address) and the Galaxy
- Left to do or known problems: the support e-mail (the lead approved the words the same day)

### Speed on a cool Galaxy, 31 December 2026
- By: Claude
- Finished: start time and 5 minutes of self-play measured (numbers on [[Phone Performance]])
- Files added or changed: plan pages
- Tested on: Galaxy F17
- Left to do or known problems: 60 fps and the 4 s start are close but not met, and slow frames are a little more than on 29 Dec (4 % against 2.7 %, cause not looked for); the Vivo still has to be measured cool

### Signing key and web pages, 31 December 2026
- By: Claude
- Finished: the signing key (outside the project), a signed bundle built and verified, a script for the privacy and terms pages, tried with an example address
- Files added or changed: `tools/release/make_pages.py`, plan pages
- Tested on: this computer
- Left to do or known problems: two safe copies of the key; approval, support e-mail and Pages switched on by the repository owner; the bundle has not been installed on a phone

### Logo, 31 December 2026
- By: Claude
- Finished: our own logo, on the home page, pen box card, tin lid and store feature graphic; Loading Screen accepted and closed
- Files added or changed: `make_logo.py`, `logo.png`, `logo.gd`, `lid_logo.png`, `make_lid_logo.py`, `make_icon.py`, `feature_graphic.png`, two tests, plan pages
- Tested on: all suites here, pictures at 390x844 and 1280x800, and the Galaxy; store screenshots taken again
- Left to do or known problems: none for the logo

### Third phone check, 31 December 2026
- By: Claude
- Finished: on the Galaxy: title, certificate, Save picture, a title defence kept half way and then lost with the Needle staked, pen box filmed. Fixed: one press of Back could go two pages when the next page opened slowly (certificate to home, past the ladder); Save picture told players to look in the phone's files, where it was not: it now goes in the gallery
- Files added or changed: `app.gd`, `certificate_screen.gd`, `test_home_screen.gd`, `test_solo_championship.gd`, plan pages
- Tested on: Galaxy F17, and all suites here
- Left to do or known problems: speed not measured (battery 26 %, thermal status 2). Winning the last match by hand was not played on the phone, only its result

### Second phone check, 31 December 2026
- By: Claude
- Finished: on the Galaxy: a whole match with the same pen twice, result, review, home menu, a switch kept after a kill, pen box, info pages, ladder, rival card, a rival's turn, start-up. Fixed: a tap on a menu switch closed the menu (from the swipe fix the same day), and the menu could open on top of "Leave the game?". Store screenshots taken again with the faces
- Files added or changed: `home_menu.gd`, `home_screen.gd`, `test_home_menu.gd`, `CREDITS.md`, store screenshots, plan pages
- Tested on: Galaxy F17, and all suites here
- Left to do or known problems: speed not measured (battery 30 %, phone warm, thermal status 2); the pen box's opening needs a look by eye; the title and certificate were not reached on the phone

### Phone check of Local Players, Player Card, Pen Picker and Faces, 31 December 2026
- By: Claude
- Finished: checked on the Galaxy and fixed three things. (1) The face strip could not be swiped, so only 4 of 12 faces could be picked: every scrolling list is now a `TouchScroll`, and half a fifth face shows there are more. (2) Tamil and Hindi vowel signs were counted as letters on the phone only, because the text server's data is not in the build: `NameCheck` counts letters itself. (3) Two players with the same pen could not be told apart: they now get a wide sleeve in their colour (looks only)
- Files added or changed: `game/ui/touch_scroll.gd`, `face_button.gd`, `name_check.gd`, `pen.gd`, `match_desk.gd`, the scrolling screens, tests
- Tested on: Galaxy F17: the ladder, all 12 faces, the keyboard, a Tamil and a Hindi name, OUT stamp and moods, a kept match after a reinstall. All suites here
- Left to do or known problems: the sleeves and the result page's happy and upset faces were only seen on this machine; another game was being tested on the phone at the same time

### Faces in the game, 31 December 2026
- By: Codex (drawing), Claude (game)
- Finished: 12 player faces and 11 rival faces, each normal, happy and upset. Rivals show their own face on the ladder, the rival card, the desk, the pause card, the result and the review. The winner looks happy and the others upset
- Files added or changed: `game/art/faces/`, `faces.gd`, `portrait.gd`, `face_button.gd`, `match_setup.gd`, `match_desk_screen.gd`, `result_sheet.gd`, `match_review.gd`, `solo_ladder_screen.gd`, `test_faces.gd`, `tools/faces/`
- Tested on: this machine (all suites, and pictures of the player card, ladder and portraits). Not yet on a phone
- Compared with reference: yes, on purpose different
- Left to do or known problems: phone check. Also fixed: Local Players and Pen Picker asked for focus after they were closed, which printed an error in their tests

### Pen Picker built, 31 December 2026
- By: Claude
- Finished: from "Who's at the desk?" to everybody's pens, then the match. Six pens with weight, grip and slide bars; two players may take the same one; each player's pen is remembered. Fixed: after a solo match the result and review pages showed "change players", which led out of solo
- Files added or changed: `pen_picker_screen.gd`, `card_screen.gd`, `pen_tile.gd`, `local_group.gd`, `pen_collection.gd`, `pen_data.gd`, `result_sheet.gd`, `match_review.gd`, tests, Pen Picker, Status
- Tested on: this Linux machine (1,998 checks pass)
- Compared with reference: yes, differences: our words, bars on each pen, the pens go four to a row on a wide screen
- Left to do or known problems: the phone check; the coloured bands are small when two players have the same pen

### Local Players built, 31 December 2026
- By: Claude
- Finished: Local opens "Who's at the desk?": 2 to 6 players with names and faces, remembered next time. Faces show on the desk, pause card, result and review. "Change players" is on the pause card and the result sheet
- Files added or changed: `local_players_screen.gd`, `local_group.gd`, `player_tile.gd`, `match_setup.gd`, `palette.gd`, `player_card.gd`, `pause_menu.gd`, `saved_match_screen.gd`, `match_desk_screen.gd`, `result_sheet.gd`, `match_review.gd`, tests, Local Players, Status
- Tested on: this Linux machine (1,937 checks pass). Installed on the Galaxy, not yet tried there
- Compared with reference: yes, differences: our words, no tilted cards or stripes, player 1 is dark blue, not black
- Left to do or known problems: the phone check (keyboard, Tamil and Hindi fonts); Pen Picker is next

### Player Card built, 31 December 2026
- By: Claude
- Finished: the card with a name, a face and a live portrait; it stays above the keyboard. The first-flick card now says to pull all the way back to reach the other pen
- Files added or changed: `player_card.gd`, `faces.gd`, `face_button.gd`, `test_player_card.gd`, `name_check.gd`, `match_desk_screen.gd`, Player Card, Status, File Register
- Tested on: this Linux machine (1,821 checks pass, 84 new)
- Compared with reference: yes, differences: our own words, plain portrait background, two faces until the lead approves the style
- Left to do or known problems: nothing opens the card yet (Local Players is next); then the phone check with a real keyboard and Tamil and Hindi names

### Foundation closed: Flick and Aim, Pen Physics, Test Plan, 31 December 2026
- By: Claude, on the lead's word
- Finished: all 11 Foundation pages are done. The lead reports the lock and call test complete. A tool with pretend beginners, and all seven pens measured again
- Files added or changed: `game/tests/tools/beginner_shots.gd`, Flick and Aim, Pen Physics, Test Plan, Android Release, Decisions and Doubts, File Register, Status
- Tested on: this Linux machine (1,737 checks and 1,000 stress shots pass, longest rest 3.19 s) and the Galaxy F17 (the lead won a solo match, about 51 to 60 fps, no errors)
- Compared with reference: does not apply
- Left to do or known problems: no new player has tried the game; that check is on Android Release. Pretend beginners mostly fail by pulling too softly to reach the other pen. The Vivo's 37 to 41 fps is on Phone Performance

### Foundation: four pages closed, Classroom closer to the reference, 30 December 2026
- By: Claude
- Finished: Look and Feel, Turn and Round Flow, Desk and Pens are done; their last items already had proof. Classroom: the bags are soft backpacks turned toward the camera, the floor tiles are about half the old size and even in colour, the wall is a deeper green, the side desks' legs are thicker. The build script has a `--preview` bake
- Files added or changed: `blender/build_classroom.py`, `blender/classroom.blend`, `game/room/` (model, textures, lightmaps), Classroom, Desk, Pens, Flick and Aim, Pen Physics, Turn and Round Flow, Status
- Tested on: this Linux machine (1,737 checks and 1,000 stress shots pass) and the Vivo V2355 (looks right; Classroom closed)
- Compared with reference: yes, side by side at 1039 x 914. Differences: our board is slightly bigger; our side desks have a shelf and foot bars
- Left to do or known problems: the Vivo plays at 37 to 40 fps when hot, with the old room too (see Phone Performance); the lead confirmed the Game Rules, now done; new players for Flick and Aim, Pen Physics and Test Plan

### Phone: full heat run passes, battery saver, app switch, 29 December 2026
- By: Claude
- Finished: the 20-minute heat run with full-strength self-play from a cool phone stayed at thermal status 0 (chip at most 42.4 °C, 56 to 60 fps, 7 matches), so the heat check is ticked. A battery saver switch in the home menu draws every screen at 30 pictures a second for older phones (checked on the phone: 30 fps on, 60 off; left off). The home menu now measures itself again when a row's words wrap (the new row was cut off at first). Switching to another app in the middle of play and back keeps the game running and pauses the match. The lead will make the signing key at the very end and do the remaining checks by hand later
- Files added or changed: `game/autoload/settings.gd`, `game/autoload/app.gd`, `game/screens/home_menu.gd`, `game/tests/suites/test_pause_menu.gd`, `game/tests/suites/test_home_menu.gd`, Phone Performance, Test Plan, Home Menu, Android Release, Decisions and Doubts, Status
- Tested on: the Galaxy F17 and this Linux machine (all tests pass)
- Compared with reference: not needed
- Left to do or known problems: a phone call and the screen lock during a shot, and five new players, are checks for the lead by hand

### Test Plan: whole matches and every screen size tested; phone checks, 29 December 2026
- By: Claude
- Finished: new tests play whole local matches to the result sheet with real physics (2, 3 and 6 players, and with reduce motion on and sound off), and open every menu screen at five phone and tablet sizes. They found and fixed three things: the self-play (and the heat run) flicked at only 1 to 11 % of full power; long pages were 8 px wider than the screen; links could not take the keyboard or gamepad focus. On the phone: the aim's vibration works now that the permission is asked for; five store screenshots taken; the grey background looks like an Android screen-capture effect during touch, not a game bug
- Files added or changed: `game/tests/suites/test_full_match.gd`, `game/tests/suites/test_screen_sizes.gd`, `game/debug/auto_play.gd`, `game/screens/info_screen.gd`, `game/screens/home_screen.gd`, and the links in `credits.gd`, `solo_ladder_screen.gd`, `solo_entry_screen.gd`, `match_review.gd`, `result_sheet.gd`, `ui/gallery.gd`; `Plan/Reference Images/store/`; Test Plan, Flick and Aim, Phone Performance, Store Listing, Android Release, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,733 checks pass) and the Galaxy F17
- Compared with reference: not needed
- Left to do or known problems: run the heat check and slow-frame counts again with full-power self-play; five new players and a phone call or screen lock during a shot are still checks by hand

### Android Release: release export, name check and store drafts, 29 December 2026
- By: Claude
- Finished: the name Pen Fighters looks free (no app or trademark of that exact name found). A release export makes a signed Google Play bundle (AAB, 38.4 MB, tried with a throwaway key) from `tools/release/build_aab.sh`, with the key taken from the environment. Both exports now ask for the vibration permission, the only one. [[Store Listing]] holds drafts of the store text, privacy policy, data safety answers and age rating for the lead
- Files added or changed: `game/export_presets.cfg`, `game/.gitignore`, `tools/release/build_aab.sh`, Android Release, Store Listing, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (the bundle's signature verified; the debug APK lists only VIBRATE). The phone was offline
- Compared with reference: not needed
- Left to do or known problems: the signing key, Play account, approvals and publishing need the lead; screenshots and the vibration check wait for the phone

### Phone: back button, a killed match and still menus checked, 28 December 2026
- By: Claude
- Finished: on the Galaxy, one press of Android's back button reached the game twice (the ladder went home and at once asked "Leave the game?"). App now treats back requests within 0.25 s as one press, and it works one step a press on the phone. A force stop in the middle of a match keeps it ("continue, score 1 - 0", then "Not over yet" carries on). Still menus really drop to 30 fps on the phone and go back to 60
- Files added or changed: `game/autoload/app.gd`, `game/tests/suites/test_home_screen.gd`, Phone Performance, Status
- Tested on: the Galaxy F17 and this Linux machine (all tests pass)
- Compared with reference: not needed
- Left to do or known problems: an open bug, seen 4 times and then not again: "Not over yet" over a plain dark background instead of the classroom, soon after a new install or a cold start (details on Phone Performance)

### Phone: 20-minute heat run, and the backend comparison, 28 December 2026
- By: Claude
- Finished: the full 20 minutes of self-play on the Galaxy. The chip stayed flat at about 41.5 °C and the game held 55 to 60 fps. Android's thermal status was 1 (light) from the first minute, as the phone was warm from an hour of builds, and it never rose. The self-play now starts its own two-player match from the home screen and presses "Got it" on the first-time card (it stopped there after the home screen arrived); its matches go in their own save file. The [[Backend]] page now compares Supabase plus our own Godot match server with Nakama, with monthly costs; the choice waits for the lead
- Files added or changed: `game/debug/auto_play.gd`, `tools/phone/heat.sh`, Phone Performance, Backend, Decisions and Doubts, Status
- Tested on: the Galaxy F17 and this Linux machine (all tests pass)
- Compared with reference: not needed
- Left to do or known problems: run the heat check once more from a cool phone

### Phone: start-up freeze and slow start fixed, 28 December 2026
- By: Claude
- Finished: the game froze on a plain dark brown screen on the Galaxy at every start: the loading screen loaded the classroom on a background thread, and on this phone that hung the first frame for good (the build from this morning was older than the loading screen, so it had never run there). The classroom now loads on the main thread once the strip shows. Start-up then took 8.5 s: Godot's saved pipeline cache came out about 20 KB too long on this phone and was thrown away every start. `PipelineCacheFix` trims it, and the cache is saved in small steps; start is now 4.0 to 4.3 s (14.5 s the very first time after install). The lead played solo against Lunchbox Lata on the phone: works fine
- Files added or changed: `game/screens/loading_screen.gd`, `game/platform/pipeline_cache_fix.gd`, `game/autoload/app.gd`, `game/project.godot`, `game/tests/suites/test_pipeline_cache_fix.gd`, Loading Screen, Phone Performance, Solo Entry, Solo Championship, File Register, Decisions and Doubts, Status
- Tested on: the Galaxy F17 (timing builds with log lines at every start-up step; starts after a force stop, the way Android closes games) and this Linux machine (all tests pass)
- Compared with reference: not needed
- Left to do or known problems: the very first start after install is 14.5 s (every shader built once); the pen holds still while the room loads

### Solo Championship (in review), 28 December 2026
- By: Claude
- Finished: the ladder (eleven rivals, beaten, next or locked, points and how many beaten); the rival card (face, name, line, pen, what a win pays and a loss costs) with the stake: a pen from your box and a clear warning; "Flick off" plays with the staked pen. Results move pens and points (`SoloProgress`, `user://solo.json`): win their pen and points, lose your stake and half their points; the First Bench can never be lost. Beating the eleventh gives the title, the Triangle Crown and the certificate (Save picture writes a PNG); then challengers from the top six, and a lost defence loses the title. A solo match left half way is kept in its own file and waits on the ladder (carry on or give up); results are written so closing the app can never copy or lose a pen. The result sheet says what moved and leads back to the ladder or to the certificate. The home card counts real progress. I'M IN now opens the ladder with the first rival's card open. Points moved into one file
- Files added or changed: `game/match/solo_progress.gd`, `game/match/solo_rules.gd`, `game/data/solo/solo_rules.tres`, `game/screens/solo_ladder.tscn`, `game/screens/solo_ladder_screen.gd`, `game/screens/certificate.tscn`, `game/screens/certificate_screen.gd`, `game/match/match_save.gd`, `game/match/match_setup.gd`, `game/match/pen_collection.gd`, `game/match/rival_data.gd`, `game/data/rivals/*.tres`, `game/screens/match_desk_screen.gd`, `game/screens/result_sheet.gd`, `game/screens/pause_menu.gd`, `game/screens/solo_card.gd`, `game/screens/solo_entry_screen.gd`, `game/tests/test_runner.gd`, `game/tests/suites/test_solo_championship.gd`, `game/tests/suites/test_solo_entry.gd`, `game/tests/suites/test_pen_box.gd`, `Plan/Reference Images/solo ladder ours.png`, `Plan/Reference Images/certificate ours.png`, Solo Championship, Rivals, Home Screen, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,639 checks pass) and recordings at phone shape: sign-up, ladder card, a match against Lata to the result sheet, and the certificate with its saved picture (recorded with a separate user folder, so no saved data was touched)
- Compared with reference: no reference yet; studying the site waits for the lead
- Left to do or known problems: study the site (lead's yes); share the certificate from the phone; eleven real matches by hand; phone check

### Solo Entry (in review), 28 December 2026
- By: Claude
- Finished: the solo card on the home screen ("PLAY SOLO", the prize pen, "0 OF 11 BEATEN" stamp, 11 dots and a trophy, red "Start solo"); beside the list on big screens, above it elsewhere. The sign-up sheet ("BEAT THE CLASS"): the Triangle Crown, eleven classmates in the way, how points work, the name line and "I'M IN". The name is checked (`NameCheck`: length, characters of any script, no links, rude words through dots, spaces, repeats and number swaps) and kept on the phone (`PlayerProfile`); the sheet says so. I'M IN starts the match against Lunchbox Lata with the player's name and chosen pen; next time Start solo skips the sheet. The tin in the sheet's corner opens the Pen Box and comes back
- Files added or changed: `game/match/name_check.gd`, `game/match/player_profile.gd`, `game/screens/solo_entry.tscn`, `game/screens/solo_entry_screen.gd`, `game/screens/solo_card.gd`, `game/screens/home_screen.gd`, `game/screens/info_screen.gd`, `game/tests/test_runner.gd`, `game/tests/suites/test_solo_entry.gd`, `game/tests/suites/test_home_screen.gd`, `Plan/Reference Images/solo entry ours.png`, Solo Entry, Home Screen, Pen Box, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,511 checks pass) and recordings at phone shape, 1280 x 800 and 1920 x 1080
- Compared with reference: yes, same order on the sheet; our words
- Left to do or known problems: the ladder page, stakes, points and the real beaten count ([[Solo Championship]]); a solo match that is left half way shows under Local as a kept match until Solo Championship gives solo its own save; typing a name with the phone keyboard to check on the phone

### Pen Box (in review), 28 December 2026
- By: Claude
- Finished: the Pen Box screen. The tin opens in its own small 3D view over the darkened room; pens in the player's box are bright and the rest are dark shapes. Tap a pen: it lifts and its paper card shows the picture, name, kind and status ("The reserve. Never at stake.", "Playing this next match.", or how to win it). Tap again or "This is your pen" to play with it; "Shut the box" (or back) closes the lid and returns. Card under the tin on phones, beside it on wide screens. The player's pens are saved (`PenCollection`); a new player has the First Bench, which can never be lost. A new local match gives player 1 the chosen pen. The home screen has the small closed tin in its corner. Lunchbox Lata now plays the Needle, so every pen but the prize can be won
- Files added or changed: `game/match/pen_collection.gd`, `game/screens/pen_box_screen.gd`, `game/screens/pen_box.tscn`, `game/screens/home_screen.gd`, `game/screens/match_desk_screen.gd`, `game/autoload/app.gd`, `game/match/rival_data.gd`, `game/data/rivals/lunchbox_lata.tres`, `game/tests/test_runner.gd`, `game/tests/suites/test_pen_box.gd`, `game/tests/suites/test_rivals.gd`, `game/tests/suites/test_rival_ladder.gd`, `Plan/Reference Images/pen box screen ours.png`, Pen Box, Rivals, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,408 checks pass) and recordings at phone shape and 1280 x 800
- Compared with reference: yes, same layout and flow; our words
- Left to do or known problems: opening from the empty desk (Solo Entry); more than 7 pens (a second tray, suggested); share, ranking and community tabs when those screens exist; phone check

### Pen Box Model (in review), 28 December 2026
- By: Claude
- Finished: the orange tin, built from nothing by `blender/build_pen_box.py`: rounded tin with rolled rims, two hinges and a clasp, black foam with seven rounded slots (all pens fit), worn orange paint baked with bare metal and rust on the rubbed edges, and soft corner shading. Our print inside the lid ("PEN FIGHTERS" and the app icon's picture) is its own file for the logo swap. `PenBoxModel` puts our materials on it, swings the lid open (0.7 s) and shut (0.45 s), and gives the seven slot positions for Pen Box. The small closed tin is a 512 picture for the home screen corner
- Files added or changed: `blender/build_pen_box.py`, `blender/pen_box.blend`, `tools/pen_box/make_lid_logo.py`, `game/room/pen_box/` (model, textures, print, closed picture, `pen_box.tscn`, `pen_box_model.gd`), `game/tests/suites/test_pen_box_model.gd`, `Plan/Reference Images/pen box ours.png`, Pen Box Model, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,337 checks pass) and a recording of the tin opening and closing on the desk with all seven pens
- Compared with reference: yes, same kind of tin, slots and printed lid; the print and drawing are ours
- Left to do or known problems: the lead's logo when it comes (swap `lid_logo.png`); opening on the phone

### Rivals (in review), 28 December 2026
- By: Claude
- Finished: computer rivals. `RivalModel` guesses what a flick does from tables measured on the real physics (each pen's slide per pull, the push a hit gives, how a glancing hit sends the shooter sideways, and the jump of a full-power flick from very close). `RivalBrain` tries a rival's shots a few each frame, scores each over several wobbly guesses (knock-off, own fall, near the edge, middle) and adds the rival's aim and pull error. The match desk lets a seat be a rival: about one second of thinking, "… is thinking" on the chit, no aiming for the person, the flick goes through the same signal as a finger. Rival seats are kept in the saved match and checked on load. 11 rivals with our own names, lines, pens and habits, tuned by automatic play
- Files added or changed: `game/match/rival_model.gd`, `game/match/rival_brain.gd`, `game/match/rival_data.gd`, `game/data/rivals/*.tres`, `game/match/match_desk.gd`, `game/match/match_setup.gd`, `game/screens/match_desk_screen.gd`, `game/tests/suites/test_rivals.gd`, `game/tests/suites/test_rival_ladder.gd`, Rivals, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,285 checks pass) and about 2,000 automatic rival matches
- Compared with reference: yes, the site's rivals pause briefly and then flick; ours do the same with our own people
- Left to do or known problems: the middle of the ladder is flat within chance; short-sliding pens are strong (for Pen Box Model); the rival faces wait on the Faces style test; phone check

### Paper and Icons (in review), 28 December 2026
- By: Claude
- Finished: the logo in one file (`Logo`: the Needle and "PEN FIGHTERS" in Anton until the lead's logo; one line swaps it everywhere). One icon set drawn in code: Local, Instant, Friend, Tournaments, menu, camera, arrows, crown, podium, trophy; the home rows and desk buttons use it. Stamp (the portrait's OUT) and tape. The app icon: our pen knocking another away on notebook paper, in every Android size, adaptive and themed; until now builds showed Godot's icon. A first-draft store feature graphic
- Files added or changed: `game/ui/logo.gd`, `game/ui/icons.gd`, `game/ui/icon_view.gd`, `game/ui/stamp.gd`, `game/ui/tape.gd`, `game/ui/icon_button.gd`, `game/ui/portrait.gd`, `game/ui/gallery.gd`, `game/screens/home_screen.gd`, `game/room/chalkboard.gd`, `tools/icon/make_icon.py`, `game/art/icon/`, `store/feature_graphic.png`, `game/project.godot`, `game/export_presets.cfg`, `game/tests/suites/test_paper_icons.gd`, Paper and Icons, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,218 checks pass), the UI gallery, and an exported Android APK (icons inside)
- Compared with reference: yes, same kind of hand-drawn icons and paper; nothing taken from the site
- Left to do or known problems: the lead's logo when it comes; store screenshots with the phone at Android Release; the icon on the phone's home screen not seen yet

### Faces (style test, waiting on the lead), 28 December 2026
- By: Claude
- Finished: a face maker of our own (`tools/faces/make_faces.py`) drawing half-body school portraits from vector shapes (navy waistcoat, white shirt and tie, soft shading, dark outline, a prop). Style test: two faces, each in normal, happy and upset, and at 60 pixels, on `Plan/Reference Images/faces style test.png`. The silhouette with a question mark now shows on every portrait in the player's colour
- Files added or changed: `tools/faces/make_faces.py`, `game/art/faces/*.png`, `game/ui/portrait.gd`, `game/CREDITS.md`, Faces, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (all checks pass) and a recording of the desk corners
- Compared with reference: yes, same kind of portrait as the reference's face picker; our own drawing
- Left to do or known problems: the lead approves the style (or asks for changes), then the 12 player faces and 11 rivals with three expressions each

### Save (in review), 28 December 2026
- By: Claude
- Finished: one writer for every save (`SaveFile`): JSON with a version, written to a temporary file then renamed, with the file before kept as a backup; a broken or wrong-version file falls back to the backup, then to a new game. The kept match now checks every value on loading (kinds, ranges, players at the desk, pen names) and is refused cleanly if damaged. Settings and the first-time tips moved from ConfigFile to JSON. The match is still kept at every turn and when the app goes to the background
- Files added or changed: `game/autoload/save_file.gd`, `game/match/match_save.gd`, `game/match/match_rules.gd`, `game/match/match_setup.gd`, `game/match/match_desk.gd`, `game/autoload/settings.gd`, `game/screens/match_desk_screen.gd`, `game/tests/suites/test_save.gd`, tests that used the old file names, Save, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,200 checks pass), including a kill at each step of a write and over 100 damaged saves
- Compared with reference: no reference (a system page)
- Left to do or known problems: killing the app on the phone still to try. Players, solo progress, owned pens and points get saved when their pages are built

### Info Pages (in review, waiting on the lead), 28 December 2026
- By: Claude
- Finished: How to Play, four picture cards drawn in code (knock theirs off, pull back and let go, one flick each, stay on the desk) with Next and Back, swipe and arrow keys; the last card opens Local. Credits, read from CREDITS.md, with each font's source and licence and the full licence text on request. The home screen has a footer with both links. CREDITS.md and the font licence files now ship in the Android build
- Files added or changed: `game/screens/info_screen.gd`, `game/screens/how_to_play.tscn`, `game/screens/how_to_play.gd`, `game/screens/credits.tscn`, `game/screens/credits.gd`, `game/screens/home_screen.gd`, `game/export_presets.cfg`, `game/CREDITS.md`, `game/tests/suites/test_info_pages.gd`, Info Pages, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,156 checks pass) and a recording at a phone shape
- Compared with reference: no reference image; the site keeps these on web pages. Our words throughout
- Left to do or known problems: the lead needs to supply terms, a privacy policy and a support address; then the links go in. Not tried on the phone yet

### Match Review (in review), 28 December 2026
- By: Claude
- Finished: the result sheet's Match Review button now shows and opens a review sheet over the same desk: "5 rounds · 77 flicks", each player's knocked off, went off and flicks, and round by round who took it, flicks, time and what happened. Long lines are cut with "…" and a tap shows them in full. Back (and Android back, Escape) returns to the result sheet; Rematch and the links work there too
- Files added or changed: `game/screens/match_review.tscn`, `game/screens/match_review.gd`, `game/screens/match_desk_screen.gd`, `game/tests/suites/test_match_review.gd`, Match Review, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (all checks pass) and recordings at a phone shape and 1280 x 800
- Compared with reference: yes, same sheet over the desk with the two tables, totals in the heading, Back and Rematch; our own words
- Left to do or known problems: not seen on the phone yet (no phone today)

### Home Menu (in review), 28 December 2026
- By: Claude
- Finished: ≡ at the top right of the home screen drops a torn paper panel with switches for room sound, game sounds, crowd, reduce motion and vibration. Each takes effect at once and is kept after a restart (`Settings`). The pause menu's sound switch is kept as well. The panel closes on a tap outside, back and Escape; on short screens its list scrolls. Rows for class ranking, feedback, privacy and support appear once their pages are built
- Files added or changed: `game/autoload/settings.gd`, `game/screens/home_menu.gd`, `game/screens/home_screen.gd`, `game/match/flick_aim.gd`, `game/screens/match_desk_screen.gd`, `game/project.godot`, `game/tests/test_runner.gd`, `game/tests/suites/test_home_menu.gd`, Home Menu, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (1,028 checks pass) and recordings at a phone shape and 1280 x 800
- Compared with reference: yes, same drop-down under ≡ with sound in three switches; our own lines under each; reduce motion and vibration added
- Left to do or known problems: not tried on the phone yet (no phone today), including whether the vibration switch stops the buzz

### Home Screen (in review), 28 December 2026
- By: Claude
- Finished: the game now opens on a home screen after loading: a notebook page over the darkened classroom with our logo ("PEN FIGHTERS"), heading and help line, and "PLAY TOGETHER" with the Local row. A kept match turns Local into "continue" with the score in red; it opens the "Not over yet" card. Other rows (Instant, Friend, Tournaments) are written in and appear once their screens exist. Page drop-in and row fade, none with reduce motion. Short screens get a tighter page. Android back asks "Leave the game?" on home, opens or closes the pause menu on the desk, and goes home elsewhere. "Leave the desk" in the pause menu and on the result sheet now go home
- Files added or changed: `game/screens/home_screen.tscn`, `game/screens/home_screen.gd`, `game/main.gd`, `game/autoload/app.gd`, `game/screens/match_desk_screen.gd`, `game/screens/saved_match_screen.gd`, `game/project.godot`, `game/tests/suites/test_home_screen.gd`, `game/tests/suites/test_pause_menu.gd`, Home Screen, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (979 checks pass) and recordings of the real start at a phone shape and 1280 x 800
- Compared with reference: yes, same page-over-the-room layout, heading, help line and rows with an icon, name, line, kept match and red arrow; the solo card and the other rows wait for their pages; our words throughout
- Left to do or known problems: not seen on the phone yet (no phone today), including the back button. The wide two-column layout comes with the solo card. The solo card needs [[Save]] and [[Solo Entry]]

### Loading Screen (in review), 28 December 2026
- By: Claude
- Finished: the game now starts on a loading screen: a torn notebook strip tilted 1 degree on a dark brown-grey background, our own words, and a pen that slides along under the strip with the real loading progress. The classroom and desk (`main.tscn`) load in the background; the game is put in the tree under the strip, which fades out after the game has drawn, so there is no flash. A failed load shows "Try again". The boot splash has the same colour and no image. Reduce motion skips the drop and fade
- Files added or changed: `game/loading.tscn`, `game/screens/loading_screen.gd`, `game/project.godot` (main scene, boot splash), `game/tests/suites/test_loading_screen.gd`, `game/tests/run_tests.sh` (the forced error's log lines are expected), Loading Screen, File Register, Decisions and Doubts, Status
- Tested on: this Linux machine (916 checks pass, 19 new) and a frame-by-frame recording of the start at phone size: strip drops in, pen slides, the game fades in under it
- Compared with reference: yes, same layout; ours adds the moving pen
- Left to do or known problems: not yet seen on the phone (no phone today): smoothness, and whether Android's own start-up splash flashes another colour before ours. Start time should be measured again with it

### Phone Performance (in review), 26 to 28 December 2026
- By: Claude
- Finished: found the slow frames and cut them from about 15 % to 2 % of frames in real play, without changing the pen physics:
  - the game asks Android for a 60 Hz screen while it runs (the test phone's 90 Hz screen left every other 60 fps frame only 11.1 ms), through Godot's AndroidRuntime bridge, no plugin;
  - Godot's worker pool cut to 1 thread: an Android system trace showed 8 threads waking about 830 times a second each to run the physics jobs for two pens, taking power the GPU needed;
  - still menus (Not over yet, pause menu, settled result sheet) draw at 30 fps;
  - the Mobile renderer stays (Compatibility draws the room at three times the cost)
- Files added or changed: `game/platform/display_rate.gd`, `game/debug/perf_probe.gd`, `game/debug/auto_play.gd`, `game/main.gd`, `game/autoload/app.gd`, `game/screens/saved_match_screen.gd`, `game/screens/match_desk_screen.gd`, `game/project.godot`, `game/tests/suites/test_perf_probe.gd` and new checks in the pause menu and result tests, `tools/phone/` (run, probe, start time, heat check), Phone Performance, Decisions and Doubts, File Register, Status
- Tested on: this Linux machine (897 checks pass) and the test phone: download 48.2 MB (target 80); start to first screen 2.8 to 2.95 s (target 4); the game playing itself for 13.5 minutes: 58.5 fps on average, 90 of 160 five-second windows at a full 60, about 2 % of frames over 25 ms; thermal status 0 throughout, chip steady at 40.0 to 40.4 °C from minute 2, skin 37 °C
- Compared with reference: no (targets are ours)
- Left to do or known problems: the heat run stopped at 13.5 of 20 minutes when another app came to the front; run the last minutes again with the phone left alone. 60 fps is met on average but about 2 % of frames still take 33 ms; 120 physics steps would cut that further but needs the lead's feel test. The lower-quality setting for weaker phones is not built. Start time and download size should be measured again on a release build and once the Home Screen exists

### Result Screen (done), 26 December 2026
- By: Claude, with the lead
- Finished: the lead played a full match on the phone and the result sheet worked
- Files added or changed: Result Screen, Status, Record
- Tested on: the test phone, by the lead
- Compared with reference: see the entry below
- Left to do or known problems: links and Match Review wait for their pages

### Result Screen (in review), 26 December 2026
- By: Claude
- Finished: after the match-won moment a torn paper sheet slides up: a badge and its line (came from behind, last-round win, clean sweep, quick finish, steady hand), the players and their rounds, a square per round in its winner's colour with the flicks under it, and Rematch (same players and pens, the next player opens). The winner's name over the desk is in their colour and stays above the sheet. Links and Match Review appear once their screens are built. Compact sheet for many players or short wide screens
- Files added or changed: `game/screens/result_sheet.gd`, `game/screens/match_desk_screen.gd`, `game/screens/match_moments.gd`, `game/autoload/app.gd` (`has_screen`), `game/room/chalkboard.gd` (digits made early), `game/fonts/anton_regular.ttf.import` (distance field), `game/main.gd` (`worst_ms` in PERF), `game/tests/suites/test_result_screen.gd`, `test_match_desk.gd`, `test_match_moments.gd`, Result Screen, Phone Performance, Pen Picker, Local Players, Home Screen, Match Review, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine (880 checks pass, 78 new: badges, the recorded 3-2 match against the reference, rematch, links, 2/3/6 players on six screen shapes) and the phone (a match played by swipes ended on the sheet; Rematch started the next match with the other player opening)
- Compared with reference: yes, `result.jpg`. Links and Match Review are left off until their pages exist
- Left to do or known problems: frames around a knockout are slow on the phone (25-40 ms, some windows 32-47 fps); measured and not caused by this page or Match Moments; written on [[Phone Performance]]

### Match Moments (done), 26 December 2026
- By: Claude, with the lead
- Finished: the lead played a full match on the phone; it ended 3 - 2 with the board circling the winner and the win card
- Files added or changed: Match Moments, Status, Record
- Tested on: the test phone, by the lead
- Compared with reference: see the entry below
- Left to do or known problems: none

### Match Moments (in review), 26 December 2026
- By: Claude
- Finished: watched a knockout and a match win on the live site (a local match only) and wrote down what happens. Built: knockout slow motion and an OUT stamp on the fallen player's portrait; the round's score in the players' colours landing on the desk with "PLAYER 1 TAKES IT"; the loser struck through on the board; MATCH POINT with the name when a round starts; on a won match the desk clears, the winner's pen floats up big, paper planes fly, the board circles the winner's score, "PLAYER 1 / WON 3-0", then the card. A tap skips any moment; nothing holds up play for more than 2 seconds; reduce motion takes out the slow motion, tilt, slam and paper planes
- Files added or changed: `game/screens/match_moments.gd`, `game/screens/match_desk_screen.gd`, `game/ui/portrait.gd` (OUT stamp), `game/room/chalkboard.gd` (strike through, circle), `game/match/match_desk.gd` (`match_point_players`, 2 s wait, "takes the match"), `game/tests/suites/test_match_moments.gd`, `test_match_desk.gd`, Match Moments, Site Reference Guide, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine (802 checks pass, 38 new: timings, slow motion and back, OUT, round score and colours, board marks cleared next round, tap to skip, match point does not stop aiming, match won with pen lift, planes, circle and card, reduce motion) and the phone (a knockout: OUT, "0-1 / PLAYER 2 TAKES IT", struck-through score, 60 fps)
- Compared with reference: yes, the live site and `match point.jpg`. Ours adds the slow motion and camera push the plan asked for; the site's planes and stamps are drawn our own way
- Left to do or known problems: the lead to play a full match on the phone to see match point and match won there. One phone frame-time sample during a shot showed 7.9 ms of physics (the others 0.3 to 0.5); watch it on [[Phone Performance]]

### Sound (done), 26 December 2026
- By: Claude, with the lead
- Finished: the lead heard the sounds on the phone ("sound is audible, I hear the sound now")
- Files added or changed: Sound, Status, Record
- Tested on: the test phone, by the lead
- Compared with reference: see the entry below
- Left to do or known problems: recording real pens on a real desk stays a to-do on the Sound page for a person

### Sound (in review), 26 December 2026
- By: Claude
- Finished: three buses (Room, Game, Crowd); 49 sounds made by our own script (flick, pen hits soft and hard, desk taps, floor falls, slide, chalk, paper, stamp, tin, cheer, groan, ooh, whispers, fan, the class outside, the bell), at least 4 versions of every hit; hit loudness follows how hard the hit was; the slide follows the fastest pen; never the same version twice in a row; the class cheers, groans and goes "ooh" at close calls; chalk, paper, stamp, bell and the room
- Files added or changed: `sound_src/make_sounds.py`, `game/sound/*.wav` (49), `game/default_bus_layout.tres`, `game/autoload/sound.gd`, `game/match/match_sounds.gd`, `game/match/pen.gd` (hit reports), `game/match/match_desk.gd` (`shot_finished`, sounds child), `game/screens/match_desk_screen.gd`, `game/room/chalkboard.gd`, `game/main.gd`, `game/project.godot`, `game/tests/suites/test_sound.gd`, `game/tests/test_runner.gd` (run named suites only), `game/CREDITS.md`, Sound, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine (764 checks pass, 66 new: buses and files, no repeats, loudness, switches, silence at rest, a drop, pen on pen counted once, slide on and off, cheer, groan, one floor fall, chalk, close call, bell, paper, room) and the phone (the game's sound stream runs and is not muted, 60 fps, no errors)
- Compared with reference: the site has a bell, a cheer and a boo; ours has those (the groan is our boo) and more
- Left to do or known problems: I cannot hear, so the lead must listen on the phone at half volume. The crowd voices are the weakest made sounds; real recordings (pens on a desk, a few people cheering) would be better, as the page asks

### Pause Menu (done), 26 December 2026
- By: Claude
- Finished: the pause card from ≡: "paused" and "round 1 · first to 3", a tile per player with portrait, score, round marks, name and "to flick", red "Back to the desk", "play this round again", "sound off", "leave the desk" in red and "The match is kept on this phone." The game freezes while it is open and carries on exactly. Play this round again resets only the round. The match is kept at every turn start, between rounds, when the card opens and when the app loses focus; leaving shows "Not over yet" with "Carry on" and "new match", and the game opens there while a match is kept. Losing focus opens the card. Online matches neither freeze nor replay a round
- Files added or changed: `game/match/match_save.gd`, `game/screens/pause_menu.gd`, `game/screens/saved_match.tscn`, `game/screens/saved_match_screen.gd`, `game/match/match_desk.gd`, `game/match/match_setup.gd`, `game/match/pen.gd` (`set_pose`), `game/ui/portrait.gd`, `game/screens/match_desk_screen.gd`, `game/autoload/app.gd`, `game/main.gd`, `game/tests/suites/test_pause_menu.gd`, `test_match_desk.gd`, Pause Menu, Local Players, Save, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine (698 checks pass, 49 new: the card's contents, a pen paused mid-slide ends where it would have without the pause, play this round again in rounds 1 and 2, sound, leave and carry on exactly, leaving mid-shot, losing focus, online, the saved card, a broken file) and the phone: pause, leave, carry on, the home button, and closing the app (the match came back)
- Compared with reference: yes. Same card layout as the pause menu picture; "change players" is left off until Local Players
- Left to do or known problems: the first phone run showed the card never opened on losing focus (a node cannot be added while that message goes round the tree); fixed by opening it one step later, and the test now sends the message the same way

### Match Desk (done), 26 December 2026
- By: the lead, with Claude
- Finished: the lead played a full two-player match on the test phone without help. Match Desk is done
- Files added or changed: Match Desk, Status
- Tested on: the Galaxy F17 5G
- Compared with reference: yes (see the review entry)
- Left to do or known problems: none on this page

### Match Desk (review), 26 December 2026
- By: Claude
- Finished: a full local match on the desk. `MatchDesk` sets out the pens on their start spots, lets only the current player's pen be flicked, watches each shot, pushes the camera on a knockout and drives `MatchRules`; 4 to 6 players get the wide desk. The screen has portraits (bright for the player to flick), ≡ and camera buttons, the turn chit under the desk ("player 2's turn · Needle · they open"), "player 2's flick" over the pen, the chalk score with names and one line ("first to 3", "player 1 needs one more"), the first-flick card and the take-it-back tip (shown once), a small menu card and a match-won card. The game now opens on the match desk
- Files added or changed: `game/match/match_setup.gd`, `game/match/match_desk.gd`, `game/screens/match_desk.tscn`, `game/screens/match_desk_screen.gd`, `game/ui/portrait.gd`, `game/ui/icon_button.gd`, `game/room/chalkboard.gd` (match mode), `game/room/desk.gd` (no rebuild when the size does not change: it made the engine print an error), `game/autoload/app.gd`, `game/main.gd`, `game/tests/suites/test_match_desk.gd`, Match Desk, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine (649 checks pass, 114 new: start spots for 2 to 6 players, turns, a wrong pen is ignored, knockout and the next round, a full match to 3, score lines, first-time card and tip shown once, menu, camera walk, 3 to 6 players, and no button covering the desk on six screen shapes with 2 and 6 players) and the phone at 60 fps: the first-flick card, turns passing, a full-power knockout (1 - 0 on the board, "player 1 knocked player 2 off", round 2 opened by player 2 at the near end) and the menu
- Compared with reference: yes. Same camera and proportions as the aiming picture; portraits top left and right, ≡ and camera buttons on the right, the chit under the desk, big chalk scores with one line under them
- Left to do or known problems: two people should finish a match without help. The full pause menu, result screen and match moments (slow motion, banners, sound) are their own pages. With two players the second player flicks from the far end unless they use the camera button

### Foundation approved, 26 December 2026
- By: the lead, with Claude
- Finished: the lead played the physics lab on the test phone and approved the feel. Foundation stage approved; the Local game stage starts with [[Match Desk]]
- Files added or changed: `game/match/physics_lab.gd` (finds the pens in exported builds), Pen Physics, Status
- Tested on: the Galaxy F17 5G
- Compared with reference: not needed
- Left to do or known problems: Pen Physics still wants testers to tell the pens apart without names

### Setup (done), 26 December 2026
- By: Claude
- Finished: the last Setup check, a real Android phone, passed (Galaxy F17 5G; see the Classroom baked shadows entry). Every Setup to-do is ticked
- Files added or changed: Setup, Status
- Tested on: the test phone
- Compared with reference: not needed
- Left to do or known problems: none

### Test Plan (review), 26 December 2026
- By: Claude
- Finished: `game/tests/run_tests.sh` runs every automatic test from one command: it imports, runs all suites, and fails on a failed check, a missing results line or any unexpected script error in the log (Godot can print one and still exit 0). `--stress` adds the 1,000-shot test. The page now says how to add a suite, which log lines are fine, and when the by-hand phone checks happen
- Files added or changed: `game/tests/run_tests.sh`, Test Plan, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine. 535 checks and 1,000 shots pass (0 pens through pens or the desk, longest rest 4.09 s). The script was checked by breaking one check on purpose (exit 1) and by adding a test with a script error (caught and reported), then both were put back
- Compared with reference: not needed (our own checks)
- Left to do or known problems: the by-hand checks (full matches with 2, 3 and 6 players, phone call and screen lock during a shot, screen sizes, reduce motion and sound off, five new players) wait for [[Match Desk]] and the menus. Saving and table tests come with [[Save]] and [[Result Screen]]

### Pens (review), 26 December 2026
- By: Claude
- Finished: all seven pens modelled by `blender/build_pens.py`, our own designs with our own printed patterns (rings, dashes, zigzag, dots, lines, crown), 260 to 1,406 triangles, 1.5 units long and sitting exactly on their collision. Clear barrels show the refill. Each pen has a band that takes the player's colour, and a menu picture rendered from the model. Each pen gets a flat shadow on the desk along the sun's direction (one draw per pen, mesh shared per kind, cut at the desk's edges). "Rubber Raja" was renamed "Rubber Dada" after the name search. Phones are now capped at 60 fps, the plan's target
- Files added or changed: `blender/build_pens.py`, `blender/pens.blend`, `game/art/pens/*`, `game/match/pen_data.gd`, `game/match/pen.gd`, `game/match/pen_shadow.gdshader`, `game/room/desk.gd`, `game/data/pens/*.tres` (`rubber_raja.tres` became `rubber_dada.tres`), `game/project.godot`, `game/tests/suites/test_pens.gd`, `game/tests/test_runner.gd`, Pens, Pen Physics, Phone Performance, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine (535 checks pass, 68 new) and the phone. Without pen shadows seven pens hold 90 fps (GPU 8.3 ms). With shadows they held 90 when the phone was cool but dropped to 45 once it was warm: the room alone leaves little room in a 90 Hz frame. Multiply blending doubled the frame time and was replaced. With the 60 fps cap the scene holds a steady 60
- Compared with reference: yes. Pens read clearly by shape at match distance, like the reference pen picker and aiming pictures
- Left to do or known problems: the lead can still change the designs and names. The shadows are thin, as a pen lying flat is only 5 mm tall. At 60 fps the test phone's screen stays at 90 Hz, so frames alternate between 1 and 2 refreshes; asking for 60 Hz is a to-do on [[Phone Performance]]

### Camera (review), 26 December 2026
- By: Claude
- Finished: `room/desk_camera.gd` (DeskCamera) on the room's camera. It keeps the reference framing (fitted on [[Classroom]]) and adapts it: screens taller than the reference keep its width (66.86°), wider ones keep its height (60.29°), so no shape cuts off the desk. On touch screens the camera backs off only as far as needed for every edge pen to be pulled to 90% power with the finger on screen (portrait phones need no change; landscape backs off 1.41x). With a mouse it keeps the exact reference framing. Walk-round to the other end in 1.4 s, a small push for knockouts, and a 1.43x pull-back for the wide desk so it fills the same width. Reduce motion turns the walk into a cut and drops the push. The classroom got its other three walls for the walk-round: two windows on the left, a plain right wall, a door and a notice board behind the camera (own lightmap `light_sides.png`; they do not block the baked sun)
- Files added or changed: `game/room/desk_camera.gd`, `game/room/classroom.tscn`, `game/match/flick_aim.gd` (`reach_report` takes a desk size), `blender/build_classroom.py`, `blender/classroom.blend`, `game/room/classroom.glb`, `game/room/lightmaps/*`, `game/room/classroom_import.gd`, `game/room/room_baked.gdshader` (emission for the window panes), `game/tests/suites/test_camera.gd`, `test_classroom.gd`, Camera, Match Desk, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine (467 checks pass, 63 new: framing on 7 screen shapes for both desks with mouse and touch, touch reach of 90% everywhere, desk width the same on all portrait phones, wide desk, walk-round path and end, reduce motion, knockout push returns to rest) and the phone: 89 to 90 fps while walking round and at rest, GPU 8 to 8.7 ms. Screenshots from all four sides
- Compared with reference: yes. The reference view is unchanged (corner test still within 3 px; the new walls sit just outside it)
- Left to do or known problems: the walk-round button is connected on [[Match Desk]]. In landscape on a phone the desk is smaller (about 41% of the height) so pulls stay on screen. The first touch fit for a new screen size takes about 50 ms on this machine (cached after that)

### Classroom: baked shadows and first phone test, 26 December 2026
- By: Claude
- Finished: the game runs on a real phone (Galaxy F17 5G, Mali-G68, Vulkan Mobile) at a steady **90 fps**, the phone's full refresh rate, up from 45. The room's sun shadows and ambient occlusion are now baked in Blender into lightmaps (`game/room/lightmaps/`: red = occlusion, green = sun), including the play desk's shadow on the floor, with one floor lightmap for each desk size. The room draws with our own unshaded shader (`room/room_baked.gdshader`) that lights itself from the Sun and Environment values, which `room/classroom.gd` copies in. Live shadows are off: on this phone just switching them on cost about 8 ms a frame, even with nothing casting. Android tooling installed on this machine (export templates, SDK, debug key) and an Android export preset added
- Files added or changed: `blender/build_classroom.py` (sun lamp, desk casters, AO and shadow bake; props baked as one joined copy, which cut that bake from over 30 minutes to 2.5), `blender/classroom.blend`, `game/room/classroom.glb`, `game/room/lightmaps/*.png`, `game/room/room_baked.gdshader`, `game/room/classroom.gd`, `game/room/classroom.tscn`, `game/room/classroom_import.gd`, `game/room/desk.gd` (casts no live shadow), `game/project.godot` (three shader globals), `game/main.gd` (frame-time log in phone debug builds), `game/export_presets.cfg`, `game/tests/suites/test_classroom.gd`, `test_desk.gd`; removed `game/room/textures/ao_*.png`. Setup, Classroom, File Register, Decisions and Doubts
- Tested on: this Linux machine (404 checks pass, 9 new: baked shader on the floor, lightmap per desk size, no room or desk mesh casts a live shadow, the shader gets the sun direction, colour and ambient) and the phone over wireless debugging: 90 fps, GPU 8.2 ms, 48 draw calls, CPU under 1 ms, at 36 to 39.5 °C with no throttling
- Measured on the phone before the change: 45 fps (GPU 17 to 18 ms). Live shadows off: 89 fps (9.3 ms). Lower frame cap, softer shadows, 1024 shadow map and 75% 3D resolution did not help
- Compared with reference: yes. Floor in the desk's shadow against open floor: ours 124 against 194, reference about 100 against 145, so the shadow strength is about the same. The PC's OpenGL fallback shows the shadows much harsher than the phone does; judge the look on the phone
- Left to do or known problems: pens need their own shadow now, since live shadows are off; see [[Pens]]. Package ID `com.penfighters.dev` is a temporary debug ID. No release build or release key (those need the lead)

### Desk (review), 26 December 2026
- By: Claude
- Finished: standard (5.5 x 8) and wide (8.5 x 8) desks with slightly rounded edges, a darker thick edge, an under-frame and black square-tube legs (448 triangles each, 4 draws). Our own wood textures at 2048 with roughness and normal maps. Carved marks, cup rings, ink blots and scratches as a separate layer, with two layouts for the standard desk and one for the wide desk. The `Desk` scene builds its collision box from the same size as the drawn top, and `desk_body.tscn` now uses it
- Files added or changed: `blender/build_desk.py`, `blender/desk.blend`, `game/room/desk/*`, `game/room/desk.gd`, `game/room/desk.tscn`, `game/match/desk_body.tscn`, `game/match/pen_physics.gd` (`DESK_SIZE_WIDE`), `game/ui/motion.gd` (an empty tween with reduce motion), `game/tests/suites/test_desk.gd`, Desk, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine. 398 checks pass, 29 of them new: the drawn top matches the collision box to 2 mm on both desks; a pen whose balance point is 6 mm inside the drawn edge stays on and 6 mm past it falls, on both desks; marks swap and switch off; each desk has its own material. The 1,000-shot stress test is still clean (longest rest 4.09 s). Windowed shots from the game camera, a low close-up at the edge with two pens, and the wide desk
- Compared with reference: yes. Desk colour now within a few points of the reference picture (middle of the desk: ours 171, 111, 51; reference 176, 125, 61). Front edge dark like the reference. Our marks are our own
- Left to do or known problems: no phone test. The marks have no depth (colour only), because Godot's detail layer would replace the wood's normal map everywhere. The wide desk's size (8.5 x 8) is a first guess; Match Desk decides

### Classroom (review), 26 December 2026
- By: Claude
- Finished: the room behind every screen. `blender/build_classroom.py` builds everything from nothing in about 5 minutes: floor, back wall, chalkboard with frame, tray, two chalks and a duster, four side desks with black frames and shelves, a blue and a red bag. Our own generated textures (tiles, wall, wood, slate, bag cloth). Ambient occlusion baked in Cycles onto a second UV set and used by Godot for the fill light. Parts are joined into one object per item after the bake. `room/classroom.tscn` adds the sun, fill light, the camera and the chalkboard writing (`room/chalkboard.gd`: class, subject, today's date, thought for the day, homework, monitor and a score, all our own text). `main.tscn` now shows the room with the placeholder desk
- Camera: fitted to the four desk corners of the reference picture (error under 1 px): position (0, 9.36, 5.26), 57.25° down, 66.86° wide field of view kept across the screen width. The wall (z = -12.24), board and sun (from the left, 55° up) were measured from the same picture
- Files added or changed: `blender/build_classroom.py`, `blender/classroom.blend`, `game/room/*`, `game/main.tscn`, `game/tests/suites/test_classroom.gd`, Classroom, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine. 369 checks pass, 18 of them new (room loads, under 60,000 triangles, AO on UV2, sun direction, desk corners land on the reference within 3 px, chalkboard date and score). Windowed shots at 1039 x 914 and 390 x 844. Joining parts cut the room from 174 to 81 draw calls; 356 fps on this machine
- Compared with reference: yes, side by side and as a 50% overlay. Desk outline, floor grid, board, side desks, bags and the desk shadow line up. Differences: our floor is a little lighter and warmer; the board is slightly bigger; our bags are simpler shapes
- Left to do or known problems: lights were tuned on this machine's OpenGL fallback, which lights differently from the phone's Mobile renderer, so check the look on the lead machine or a phone. Light is not fully baked: only ambient occlusion is, and the sun is live so pens get shadows. No phone test yet. The play desk is still the plain placeholder (Desk page). In portrait the desk fills about 48% of the width, with empty wall above; the Camera page sets the final framing

### Look and Feel (review), 25 December 2026
- By: Claude
- Finished: fonts (Anton, Patrick Hand, Archivo) from the Google Fonts repository with their OFL licences; `ui/palette.gd` with every colour and text size; `ui/theme.tres` built by `ui/tools/build_theme.gd`; notebook page, card, main, second, small and link buttons, chit, motion helper with reduce motion, and a gallery scene. Landscape now swaps the 2D base size to 1920 x 1080 (`ui/screen_fit.gd`, called by App), because without it a landscape phone drew buttons at about 27 dp. The test runner now fails a suite that does not load; before, a parse error stopped the later suites and still reported 0 failed
- Files added or changed: `game/fonts/*`, `game/CREDITS.md`, `game/ui/*` (palette, theme, tools/build_theme, double_outline_style, torn_paper, notebook_page, chit, paper_button, motion, screen_fit, gallery), `game/autoload/app.gd`, `game/tests/test_runner.gd`, `game/tests/suites/test_look.gd`, Look and Feel, Status, File Register, Decisions and Doubts
- Tested on: this Linux machine. 349 checks pass, 109 of them new (contrast of every text colour on every surface, theme and fonts load, notebook page and chit grow, motion and reduce motion, gallery at 390 x 844, 844 x 390 and 1280 x 800: no sideways overflow, every button at least 48 dp, first button focused, focus moves on). Breaking soft ink back to 66% or making buttons 100 px tall made the tests fail. Windowed screenshots at all three sizes; keyboard focus moves down the buttons with a gold ring
- Compared with reference: yes, by eye against the reference images. Same family of paper, ink and red; our own shapes and colours. Differences: the soft ink is darker (85%, not 66%) and there are three new text colours, because the plan's colours failed 4.5:1
- Left to do or known problems: no phone test yet. The gallery background is a plain brown, not the classroom. CheckButton still uses Godot's own switch picture. Disabled buttons can still take keyboard focus (they show it and do nothing)

### Flick and Aim (review), 25 December 2026
- By: Claude
- Finished: FlickAim (finger to desk point, generous pick area, dashed pull line with a power limit, cancel zone, push at the touched point, one finger only, mouse support, vibration ticks) and the reach check for edge pens. The physics lab now uses it. Full power changed to a 3-unit pull with a square curve, keeping the measured short-pull shot
- Files added or changed: `game/match/flick_aim.gd`, `game/match/pen_physics.gd`, `game/match/physics_lab.gd/.tscn`, `game/tests/suites/test_flick_aim.gd`, Flick and Aim, Pen Physics, Camera, Status, Decisions and Doubts, File Register
- Tested on: this Linux machine. 240 passed. In a window, a mouse drag through Godot's normal input drew the dashed line and flicked pen A, which stopped after 1.06 s
- Compared with reference: aiming.jpg (white dashed line from the pen towards the finger)
- Left to do or known problems: first-time players, vibration on a phone, and the camera framing for edge pens (the lab view gives edge pens only 12% power sideways). Questions are in [[Decisions and Doubts]]

### Turn and Round Flow (review), 25 December 2026
- By: Claude
- Finished: MatchRules with the states from this page, turn order that skips players who are out, a first player that moves each round, replays, records for the result pages (flicks, times, reasons, knocked off and went off), and saving through JSON at the start of any turn. Added an `opener` setting to GameRules.first_player, because the recorded match was opened by player 2
- Files added or changed: `game/match/match_rules.gd`, `game/match/game_rules.gd`, `game/tests/suites/test_match_rules.gd`, Turn and Round Flow, Match Review (one to-do ticked), Status, Decisions and Doubts, File Register
- Tested on: this Linux machine. 200 passed. Breaking the save (whose turn it is) gave 7 failures. Breaking the first-player rotation gave 8. Both were restored
- Compared with reference: the Result and Match Review reference images. The recorded match replays to the same totals
- Left to do or known problems: phone check. Not connected to a 3D desk yet; that is [[Match Desk]]

### Game Rules (review), 25 December 2026
- By: Claude
- Finished: read the site's "How to play pen fight" page in the browser (look only), which settled turn order after a knockout and confirmed the fall rule and the replay. Wrote the rules as plain code (`match/game_rules.gd`), with one rule for 2 to 6 players. Added a test for every rule and every choice. The runner now finds test files in `tests/suites/` by itself
- Files added or changed: `game/match/game_rules.gd`, `game/tests/suites/test_game_rules.gd`, `game/tests/test_runner.gd`, Game Rules, Decisions and Doubts, Status, File Register, Test Plan
- Tested on: this Linux machine. 142 passed. Breaking "3 players: first to 3" on purpose made the runner fail with exit 1, then it was restored
- Compared with reference: the site's rules page, see [[Game Rules]]
- Left to do or known problems: the lead must confirm the choices in [[Decisions and Doubts]]. The rules are not yet connected to a match; that is [[Turn and Round Flow]]

### Pen Physics (review), 25 December 2026
- By: Claude
- Finished: PenData resource and seven pen files; a pen that builds its shape from its data (capsule, triangle, big cap) with a balance point; desk and floor; the stopped and out checks (plus the 2-second balance rule from Game Rules); the lab scene with a slider for every value, a mouse flick and Save; the stress test, measuring tool and replay tool; first-pass tuning
- Files added or changed: see [[File Register]]. Also `project.godot` (240 Hz, Jolt contact cache off, smaller slop, higher spin limit), the test runner, Pen Physics, Project Structure, Status, Decisions and Doubts
- Tested on: this Linux machine. Test runner: 86 passed (with `--fixed-fps 240`, and also in real time). Turning the contact cache back on makes it fail, as it should. 6 x 1,000 random shots: 0 pass-throughs, all at rest within 4 s. The lab ran in a window: a dragged flick slid pen A towards pen B and it stopped after 1.07 s; the pull line follows the mouse
- Compared with reference: only against the numbers measured on the site (see [[Flick and Aim]]). The live site was not opened for this page
- Left to do or known problems: the lead's ten-round feel test, testers telling pens apart, a real phone. Jolt sometimes prints "job system exceeded the maximum number of jobs… waiting" once at start; it waits and carries on, and results are unaffected. Physics-rate and Needle changes are listed in [[Decisions and Doubts]]

### Project Structure, 25 December 2026
- By: Claude
- Finished: all to-dos. Created the folders. `project.godot` now sets the Mobile renderer, Jolt, 120 Hz physics, physics interpolation, gravity 98, the physics layers desk/pens/floor/room, and stretch (1080 x 1920, canvas_items, expand). Added the App screen switcher with one empty screen, and a headless test runner (24 checks)
- Files added or changed: see [[File Register]]. Also Project Structure, Status, Record
- Tested on: this Linux machine. Tests pass with exit 0. Breaking one check on purpose gave exit 1, then it was restored. The main scene ran headless and in a window (540 x 960 window, 1080 x 1920 UI) with no script errors. The skill's project checker found 0 errors
- Compared with reference: does not apply
- Left to do or known problems: Godot cannot report the running physics engine, so Jolt is checked through its setting only. Windowed runs here use OpenGL until a Vulkan driver is installed

### Setup (in progress), Blender, 25 December 2026
- By: Claude
- Finished: installed Blender 5.3.1 (SHA-256 checked). Installed and enabled the MCP for Blender addon (its outside-asset options are off by default). Added the Blender MCP with telemetry turned off. Tested it live: Blender answered a scene query
- Files added or changed: Setup, Decisions and Doubts, Record, Status
- Tested on: this Linux machine
- Compared with reference: does not apply
- Left to do or known problems: the Android checks are on the lead machine only. The Vulkan driver question is still open

### Setup (in progress), 25 December 2026
- By: Claude
- Finished: installed Godot 4.8 stable (SHA-512 checked against the official list), Git LFS 3.8.1 and uv 0.14 into `~/.local/bin`. Ran `git lfs install`. Added the Godot MCP, which answers. Created `game/` with an empty scene that runs headless and in a window
- Files added or changed: `.gitattributes`, `game/project.godot`, `game/main.tscn`, `game/.gitignore`, `game/CREDITS.md`, Setup, Status, Decisions and Doubts, File Register
- Tested on: this Linux machine (Intel UHD 730). No phone yet
- Compared with reference: does not apply
- Left to do or known problems: Blender and the Blender MCP, Android SDK, export templates and the phone test. There is no Vulkan driver, so windowed runs fall back to OpenGL. Questions are in [[Decisions and Doubts]]

### New rules from the lead, 25 December 2026
- By: project lead, with Claude
- Finished: added the name Pen Fighters, Claude agents only, no real brands, look-only use of the site, and questions for the team about Android phones
- Files added or changed: Start Here, Rules for the Team, Setup, Site Reference Guide, Look and Feel, Project Structure, Decisions and Doubts, Pens, Pen Box Model, Paper and Icons, Flick and Aim, Phone Performance, Android Release, and seven reference images
- Tested on: links checked
- Compared with reference: does not apply
- Left to do or known problems: during the first review, Claude also read some of the site's public page files. The colours taken from them were replaced with our own, the downloaded copies were deleted, and player names in the images were blurred

### Plan, 25 December 2026
- By: project lead, with Claude
- Finished: reviewed the live site, played one full local match, wrote this vault, installed the game skills in the project folder
- Files added or changed: everything in `Plan`, `.claude/skills` and `skills-lock.json`
- Tested on: Godot MCP answered with version 4.8. Blender MCP is configured but not tested, because Blender was closed
- Compared with reference: does not apply
- Left to do or known problems: solo matches, online matches, sign-in and the extra rooms were not seen. See [[Site Reference Guide]]
