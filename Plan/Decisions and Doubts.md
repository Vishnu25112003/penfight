---
type: decisions
---
# Decisions and Doubts

Back to [[Start Here]]. When a question is answered, write the answer and date here and update the page it affects.

## Waiting for the lead

| Question | Suggested answer | Needed before |
|---|---|---|
| Approve the store text, privacy policy, terms, data safety and age rating drafts on [[Store Listing]], and say where the privacy policy will live on the web | Approve as written; a free page we own (for example on the project's GitHub Pages) once the support address exists | the first upload |
| Which backend: Supabase plus our own Godot match server, or Nakama? (comparison and monthly costs on [[Backend]]) | Supabase plus our own Godot match server: about $5 to $45 a month at 100 players, $70 to $170 at 10,000; free plan while testing | anything online |
| Players are school children: start online play without accounts (a made-up name and a code) and add sign-in later, to keep parent consent (DPDP Act) and Play Families rules simple? | Yes | [[Sign In]] |
| May Claude play the first solo rivals on the reference site to compare? It puts a made-up name on the site's public board | Yes, with a made-up name, watching only, nothing taken | closing [[Solo Championship]] |
| The rude-word list for names is short and our own. Should someone who speaks the class's languages add to it? | Yes: add words as they come up; names are only on the phone until online play | online names |
| The tin has 7 slots and there are 7 pens. If more pens come later, how should the box hold them? | A second tray under the first (lift the top tray), rather than a scrolling foam | more than 7 pens |
| None open. The questions below were decided on 26 Dec 2026 by taking the suggested answers, on the user's instruction ("don't wait for me, take your suggestion"). The lead can still change any of them | | |


## Waiting for the team

| Question | Suggested answer | Needed before |
|---|---|---|
| Which Android phones and versions can each person test on? | List them all | [[Test Plan]] |

## Decided

| Decision | Date |
|---|---|
| The support e-mail waits until just before the Google Play upload; the game comes first (the lead) | 1 January 2027 |
| A new signing key replaces the one of 31 December 2026, which was never used (the lead) | 1 January 2027 |
| Phones that stay under 45 fps draw the 3D room at 70 % by themselves, kept only when it helps. Not for every phone: the Galaxy was slower that way | 1 January 2027 |
| A computer rival thinks for at most 3 ms a frame instead of 8 shots a frame, which took 10 ms on a slower computer | 1 January 2027 |
| Players with the same pen get a wide sleeve in their colour on it; players with different pens do not, so the pens keep their looks. The thin band alone was a few pixels on the phone | 31 December 2026 |
| Faces are cut-paper heads (style A of three), not half-body portraits in uniform, which looked too much like the reference site. The picker's pink background became pale blue-green for the same reason (the lead chose the style, 31 December 2026) | 31 December 2026 |
| Player colours 3 to 6 are now teal, blue, dark brown and purple, so colour-blind players can tell any two apart. Whoever has not picked a pen gets a free one: player 1 the pen chosen in the Pen Box. In local play everybody may use every pen, but the prize pen only once it is won | 31 December 2026 |
| Player Card refuses rude names like Solo Entry does, but takes any other text: the names stay on this phone. On a phone the keyboard opens only when the name is tapped, so it does not cover the faces | 31 December 2026 |
| Foundation is closed without the new-player checks; they are done before the first release instead, on [[Android Release]]. No hidden-name pen test: the pens stay as they are (the lead, 31 December 2026) | 31 December 2026 |
| Game Rules are final: if every pen still in falls on one shot, replay the round; a pen balancing for 2 seconds is in; no flick limit; with 3 to 6 players the last pen on the desk wins and players who are out wait (the lead, 30 December 2026) | 30 December 2026 |
| The release signing key is made at the very end, just before the first upload (the lead, 29 December 2026) | 29 December 2026 |
| Weak phones get a battery saver switch (30 pictures a second everywhere) rather than a lower 3D resolution, which measured slower on the test phone | 29 December 2026 |
| Checks by hand (five new players, a phone call or screen lock during a shot) wait for the lead; Claude tests on the connected phone itself (the lead, 29 December 2026) | 29 December 2026 |
| Every link (LinkButton) takes the keyboard and gamepad focus; Godot 4.8 gives links focus only for screen readers unless told | 29 December 2026 |
| Scroll lists set their page's width themselves, so the scroll bar's room never pushes a page past the screen edge | 29 December 2026 |
| Store screenshots are taken on the test phone and trimmed to 1080 x 2160 (Google Play: long side at most twice the short side) | 29 December 2026 |
| The release key is given to the build in environment variables (`tools/release/build_aab.sh`), so no key or password is ever in the project; Gradle's `game/android/` folder is made again when missing and stays out of Git | 29 December 2026 |
| Both Android exports ask for the vibration permission (the aim's buzz did nothing without it); it is the only permission | 29 December 2026 |
| The loading screen loads the classroom on the main thread (the strip holds still for about half a second): a background-thread load froze the Galaxy test phone at every start | 28 December 2026 |
| The Vulkan pipeline cache is saved in 0.1 MB steps and trimmed by our own code (`PipelineCacheFix`), because Godot 4.8 leaves spare bytes on this phone's driver and then rejects the file; worth checking again after a Godot update | 28 December 2026 |
| Solo stakes: you play with the pen you stake. Win: their pen and points. Lose: the stake and half their points (never below 0). The First Bench can be staked but only points go, so the choice is your best pen at a risk or the safe one | 28 December 2026 |
| Champions defend against a challenger from the top six (half their points); losing a defence loses the title, won back by beating the eleventh again. The certificate stays | 28 December 2026 |
| A solo match is kept in its own file (never in place of a local match); left half way it waits on the ladder to carry on or give up (a loss); a match never kept is called off. No replaying a round in solo | 28 December 2026 |
| Points per rival live in one file (`data/solo/solo_rules.tres`), no longer in each rival's file; Backbench Babu pays 35 so each rival pays more than the one before | 28 December 2026 |
| The certificate's Save picture writes a PNG on the phone; sharing straight from it waits for the Android share sheet | 28 December 2026 |
| Save picture also puts a copy in the phone's gallery (Android's MediaStore, no permission), because players cannot open the game's own folder. The copy stays after the game is uninstalled, and the privacy text says so | 31 December 2026 |
| The lead left the logo and the loading screen to Claude ("do it yourself"): our own logo is drawn and used everywhere; the loading screen stays as it is. Still the lead's own: publishing, the signing key, a public name on another site, the support email | 31 December 2026 |
| The lead approved everything on [[Store Listing]]: privacy policy, terms, store text, data safety and age rating answers. Publishing is a separate yes | 31 December 2026 |
| The signing key is made now, not at the very end (the lead said yes). The policy pages will live on GitHub Pages | 31 December 2026 |
| The solo name stays on the phone and nobody else sees it until online play exists; the sheet says so. Changing a name once, and names on a board, come with [[Sign In]] and [[Backend]] | 28 December 2026 |
| Names: 2 to 16 characters, letters of any script (Tamil, Hindi and others), numbers, spaces and . _ -, at least one letter, no links, no rude words (a short list of our own in English and Indian languages written in English letters) | 28 December 2026 |
| Until the ladder page exists, I'M IN goes straight to a match against the first rival, the player opening | 28 December 2026 |
| The home screen's solo card comes first and has the first focus; the solo card sits beside the list only where the page has room, otherwise above it with "scroll for more" | 28 December 2026 |
| A new player's box holds only the First Bench (the starting pen, never at stake); the other pens are won in solo, the Triangle Crown by winning the championship. Local play is not limited by the box | 28 December 2026 |
| The box keeps one of each pen, not copies: winning a pen already in the box adds nothing to it ([[Solo Championship]] decides what it gives instead) | 28 December 2026 |
| Lunchbox Lata plays the Needle, so every pen but the prize has a rival to win it from, and the first win gives a new pen | 28 December 2026 |
| The Pen Box opens from the small tin in the home screen's corner; from the desk once an empty desk exists ([[Solo Entry]]) | 28 December 2026 |
| The pen box lid opens flat (180°) as in the reference picture. It swings smoothly and falls shut without bounce, because an overshoot at 180° would push the lid through the desk | 28 December 2026 |
| The tin's paint and wear are baked into its texture in Blender (no special shader), so it costs the phone no more than plain textures | 28 December 2026 |
| Rivals guess shots with a small model measured from the real physics, not by running the physics ahead: thinking stays under 1 ms a frame, and a test re-measures the model's numbers so it notices if the physics changes | 28 December 2026 |
| Rival difficulty is measured against a middling player with the First Bench (the pen a new player starts with), 40 matches each; it reads 22 % for the first rival up to 65 % for the champion. More is hard to get: the physics carries a lot of luck | 28 December 2026 |
| Silent Sam has the First Bench, not the Needle or Rubber Dada: with the Needle he fell off too often, with Rubber Dada he jumped to 68 %. Doodle Divya lost her end-catching habit and plays the Gel Gundu for the same reason | 28 December 2026 |
| Result badge order: came from behind, then last-round win, then clean sweep, then quick finish (6 flicks a round or fewer); "steady hand" when none fits | 26 December 2026 |
| Rematch: the next player along opens round 1 | 26 December 2026 |
| Result links (change pens, change players, leave the desk) and Match Review stay hidden until their screens exist, instead of dead buttons | 26 December 2026 |
| Anton is a distance-field font, so the big tilted banners stay sharp at every size | 26 December 2026 |
| Knockouts slow time to 0.3 for under half a second, as the plan says, though the site does not seem to; the OUT stamp, round score and struck-through board follow the site | 26 December 2026 |
| Match point does not stop aiming; it is on screen for 1.4 s while the opener can already pull | 26 December 2026 |
| The wait between rounds is 2.0 s (was 2.5) so no moment holds up play for more than 2 seconds | 26 December 2026 |
| The board line for a won match is "player 1 takes the match", as on the site | 26 December 2026 |
| Sounds are made by our own script (`sound_src/make_sounds.py`) for now; real recordings replace them when somebody records pens on a desk | 26 December 2026 |
| Sounds are not placed left and right in 3D: a phone speaker is nearly mono, and plain sounds are cheaper. Can change later | 26 December 2026 |
| The pause menu's "sound off" mutes everything; the three bus switches go in Home Menu | 26 December 2026 |
| The groan is our version of the site's boo (a groan suits a classroom better) | 26 December 2026 |
| The game is called **Pen Fighters**. The lead supplies the logo later | 25 December 2026 |
| No real brands anywhere. We use our own pen names and designs | 25 December 2026 |
| Match the reference format as exactly as possible, with everything in it made by us | 25 December 2026 |
| Look at the site in a browser only. Never take its files, code or data | 25 December 2026 |
| Claude agents only | 25 December 2026 |
| Build with Godot, and Blender for 3D models | 25 December 2026 |
| 3D world with a fixed camera, for the 2.5D look | 25 December 2026 |
| The team builds. This vault is the plan | 25 December 2026 |
| The three rule choices on [[Game Rules]] stand as written (taken as suggested) | 26 December 2026 |
| To study Solo on the site, use a made-up name, never a real one (taken as suggested). Still no Instant matches against real people without asking | 26 December 2026 |
| Backend: compare the options first on [[Backend]]. No paid service or account is started without the lead's yes (taken as suggested) | 26 December 2026 |
| Tournaments are decided after the first release (taken as suggested) | 26 December 2026 |
| No logo yet: use the name in plain text until the lead supplies it (taken as suggested) | 26 December 2026 |
| Package ID: `com.penfighters.game` for release, `com.penfighters.dev` for debug builds, so both can sit on one phone. Check it is free on Google Play before the first upload, which still needs the lead's yes | 26 December 2026 |
| Pen names: First Bench, Needle, Rubber Dada, Top Heavy, Gel Gundu, Steel Sir, Triangle Crown. A web search found no real pen with any of them. "Rubber Raja" became "Rubber Dada", because a promotional "Raajaa Rubber Grip Pen" is sold. "Needle" is also a common word for a tip type, which is fine for a name | 26 December 2026 |
| A lawyer checks the finished game before release (taken as suggested) | 26 December 2026 |
| Lowest Android version: Android 7.0 (API 24), Godot 4.8's default. Revisit when the team's phone list is in | 26 December 2026 |
| Plain file names, without numbers | 25 December 2026 |

## Doubts during building

| Date | Page | Question | Checked on the live site? | Answer |
|---|---|---|---|---|
| This machine has no Vulkan driver, so Godot uses OpenGL instead of the Mobile renderer. Install `vulkan-intel` (needs sudo)? | Yes: `sudo pacman -S vulkan-intel vulkan-icd-loader` | [[Look and Feel]] and [[Classroom]], so the look matches phones |
| Physics rate changed from 120 to 240 steps a second. At 120, about 1 in 1,000 full-power shots let a pen pass through the thin Needle. Only 2 to 6 pens move, so the extra cost is small | Keep 240. Check it on a real phone in [[Phone Performance]] | [[Phone Performance]] |
| The Needle collides as 0.045 wide (9 mm), not 0.035 (7 mm), so it never gets passed through. The model can stay thinner | Keep it. Players cannot see 1 mm | [[Pens]] |
| A real off-centre push spun pens unrealistically fast, so end touches give half the spin (spin factor 0.5, and at most 25 rad/s, about 4 turns a second). Does the turning feel right? | Try it in the lab; the "Spin from end hits" slider changes it | the lead's feel test |
| Light pens get less push (the impulse grows with the square root of the mass), so the Needle goes faster than First Bench but not wildly | Keep it | [[Flick and Aim]] |
| Game Rules choice 1: both pens fall on one shot, so replay the round with the same first player. Agreed? The site also says a replay is "the cleanest option" | Yes | [[Turn and Round Flow]] |
| Game Rules choice 2: a pen balancing forever is in once nothing has moved for 2 seconds (5 mm, about 6°). Agreed? | Yes | [[Turn and Round Flow]] |
| Game Rules choice 3: no flick limit in the first version. Agreed? | Yes | [[Turn and Round Flow]] |
| With 3 to 6 players, a shooter whose own pen falls is out (not "loses the round"), and if every pen still in falls on one shot, the round is replayed. Agreed? | Yes. One rule covers 2 to 6 players; see [[Game Rules]] | [[Turn and Round Flow]] |
| Knocking a pen off does **not** give another flick; the turn always passes, as on the site ("keep the shooting order fixed after each knockout") | Yes | [[Turn and Round Flow]] |
| Who opens round 1? In the recorded match player 2 opened. MatchRules takes it as a setting | Pick at random and show it on the first-flick card ([[Match Desk]]). Check the live site with more matches | [[Match Desk]] |
| Full power is now a 3-unit pull (2 pen lengths), not 4, with power = (pull / 3)². The measured short pull gives the same shot as before | Keep | the lead's feel test |
| The physics lab uses Godot's plain UI, not the paper look. It is a tool for the team, not part of the game | Yes | none |
| Three colours on [[Look and Feel]] failed 4.5:1 for text. Changed: soft ink is Ink at 85% (not 66%); new Red ink `#AE3729` for red text on paper; new Green ink `#227040` for green text and badges; new Tin ink `#9A4F17` for Player 5's name. The original colours stay for fills and shapes | Keep. Tested in `test_look.gd` | [[Look and Feel]] |
| In landscape the 2D base size swaps to 1920 x 1080, so the short side is always 1080. Otherwise a phone on its side shows the menus at about a quarter size. The physics lab's bottom panel covers most of a landscape screen; it is only a tool | Keep | [[Look and Feel]] |
| Text sizes went up a little (small 34, second-level 38, body 44 canvas pixels, from 28, 32 and 40). Patrick Hand is small for its size and 28 was about 10 dp on a phone | Keep; check on a real phone | [[Phone Performance]] |
| Make `ui/theme.tres` the project-wide theme? Today each screen sets it on its root, so the physics lab keeps Godot's plain look | Set it on each screen root until the lab gets its own theme | [[Home Screen]] |
| The classroom is built by a Blender script, not by hand, so anyone can rebuild it and every number is written down. Edit the script, not `classroom.blend` | Keep | [[Classroom]] |
| The room's sun shadows and occlusion are baked in Blender, and live shadows are off. On the test phone live shadows halved the frame rate (45 fps, 90 without), even with nothing casting | Keep. Pens get a cheap flat shadow drawn on the desk along the sun's direction (exact on a flat desk) | [[Pens]] |
| The room uses our own unshaded shader instead of Godot's lighting, about 1 ms a frame cheaper on the phone. The Sun and Environment nodes still set its light, through `classroom.gd` | Keep | [[Classroom]] |
| Light levels were retuned on the phone (sun 1.0, ambient 0.45, exposure 0.9). This machine's OpenGL fallback shows the room harsher and the shadows darker than the phone does | Judge the look on the phone, not on this machine | [[Phone Performance]] |
| The reference camera has a 60° tall field of view, not the 40° the Camera page started with. We keep the width fixed (66.86° wide) so portrait phones show the whole desk at about 48% of the width | Camera page sets the final framing | [[Camera]] |
| Desk size on a phone: portrait phones keep the reference width (desk about 49% of the screen width), which gives 90% power from every edge. On touch screens that are wider (landscape, tablets) the camera backs off until every edge shot reaches 90%; the desk is then smaller (about 41% of the height in landscape). With a mouse the reference framing is kept, since a drag can leave the window | Keep. Look at how the site handles landscape on a phone | [[Match Desk]] |
| The room got its other three walls (windows on the left, a door and a notice board behind the camera) so the walk-round and wide screens never show empty space. They do not block the baked sun: it comes in through the windows | Keep | [[Classroom]] |
| The room's sizes come from the reference picture: desk top 75 cm above the floor, back wall 1.2 m behind the desk, board low on the wall (its tray is about 20 cm above the floor). It looks right from our camera | Keep | [[Classroom]] |
| The wide desk for 4 to 6 players is 8.5 x 8 (85 x 80 cm), as `PenPhysics.DESK_SIZE_WIDE`. A first guess | Try it when [[Match Desk]] adds 3 to 6 players | [[Match Desk]] |
| Desk marks are a colour-only layer laid over the wood, so any desk can show any layout at no extra cost. They have no depth of their own, because Godot's detail layer would wipe out the wood's grain normals | Keep. If carved depth is wanted later, bake each layout into its own wood normal map | [[Desk]] |
| The desk's legs and frame have no collision; only the top does. Pens falling off land on the floor | Keep | [[Desk]] |
| Icons, stamps and tape are drawn in code rather than as pictures, so they are sharp on any screen and share one line weight. The app icon is our pen knocking another away on notebook paper, made by our own script; until now the Android build used Godot's own icon | Keep; the lead can ask for another icon | [[Paper and Icons]] |
| Faces are drawn by our own script from vector shapes (no AI image tool, no photos), so every face shares the same parts and the set stays alike; expressions (normal, happy, upset) come from the same drawing | Keep; **lead to approve** the style test before the full set | [[Faces]] |
| Saves are separate small JSON files through one writer (`SaveFile`): the kept match, the settings, the first-time tips; later pages add players, solo progress, pens and points the same way. Separate files so clearing a finished match never touches the rest. Settings and first-time tips moved from ConfigFile to JSON, because ConfigFile values can build Godot objects. On a phone that had the earlier test build, the two first-time tips show once more | Keep | [[Save]] |
| How to Play and Credits are inside the game; Credits reads `CREDITS.md`, so that file and the font licences are now in the Android export (`include_filter`). Terms, privacy and support stay hidden until the lead gives the pages and a support address | Keep; **lead to supply** terms, privacy policy and support address | [[Info Pages]] |
| Match Review opens over the same desk in place of the result sheet (not as a separate screen), so the chalkboard score stays behind it and Back returns to the sheet as it was. The round's time is from the round's start to its last shot | Keep | [[Match Review]] |
| All switches live in one `Settings` autoload saved to `user://settings.cfg`; the pause menu's sound switch is kept there too. Tests use their own file so the player's switches never change a test | Keep | [[Home Menu]] |
| Home menu rows: sound (room, game sounds, crowd) and "moving" (reduce motion, vibration). Language waits until there is a second language; class ranking, feedback, privacy and support show once their pages exist | Keep | [[Home Menu]] |
| Home screen words are ours: "READY TO FLICK?", "Bring your friends to the desk.", "PLAY TOGETHER", row lines like "2 to 6 players · one phone". The game is "PEN FIGHTERS" with the Needle's picture as the logo until Paper and Icons makes one | Keep | [[Home Screen]] |
| The home screen shows only rows whose screens are built (now only Local); the solo card, top buttons, pen tin and footer wait for their pages, so there are no dead buttons | Keep | [[Home Screen]] |
| With a kept match, Local opens the "Not over yet" card (Carry on or new match) rather than carrying on at once, so a new match is still one tap away. "Leave the desk" in the pause menu now goes home | Keep | [[Home Screen]] |
| Android back: home asks "Leave the game?" (Stay has focus); the desk opens or closes the pause menu, and after a match goes home; other screens go home. `application/config/quit_on_go_back` is off | Keep | [[Home Screen]] |
| Loading screen words are ours: "THE BELL IS ABOUT TO RING." and "Getting the desk ready for you."; when loading fails, "THE CLASSROOM DOOR IS STUCK." with Try again. The moving pen is the Needle's menu picture | Keep | [[Loading Screen]] |
| The game starts on `loading.tscn`, which loads `main.tscn` in the background and adds it to the tree, staying on top (layer 100) until the game has drawn two frames, then fading out. The boot splash shows no image, only the loading background colour | Keep | [[Loading Screen]] |
| The game asks Android for a 60 Hz screen while it runs (`DisplayRate`, through Godot's AndroidRuntime bridge, no plugin): on the 90 Hz test phone every frame now gets 16.7 ms instead of alternating 11.1 and 22.2 ms | Keep | [[Phone Performance]] |
| Godot's worker pool is limited to 1 thread (`threading/worker_pool/max_threads=1`): with 8, Jolt's jobs woke each thread about 830 times a second for two pens and took power from the GPU. Slow frames in play in each 5 s: 45 with 8 threads, 15 with 2, 6.5 with 1. This keeps 240 physics steps, so the approved feel is unchanged | Keep | [[Phone Performance]] |
| The game stays on the Mobile renderer. Compatibility (OpenGL) was measured on the test phone: it saves Mobile's full-screen passes but draws the room at three times the cost, so the whole scene costs 465 against 355 (million GPU cycles a second) | Keep | [[Phone Performance]] |
| Still menus run at 30 fps on phones: the "Not over yet" card, the pause menu, and the settled result sheet. Each screen says when it is still (`is_still()`), and the App sets the cap (`App.STILL_FPS`). Desktop stays uncapped | Keep | [[Phone Performance]] |
| Phones run at 60 fps (`application/run/max_fps.mobile=60`) with Android frame pacing mode 0, which keeps to that cap. The test phone's screen is 90 Hz and the room alone takes 8.3 of the 11.1 ms a 90 Hz frame allows; with Godot's default pacing mode, any frame past that dropped the game to 45 fps, which happened with the pen shadows once the phone was warm. At 60 the same scene holds a steady 60. The plan's target is 60 fps | Keep. Asking the screen to switch to 60 Hz is a to-do on [[Phone Performance]] | [[Phone Performance]] |
| Pen shadows are drawn black at partial opacity, not with multiply blending: on the test phone multiply blending doubled the frame time. Back faces stay culled. A stencil keeps overlapping shadows from darkening twice; it made no measurable difference to speed | Keep | [[Pens]] |
| Until [[Home Screen]] exists the game opens straight into a two-player match ("player 1" with First Bench, "player 2" with Needle), so it can be played on a phone | Taken as suggested | [[Home Screen]] |
| Start spots: an oval round the middle of the desk, pens lying across. Each player's Game Rules start position is counted from the round-1 opener, so the opener starts at the near end; with two players whoever opens a round is always nearest the camera, as in the reference | Taken as suggested | [[Match Desk]] |
| The wide desk is used from 4 players; 3 players fit on the standard desk (spots at least 3 units apart) | Taken as suggested. The Camera page said "3 to 6"; the Desk page and `PenPhysics` say "4 to 6" | [[Match Desk]] |
| The match chalkboard is written with Label3D, not a SubViewport as the page first said: it is sharp at any distance, needs no extra render pass and matches how the idle board is written | Keep | [[Match Desk]] |
| First-time cards (first-flick card, take-it-back tip) are remembered in `user://first_time.cfg` until [[Save]] takes it over | Taken as suggested | [[Save]] |
| ≡ opens a small card ("Back to the desk", "new match") and a won match shows a small card with "new match", until [[Pause Menu]] and [[Result Screen]] are built | Taken as suggested | [[Pause Menu]] |
| Portraits are an outline in the player's colour, and the side buttons have drawn icons, until [[Faces]] and [[Paper and Icons]] | Taken as suggested | [[Faces]] |
| Pausing a local match pauses the whole game (`SceneTree.paused`), so the physics stops between two steps and a sliding pen carries on exactly as it would have | Keep. Tested to 0.0001 after 90 steps | [[Pause Menu]] |
| "Leave the desk" keeps the match in `user://saved_match.json` and shows a stand-in "Not over yet" card (score, whose flick, Carry on, new match); the game opens on it while a match is kept. The match is also kept at every turn start, between rounds and when the app loses focus | Taken as suggested. [[Local Players]] and [[Home Screen]] will show it in their place; [[Save]] will fold the file in | [[Save]] |
| A match is kept as it stood at the start of the turn, so leaving or the phone closing the game mid-shot undoes that shot. A shot in motion cannot be saved exactly | Taken as suggested | [[Save]] |
| "Change players" is left off the pause card until [[Local Players]] exists; "sound off" mutes the main bus, not yet remembered | Taken as suggested | [[Local Players]] |
| The pause card's last line says "The match is kept on this phone." on phones (the site says "this computer") | Taken as suggested | [[Pause Menu]] |
| Test Plan's by-hand phone checks (full match, phone call, screen sizes, five new players) are a list to run before each release, not work that keeps the page open. The page goes to review once the automatic tests run from one command | Taken as suggested | [[Android Release]] |
| Headless test runs sometimes print `Jolt Physics job system exceeded the maximum number of jobs`. Jolt waits for a free job and carries on; the 1,000-shot results are the same | Ignore in tests. Watch for it on the phone during [[Phone Performance]] | [[Phone Performance]] |
| Pen designs are drawn in the Blender build script (`blender/build_pens.py`), not on paper first. Each pen's look follows the table on [[Pens]] | Taken as suggested; the lead can still change them | [[Pens]] |

## Answered

| Question | Answer | Date |
|---|---|---|
| Install Blender 5.3 on the second machine? | Yes. Installed 5.3.1 in `~/.local/opt` | 25 Dec 2026 |
| Android SDK and export templates on the second machine? | No. Android builds and phone tests happen on the lead machine | 25 Dec 2026 |
| Android SDK and export templates on the second machine? (asked again) | Yes, for debug builds and phone tests ("install here"). Release builds, the release key and store upload still need the lead | 26 Dec 2026 |
| Which Android phone is the test phone? | Samsung Galaxy F17 5G: Exynos 1330, Mali-G68, Android 16, 1080 x 2340, 90 Hz. Connected by wireless debugging | 26 Dec 2026 |
