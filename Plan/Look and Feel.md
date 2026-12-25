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
| Ink soft | Ink at 66% | second-level text |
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
| Green | `#32985C` | Player 3, success |

## Fonts

| Font | Use | Source |
|---|---|---|
| Anton | headings, buttons, big moments | Google Fonts |
| Patrick Hand | everything handwritten | Google Fonts |
| Archivo | league pages | Google Fonts |

- [ ] Download all three from Google Fonts, not from the reference site, and record their licences in `game/CREDITS.md`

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

## To-do

- [ ] Create `ui/theme.tres` with the colours, fonts and text sizes above
- [ ] Notebook page component that stretches to any height
- [ ] Card, main button, second button and link button, each with normal, pressed, focus and disabled states
- [ ] Chit component
- [ ] Shared motion helper with the reduce-motion switch
- [ ] A gallery scene showing every component
- [ ] Check the gallery at 390 x 844, 844 x 390 and 1280 x 800
- [ ] Check that all text has at least 4.5:1 contrast
