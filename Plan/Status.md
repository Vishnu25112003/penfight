---
type: status
---
# Status

The one place that shows where the project stands. Back to [[Start Here]].

Use only these words: **not started**, **in progress**, **blocked**, **review**, **done**.

**Current stage:** Local game
**Last updated:** 1 January 2027, the Vivo plays at about 60 fps (automatic 3D resolution), rivals think without dropping frames, new signing key, tests and phone scripts run on Windows. 31 December 2026, Our own logo is in the game and the store graphic; Loading Screen and Paper and Icons are done. Third Galaxy check: the title, the certificate and a lost defence work; Pen Box Model is done; Back skipping a page and Save picture fixed. Second Galaxy check: Home Menu, Match Review, Camera, Save, Solo Entry, Pen Box and Rivals are done; two menu faults fixed. Home Screen, Local Players, Player Card, Pen Picker and Faces are done after a check on the Galaxy (three faults found and fixed). Terms are drafted on Store Listing. Faces is in review: 12 players and 11 rivals in cut paper, chosen by the lead, are in the game with three moods (phone check left). Local Players, Player Card and Pen Picker are in review (built and tested here; phone check left). Foundation is closed by the lead, 11 of 11 pages; the new-player checks moved to Android Release. 29 December 2026, the 20-minute heat check passes (thermal 0), battery saver switch for older phones, app switch checked on the phone. whole matches and every screen size are tested automatically (three bugs found and fixed), vibration works on the phone, store screenshots taken. Android Release started: release bundle export, name check, store and privacy drafts on Store Listing (waiting for the lead). 28 December 2026, back button fixed on the phone (one press arrived twice), a killed match and 30 fps still menus checked there; an open bug with a dark background behind "Not over yet" is written up on Phone Performance. a full 20-minute heat run on the phone (flat 41.5 °C, thermal status 1 from the start); the Backend comparison is written and waits for the lead's choice. the start-up freeze on the phone is fixed and start-up is 4.0 to 4.3 s again (pipeline cache fix); the lead played solo against Lata on the phone. Solo Championship is in review: the ladder, rival cards with a pen at stake, pens and points that move with each result, the certificate and title defences; studying the site waits for the lead's yes. Solo Entry is in review: a solo card on the home screen, a sign-up sheet with a checked name that stays on the phone, and I'M IN starts the match against the first rival; a player with a name skips the sheet. Pen Box is in review: the small tin on the home screen opens the box; pens not won are dark shapes that say how to win them; tap to see, tap again to choose, and the next match uses the pen; opening from the empty desk waits for Solo Entry. Pen Box Model is in review: the orange tin is built by a Blender script with worn paint, foam slots for all 7 pens, our print inside the lid (one file to swap for the logo), a lid that swings open and shut, and the small closed tin; phone check waits for the phone. Rivals is in review: 11 computer rivals with our own names think for about a second and flick through the same physics; in automatic play their win rates rise from 22 % to 65 % against a middling player; phone check waits for the phone. Paper and Icons is in review (icon set drawn in code, logo in one file, our own app icon in the Android build). Faces: the style test (2 faces) is ready for the lead in `Plan/Reference Images/faces style test.png`; the silhouette is in the game. Save is in review (one JSON writer with backup for every save; a kill at any step or a broken file never loses the match). Info Pages is in review: How to Play and Credits are built; the lead needs to supply terms, privacy policy and a support address. Match Review is in review (opens from the result sheet over the desk; totals match the rounds). Home Menu is in review (≡ with sound, reduce motion and vibration switches, kept after restart). Home Screen is in review: the game opens on it after loading, with the Local row and a kept match; phone check waits for the phone. Loading Screen is in review: built and tested on this machine; the phone check waits for the phone. Phone Performance is in review (phone checks left): download 48.2 MB and start 2.9 s meet their targets; the screen now runs at 60 Hz in the game and the worker pool is cut to 1 thread, which took slow frames in play from 15 % to 2 % with the pen physics unchanged. A 13.5-minute self-play run stayed at 58.5 fps and 40 °C with no heat warning. Left: the full 20 minutes with the phone left alone, and the lead's call on the remaining 2 % slow frames. Result Screen is done: the lead played a full match to the sheet. Slow frames around knockouts were measured and written on Phone Performance. Match Moments is done: the lead played a full match on the phone (3 - 2). Sound is done: the lead heard it on the phone. Real recordings of pens on a desk can replace the made sounds later. Pause Menu is done: pause, play this round again, sound off, leave and carry on, all working on the phone. Match Desk is done (the lead played a full match on the phone). The lead approved the feel and the Foundation stage. Setup is done. Test Plan is in review (automatic tests done; the by-hand phone checks run before each release). Pens is in review (the lead can still change the designs and names); phones now run at 60 fps. Earlier, 25 December 2026: Flick and Aim is in review (first-time players, phone, camera framing). Turn and Round Flow is in review (phone check only). Game Rules is in review: the lead needs to confirm the choices. Pen Physics is in review: it needs the lead's feel test and a phone. Setup is waiting only on the Android checks on the lead machine

