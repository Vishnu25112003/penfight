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

## Final values (first pass, 25 December 2026)

Tuned with `tests/tools/measure_pens.gd`. The lead's ten rounds may change them. Change them in the lab, press **Save pen**, then copy them here.

| Pen | Type | Shape | Radius | Mass | Friction | Bounce | Balance | Slide damp | Turn damp | Roll damp |
|---|---|---|---|---|---|---|---|---|---|---|
| First Bench | Standard | capsule | 0.05 | 1.0 | 0.35 | 0.2 | 0.05 | 0.5 | 1.0 | 20 |
| Needle | Slim | capsule | 0.045* | 0.7 | 0.25 | 0.2 | 0 | 0.5 | 1.0 | 12 |
| Rubber Dada | Rubber grip | capsule | 0.055 | 1.0 | 0.55 | 0.12 | -0.05 | 1.5 | 1.0 | 40 |
| Top Heavy | Big cap | capsule + cap (r 0.08, 0.35 long) | 0.05 | 1.1 | 0.35 | 0.2 | 0.3 | 0.5 | 1.0 | 20 |
| Gel Gundu | Gel | capsule | 0.065 | 1.2 | 0.35 | 0.2 | 0 | 0.5 | 1.0 | 20 |
| Steel Sir | Metal | capsule | 0.05 | 1.6 | 0.3 | 0.1 | 0 | 0.5 | 1.0 | 20 |
| Triangle Crown | Triangle | triangular prism | 0.07 (corners) | 1.0 | 0.4 | 0.15 | 0 | 0.5 | 1.0 | 20 |

\* The Needle's **collision** radius is 0.045. At 0.035 a full-power Needle could pass through another pen. Its Blender model can still be drawn at 0.035. All pens are 1.5 long. The desk is 5.5 x 8, with friction 1.0 and bounce 0.

**Flick (in `match/pen_physics.gd`):** power = (pull / 3.0) ^ 2 (changed on [[Flick and Aim]] from (pull / 4.0) ^ 1.5, with the same power at the measured pull); impulse = power x 26 x sqrt(mass); spin from an off-centre push x 0.5. A pull of 0.8 pen lengths slides First Bench **0.41** (target about 0.375). Full power slides it about 7.5, almost the whole desk.

**What the pens do** (the same push in the middle of the desk):

| Pen | Short pull (1.2) | Medium pull (2.0) | Comes to rest |
|---|---|---|---|
| First Bench | 0.41 | 1.25 | 0.7 to 1.0 s |
| Needle | 0.71, slides far | 2.30 | 1.1 to 2.0 s |
| Rubber Dada | 0.23, stops early | 0.73 | 0.3 to 0.6 s |
| Top Heavy | 0.57, turns 6 to 62° even when hit in the middle | 1.45 | 0.8 to 1.1 s |
| Gel Gundu | 0.40 | 1.11 | 0.7 to 1.0 s |
| Steel Sir | 0.33, heavy, hits hardest | 0.96 | 0.7 to 1.1 s |
| Triangle Crown | 0.21, never rolls | 0.97 | 0.1 to 0.4 s |

## How it was built

- **Files:** `match/pen_data.gd` (the PenData resource), `match/pen.gd` and `pen.tscn` (builds its shapes from the data), `match/pen_physics.gd` (shared numbers), `match/pen_watch.gd` (stopped and out), `match/desk_body.tscn` (desk and floor), `match/physics_lab.tscn` (the lab), and one `.tres` per pen in `data/pens/`.
- **Pen axis:** local X, with the cap end at +X. The balance point is a custom centre of mass, given as a fraction of the length from the middle.
- **Stopped:** every pen in play under 0.05 units/s and 0.3 rad/s for 0.4 s, **or** nothing has moved more than 5 mm or turned more than 0.1 rad for 2 s (Game Rules: "a pen balances forever"). Pens that are out are not checked.
- **Out:** the pen's balance point is more than 0.5 below the desk top. A pen hanging over the edge stays in. This has a test.
- **Problems found and fixed:**
  1. **Pens rolled forever.** Jolt's contact cache reuses old contact points, which kept a slowly rolling pen going. It is now turned off in `project.godot`. Jolt also has no rolling resistance, so each pen has **roll damp**, which slows spin around its own long axis only.
  2. **Pens dug into the desk and went through thin pens** when flicked hard near one end. A true off-centre push spun pens at up to 23 turns a second, and Jolt's CCD does not cover spinning. Fixes: spin from the push x 0.5; speed limit 40 units/s; spin limit 25 rad/s; the impulse grows with sqrt(mass), so light pens are not launched; **240 physics steps a second instead of 120**; Needle collision radius 0.045.
  3. **Pens rocked forever** on the desk edge or on top of another pen. After 0.8 s of very slow motion a pen is damped hard. After 2 s it is put to sleep, and it wakes when touched.
- **Results:** 6 runs of 1,000 random shots (seeds 20261225, 777, 4242, 99, 5, 31337) with 2 to 4 random pens. Mostly aimed at another pen, with any pull and any touch point. No pen passed through a pen or the desk, and every shot rested within 4 seconds.

## Lab and tools

```bash
cd game
godot res://match/physics_lab.tscn                     # the lab: drag from a pen to flick
godot --headless --fixed-fps 240 --script res://tests/pen_stress.gd -- 1000 [seed]   # about 1 minute
godot --headless --fixed-fps 240 --script res://tests/tools/measure_pens.gd [-- pen_id ...]
godot --headless --fixed-fps 240 --script res://tests/tools/replay_shot.gd -- <shot> [seed]
```

In the lab, the boxes at the bottom choose pens A and B. The third box chooses which pen the sliders change. **Save pen** writes that pen's `.tres`. The flick sliders change all pens, but are not saved: copy good values into `pen_physics.gd`. While pens move, touches are ignored. Let go near where you started to cancel. The lab uses placeholder pens and a plain desk until the Pens and Desk pages are done.

## To-do

- [x] Test scene with a desk, two pens and sliders for every value
- [x] Balance point for each pen
- [x] Stopped and out checks
- [x] Tune the standard pen against the measured pull in Flick and Aim
- [x] Tune the other pens against the standard one
- [x] Write the final values into data/pens and into this page

## Done when

- [x] 1,000 automatic random shots: no pen passes through another or through the desk
- [x] Every shot comes to rest within 6 seconds
- [ ] Testers can tell the pens apart without seeing names (moved to [[Android Release]], 31 Dec 2026: the lead closed this page without it; not tried with real people. The lead accepts the pens as they are. Measured slide for a pull of 2.0 at the middle: Needle 3.38, Top Heavy 2.04, First Bench 1.85, Gel Gundu 1.62, Triangle Crown 1.50 (does not roll, stops in 0.27 s), Steel Sir 1.40, Rubber Dada 1.07. Closest pair in how they move: Gel Gundu and Steel Sir)
- [x] The lead plays ten rounds and approves the feel (approved on the test phone in the physics lab, 26 Dec 2026)

## Close this page

- [x] Checked against the reference image or the live site (tuned to the pull measured there: 0.41 against about 0.375 for a pull of 0.8 pen lengths)
- [x] Works on a real phone (physics lab on the Galaxy F17 5G, 26 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done** (31 Dec 2026, closed by the lead)
