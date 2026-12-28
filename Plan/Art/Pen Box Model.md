---
type: art
stage: Solo game
---
# Pen Box Model

The orange tin.

**Stage:** Solo game · **Needs first:** [[Look and Feel]] · **Back to:** [[Start Here]]

## Reference

![[pen box.jpg]]

## Details

Painted metal tin, scratched and slightly rusty at the edges, with two hinges and a clasp. Our logo is printed inside the lid. The tray is black foam with long rounded slots.

Also make a small closed version for the home screen corner.

## To-do

- [x] Model tin, lid, clasp and foam (`blender/build_pen_box.py` builds it from nothing: rounded tin 2.2 x 1.7, two hinges, clasp, black foam with 7 rounded slots that fit every pen; about 11,000 triangles)
- [x] Painted metal texture with worn edges (orange paint baked in Blender with bare metal and rust where the edges rub, scratches and a few chips, and soft shading in the corners)
- [x] Lid opening animation (`PenBoxModel.open()` / `close()`: a smooth 0.7 s swing to flat, falling shut in 0.45 s; at once with reduce motion)
- [x] Small closed version (`pen_box_closed.png`, 512, see-through around it, for the home screen corner)
- [x] "PEN FIGHTERS" on the lid as a separate texture, ready to swap for the logo (`room/pen_box/lid_logo.png`, made by `tools/pen_box/make_lid_logo.py`: the words in Anton and the app icon's picture, two inks, a little worn. Replace the file, same 1024 x 704 shape, for the lead's logo)

## Done when

- [ ] Opens smoothly on the test phone (smooth on this machine; the phone is away)
- [x] Matches the reference in shape and colour, with our own logo (see `Reference Images/pen box ours.png`)

![[pen box ours.png]]

## Close this page

- [x] Checked against the reference image or the live site (same orange tin, hinges, clasp and foam slots; our own print and drawing)
- [ ] Works on a real phone
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
