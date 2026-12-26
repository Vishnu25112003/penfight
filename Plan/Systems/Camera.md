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

- [x] Match the reference image using an overlay (done on [[Classroom]]: desk corners within 0.5 px at 1039 x 914; checked by `test_classroom.gd`)
- [x] Keep the whole desk visible at every screen shape (`room/desk_camera.gd`: taller screens keep the width, wider screens keep the height; touch screens back off until every edge shot reaches 90% power)
- [x] Walk-round with a smooth move (`DeskCamera.walk_round()`, 1.4 s round the desk; a cut with reduce motion). The button itself is connected on [[Match Desk]]. The rest of the room (windows, door, notice board) was built so every side has something to see
- [x] Small push for knockouts (`DeskCamera.knock()`, 0.35 units toward the desk and back in 0.4 s; off with reduce motion)
- [x] Wider view for 4 to 6 players (`wide = true`: the camera backs off 1.43x so the wide desk fills the same width)

## Done when

- [x] Desk edges overlap the reference closely at 1039 x 914
- [x] No screen size cuts off the desk (7 shapes from 9:20 to 21:9, both desks, mouse and touch)

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
