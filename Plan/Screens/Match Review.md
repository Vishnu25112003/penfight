---
type: screens
stage: Local game
---
# Match Review

Details of the finished match.

**Stage:** Local game · **Needs first:** [[Result Screen]] · **Back to:** [[Start Here]]

## Reference

![[match review.jpg]]

## Details

**Layout:** same paper sheet. Heading with total rounds and flicks.
- **Left table:** knocked off, went off, flicks for each player
- **Right list:** round number, winner, flicks, time, what happened

"Went off" counts a player's own falls. Buttons: Back and Rematch.

## To-do

- [x] Record flicks, time and reason for each round in match rules (done on [[Turn and Round Flow]]: `MatchRules.history` and `describe()`)
- [x] Build both tables (left: knocked off, went off, flicks per player; right: round, who took it, flicks, time, what happened. Replayed rounds say "replayed")
- [x] Name the screen `screens/match_review.tscn`: the [[Result Screen]] Match Review button appears by itself once it exists (it opens over the same desk in place of the result sheet; Back, Android back and Escape bring the sheet back; Rematch and the links work as on the sheet)
- [x] Cut long text neatly, and show the full text on tap (long names too)

## Done when

- [x] Totals always equal the sum of the rounds (tested with 2, 3 and 6 players)
- [x] Readable on a 390-wide phone (tested on five screen shapes with 2 and 6 players)

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (Galaxy, 31 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
