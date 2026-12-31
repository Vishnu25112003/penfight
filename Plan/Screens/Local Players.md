---
type: screens
stage: Local game
---
# Local Players

"Who's playing?" Set up 2 to 6 people on one device.

**Stage:** Local game · **Needs first:** [[Home Screen]], [[Player Card]] · **Back to:** [[Start Here]]

## Reference

![[local players.jpg]]

Ours (31 Dec 2026):

![[local players ours.png]]

## Details

**Layout:** white card over the dark desk. Top line "Local multiplayer" and "2 players · first to 3". Player cards in a row: black for Player 1, red for Player 2, then a dashed "Add player" card.

**Buttons:** red "Choose your pens", small links "new players" and "back".

**If a match is saved,** show "Not over yet" first: score, whose flick it is, "Carry on", "new match" and "back".

## To-do

- [x] Build the card with 2 players by default
- [x] Name the screen `screens/local_players.tscn`: the [[Result Screen]] link appears by itself once it exists
- [x] Add and remove players, up to 6 ("take them off" is on the player's own card while more than two play)
- [x] Change the top line for the player count, using Game Rules
- [x] Pick six player colours that also differ for colour-blind players (night ink, red, teal, blue, dark brown, purple. Before, red and green, and red and brown, looked nearly the same to some players: a distance of 6 to 7; the closest pair is now 23. `test_local_players.gd` checks every pair for three kinds of colour blindness)
- [x] Build the "Not over yet" card ("back" added; "new match" asks who is playing, and the kept match goes only when a new one starts. Earlier: a stand-in exists: `screens/saved_match.tscn`, from [[Pause Menu]]; add "back")
- [x] Put "change players" back on the pause card
- [x] Remember the last group (`user://local_group.json`)

## Done when

- [x] 2, 3 and 6 players all fit on a small phone
- [x] "Carry on" returns to the same score, turn and pen positions

## Close this page

- [x] Checked against the reference image or the live site
- [ ] Works on a real phone (installed on the Galaxy, 31 Dec 2026; the lead tries it)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done** (now **review**: phone check, and "Choose your pens" once [[Pen Picker]] exists)
