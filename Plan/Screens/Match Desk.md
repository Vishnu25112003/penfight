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

## How it was built

`MatchDesk` (`game/match/match_desk.gd`) runs the match on the 3D desk and has no 2D parts. `MatchDeskScreen` (`game/screens/match_desk_screen.gd`) shows it. Who plays comes from a `MatchSetup` in `App.next_match`; until [[Local Players]] and [[Pen Picker]] exist it is two players, "player 1" with First Bench and "player 2" with Needle.

- **Start spots** lie on an oval round the middle of the desk (2.4 units from the middle along the desk), pens lying across, cap to the right. Spot 0 is at the near end. Each player's spot is their Game Rules start position counted from the round-1 opener, so the opener starts nearest the camera; with two players whoever opens a round is always at the near end.
- **A turn:** only the current player's pen can be picked. On release the shot is passed to `MatchRules`, `PenWatch` watches the pens still in, the camera gives a push for each pen that falls, and when every pen has stopped the fallen players go to `MatchRules.pens_stopped`.
- **Between rounds** the chit says what happened ("player 1 knocked player 2 off") and the chalk score changes; after 2.5 s (or a tap) the pens are set out for the next round.
- **First match:** a card says who goes first and how to flick ("Got it"). On the first pull a tip says "wrong spot? take it back" with "skip"; it goes after a pull is taken back, after "skip", or at the end of the first round. Both are remembered in `user://first_time.cfg`.
- **≡** opens a small card ("Back to the desk", "new match") until [[Pause Menu]] builds the real one. A won match shows a card with the winner and "new match" until [[Result Screen]]. The camera button walks round the desk; no aiming while it moves.
- **Layout:** portraits of odd seats on the left and even seats on the right, the buttons under the right column, the chit just under the desk (beside it in landscape), all inside the safe area.

## To-do

- [x] Put room, desk, pens, camera and lights together (`match/match_desk.gd`, `screens/match_desk.tscn`)
- [x] Draw the chalkboard text on the board (with Label3D, not a SubViewport; see [[Decisions and Doubts]])
- [x] Portraits with bright and dim states (an outline in the player's colour until [[Faces]])
- [x] Turn chit and label above the pen
- [x] First-flick card and cancel tip, shown once
- [x] Connect ≡ and camera buttons (≡ opens a small card until [[Pause Menu]] is built) (the camera button calls `DeskCamera.walk_round()`; call `knock()` on a knockout and set `wide` for 3 to 6 players)
- [x] Support 3 to 6 players: more portraits and a wider desk (wide from 4 players)

## Done when

- [x] Two people can finish a full match without help (the lead played a full match on the phone, 26 Dec 2026)
- [x] The desk is never hidden by buttons on a small phone (tested on six screen shapes with 2 and 6 players)
- [x] Side by side with the reference, camera angle and proportions look the same

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (Galaxy F17 5G at 60 fps: turns, a knockout, the next round and the menu)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
