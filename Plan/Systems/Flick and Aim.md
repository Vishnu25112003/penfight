---
type: systems
stage: Foundation
---
# Flick and Aim

Touch your pen, pull back, release.

**Stage:** Foundation · **Needs first:** [[Project Structure]], [[Pen Physics]] · **Back to:** [[Start Here]]

## Reference

![[aiming.jpg]]

## Details

**Behaviour**
1. Touch must start on or near your own pen. Allow a generous area around it.
2. Pull away. The shot goes the opposite way.
3. A dashed line shows the pull. Longer pull, harder shot, up to a limit.
4. Sliding back to the pen and letting go cancels.
5. One finger only. Ignore touches while pens move.

**Where you touch matters:** touching near one end pushes there, so the pen turns.

**Seen while playing in the browser:** on a 914-high screen, a 117-pixel pull moved the standard pen only about 33 pixels. That is a pull of 0.8 pen lengths for a slide of about a quarter of a pen length. So full power needs a much longer pull.

## How it was built

`game/match/flick_aim.gd` (class `FlickAim`) is a Node2D placed above the 3D view. Give it the camera, the pens and, in a match, `active_pen`, the pen of the player whose turn it is. The physics lab uses it already.

- **Picking:** a touch within **110 px** (in the 1080-wide layout, about 1 cm) of a pen picks it. The push point is the nearest spot on the pen's axis, so touching near one end turns the pen.
- **Pull:** measured on the desk under the finger, so it matches what the player sees. **Full power is a pull of 3 units (2 pen lengths)**, and pulling further adds nothing. Power = (pull / 3)². A pull of 0.8 pen lengths gives 16% power, the same as before, so the standard pen still slides 0.41 (see [[Pen Physics]]).
- **Line:** a white dashed line from the touch point, like the reference image. At full power it turns a warm white, gets thicker and stops growing.
- **Cancel:** with less than 0.3 units of pull, the line fades and a faint ring shows the cancel zone. Letting go there cancels.
- **Input:** one finger only. Other touches are ignored until it lifts. Touches are ignored while `enabled` is off (pens moving). A real mouse works. The mouse events Godot makes up from touches are ignored, so one touch is never counted twice.
- **Vibration:** a light tick at 20, 40, 60, 80 and 100% power, a little stronger each time. Turn it off with `vibration = false` (for the Home Menu switch).
- **Signals:** `aim_started`, `aim_changed(pull, power, cancelling)`, `aim_cancelled`, `flicked(pen, point, direction, pull)`. With `auto_apply` on (the default) it pushes the pen itself. Turn it off to push from the match code after `MatchRules.flick()`.

**Tests:** `game/tests/suites/test_flick_aim.gd` (40 checks) covers desk points, picking, push point, direction, power limit, cancel, one finger, mouse, disabled, vibration, three identical pulls ending in the same place, and the reach check.

## Edge pens and the match camera

The finger must stay on the screen, so how far an edge pen can be pulled depends on how much of the screen the desk fills. `FlickAim.reach_report(camera, screen_size)` finds the weakest shot an edge pen can make in any direction. With the lab's view angle on a 9:16 phone:

| Desk width on screen | Weakest edge shot |
|---|---|
| 71% (the physics lab) | 12% power |
| 61% | 30% |
| 54% | 56% |
| 48% | 90% |
| 43% | 100% |

The side edges are the problem: pulling sideways runs off the screen. Tablets and landscape are fine (100% with the desk at 46% of the width or less). Phones taller than 9:16 need the camera to keep the **width** fixed, not the height. The [[Camera]] page must choose the framing and run this check. See [[Decisions and Doubts]].

**Camera note:** with physics interpolation on, a camera moved by code only updates on the next frame. A camera moved by code should turn interpolation off or call `reset_physics_interpolation()`.

## To-do

- [x] Turn the finger position into a point on the desk
- [x] Pick the pen with a larger touch area
- [x] Pull line and power limit
- [x] Cancel zone with clear feedback
- [x] Apply the push at the touched point
- [x] Light vibration as power rises (five ticks on the way to full power. It did nothing on the phone until the exports asked for the vibration permission, 29 Dec 2026; then Android's vibration log showed the game's buzzes while aiming on the Galaxy)
- [x] Mouse support for testing

## Done when

- [ ] A first-time player makes a sensible shot within three tries (moved to [[Android Release]], 31 Dec 2026: the lead closed this page without it; not tried with real people. Pretend beginners in `beginner_shots.gd`, from the 2-player start, random pen and random spot on it: with any pull from nothing to full and 20 degrees of aiming error, 54 of 315 moved the rival's pen within three tries; with nearly full pulls (2.5 to 3.0 of 3.0) 131 of 210 did. Aimed perfectly, a pull of 2.0 never reached the rival's pen and a full pull did in 65 of 70 first tries. So strength, not aim, is what a beginner is most likely to get wrong. A hint to pull all the way back on the first-flick card is an idea for the lead)
- [x] The same pull always gives the same shot
- [x] Edge pens can still be aimed on a small phone (the match camera backs off until every edge shot reaches 90% power; `test_camera.gd` checks it at each screen shape, 30 Dec 2026)

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (Galaxy F17: the lead approved the feel on 26 Dec and played Lata on 28 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done** (31 Dec 2026, closed by the lead)
