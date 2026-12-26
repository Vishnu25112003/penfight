---
type: guide
---
# Site Reference Guide

Reference: https://www.penfight.xyz. Back to [[Start Here]].

**Rule:** if a page here does not answer your question, check the live site before you build. Then write what you learned into that page and into [[Decisions and Doubts]].

**Look only.** Use the browser to see and play. Never download, inspect or copy the site's files, code or data. See [[Rules for the Team]].

## Open it with the Orca skill

Tell Claude: *"Use the orca-cli skill, open https://www.penfight.xyz in the browser and look at …"*

```bash
orca skills get orca-cli --reference references/browser.md
orca tab create --url https://www.penfight.xyz --json
orca snapshot --page <id>
orca screenshot --page <id>
orca viewport --page <id> --width 390 --height 844 --scale 2 --mobile --json
```

Outside an Orca terminal on Linux, the command is `orca-ide`.

## How to reach each part

| Part | Path on the site |
|---|---|
| Loading | First visit in a fresh browser profile. It is quick, so capture straight away |
| Home menu | ≡ at the top right |
| Solo entry | Start Solo |
| Player cards | Local, then tap a card or Add Player |
| Pen picker | Local, Choose Your Pens, tap a pen |
| Pause menu | Local match, ≡ |
| Result and review | Finish a local match, then Match Review |
| Class ranking | ≡, the class ranking |
| Pen box | ≡, the class ranking, Go To The Desk, then the tin at the bottom left. It does not open while the home sheet is showing |
| League pages | Tournaments, Scores & fixtures |

## Tips from the first review

- Close extra tabs. Several 3D tabs at once stop screenshots from working.
- To aim: press on the pen, move in small steps, then release.
- A saved local match changes Local from "Start" to "Continue". Choose "new match" to get back to setup.

## Take care

- New screenshots must not show real player names. Crop or blur them first. The league and ranking images here are already blurred.
- A name typed in Solo goes on a **public** board. Ask the lead before entering one.
- Instant matches are against real people. Ask first.
- If a Cloudflare check appears, a person should complete it. Do not try to bypass it.

## Never seen yet

Pages mark these as **not seen**. Check them live before building:

- [ ] A solo match, its rivals, stakes and certificate
- [ ] A friend room and an instant match in play
- [ ] A match with three to six players
- [ ] Corridor rooms and labs
- [ ] Sign-in sheet and feedback form
- [x] A close look at the knockout moment (26 Dec 2026, written on [[Match Moments]])
