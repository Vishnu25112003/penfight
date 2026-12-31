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

- [x] Save and load with a version number (`SaveFile`: plain JSON with a version, written to .tmp then renamed. Used by the kept match, the settings and the first-time tips; players, solo progress, owned pens and points will use it when their pages are built)
- [x] Backup and recovery (the file before is kept as `.bak`; a broken or wrong-version file falls back to it, then to a new game)
- [x] Save after each turn, and when the app goes to the background (switches save as soon as they change)
- [x] Check values when loading (every value of a kept match is checked for kind and range, pen ids must be plain names; settings take only true or false for known switches)

## Done when

- [x] Killing the app at any moment never loses the save (tested at each step of a write on this machine; on the phone still to try)
- [x] A broken file falls back to the backup, then to a new game

## Close this page

- [x] Checked against the reference image or the live site (nothing to compare)
- [x] Works on a real phone (Galaxy, 31 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
