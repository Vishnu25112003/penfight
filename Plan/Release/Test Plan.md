---
type: release
stage: Foundation
---
# Test Plan

How we check the game.

**Stage:** Foundation · **Needs first:** [[Project Structure]] · **Back to:** [[Start Here]]

## Details

Run all automatic tests:

```bash
godot --headless --path game --import
godot --headless --path game --fixed-fps 240 --script res://tests/test_runner.gd   # exit 0 = all passed
```

**By hand, on a real phone, before every release**

## To-do

- [ ] Automatic tests for rules, saving, turn order and tables
- [ ] Automatic 1,000-shot physics test
- [ ] Full local match with 2, 3 and 6 players
- [ ] Phone call, screen lock and app switch during a shot
- [ ] Small phone, large phone, tablet, portrait and landscape
- [ ] Reduce motion on, sound off
- [ ] Five new players try it without help. Write down where they get stuck

## Done when

- [ ] All automatic tests pass
- [ ] No open bug stops a match from finishing

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
