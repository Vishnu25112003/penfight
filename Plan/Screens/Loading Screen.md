---
type: screens
stage: Local game
---
# Loading Screen

The first thing a player sees while the classroom loads.

**Stage:** Local game · **Needs first:** [[Look and Feel]], [[Project Structure]] · **Back to:** [[Start Here]]

## Reference

![[loading.jpg]]

## Details

**Seen on the site**
- Dark brown-grey background with darker corners.
- One wide torn paper strip in the centre, tilted about 1 degree.
- Heading "Finding your seat." and a smaller line, "Your pens will be here in a moment."
- It changes to the home screen as soon as loading ends.

**Our version**
- Same layout, with our own words.
- Loading animation: the strip drops in, then a pen slides slowly along it as the progress bar.
- Load the classroom in the background with `ResourceLoader.load_threaded_request`, so the animation never freezes.

## To-do

- [x] Build the background and paper strip from shared parts (`NotebookPage` strip tilted 1 degree, radial dark brown-grey background; our words: "THE BELL IS ABOUT TO RING." / "Getting the desk ready for you.")
- [x] Add the drop-in and the moving pen (the Needle pen's menu picture slides along under the strip)
- [x] Load the classroom and home screen in the background (`main.tscn` with the classroom and desk, by `ResourceLoader.load_threaded_request`; the home screen joins when [[Home Screen]] exists, as `main.gd` opens the first screen)
- [x] Connect the pen's position to real loading progress (it never slides back and moves at most 1.6 strip lengths a second)
- [x] Show a "Try again" button if loading fails ("THE CLASSROOM DOOR IS STUCK.")
- [x] Set the same background colour in Godot's boot splash, so there is no flash (`#38342C`, no splash image). The game is put in the tree under the loading screen, which waits two drawn frames and then fades out in 0.25 s
- [x] Support reduce motion (no drop-in or fade: the strip fades in and the switch is instant)

## Done when

- [ ] The animation stays smooth on a real phone
- [ ] It moves to Home by itself, with no white or black flash (on this machine yes, recorded frame by frame; check on the phone, including Android's own start-up splash)
- [x] A forced loading error shows "Try again" (automatic test)

## Close this page

- [x] Checked against the reference image (same layout: one tilted torn strip on a dark background with darker corners, heading and a smaller line; our words, plus our moving pen)
- [ ] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
