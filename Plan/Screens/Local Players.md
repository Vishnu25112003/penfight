---
type: screens
stage: Local game
---
# Local Players

"Who's playing?" Set up 2 to 6 people on one device.

**Stage:** Local game · **Needs first:** [[Home Screen]], [[Player Card]] · **Back to:** [[Start Here]]

## Reference

![[local players.jpg]]

## Details

**Layout:** white card over the dark desk. Top line "Local multiplayer" and "2 players · first to 3". Player cards in a row: black for Player 1, red for Player 2, then a dashed "Add player" card.

**Buttons:** red "Choose your pens", small links "new players" and "back".

**If a match is saved,** show "Not over yet" first: score, whose flick it is, "Carry on", "new match" and "back".

## To-do

- [ ] Build the card with 2 players by default
- [ ] Name the screen `screens/local_players.tscn`: the [[Result Screen]] link appears by itself once it exists
- [ ] Add and remove players, up to 6
- [ ] Change the top line for the player count, using Game Rules
- [ ] Pick six player colours that also differ for colour-blind players
- [ ] Build the "Not over yet" card (a stand-in exists: `screens/saved_match.tscn`, from [[Pause Menu]]; add "back")
- [ ] Put "change players" back on the pause card
- [ ] Remember the last group

## Done when

- [ ] 2, 3 and 6 players all fit on a small phone
- [ ] "Carry on" returns to the same score, turn and pen positions

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
