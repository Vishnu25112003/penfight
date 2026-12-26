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
- [ ] Ask Android for the screen's 60 Hz mode while playing. The game is capped at 60 fps, but the test phone keeps its screen at 90 Hz, so frames alternate between 1 and 2 refreshes. Godot has no setting for it; it needs `Surface.setFrameRate` from a small Android plugin. Check whether it judders first
- [ ] Find the slow frames around a knockout. Measured 26 Dec 2026 on the test phone: at rest 60 fps with the longest frame 17 ms, but from the shot through the round end many frames take 25 to 40 ms (graphics time 15 to 30 ms instead of 12.5), and some 5-second windows average 32 to 47 fps. It stays the same with the round banner hidden and with reduce motion on, so the Match Moments banners, slow motion and paper planes are not the cause. Suspects: the pen on the floor tiles, the struck-through chalk on the board, the portraits redrawing, sound starting. The PERF line in `adb logcat` now shows `worst_ms`, the longest frame in each 5 seconds
- [ ] Measure before changing anything
- [ ] Check shadows, clear materials and texture sizes first
- [ ] Lower-quality setting for weak phones
- [ ] Limit to 30 fps on still menus to save battery

## Done when

- [ ] All three targets are met on the named phone
- [ ] No heat warning after 20 minutes of play

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
