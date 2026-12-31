---
type: art
stage: Foundation
---
# Desk

The playing surface and the most-seen object.

**Stage:** Foundation · **Needs first:** [[Classroom]] · **Back to:** [[Start Here]]

## Reference

![[aiming.jpg]]

## Details

**Look:** warm orange-brown wood, grain along its length, worn lighter patches, thick front edge, black legs.

**Marks:** scratches, carved initials and names, a noughts-and-crosses grid, a round cup stain, an ink blot. Invent our own names and marks.

## How it is built

- Run `blender -b --python blender/build_desk.py` (a few seconds). It writes `blender/desk.blend`, the models `game/room/desk/desk.glb` (5.5 x 8) and `desk_wide.glb` (8.5 x 8), the wood textures (colour, roughness, normal, 2048) and the marks images.
- `game/room/desk.tscn` (class `Desk`): set `wide` for 4 to 6 players and `marks` (0 = clean, 1 or 2 = a layout; the wide desk has 1). It builds the collision box from `PenPhysics.DESK_SIZE` or `DESK_SIZE_WIDE`, so the drawn edge and the physics edge are the same line.
- Marks are a "detail" layer on the top's material (on UV2), so each desk can show different marks without new textures. Names and marks are our own: RK, S+M, ARUN, PV, BEST DESK, TEN, DIVYA, K+S, MAT 3, noughts and crosses, cup rings, ink blots, scratches.
- `match/desk_body.tscn` uses this desk, so the lab, the tests and the main scene all get it.

## To-do

- [x] Model with slightly rounded edges
- [x] Wood texture at 2048, with roughness and normal maps
- [x] Marks as a separate layer, so desks can vary
- [x] Simple box for collision, exactly the size of the visible top
- [x] Wider desk for 4 to 6 players

## Done when

- [x] A pen falls exactly where the visible edge is
- [x] Looks good close up during a knockout

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone (shown in the classroom at 90 fps, 26 Dec 2026; pens not yet)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done** (30 Dec 2026)
