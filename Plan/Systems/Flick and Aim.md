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

## To-do

- [ ] Turn the finger position into a point on the desk
- [ ] Pick the pen with a larger touch area
- [ ] Pull line and power limit
- [ ] Cancel zone with clear feedback
- [ ] Apply the push at the touched point
- [ ] Light vibration as power rises
- [ ] Mouse support for testing

## Done when

- [ ] A first-time player makes a sensible shot within three tries
- [ ] The same pull always gives the same shot
- [ ] Edge pens can still be aimed on a small phone

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
