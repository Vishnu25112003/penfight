---
type: release
stage: Local game
---
# Phone Performance

Keep it smooth and small.

**Stage:** Local game · **Needs first:** [[Match Desk]] · **Back to:** [[Start Here]]

## Details

| Target | Value |
|---|---|
| Frame rate | 60 fps on a mid-range Android phone |
| Start to home | under 4 seconds |
| Android download | under 80 MB |

These are our targets, not measurements from the site.

## To-do

- [x] Team chooses the Android test phone and writes its model here and in [[Decisions and Doubts]] (Samsung Galaxy F17 5G, 90 Hz screen)
- [x] Ask Android for the screen's 60 Hz mode while playing. Done 28 Dec 2026 without a plugin: `game/platform/display_rate.gd` uses Godot's AndroidRuntime bridge to set the window's preferred refresh rate to 60 (Android 16 lists one 90 Hz mode with 60 as an alternative rate). Checked on the phone: the display service reports the app asks for 60 and the screen runs at 60 Hz while the game is open. At 90 Hz, 60 fps frames alternated between 11.1 and 22.2 ms, so every other frame had only 11.1 ms; now each has 16.7 ms. At rest: 60 fps, longest frame 17 ms
- [ ] Find the slow frames (work in progress, 26 Dec 2026). What the measurements found:
  - It is not only knockouts: **any flick** gives 25 to 50 ms frames while the pens move and for a while after. With the 3D view switched off, the same moving pens give smooth frames, so the graphics chip is the limit
  - The phone keeps the graphics clock low: it never went above 611 MHz (the chip can do 949) even at 90 % busy, and it moves the clock to keep about 80 % busy. So the "gpu ms" figure barely changes when work is removed; measure **clock x busy** instead (`/sys/kernel/gpu/gpu_clock` and `gpu_busy`, readable by adb)
  - Work at rest, Mobile renderer (million GPU cycles a second): whole scene about 420; 2D only 73; empty 3D view (nothing drawn) 190 to 240, so the Mobile renderer's own full-screen passes cost about 140; room about 90; desk about 25; pen shadows about 0; half 3D resolution saves only 30 to 50; tonemap and environment make no difference
  - Moving pens raise graphics time even with the pens hidden, and 120 physics steps a second instead of 240 gave fewer slow frames (0 to 18 against 33 to 43). Pen contact reports for sound made little difference
  - First try with the Compatibility renderer (`renderer/rendering_method.mobile="gl_compatibility"`): the empty 3D view drops to about 85, but the room costs about 330 instead of 90, so the whole scene was slightly worse (about 510). The picture looked right. Next: find why the room is so costly there (anisotropic filtering on the room textures, overdraw, texture compression), then compare again
  - The probe used is saved outside the repo; it is easy to rebuild: a `_probe()` in `main.gd` that switches parts off every 4 to 5 seconds and logs the graphics time, read together with the clock and busy files
- [x] Decide the renderer: **Mobile stays** (28 Dec 2026). Measured with `tools/phone/probe.sh` (million GPU cycles a second, at rest):

  | | Mobile | Compatibility |
  |---|---|---|
  | whole scene | 355 | 465 |
  | 2D only | 60 | 77 |
  | empty 3D view | 180 | 95 |
  | room | 110 | 355 |
  | room in one flat colour | 35 | 230 |
  | room without anisotropic filtering | same | same |

  Compatibility saves Mobile's own full-screen passes (about 120 less for the empty 3D view), but the room costs three times as much, even in a flat colour, so the cost there is covering the screen (likely drawing the room's pixels several times, as it does not sort solid objects front to back), not the room's shader or its filtering. Mobile is cheaper overall
- [ ] Slow frames in real play (28 Dec 2026). `tools/phone/heat.sh 3` lets the game play itself (`game/debug/auto_play.gd`, a flick every 4 s, Rematch at the end) and counts frames over 25 ms in each 5 s window (about 300 frames):

  | Setting (screen at 60 Hz) | Slow frames per 5 s |
  |---|---|
  | as before (8 worker threads, 240 physics steps) | about 45 (15 %) |
  | 3D at 75 % resolution | worse (about 80 to 90) |
  | 2 worker threads | 15 (5 %) |
  | **1 worker thread** (kept) | **6.5 (2 %), 57.4 fps on average** |
  | 2 worker threads and 120 physics steps | 5 (under 2 %), 58 fps on average, a whole match played |

  An Android system trace (Perfetto, 12 s of play) showed why: the GPU took 17.3 ms a frame on average, and Godot's 8 worker threads (Jolt's physics jobs) woke about 830 times a second each and used about 8 s of CPU in 12 s on the small cores, for two pens. Phone CPU and GPU share one power budget. `threading/worker_pool/max_threads=1` is now set: nearly as good as 120 physics steps with 2 threads, and the pen physics stay as approved
