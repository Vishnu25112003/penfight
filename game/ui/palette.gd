class_name Palette
extends RefCounted
## Colours and text sizes from Plan/Look and Feel.md. Use these names, not raw colours.

const INK := Color("#264A94")
## Second-level text. The plan said 66%, but that is only 3.2:1 on paper; 85% passes 4.5:1.
const INK_SOFT := Color(0.149, 0.290, 0.580, 0.85)
## Dividers only, never text.
const INK_FAINT := Color(0.149, 0.290, 0.580, 0.32)
const RED := Color("#C23F30")
const RED_DARK := Color("#8A2C24")
## Red text on paper (plain RED is only 4.1:1 on paper).
const RED_INK := Color("#AE3729")
const TEAM_RED := Color("#C8352A")
const TEAM_BLUE := Color("#2A5BBE")
const PAPER := Color("#EAE3D2")
const PAPER_LIGHT := Color("#F5F0E3")
const CARD_WHITE := Color("#FFFCF5")
const NIGHT_INK := Color("#212F62")
const TIN := Color("#C96C22")
## Darker tin for text and player names (plain tin is only 3.6:1 on card white).
const TIN_INK := Color("#9A4F17")
const GOLD := Color("#EFBE52")
const GREEN := Color("#32985C")
## Green text, and green badges with white text (plain GREEN is only 3.5:1).
const GREEN_INK := Color("#227040")
const WHITE := Color.WHITE

## Lines on the notebook page.
const RULE_BLUE := Color(0.45, 0.62, 0.85, 0.35)
const MARGIN_RED := Color(0.85, 0.35, 0.33, 0.75)
const CARD_EDGE := Color("#E3DAC6")
const SHADOW := Color(0.0, 0.0, 0.0, 0.28)

## Text sizes in the 1080-wide layout (a 390 dp phone is about 2.8 px per dp).
const TEXT_TINY := 34
const TEXT_SMALL := 38
const TEXT_BODY := 44
const TEXT_BUTTON := 56
const TEXT_HEADING := 80
const TEXT_BIG := 160

## Player colours in seat order: night ink, team red, teal green, blue, dark brown, purple.
## Chosen so that any two also differ for players with any kind of colour blindness
## (test_local_players.gd checks it), and each reads as text on a white card.
const PLAYER_COLORS: Array[Color] = [NIGHT_INK, TEAM_RED, Color("#007F74"), Color("#1A48F0"), Color("#4A2410"), Color("#9C4FC0")]
