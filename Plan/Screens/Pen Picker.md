---
type: screens
stage: Local game
---
# Pen Picker

Each player chooses a pen.

**Stage:** Local game · **Needs first:** [[Local Players]], [[Pens]] · **Back to:** [[Start Here]]

## Reference

![[pen picker.jpg]]

## Details

**First card, "Choose your pens":** each player's card with their pen under it and "change". Red button "Start the match".

**Second card, "Player 1, pick a pen":** a grid 3 wide with a pen picture, short name and full name. The chosen pen has a dark outline and a tick.

The site offers 6 pens in local play. Two players may choose the same pen, and coloured bands tell them apart.

## To-do

- [x] Build the overview card
- [x] Name the screen `screens/pen_picker.tscn`: the [[Result Screen]] link appears by itself once it exists
- [x] Build the pen grid from the files in data/pens (six pens; the prize pen joins once it is won)
- [x] Show weight, grip and slide as three small bars (our addition)
- [x] Give each player's pen coloured bands on the desk
- [x] Remember each player's last pen

## Done when

- [x] A new pen file appears in the grid with no code change
- [ ] Two identical pens are easy to tell apart during a match (the bands are in the players' colours, but small, and dark blue on the First Bench is close to its own blue; judge on the phone, and widen the bands in `blender/build_pens.py` if needed)

## Close this page

- [x] Checked against the reference image or the live site
- [ ] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done** (now **review**: phone check and the bands)
