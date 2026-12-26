---
type: screens
stage: Local game
---
# Match Desk

The game itself.

**Stage:** Local game · **Needs first:** [[Flick and Aim]], [[Pen Physics]], [[Turn and Round Flow]], [[Camera]], [[Classroom]], [[Desk]], [[Pens]] · **Back to:** [[Start Here]]

## Reference

![[aiming.jpg]]
![[empty desk.jpg]]

## Details

**On screen**
- Desk in the centre, long side running away from the player.
- **Chalkboard** at the back: names, big chalk score and one line, such as "first to 3" or "player 1 needs one more".
- Player portraits in the top corners. The active one is bright, the others are dim.
- Right side: ≡ and a camera button.
- **Chit** at the bottom: whose turn, their pen, and "they open" on the first flick.
- A label above the active pen: "player 2's flick".

**First match only:** a card says who goes first and how to flick, with "Got it". A small tip, "wrong spot? take it back", explains how to cancel, with "skip".

**Aiming:** a dashed line runs from the pen to the finger.

## To-do

- [ ] Put room, desk, pens, camera and lights together
- [ ] Draw the chalkboard text with a SubViewport on the board
- [ ] Portraits with bright and dim states
- [ ] Turn chit and label above the pen
- [ ] First-flick card and cancel tip, shown once
- [ ] Connect ≡ and camera buttons (the camera button calls `DeskCamera.walk_round()`; call `knock()` on a knockout and set `wide` for 3 to 6 players)
- [ ] Support 3 to 6 players: more portraits and a wider desk

## Done when

- [ ] Two people can finish a full match without help
- [ ] The desk is never hidden by buttons on a small phone
- [ ] Side by side with the reference, camera angle and proportions look the same

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
