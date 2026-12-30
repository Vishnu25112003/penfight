---
type: release
stage: Foundation
---
# Test Plan

How we check the game.

**Stage:** Foundation · **Needs first:** [[Project Structure]] · **Back to:** [[Start Here]]

## Details

Run all automatic tests with one command from the project folder:

```bash
game/tests/run_tests.sh            # import, then every test suite, about 1 minute. Exit 0 = all passed
game/tests/run_tests.sh --stress   # also the 1,000-shot physics test, about 1 minute more
```

It fails on any failed check and on any script error in the log, because Godot can print a script error and still exit 0. Set `GODOT` to use another Godot binary. The same two steps by hand:

```bash
godot --headless --path game --import
godot --headless --path game --fixed-fps 240 --script res://tests/test_runner.gd   # exit 0 = all passed
```

**Lines in the log that are fine:** `ERROR: App: no screen at res://screens/no_such_screen.tscn` (a test asks for a missing screen on purpose) and, sometimes, `WARNING: Jolt Physics job system exceeded the maximum number of jobs` (Jolt waits and carries on; results are unchanged).

**Where the tests are:** `game/tests/test_runner.gd` runs its own checks and then every `test_*` function in every file in `game/tests/suites/`. A new suite needs no registration: put a file there, give it `var t` and functions named `test_...` that call `t.check()` and end with `return true`. Tools that print numbers but test nothing are in `game/tests/tools/`.

**By hand, on a real phone, before every release**

Use the test phone ([[Decisions and Doubts]]) with a debug build. Write the result of each check in [[Record]]. These checks need the finished local game, so they start once [[Match Desk]] and the menus exist.

## To-do

- [x] Automatic tests for rules, saving, turn order and tables (rules and turn order in `test_game_rules.gd` and `test_match_rules.gd`; saving in `test_save.gd`, including a save killed at any moment; tables in `test_result_screen.gd`, checked against a recorded match)
- [x] Automatic 1,000-shot physics test (`run_tests.sh --stress`: 0 pens through pens or the desk, longest rest 4.09 s, 26 Dec 2026)
- [x] Full local match with 2, 3 and 6 players (29 Dec 2026, automatic: `test_full_match.gd` plays whole matches on the real match desk with real physics, each turn a firm flick at the nearest pen with a little aiming error. 2 players: 32 flicks, 5 rounds; 3 players: 59 flicks; 6 players on the wide desk: 285 flicks. Each ends on the result sheet with one winner who has the most rounds. Still worth playing by hand with real people)
- [ ] Phone call, screen lock and app switch during a shot (29 Dec 2026, app switch checked on the Galaxy: Home pressed 4 times while the self-play was flicking; the game came back in the same process with no errors, paused itself with "The match is kept on this phone", and the match carried on. 30 Dec 2026, tried by the lead on the Vivo while the log was watched: two screen locks, about 2 and 11 seconds, and one answered phone call; same process throughout, no script errors, the saved match unchanged after each lock, and the match carried on through the call. Still open: whether a pen was moving at those moments, and whether the lead pressed "play this round again" after the long lock, when the round went back to 0 flicks)
- [x] Small phone, large phone, tablet, portrait and landscape (29 Dec 2026, automatic: `test_screen_sizes.gd` opens every menu screen at 720 x 1280, 1440 x 3200, a tablet both ways and a phone on its side; nothing visible lies off the screen and something always has the keyboard focus. It found two bugs, both fixed: long pages were 8 px wider than the screen, and links could not take the keyboard or gamepad focus)
- [x] Reduce motion on, sound off (29 Dec 2026: a whole 2-player match with both, in `test_full_match.gd`)
- [ ] Five new players try it without help. Write down where they get stuck

## Done when

- [x] All automatic tests pass (535 checks and 1,000 shots, 26 Dec 2026)
- [x] No open bug stops a match from finishing (29 Dec 2026: the full-match tests finish at 2, 3 and 6 players; the one open bug, a grey picture, is in screenshots only and does not stop play)

## Close this page

- [x] Checked against the reference image or the live site (nothing to compare: this page is about our own checks)
- [ ] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
