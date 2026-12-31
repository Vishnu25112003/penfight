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
- [x] Load the classroom and home screen (`main.tscn` with the classroom and desk; the home screen joins as `main.gd` opens the first screen). **Changed 28 Dec:** the load runs on the main thread once the strip is showing. Loading on a background thread (`load_threaded_request`) froze the Galaxy test phone for good on the first frame, every start; the pen now runs to a third, the screen holds still while the room loads (about 0.5 s), then the pen runs to the end
- [x] Connect the pen's position to loading (it never slides back and moves at most 1.6 strip lengths a second, 4 times that once the room has loaded; with the load on the main thread it shows the steps, not a smooth percentage)
- [x] Show a "Try again" button if loading fails ("THE CLASSROOM DOOR IS STUCK.")
- [x] Set the same background colour in Godot's boot splash, so there is no flash (`#38342C`, no splash image). The game is put in the tree under the loading screen, which waits two drawn frames and then fades out in 0.25 s
- [x] Support reduce motion (no drop-in or fade: the strip fades in and the switch is instant)

## Done when

- [ ] The animation stays smooth on a real phone (no: the pen stands still while the classroom loads, because loading in the background froze this phone; the lead decides if that is good enough)
- [x] It moves to Home by itself, with no white flash (filmed on the Galaxy, 31 Dec 2026: icon, about 1.5 s of black while the engine starts, the strip, home at about 4.5 s)
- [x] A forced loading error shows "Try again" (automatic test)

## Close this page

- [x] Checked against the reference image (same layout: one tilted torn strip on a dark background with darker corners, heading and a smaller line; our words, plus our moving pen)
- [ ] Works on a real phone (28 Dec: it shows and moves on to home on the Galaxy after the freeze fix; the "no flash" check by eye is still to do)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
