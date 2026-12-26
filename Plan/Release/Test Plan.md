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

- [ ] Automatic tests for rules, saving, turn order and tables (rules and turn order done in `test_game_rules.gd` and `test_match_rules.gd`; saving comes with [[Save]], tables with [[Result Screen]])
- [x] Automatic 1,000-shot physics test (`run_tests.sh --stress`: 0 pens through pens or the desk, longest rest 4.09 s, 26 Dec 2026)
- [ ] Full local match with 2, 3 and 6 players
- [ ] Phone call, screen lock and app switch during a shot
- [ ] Small phone, large phone, tablet, portrait and landscape
- [ ] Reduce motion on, sound off
- [ ] Five new players try it without help. Write down where they get stuck

## Done when

- [x] All automatic tests pass (535 checks and 1,000 shots, 26 Dec 2026)
- [ ] No open bug stops a match from finishing

## Close this page

- [x] Checked against the reference image or the live site (nothing to compare: this page is about our own checks)
- [ ] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
