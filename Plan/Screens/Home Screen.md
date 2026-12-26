---
type: screens
stage: Local game
---
# Home Screen

The main menu: a notebook page lying over the classroom.

**Stage:** Local game · **Needs first:** [[Look and Feel]], [[Classroom]], [[Loading Screen]] · **Back to:** [[Start Here]]

## Reference

![[home saved match.jpg]]
![[home phone.jpg]]

## Details

**Layout, top to bottom**
1. Logo, blue line, heading "Pick your fight", one line of help text
2. **Solo card**, taped to the page: title, short line, "0/11 beaten" stamp, prize pen picture, progress line with 11 dots and a trophy, red Start Solo button
3. **Play with people:** Local, Instant, Friend, Tournaments. Each row has an icon, name, short line and a red arrow
4. Get the app, social link, credits, info links

**Wide screens:** solo card on the left, the list on the right. **Phones:** one column, with "scroll for more modes" at the bottom.

**Always visible around the page:** Friend, Instant, community, Sign In and ≡ at the top right. Pen tin and current pen name at the bottom left.

**Behaviour**
- A saved local match changes that row to "Continue", with the score in red.
- The room behind is darkened and cannot be touched.

## To-do

- [ ] Build the page for phone portrait
- [ ] Name the screen `screens/home_screen.tscn`: the [[Result Screen]] link appears by itself once it exists
- [ ] Add the wide layout
- [ ] Solo card reads real progress from Save
- [ ] Local row shows a saved match and its score
- [ ] Hide rows whose feature is not built yet, instead of showing dead buttons
- [ ] Add the page drop-in and small stagger for the rows
- [ ] Leave out "Get the app" inside the app itself
- [ ] Connect every row to its screen

## Done when

- [ ] Matches the reference images at 390 x 844 and 1280 x 800
- [ ] No sideways scrolling, and all text is readable
- [ ] Every visible button goes somewhere
- [ ] Android back button asks before closing the game

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
