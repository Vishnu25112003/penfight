---
type: screens
stage: Solo game
---
# Solo Entry

The entry sheet for the class championship.

**Stage:** Solo game · **Needs first:** [[Home Screen]], [[Save]] · **Back to:** [[Start Here]]

## Reference

![[solo entry.jpg]]

## Details

**Layout:** narrow notebook page. Prize pen, heading, "11 kids between you and it", a line about points, name field, outlined "Deal me in" button, and "Played before? Sign in".

The site shows names publicly and lets the player change theirs once.

## To-do

- [x] Build the page (`screens/solo_entry.tscn`: a narrow sheet over the darkened room with the prize pen, the Triangle Crown, who stands in the way, how points work, the name line and an outlined "I'M IN". Our words: "BEAT THE CLASS", "ELEVEN CLASSMATES. ONE PRIZE.", "THE PRIZE PEN". The small tin in the corner opens the Pen Box. Short screens get a tighter sheet so the name and button show without scrolling)
- [x] Name field with length and bad-word checks (`NameCheck`: 2 to 16 characters; letters of any script, numbers, spaces and . _ -; at least one letter; no links; rude words in English and Indian languages written in English letters, caught through dots, spaces, repeats and number swaps. The sheet says what is wrong in red)
- [x] Say clearly if a name will be public ("Your name stays on this phone. Nobody else sees it." Online names come with [[Sign In]] and [[Backend]])
- [x] Skip this page when the player already has a name (`PlayerProfile`, `user://profile.json`)
- [x] Show sign in only when Sign In is built (the link is written in and shows once `sign_in` exists)

## Done when

- [x] A new player reaches the first rival in under three taps after typing a name (Start solo, type, I'M IN: the match against Lunchbox Lata starts. The return key also works. Once [[Solo Championship]] has the ladder page, I'M IN goes there instead)
- [x] Works fully offline

![[solo entry ours.png]]

## Close this page

- [x] Checked against the reference image or the live site (same order: prize pen, its name, how many stand in the way, points, name line, outlined button, sign in when built; our words; home screen card and sheet side by side above)
- [x] Works on a real phone (28 Dec: the lead typed a name and played solo against Lata on the Galaxy: "works fine")
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