- [ ] 120 physics steps a second (only if still needed after the heat check): the lead must feel it first (Pen Physics was tuned and approved at 240; damping depends on the step rate). If approved, re-run the Pen Physics tests and tune
- [ ] Pens moving on Mobile (28 Dec 2026, `push=1`): 1 to 14 slow frames in each 4 seconds (3 to 6 %); 120 physics steps gave a few fewer (1 and 8 against 6 and 14), not enough alone to change the feel the lead approved at 240
- [x] Download size measured (28 Dec 2026): the debug APK is **48.2 MB**, under the 80 MB target. About 25 MB of it is the engine library (70 MB unpacked); the largest game files are the four baked light maps (2.8 MB each). A release build drops debug code from the engine, so it will be smaller
- [x] Start time measured (28 Dec 2026): **2.8 to 2.95 s** from launch to the first drawn screen ("Not over yet"), six starts of the debug build after a force stop, against the 4 s target. There is no home screen yet; measure again when [[Home Screen]] exists. `tools/phone/start_time.sh` reads the `FIRST_FRAME` log line
- [x] Start time again with the loading and home screens (28 Dec 2026, evening): **4.0 to 4.3 s** to the home screen once the phone has started the game twice; **14.5 s** the very first time after install (every shader is built) and about 7 s the second time. It had grown to 8.5 s on every start: Godot saved the graphics pipeline cache with about 20 KB of spare bytes on this phone (the Mali driver says the cache is bigger than it writes), so every start threw the cache away and rebuilt all pipelines (2.5 s on the room's first frame). Only a clean quit wrote a good file, and Android players rarely quit cleanly. Fixed on our side: the cache is saved in 0.1 MB steps (`rendering_device/pipeline_cache/save_chunk_size_mb`) and `PipelineCacheFix` trims the spare bytes every 5 s and when the game goes to the background; Godot still checks the data's hash, so a wrong trim only means no cache. The loading screen's pen also runs the last stretch 4 times faster once the room has loaded
- [x] Phone tools kept in the repo so they survive restarts: `tools/phone/run.sh` (build, install, screenshot), `probe.sh` (probe phases with clock x busy), `start_time.sh`, `heat.sh` (20 minutes of automatic play with thermal status each minute). The probe is `game/debug/perf_probe.gd`, started only in debug builds when `user://probe.cfg` exists. PERF lines now also count slow frames (over 25 ms)
- [ ] Measure before changing anything
- [ ] Check shadows, clear materials and texture sizes first
- [x] Lower-quality setting for weak phones (29 Dec 2026): a **battery saver** switch in the home menu draws every screen at 30 pictures a second (`App.frame_cap`, `Settings` key `battery_saver`, off at first). The physics keeps its 240 steps a second, so the pens move exactly the same. Chosen over a lower 3D resolution, which made this phone slower (see the slow-frames table), and over turning shadows off, which are already off
- [x] Limit to 30 fps on still menus to save battery. Built 28 Dec 2026: a screen with `is_still()` true gets 30 fps (`App.STILL_FPS`): the "Not over yet" card once it has popped in, the pause menu, and the result sheet 1.5 s after it comes up. Checked on the Galaxy (28 Dec, evening): PERF fps=30 on "Not over yet", 60 again as soon as Carry on opens the desk
- [x] Android's back button, checked on the Galaxy (28 Dec, evening): one press arrived twice, so the ladder went home and at once asked "Leave the game?", and a second press could not close the question. App now takes back requests closer than 0.25 s as one press; on the phone it is ladder, home, the question, closed, one step a press
- [x] The game killed in the middle of a match (force stop, 28 Dec): the home screen still says "continue, score 1 - 0" and "Not over yet" carries on at round 2
- [ ] **Open bug, probably not in the game:** a few times "Not over yet" showed over a plain dark green, then grey, background instead of the classroom (the desk sometimes still showing), for at least 6 s. It came within about a minute of a new install or a cold start, and not once the game had run a few minutes: 4 times in 10 tries, then not at all in 5 tries with extra logging. The camera does not move and there are no errors in the log. Not seen on this machine. **29 Dec:** caught again in a screenshot taken while a finger was aiming, and the classroom came back the moment the finger lifted; nearly every grey screenshot was taken within a few seconds of a touch, and the lead has played whole matches without seeing it. So it is most likely Android's screen capture during the touch speed-up, not what the player sees. Lead: if you ever see the classroom go grey while playing, say so

## Done when

- [x] Vivo V2355 (30 Dec 2026): self-play runs at 37 to 40 fps, about 100 slow frames in each 5 s, graphics time 22 to 25 ms (60 fps needs under 16.7). The phone was hot and charging (skin 42 °C, thermal status 2). Same result with the room before and after the 30 Dec changes. Measure again with the phone cool and not charging before changing anything
- [x] Vivo V2355 measured cool and not charging (1 Jan 2027, Android 16, battery 33 to 34 °C, thermal status 0). **Heat was not the cause:** still 37 to 40 fps, about 106 slow frames in each 5 s, graphics time 22.4 ms, processor about 2 ms. The graphics chip (94 % busy) is the limit, and the cost follows the number of 3D pixels. Graphics time by part, with the probe: everything 22.8 ms; room in one flat colour 15.4; no room 12.0; no desk 18.7; empty 3D view 10.9; no 3D 2.9; 3D at 75 % 16.8, at 50 % 13.0
  - **Fixed with `AutoResolution`** (`game/platform/auto_resolution.gd`): after three 5-second spells in a row under 45 fps, the 3D room is drawn at 70 % (menus and text stay sharp). It is kept and remembered only if play gets at least 5 fps faster, else it goes back to full, because the Galaxy was slower at a lower resolution. On the Vivo: 37 to 38 fps before, **59 to 60 after**, 1 to 8 slow frames in most 5 s spells, 18 around a knockout (52 fps); the next start begins at 70 %. 60 % was a little faster, but thin pens looked jagged
  - Start on the Vivo: 6.7, 4.5 and 4.5 s (target 4 s)
  - **5 minutes of self-play on a hot Vivo** (1 Jan 2027, battery 37 °C, thermal status 2 to 3, not charging, first start after install): 33 fps until the game lowered the resolution, then **57.8 fps on average**, 43 of 49 five-second spells at 56 fps or more, 2.6 % of frames slow, no errors. 5 spells were under 50 fps (28 to 48), mostly when more is drawn at once, as at the end of a round or match. The first start after install took 19 s
  - Left: a check on the Galaxy that it stays at full resolution. The Vivo now has this build, signed with the Windows machine's debug key; its saves were backed up and put back
- [ ] (Speed on the Galaxy accepted for the first release, 31 Dec 2026: Claude's suggestion, taken when the lead said to continue; the Vivo is still to measure cool) All three targets are met on the named phone (28 Dec 2026: download 48.2 MB is met; start 4.0 to 4.3 s to the home screen is at the 4 s line, the first start after install 14.5 s; play averages 58.5 fps with about 2 % of frames slow, close to 60 but not every frame)
  - **31 Dec 2026, Galaxy, debug build with faces and logo,** cool (battery 33.7 °C, thermal status 0) and not charging, battery 20 %: start 5.4, 4.1 and 4.1 s; 5 minutes of self-play, 58 windows of 5 s: **57.4 fps on average, about 4 % of frames slow** (2.7 % on 29 Dec), 47 windows at 56 fps or more, 4 under 50 (lowest 40), slowest frame 68 ms; chip 39.3 to 40.5 °C, thermal status 0 all the time. So 60 fps and the 4 s start are close but **not met**. Suggested: accept for the first release; the next thing to try is 120 physics steps, which the lead must feel first
- [x] No heat warning after 20 minutes of play (29 Dec 2026, 10:32 to 10:52, on the Galaxy from a cool start, with the self-play flicking at full strength: **thermal status 0 for all 20 minutes**, chip 39.6 to 42.4 °C, skin 36.7 to 38.0 °C; 56 to 60 fps in nearly every 5-second window, 2.7 % of frames slow; 7 whole matches. Earlier runs on 28 Dec flicked too weakly or started warm)

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
