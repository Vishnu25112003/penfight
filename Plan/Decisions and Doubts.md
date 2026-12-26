---
type: decisions
---
# Decisions and Doubts

Back to [[Start Here]]. When a question is answered, write the answer and date here and update the page it affects.

## Waiting for the lead

| Question | Suggested answer | Needed before |
|---|---|---|
| Are the three rule choices right? | Yes, as written | [[Game Rules]] |
| May we enter a public name to study Solo on the site? | Use a made-up name | [[Solo Championship]] |
| Which backend, and what monthly budget? | Compare first | [[Backend]] |
| Do we run tournaments? | Decide after the first release | [[Tournaments]] |

| When will the logo be ready? | Use plain text until then | [[Android Release]] |
| What is the final package ID? Debug builds use `com.penfighters.dev` for now | Choose before the first release build | [[Android Release]] |
| Are the seven pen names right? | Yes, after a name search | [[Pens]] |
| Will a lawyer check the finished game? | Yes. A very close copy of the format can still be reported, even when every file is ours | [[Android Release]] |

## Waiting for the team

| Question | Suggested answer | Needed before |
|---|---|---|
| Which Android phones and versions can each person test on? | List them all | [[Test Plan]] |
| What is the lowest Android version we support? | Decide from that list | [[Android Release]] |

## Decided

| Decision | Date |
|---|---|
| The game is called **Pen Fighters**. The lead supplies the logo later | 25 December 2026 |
| No real brands anywhere. We use our own pen names and designs | 25 December 2026 |
| Match the reference format as exactly as possible, with everything in it made by us | 25 December 2026 |
| Look at the site in a browser only. Never take its files, code or data | 25 December 2026 |
| Claude agents only | 25 December 2026 |
| Build with Godot, and Blender for 3D models | 25 December 2026 |
| 3D world with a fixed camera, for the 2.5D look | 25 December 2026 |
| The team builds. This vault is the plan | 25 December 2026 |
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

## Answered

| Question | Answer | Date |
|---|---|---|
| Install Blender 5.3 on the second machine? | Yes. Installed 5.3.1 in `~/.local/opt` | 25 Dec 2026 |
| Android SDK and export templates on the second machine? | No. Android builds and phone tests happen on the lead machine | 25 Dec 2026 |
| Android SDK and export templates on the second machine? (asked again) | Yes, for debug builds and phone tests ("install here"). Release builds, the release key and store upload still need the lead | 26 Dec 2026 |
| Which Android phone is the test phone? | Samsung Galaxy F17 5G: Exynos 1330, Mali-G68, Android 16, 1080 x 2340, 90 Hz. Connected by wireless debugging | 26 Dec 2026 |
