---
type: systems
stage: Online
---
# Online Play

Keep every device showing the same match.

**Stage:** Online · **Needs first:** [[Turn and Round Flow]], [[Pen Physics]], [[Backend]] · **Back to:** [[Start Here]]

## Details

**Main rule:** phones do not all calculate the same physics, so do not trust each one.

1. The active player sends only the shot: touch point, direction, power.
2. A server runs the shot with the same Godot match code.
3. The server sends the movement and final positions.
4. Every device plays that back, then shows the same result.

The active player may see their own shot at once, then ease into the server's result.

## To-do

- [ ] Headless Godot server running match_rules and physics
- [ ] Rooms, join, ready and leave
- [ ] Send shots, check them on the server and play back results
- [ ] Reconnect within 60 seconds
- [ ] Turn time limit
- [ ] Test with 200 ms delay and lost packets
- [ ] Measure how many matches one server can run

## Done when

- [ ] 100 automatic matches end with identical scores on both sides
- [ ] Impossible shots are refused by the server

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
