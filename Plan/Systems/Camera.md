---
type: systems
stage: Local game
---
# Camera

A fixed view that sells the 2.5D look.

**Stage:** Local game · **Needs first:** [[Classroom]], [[Desk]] · **Back to:** [[Start Here]]

## Reference

![[empty desk.jpg]]

## Details

**Seen:** camera high behind the near end, looking down at the desk with the chalkboard in view. The desk narrows with distance. A button walks around the desk to change ends.

Start with a field of view of 40 degrees, about 50 degrees down, then adjust until it overlaps the reference image.

## Must fit Flick and Aim

Edge pens must still be aimable: the finger has to stay on screen while pulling up to 3 units. Run `FlickAim.reach_report(camera, screen_size)` for 9:16, 9:19.5, 3:4 and 16:9 screens. On a 9:16 phone, 90% power everywhere needs the desk at about **48% of the screen width** or less. On taller phones, keep the width fixed (Camera3D `keep_aspect = KEEP_WIDTH`) in portrait. Numbers are on [[Flick and Aim]]. Turn off physics interpolation for a camera moved by code, or call `reset_physics_interpolation()` after moving it.

## To-do

- [ ] Match the reference image using an overlay
- [ ] Keep the whole desk visible at every screen shape
- [ ] Walk-round button with a smooth move
- [ ] Small push for knockouts
- [ ] Wider view for 4 to 6 players

## Done when

- [ ] Desk edges overlap the reference closely at 1039 x 914
- [ ] No screen size cuts off the desk

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
