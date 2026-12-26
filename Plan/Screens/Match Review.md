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
- [ ] Build both tables
- [ ] Name the screen `screens/match_review.tscn`: the [[Result Screen]] Match Review button appears by itself once it exists
- [ ] Cut long text neatly, and show the full text on tap

## Done when

- [ ] Totals always equal the sum of the rounds
- [ ] Readable on a 390-wide phone

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
