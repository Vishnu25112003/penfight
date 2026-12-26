---
type: screens
stage: Local game
---
# Match Moments

Big moments during a match.

**Stage:** Local game · **Needs first:** [[Match Desk]], [[Sound]] · **Back to:** [[Start Here]]

## Reference

![[match point.jpg]]

## Details

| Moment | What happens |
|---|---|
| Knockout | seen on the live site, 26 Dec 2026 (local match, two players): the pen goes over the edge with no clear slow motion or camera move; the fallen player's portrait gets a red "OUT" stamp; on the board the loser's name and score go faint and the score is struck through in chalk; a large tilted score in the players' colours ("1 - 0", navy and red, white edge) comes onto the desk, the old score showing first and the new number landing on it, with "PLAYER 1 TAKES IT" under it, for about 2 to 3 seconds |
| Round won | chalk score changes, "player 1 knocked player 2 off" |
| Match point | large tilted "MATCH POINT" with the player's name, slams in and leaves |
| Match won | winner's pen floats up large, score is circled in chalk and the loser's is crossed out. Seen on the live site: the portraits and buttons go, paper planes fly across, the board line reads "player 1 takes the match", "PLAYER 1 / WON 3-0" over the desk, then the result sheet slides up |

**Our knockout:** slow time briefly as the pen passes the edge, a small camera push, the pen clatters on the floor, then the crowd reacts.

## To-do

- [x] Check the knockout on the live site and write what you see here
- [x] Knockout slow motion, camera push and sound (0.3 speed for 0.45 s; the push and the floor clatter and crowd were already there), and the OUT stamp
- [x] Chalk score change (the round's score on the desk; on the board the loser is struck through)
- [x] Match point banner
- [x] Winner's pen lift and chalk circle, paper planes, "PLAYER 1 / WON 3-0"
- [x] Tap to skip any moment

## Done when

- [x] No moment blocks play for more than 2 seconds (round score 1.9 s, match point 1.4 s and does not stop aiming, match won 2.0 s; the wait between rounds is now 2.0 s)
- [x] Reduce motion removes slow motion, shake and slam (also the tilt and the paper planes; things fade instead)

## How it was built

- `game/screens/match_moments.gd` (MatchMoments): a see-through layer over the desk on the match desk screen. `knockout()` sets `Engine.time_scale`, timed in real seconds; `round_won()`, `match_point()` and `match_won()` build the banners from labels in Anton with outlines and a shadow, tilted with `Motion.tilt` and landed with `Motion.stamp`. The winner's pen is frozen and moved to a point in front of the camera over the desk's far end. Paper planes are drawn shapes, not pictures. `skip()` ends any moment.
- `Portrait.out` draws the OUT stamp. `Chalkboard.show_match()` takes the players to strike through and the winner to circle. `MatchDesk.match_point_players()`; the board line for a won match is now "player 1 takes the match".
- The win card (until [[Result Screen]]) now comes after the match-won moment.

## Close this page

- [x] Checked against the reference image or the live site
- [ ] Works on a real phone (a knockout and the round score shown on the phone at 60 fps; the lead to play a full match)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
