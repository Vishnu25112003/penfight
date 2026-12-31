---
type: screens
stage: Solo game
---
# Pen Box

The orange tin that holds the player's pens.

**Stage:** Solo game · **Needs first:** [[Save]], [[Pens]], [[Pen Box Model]] · **Back to:** [[Start Here]]

## Reference

![[pen box.jpg]]

## Details

**Layout**
- Open tin: logo inside the lid, black foam tray with one slot per pen.
- Owned pens are bright. Others are dark shapes.
- Beside it: Share, Ranking and Community tabs, and a paper card with the pen's picture, name and status, such as "The reserve. Never at stake".
- Buttons: "This is your pen" and "Shut the box".

**Opening:** tap the small tin at the bottom left. The lid swings open. On the site it opens only from the desk, not while the home page is up. **Ours should open from both.**

## To-do

- [x] Tin opening and closing animation (the lid swings open as the screen opens and shuts before it leaves; the tin sound plays)
- [x] Slots filled from Save (`PenCollection`, `user://pens.json` through SaveFile: pens in the box and the chosen pen. A new player has the First Bench)
- [x] Tap a pen to see its card, tap again to choose it (the pen lifts out of its slot; "This is your pen" does the same; up and down keys move between pens)
- [x] Locked pens say how to win them ("Beat Lunchbox Lata to win it.", "Win the championship to earn it.")
- [x] Phone layout with the card under the tin (beside it on wide screens; a smaller card on short screens)
- [x] Open from home and from the empty desk (the small closed tin in the bottom left corner of the home screen and of the Solo Entry sheet; shutting the box goes back to where it was opened)

## Done when

- [x] Choosing a pen changes it in the next match (player 1's pen in a new local match now; solo matches will use it from [[Solo Championship]])
- [ ] A long list of pens scrolls smoothly (all 7 pens fit the tin's 7 slots, so nothing scrolls yet. Suggested: a second tray when there are more pens; see [[Decisions and Doubts]])

![[pen box screen ours.png]]

## Close this page

- [x] Checked against the reference image or the live site (same layout: open tin, dark shapes for pens not won, paper card with the pen, name and status, "This is your pen" and "Shut the box". The tabs show once their screens exist)
- [x] Works on a real phone (Galaxy, 31 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
