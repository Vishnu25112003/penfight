---
type: systems
stage: Solo game
---
# Rivals

Computer players for solo.

**Stage:** Solo game · **Needs first:** [[Flick and Aim]], [[Turn and Round Flow]] · **Back to:** [[Start Here]]

## Details

**How a rival thinks:** try many possible shots, score each one (knocks the pen off, moves it towards an edge, risk of falling), choose one, then add aiming error.

| Setting | Easy to hard |
|---|---|
| Aim error | large to small |
| Risk taking | wild to careful |
| Shots considered | few to many |

Each rival also gets one habit, such as always hitting hard, or hiding in the middle.

## To-do

- [x] Shot scoring without freezing the game (`RivalModel` guesses a shot's result from tables measured on the real physics, with no physics run; `RivalBrain` scores 8 shots a frame, at most about 1 ms each)
- [x] Rival data files with error, risk and habit (`RivalData`, `game/data/rivals/*.tres`: aim error, pull error, risk, shots considered, habit, pen. Points moved to one file with Solo Championship: `game/data/solo/solo_rules.tres`; Backbench Babu pays 35, so each rival pays more than the one before)
- [x] Thinking pause of about one second (the chit says "… is thinking"; the person cannot aim on the rival's turn)
- [x] Play rival against rival automatically to measure difficulty (`test_rival_ladder.gd`, see below)
- [x] Write 11 rivals with our own names and lines

## Done when

- [x] Win rates rise steadily from the first rival to the last in automatic play (against a middling player with the First Bench, 40 matches each: 6, 14, 14, 15, 18, 16, 14, 20, 19, 24, 26 of 40, so 15 % to 65 %. The middle five are within chance of each other, about ±3 of 40; the champion beats the first rival 25 of 30)
- [x] No rival takes more than 2 seconds to shoot (about 1.0 s; tested)
- [x] Rivals use the same physics as the player (they flick through the same `aim.flicked` signal as a finger)

## The rivals

| Rank | Rival | Pen | Habit | Aim error | Line |
|---|---|---|---|---|---|
| 1 | Lunchbox Lata | Needle | catches pens at the ends | 24° | Flicks between bites, and somehow always clips the end of your pen. |
| 2 | Sleepy Siddhu | Rubber Dada | always hits hard | 14° | Wakes up, hits as hard as he can, and goes back to sleep. |
| 3 | Monitor Meena | Gel Gundu | stays in the middle | 9° | Never leaves the middle of the desk. Rules are rules. |
| 4 | Doodle Divya | Gel Gundu | none | 6° | Draws in the margins all day, then lands one clean hit. |
| 5 | Backbench Babu | Top Heavy | always hits hard | 4.5° | Bigger pen, bigger flick, no plan at all. |
| 6 | Captain Karthik | First Bench | goes for the closest pen | 3.6° | Always goes for whoever is closest. No waiting. |
| 7 | Quiz Queen Zoya | Gel Gundu | goes for the pen nearest an edge | 3.0° | Spots the pen nearest the edge before you do. |
| 8 | Silent Sam | First Bench | stays in the middle | 2.5° | Says nothing. Stays in the middle. Waits for your mistake. |
| 9 | Fast Faiz | First Bench | always hits hard | 2.0° | The hardest flick in the school, and he knows it. |
| 10 | Head Girl Hema | Steel Sir | goes for the pen nearest an edge | 1.4° | Careful, clever, and always hunting the edge. |
| 11 | Champion Chitra | Top Heavy | none | 1.0° | Last year's champion. Beat her for the Triangle Crown. |

Pull error, risk and shots considered also go from loose to tight along the ladder (pull error 35 % to 3 %, shots 4 to 150). Measure again after any change to the physics, the pens or the brain:
`PF_LADDER=40 godot --headless --fixed-fps 240 --script res://tests/test_runner.gd -- test_rival_ladder` (about 15 minutes). `test_rivals.gd` checks that the slide table still matches the physics.

**28 Dec, with Pen Box:** Lunchbox Lata now plays the Needle (6 of 40), so every pen but the prize can be won and the first win gives a new pen. With the Needle, Fast Faiz fell to 14 of 40, so he keeps the First Bench.

**What the measuring found:** a pen's own slide decides much of a match. Pens that slide short (Rubber Dada, Steel Sir) rarely fall off, and a careless rival with one beat even a near-perfect rival with the Top Heavy. Worth a look on [[Pen Box Model]] when pen prices and strengths are set.

## Close this page

- [x] Checked against the reference image or the live site (the site's rivals think briefly, then flick; ours do the same. Names and lines are our own)
- [x] Works on a real phone (Galaxy, 31 Dec 2026)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done**
