---
type: systems
stage: Local game
---
# Save

Keep progress on the device.

**Stage:** Local game · **Needs first:** [[Project Structure]] · **Back to:** [[Start Here]]

## Details

**Save:** settings, players and faces, unfinished local match, solo progress, owned pens, points.

Write to a temporary file, then rename it, and keep one backup. Include a version number for later changes. Never load saves as Godot resources, because those can run code. Use JSON.

## To-do

- [ ] Save and load with a version number (the unfinished match is already kept in `user://saved_match.json` by `MatchSave`, written then renamed, with a version; fold it in)
- [ ] Backup and recovery
- [ ] Save after each turn, and when the app goes to the background
- [ ] Check values when loading

## Done when

- [ ] Killing the app at any moment never loses the save
- [ ] A broken file falls back to the backup, then to a new game

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
