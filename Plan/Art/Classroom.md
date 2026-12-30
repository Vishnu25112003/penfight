---
type: art
stage: Foundation
---
# Classroom

The 3D room behind every screen. Made in Blender.

**Stage:** Foundation · **Needs first:** [[Project Structure]], [[Look and Feel]] · **Back to:** [[Start Here]]

## Reference

![[empty desk.jpg]]

## Details

**In view:** dark green wall, chalkboard in a wooden frame with a tray, chalk and duster, pale floor tiles with dark gaps, brown desks at both sides with black metal legs, a blue bag and a red bag, long afternoon shadows.

**Idle chalkboard:** class and subject, date, thought for the day, homework list, a small score. Write our own text.

## How it is built

- Run `blender -b --python blender/build_classroom.py` (about 5 minutes). It writes `blender/classroom.blend`, the textures in `game/room/textures/` and `game/room/classroom.glb`. Edit the script, not the .blend.
- `game/room/classroom.tscn` holds the model, the sun, the fill light, the camera and the chalkboard. Chalkboard text lives in `game/room/chalkboard.gd`; `set_score()` writes a match score on the board.
- Camera matched to the reference picture: position (0, 9.36, 5.26), 57.25° down, 66.86° wide. Sun from the left, 55° up.
- About 15,300 triangles (4,500 before the soft bags of 30 Dec 2026).
- To try shapes quickly, add `-- --preview` to the command: a small, grainy bake. Always finish with a full bake (about 15 minutes on 30 Dec 2026).

## To-do

- [x] Block out the room with simple boxes and match the camera first
- [x] Model desks, legs, bags, board, tray, chalk and duster
- [x] Textures for wall, tile and wood, made by us or under a free licence
- [x] One sunlight with long shadows, plus soft fill light
- [x] Bake lighting for parts that never move (sun shadows and ambient occlusion, in Blender; live shadows are off, see [[Decisions and Doubts]])
- [x] Export GLB and check in Godot

## Done when

- [x] Side by side with the reference, shapes, colours and shadows feel the same (30 Dec 2026: soft backpacks, floor tiles about half the old size, deeper green wall, thicker desk legs; judged on the Vivo V2355)
- [x] The whole room is under 60,000 triangles (yes, about 15,300) and holds 60 fps on the test phone (90 fps on 26 Dec 2026 with the older room; 30 Dec 2026, new room: 60 fps on the Galaxy with the game open but no match playing. On a hot Vivo the old and new rooms run the same, 37 to 40 fps in play; see [[Phone Performance]])

## Close this page

- [x] Checked against the reference image or the live site
- [x] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [x] [[Status]] changed to **done** (30 Dec 2026)
