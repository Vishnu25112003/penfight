---
type: systems
stage: Local game
---
# Sound

Room, pens and crowd.

**Stage:** Local game · **Needs first:** [[Project Structure]] · **Back to:** [[Start Here]]

## Details

| Bus | Sounds |
|---|---|
| Room | ceiling fan, distant voices, school bell |
| Game | flick, slide, pen hit (soft and hard), fall on tiles, chalk, paper, stamp, tin |
| Crowd | cheer, groan, whispers |

The site has a school bell, a cheer and a boo. **Record ours** with real pens on a real desk. It is easy and sounds right.

## To-do

- [x] Three buses (Room, Game, Crowd); `Sound.set_bus_on()` is ready for the Home Menu switches, which that page adds
- [x] Pen and desk sounds, 4 versions of each hit (made by `sound_src/make_sounds.py` for now)
- [ ] Record pen and desk sounds with real pens on a real desk, to replace the made ones (needs a person and a microphone)
- [x] Hit volume follows impact strength
- [x] Slide sound follows speed
- [x] Crowd reacts to close calls and knockouts
- [x] Record sources in CREDITS.md

## Done when

- [x] No sound repeats in an obvious way (never the same version twice in a row, and a small change of pitch each time)
- [ ] Clear on a phone speaker at half volume (the lead to listen)

## How it was built

- Every sound is made by `sound_src/make_sounds.py` (numpy and scipy, fixed seed): `cd sound_src && uv run -q --with numpy --with scipy python make_sounds.py` writes the 49 WAVs in `game/sound/` in about 2 seconds. Nothing is taken from anywhere.
- `game/default_bus_layout.tres`: Room, Game and Crowd, each into Master.
- Autoload `Sound` (`game/autoload/sound.gd`): `play(name, strength)` picks a version that was not the last one, sets loudness from strength and a small pitch change, at most 3 copies of one sound at once. `set_loop()` for the slide, fan and voices loops. `set_bus_on()`, `set_all_on()` (the pause menu), `history` for tests. With no sound device (headless tests) it starts nothing, as the dummy driver never lets go of sounds.
- Pens report hits (`Pen.report_impacts`, `impact` signal): the change of speed a contact caused. A pen resting or sliding gives about 0.2 to 0.5; a 5 cm drop gives about 5 to 6.6; pens are heard from 1.0.
- `MatchSounds` (child of MatchDesk): pen on pen (soft below 3.5, hard above, counted once for both pens), desk taps, one floor fall per pen, the slide loop following the fastest pen on the desk, the flick by power, cheer when somebody else's pen goes off, groan for your own, "ooh" or whispers when a pen stops within 3.5 cm of an edge after moving.
- Chalk when a score goes up on the board, paper when a card opens, the stamp when a match is won, the bell when a new match starts, a tin clink when sound comes back on, and the room (fan and the class outside) from the start.

## Close this page

- [ ] Checked against the reference image or the live site
- [x] Works on a real phone (plays through the phone's media output, 60 fps, no errors; the lead to listen)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
