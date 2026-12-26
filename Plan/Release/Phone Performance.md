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
