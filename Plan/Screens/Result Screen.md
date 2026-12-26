---
type: screens
stage: Local game
---
# Result Screen

Shown after a match.

**Stage:** Local game · **Needs first:** [[Match Moments]] · **Back to:** [[Start Here]]

## Reference

![[result.jpg]]

## Details

**Layout**
- Huge "PLAYER 2" with "WON 3-2" over the desk
- Torn paper sheet from the bottom
- Left: a badge and one line, for example "Came from behind"
- Right: table of players and rounds, then one small square per round in the winner's colour, with its flick count
- Links: change pens, change players, leave the desk
- Buttons: Match Review and red Rematch

**Badges to build:** came from behind, clean sweep, last-round win, quick finish.

## To-do

- [x] Winner title and paper sheet (the title is the match-won moment from [[Match Moments]], in the winner's colour; it shrinks to fit above the sheet)
- [x] Rounds table and round squares (a replayed round shows as a grey square)
- [x] Pick one badge from match data (came from behind, last-round win, clean sweep, quick finish, and "steady hand" when none fits)
- [x] Rematch keeps players and pens, and changes who starts (the next player along opens round 1)
- [ ] Connect all links (each link and Match Review show by themselves once their screen exists: `pen_picker`, `local_players`, `home_screen`, `match_review`)
- [x] Layout for 3 to 6 players (and a compact sheet with the buttons under the badge on short wide screens)

## Done when

- [x] The recorded 3-2 match (20, 13, 7, 10, 27 flicks) shows the same facts as the reference image (test: came from behind, player 2 3, player 1 2, the five squares and flicks)
- [x] Rematch starts in one tap

## How it was built

- `game/screens/result_sheet.gd` (ResultSheet): torn paper drawn with `TornPaper`, badge with a drawn icon, table with small portraits, `RoundSquare`s, links, Match Review and Rematch. `pick_badge()` is a static function, so tests feed it any history.
- The match desk screen shows it when the match-won moment ends (2 s or a tap); `rematch_setup()` makes the next MatchSetup. `App.has_screen()` hides links to pages not built yet.
- Anton is now a distance-field font (sharp when the banners grow, tilt and shrink); the banner letters and the board's chalk digits are made when the match screen opens, which took the first round end from 33-52 ms to 9 ms on the phone.

## Close this page

- [x] Checked against the reference image or the live site
- [ ] Works on a real phone (a match played by swipes on the phone ended on the sheet, "QUICK FINISH", and Rematch started a new match with the other player opening; the lead to play one)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