## Foundation

One desk, two pens, and a flick that feels good. **Do not continue until the lead approves the feel.**

| Page | Needs first | Owner | Status |
|---|---|---|---|
| [[Setup]] | nothing | Claude | done |
| [[Look and Feel]] | [[Setup]] | Claude | done |
| [[Game Rules]] | [[Setup]] | Claude | done |
| [[Project Structure]] | [[Setup]] | Claude | done |
| [[Flick and Aim]] | [[Project Structure]], [[Pen Physics]] | Claude | done |
| [[Pen Physics]] | [[Project Structure]] | Claude | done |
| [[Turn and Round Flow]] | [[Game Rules]], [[Project Structure]] | Claude | done |
| [[Classroom]] | [[Project Structure]], [[Look and Feel]] | Claude | done |
| [[Desk]] | [[Classroom]] | Claude | done |
| [[Pens]] | [[Project Structure]] | Claude | done |
| [[Test Plan]] | [[Project Structure]] | Claude | done |

- [x] Foundation stage approved by the lead (feel approved on the test phone, 26 Dec 2026)

## Local game

A complete 2 to 6 player game on one phone. This is the first release.

| Page | Needs first | Owner | Status |
|---|---|---|---|
| [[Loading Screen]] | [[Look and Feel]], [[Project Structure]] | Claude | done |
| [[Home Screen]] | [[Look and Feel]], [[Classroom]], [[Loading Screen]] | Claude | done |
| [[Home Menu]] | [[Home Screen]], [[Sound]] | Claude | done |
| [[Local Players]] | [[Home Screen]], [[Player Card]] | Claude | done |
| [[Player Card]] | [[Look and Feel]], [[Faces]] | Claude | done |
| [[Pen Picker]] | [[Local Players]], [[Pens]] | Claude | done |
| [[Match Desk]] | [[Flick and Aim]], [[Pen Physics]], [[Turn and Round Flow]], [[Camera]], [[Classroom]], [[Desk]], [[Pens]] | Claude | done |
| [[Match Moments]] | [[Match Desk]], [[Sound]] | Claude | done |
| [[Pause Menu]] | [[Match Desk]] | Claude | done |
| [[Result Screen]] | [[Match Moments]] | Claude | done |
| [[Match Review]] | [[Result Screen]] | Claude | done |
| [[Info Pages]] | [[Home Screen]] | Claude | review |
| [[Camera]] | [[Classroom]], [[Desk]] | Claude | done |
| [[Save]] | [[Project Structure]] | Claude | done |
| [[Sound]] | [[Project Structure]] | Claude | done |
| [[Faces]] | [[Look and Feel]] | Codex, Claude | done |
| [[Paper and Icons]] | [[Look and Feel]] | Claude | done |
| [[Phone Performance]] | [[Match Desk]] | Claude | review |
| [[Android Release]] | [[Test Plan]], [[Phone Performance]], [[Info Pages]] | Claude | in progress: key, approvals and publishing wait for the lead |

- [ ] Local game stage approved by the lead

## Solo game

Eleven rivals, pens at stake and the pen box.

| Page | Needs first | Owner | Status |
|---|---|---|---|
| [[Solo Entry]] | [[Home Screen]], [[Save]] | Claude | done |
| [[Solo Championship]] | [[Solo Entry]], [[Rivals]], [[Pen Box]] | Claude | review |
| [[Pen Box]] | [[Save]], [[Pens]], [[Pen Box Model]] | Claude | done |
| [[Corridor Rooms]] | [[Solo Championship]] | | not started |
| [[Rivals]] | [[Flick and Aim]], [[Turn and Round Flow]] | Claude | done |
| [[Pen Box Model]] | [[Look and Feel]] | Claude | done |

- [ ] Solo game stage approved by the lead

## Online

Friends, instant matches, accounts, ranking and iPhone.

| Page | Needs first | Owner | Status |
|---|---|---|---|
| [[Friend Desk]] | [[Online Play]] | | not started |
| [[Instant Match]] | [[Friend Desk]], [[Backend]] | | not started |
| [[Class Ranking]] | [[Backend]], [[Sign In]] | | not started |
| [[Sign In]] | [[Backend]] | | not started |
| [[Online Play]] | [[Turn and Round Flow]], [[Pen Physics]], [[Backend]] | | not started |
| [[Backend]] | nothing | Claude | blocked |
| [[iPhone Release]] | [[Android Release]] | | not started |

- [ ] Online stage approved by the lead

## League

Tournaments and seasons.

| Page | Needs first | Owner | Status |
|---|---|---|---|
| [[Tournaments]] | [[Class Ranking]] | | not started |
| [[League Pages]] | [[Tournaments]] | | not started |

- [ ] League stage approved by the lead

## Blocked

| Page | Why | Who can fix it | Since |
|---|---|---|---|
| [[Backend]] | the comparison is written; the choice and its monthly cost need the lead's yes | the lead | 28 Dec 2026 |
