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

- [ ] Build the background and paper strip from shared parts
- [ ] Add the drop-in and the moving pen
- [ ] Load the classroom and home screen in the background
- [ ] Connect the pen's position to real loading progress
- [ ] Show a "Try again" button if loading fails
- [ ] Set the same background colour in Godot's boot splash, so there is no flash
- [ ] Support reduce motion

## Done when

- [ ] The animation stays smooth on a real phone
- [ ] It moves to Home by itself, with no white or black flash
- [ ] A forced loading error shows "Try again"

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
