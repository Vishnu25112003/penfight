---
type: screens
stage: Local game
---
# Home Menu

The paper drop-down under ≡.

**Stage:** Local game · **Needs first:** [[Home Screen]], [[Sound]] · **Back to:** [[Start Here]]

## Reference

![[home menu.jpg]]

## Details

**Seen on the site**
- The class ranking
- Feedback, "a problem or an idea"
- **Sound**, with three switches: room (voices, fans, room tone), game sounds (pens, bell, cheers), crowd (what watchers say and throw)

**Add in ours:** reduce motion, vibration, language, and links to privacy and support.

## To-do

- [x] Build the paper panel with rows and switches (torn paper under ≡ at the top right of the home screen; the list scrolls inside the paper on short screens)
- [x] Three sound switches change their audio buses at once (room, game sounds, crowd; our own lines under each)
- [x] Add reduce motion and vibration switches (language waits for a second language; privacy and support links wait for Info Pages)
- [x] Battery saver switch (29 Dec 2026, under MOVING, off at first): every screen at 30 pictures a second; see [[Phone Performance]]
- [x] Save every switch (`autoload/settings.gd`, `user://settings.cfg`; the pause menu's sound switch is kept too)
- [x] Close on outside tap, back button and Escape
- [x] Show Class Ranking only when it is built (feedback, privacy and support the same way)

## Done when

- [x] Switches keep their values after a restart
- [x] Each switch changes only its own sounds

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (Galaxy, 31 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
