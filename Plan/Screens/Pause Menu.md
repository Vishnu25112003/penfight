---
type: screens
stage: Local game
---
# Pause Menu

Opened by ≡ during a match.

**Stage:** Local game · **Needs first:** [[Match Desk]] · **Back to:** [[Start Here]]

## Reference

![[pause menu.jpg]]

## Details

**Layout:** white card. "Paused" and "Round 1 · first to 3" at the top. Both portraits with score and small round marks, and "to flick" under the active player.

**Buttons:** red "Back to the desk", then "play this round again", "change players", "sound off" and "leave the desk" in red text. Last line: "The match is kept on this computer."

## How it was built

`PauseMenu` (`game/screens/pause_menu.gd`) is the card; `MatchDeskScreen` opens it from ≡ and does what its buttons ask.

- **Freezing:** a local match pauses the whole game (`SceneTree.paused`), so the physics stops between two steps and carries on from the same state. The screen keeps running; the desk, the aim and the pens stop. Online matches (`MatchSetup.online`) neither freeze nor offer "play this round again".
- **Play this round again:** the match goes back to how it stood when the round began (`MatchDesk.restart_round`): same score and opener, pens on their start spots, the round's flicks dropped. Greyed out between rounds.
- **Keeping the match:** `MatchDesk.build_save()` takes the match as it stood at the start of the current turn (rules, every pen's exact pose, the clock), so leaving mid-shot undoes that shot. It is written to `user://saved_match.json` (`MatchSave`) at the start of every turn, between rounds, when the card opens and when the app loses focus; a won match removes it.
- **Leave the desk** keeps the match and shows "Not over yet" (`screens/saved_match.tscn`): the score, whose flick it is, "Carry on" and "new match". The game opens on that card while a match is kept. It stands in until [[Local Players]] and [[Home Screen]] show it in their place.
- **The app losing focus** (a call, the home button) opens the card and keeps the match.
- **Sound off** mutes the main sound bus (there are no sounds yet; [[Sound]] and [[Save]] will keep the setting).
- **Change players** is left off until [[Local Players]] exists.
- The last line says "this phone" on phones and "this computer" elsewhere.

## To-do

- [x] Build the card with live scores
- [x] Freeze physics while it is open
- [x] Play this round again resets only the round
- [x] Leave saves the match first
- [x] Open it automatically when the app loses focus
- [x] Online matches: hide "play this round again" and do not freeze (tested with the online flag; online play itself comes later)

## Done when

- [x] Pausing while a pen slides, then resuming, gives the same movement (same pose to 0.0001 after 90 physics steps)
- [x] Leaving and carrying on restores the match exactly (rules identical, every pen within 0.00001)

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (pause, leave, carry on, home button, and the app being closed)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
