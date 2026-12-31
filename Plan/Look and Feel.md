---
type: design
---
# Look and Feel

The shared visual rules. Every screen uses these. Back to [[Start Here]].

## The idea

A real Indian classroom, seen from the last bench. The world is **full 3D with a fixed camera angle**, which gives the 2.5D look. Menus are paper objects laid over it: a torn notebook page, a chit, a card, a tin box.

![[empty desk.jpg]]

## Colours

Our own palette, in the same colour family as the reference. Adjust it by eye.

| Name | Value | Use |
|---|---|---|
| Ink | `#264A94` | text and lines on paper |
| Ink soft | Ink at 85% | second-level text (66% failed 4.5:1) |
| Ink faint | Ink at 32% | dividers |
| Red | `#C23F30` | main buttons |
| Red dark | `#8A2C24` | bottom edge of buttons |
| Team red | `#C8352A` | Player 2 |
| Team blue | `#2A5BBE` | team blue, league pages |
| Paper | `#EAE3D2` | notebook page |
| Paper light | `#F5F0E3` | cards |
| Card white | `#FFFCF5` | local setup and pause cards |
| Night ink | `#212F62` | headings on cards |
| Tin | `#C96C22` | pen box |
| Gold | `#EFBE52` | highlights |
| Green | `#32985C` | success fills and shapes |
| Red ink | `#AE3729` | red text on paper |
| Green ink | `#227040` | green text, badges with white text |
| Player 3 teal | `#007F74` | Player 3 (players 3 to 6 are chosen so colour-blind players can tell any two apart, 31 Dec 2026) |
| Player 4 blue | `#1A48F0` | Player 4 |
| Player 5 brown | `#4A2410` | Player 5 |
| Player 6 purple | `#9C4FC0` | Player 6 |
| Tin ink | `#9A4F17` | tin-coloured text |

All colours live in `game/ui/palette.gd`. Fills and shapes may use any colour; **text** must use a pair that passes 4.5:1, which `tests/suites/test_look.gd` checks.

## Fonts

| Font | Use | Source |
|---|---|---|
| Anton | headings, buttons, big moments | Google Fonts |
| Patrick Hand | everything handwritten | Google Fonts |
| Archivo | league pages | Google Fonts |

- [x] Download all three from Google Fonts, not from the reference site, and record their licences in `game/CREDITS.md`

## Shapes

- **Notebook page:** torn top and bottom edges, faint blue lines, one red margin line, turned about 1 degree.
- **Card:** white, large rounded corners, soft shadow, thicker bottom edge.
- **Main button:** red block, Anton capitals, dark red bottom edge, very slight tilt.
- **Second button:** blue double outline, no fill.
- **Chit:** small torn paper strip at the bottom of the screen for turn messages.

## Motion

- Default ease: fast start, soft stop. In Godot, use `TRANS_QUINT` with `EASE_OUT`.
- Paper and stamps overshoot a little. In Godot, use `TRANS_BACK` with `EASE_OUT`.
- Starting lengths: 0.15s for a press, 0.3s for a card, 0.5s for a page.
- **Reduce motion** setting: replace slides, tilts and shakes with a short fade.

## Screen sizes

- Phone portrait is the main layout. Landscape and tablet must also work.
- Base size 1080 x 1920, stretch mode `canvas_items`, aspect `expand`.
- Keep buttons inside the safe area. Smallest touch target is 48 dp.
- In landscape the base size swaps to 1920 x 1080 (`ui/screen_fit.gd`), so the short side is always 1080 canvas pixels and 48 dp is never more than 136 of them. Every button and link is at least 136 tall.

## How to use it

- Put `theme = preload("res://ui/theme.tres")` on each screen's root Control.
- To change a colour or size, edit `ui/palette.gd`, then run `godot --headless --script res://ui/tools/build_theme.gd`. Do not edit `theme.tres` by hand.
- Components: `NotebookPage` (one child; grows to fit), a PanelContainer with type variation `Card`, `PaperButton` (kind MAIN, SECOND or SMALL), Godot's `LinkButton`, and `Chit` (set `text`).
- Label variations: `HeadingLabel`, `BigLabel`, `SoftLabel`, `TinyCapsLabel` (set `uppercase = true`), `LeagueLabel`, `ChitLabel`.
- Motion: `Motion.press`, `pop_in`, `slide_in`, `stamp`, `shake`, `fade_in`, `fade_out`, `tilt`. With `Motion.reduce_motion` on they become a short fade. They use offset transforms, so they work inside containers and never move touch areas.
- See everything at once: `godot res://ui/gallery.tscn`.

## To-do

- [x] Create `ui/theme.tres` with the colours, fonts and text sizes above
- [x] Notebook page component that stretches to any height
- [x] Card, main button, second button and link button, each with normal, pressed, focus and disabled states
- [x] Chit component
- [x] Shared motion helper with the reduce-motion switch
- [x] A gallery scene showing every component
- [x] Check the gallery at 390 x 844, 844 x 390 and 1280 x 800
- [x] Check that all text has at least 4.5:1 contrast
