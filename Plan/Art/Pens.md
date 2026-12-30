---
type: art
stage: Foundation
---
# Pens

The stars of the game. Highest art priority.

**Stage:** Foundation · **Needs first:** [[Project Structure]] · **Back to:** [[Start Here]]

## Reference

![[pen picker.jpg]]
![[aiming.jpg]]

## Details

Six pens for local play, then more for solo.

| Our name | Type | Our design |
|---|---|---|
| First Bench | Standard | white barrel, blue cap with clip |
| Needle | Slim | thin, blue, metal clip |
| Rubber Dada | Rubber grip | clear barrel, ribbed grip |
| Top Heavy | Big cap | clear barrel, large cap |
| Gel Gundu | Gel | wide, silver |
| Steel Sir | Metal | steel, heavy |
| Triangle Crown | Triangle (prize) | dark blue, triangular barrel, our own bright pattern |

These names were decided on 26 Dec 2026 after a name search (see [[Decisions and Doubts]]). The lead can still change them.

**No real brands.** No real names, logos, lettering or copied printed patterns. Draw our own printed marks for each barrel.

**Method:** handle a few ordinary pens to learn size, weight and balance, sketch our own designs, then model them in Blender. Do not photograph a branded pen for a texture.

## To-do

- [x] Sketch all seven designs and get the lead's approval (designs drawn as the Blender build script; taken as suggested, 26 Dec 2026, the lead can still change them)
- [x] Search each pen name to make sure no real pen uses it ("Rubber Raja" became "Rubber Dada")
- [x] Model each at 1.5 units long, under 3,000 triangles (`blender/build_pens.py`: 260 to 1,406 triangles)
- [x] Clear plastic, rubber and metal materials that work in the Mobile renderer
- [x] Replaceable band colour for player marks (`Pen.band_color`)
- [x] Set the balance point for each design (kept from [[Pen Physics]]; the models match the collision)
- [x] Picture of each pen for menus, rendered from the model (768 x 192, clear background)
- [x] Simple collision shape for each (unchanged from [[Pen Physics]]; tests check the models sit on it)
- [x] A shadow on the desk for each pen: the pen drawn flat on the desk along the sun's direction, darkened and cut to the desk's edges. Live shadows are off because they halve the frame rate on the test phone (see [[Decisions and Doubts]])

## Done when

- [x] No real brand name, logo or pattern appears on any pen
- [x] Each pen is recognisable by its shape at match distance
- [x] Clear barrels look right on a real phone

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (seven pens with shadows hold 60 fps on the Galaxy F17 5G; see [[Decisions and Doubts]] on 60 vs 90 fps)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done** (30 Dec 2026)
