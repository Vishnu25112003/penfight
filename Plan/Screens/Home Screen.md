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

- [x] Build the page for phone portrait (our words: "PEN FIGHTERS", "READY TO FLICK?", "Bring your friends to the desk.", "PLAY TOGETHER"; the site's words are not used)
- [x] Name the screen `screens/home_screen.tscn`: the [[Result Screen]] link appears by itself once it exists
- [x] Add the wide layout (from 1,250 px wide the page is wider; where the page has room (about 1,900 px screens) it grows to 1,500 px with the solo card on the left and the list on the right; otherwise the card sits above the list and "scroll for more" shows. Short screens get a smaller card so Start solo shows without scrolling)
- [x] Solo card reads real progress from Save ("PLAY SOLO", the prize pen, "3 OF 11 BEATEN" or "CHAMPION", 11 dots filled as rivals fall, a trophy, red "Start solo"; from `SoloProgress`)
- [x] Local row shows a saved match and its score ("continue →", "2-player match kept" in red, "score 1 - 0"; it opens the "Not over yet" card with Carry on and new match)
- [x] Hide rows whose feature is not built yet, instead of showing dead buttons (Instant, Friend and Tournaments are written in and show once their screens exist; the solo card, top buttons, pen tin and footer links wait for their pages)
- [x] Add the page drop-in and small stagger for the rows (none with reduce motion)
- [x] Leave out "Get the app" inside the app itself
- [x] Connect every row to its screen (Local: the kept match, the player list once [[Local Players]] exists, or a new two-player match)

## Done when

- [x] Matches the reference images at 390 x 844 and 1280 x 800 (compared side by side, 31 Dec 2026: same layout in our own words; rows for later stages are hidden)
- [x] No sideways scrolling, and all text is readable (automatic test on six screen shapes)
- [x] Every visible button goes somewhere
- [x] Android back button asks before closing the game ("Leave the game?" with Stay focused; back again closes the question. On the desk back opens or closes the pause menu; elsewhere it goes home)

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
