---
type: systems
stage: Foundation
---
# Pen Physics

How pens slide, spin, hit and fall. **This decides whether the game is fun.**

**Stage:** Foundation · **Needs first:** [[Project Structure]] · **Back to:** [[Start Here]]

## Details

**Starting values, to be tuned** (1 unit = 10 cm)

| Setting | Start |
|---|---|
| Pen | 1.5 long, 0.1 wide. Capsule, or a triangular shape for that pen |
| Desk | about 5.5 x 8. Estimated from screenshots |
| Pen mass | 1.0 for the standard pen, others 0.7 to 1.6 |
| Friction | 0.35 standard, 0.5 for rubber grip |
| Bounce | 0.1 to 0.3 |
| Fast-body check (CCD) | on |

**Pen characters:** standard is balanced. Slim slides far. Rubber grip stops early. Big cap is top-heavy and turns. Metal is heavy. Triangle does not roll.

**Stopped** means every pen is under a small speed for 0.4 seconds. **Out** means a pen is below the desk top.

## To-do

- [ ] Test scene with a desk, two pens and sliders for every value
- [ ] Balance point for each pen
- [ ] Stopped and out checks
- [ ] Tune the standard pen against the measured pull in Flick and Aim
- [ ] Tune the other pens against the standard one
- [ ] Write the final values into data/pens and into this page

## Done when

- [ ] 1,000 automatic random shots: no pen passes through another or through the desk
- [ ] Every shot comes to rest within 6 seconds
- [ ] Testers can tell the pens apart without seeing names
- [ ] The lead plays ten rounds and approves the feel

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
