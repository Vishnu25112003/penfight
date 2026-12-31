---
type: screens
stage: Solo game
---
# Solo Championship

Eleven rivals in order, with pens at stake. **Most of this was not seen.**

**Stage:** Solo game · **Needs first:** [[Solo Entry]], [[Rivals]], [[Pen Box]] · **Back to:** [[Start Here]]

## Reference

*No reference image yet. Add one after checking the live site, if the site has this part.*

## Details

**Known from the site's text**
- 11 rivals, each with a different pen and habit. First to 3 rounds.
- Win: the rival's pen goes into your box. Lose: you lose the pen you staked.
- The starting pen can never be lost.
- Harder rivals pay more points. A loss costs points.
- The prize is a triangular pen. After that you defend the title.
- A certificate is given for winning.

**Our flow:** ladder, rival card, choose your stake, match, result, back to the ladder.

**Our rules** (built 28 Dec; the site was not studied yet)
- Every match is against the next rival on the ladder. You stake a pen from your box and play with it.
- Win: the rival's pen goes in your box (if it is not there already) and you gain their points.
- Lose: the staked pen leaves your box and you lose half their points (never below 0). The First Bench can be staked, but only points go.
- Beat the eleventh: champion, the Triangle Crown and the certificate. Then a challenger from the top six comes each time; a defence pays half their points. Lose a defence and the title goes: beat the eleventh again to win it back.
- A match left half way waits on the ladder: carry on, or give up (a loss). A match never kept (the app closed in the first seconds) is called off. No replaying a round in solo.

![[solo ladder ours.png]]
![[certificate ours.png]]

## To-do

- [ ] Ask the lead for a public name, then play the first rivals on the site and record every screen here (waiting for the lead's yes: it puts a name on the site's public board; see [[Decisions and Doubts]])
- [x] Ladder page with 11 rivals: beaten, next, locked (`screens/solo_ladder.tscn`: "THE LADDER", points and how many beaten; each row a face, name, pen and points, with "BEATEN ✓", "play →" or "locked")
- [x] Rival card: face, name, pen, one line about their habit (plus what a win pays and a loss costs; tighter on short screens)
- [x] Stake choice with a clear warning (the pens in your box; "Lose, and the Gel Gundu leaves your box for good." / "The First Bench can never be lost. Lose, and only points go.")
- [x] Win and lose results that move the pen (`SoloProgress`; the result sheet's first lines say what moved; its button says "To the ladder" or "Certificate")
- [x] Points for each rival, kept in one data file (`game/data/solo/solo_rules.tres`: points per rival, loss share, defence share, who challenges)
- [x] Certificate screen with a share picture (`screens/certificate.tscn`: name, date, points, the Crown; "Save picture" writes `user://certificate.png` and, on a phone, puts a copy in the gallery without asking for any permission (31 Dec). Sharing straight from the phone needs the Android share sheet: later, with the phone)
- [x] Title defence after winning (challengers from the top six; "Defend your title" on the ladder and certificate)

## Done when

- [x] A full run from rival 1 to the certificate works (all eleven through `SoloProgress` and the screens in the tests, and one real match against Lata recorded from sign-up to result sheet; eleven real matches by hand still to play)
- [x] Closing the app in the middle of a match cannot duplicate or lose a pen (result written first, pens next, points and ladder last in one write; tested by stopping at each step)
- [x] The starting pen can never be lost

## Close this page

- [ ] Checked against the reference image or the live site
- [x] Works on a real phone (28 Dec: the lead played Lata on the Galaxy: "works fine". 31 Dec, with test progress put on the phone: the title is given when the app closed just after the win, the certificate, Save picture, a title defence lost with the Needle staked: pen, points and title go, the Crown and certificate stay)
- [x] New files added to [[File Register]]
- [x] Doubts and answers added to [[Decisions and Doubts]]
- [x] Entry written in [[Record]]
- [ ] [[Status]] changed to **done** (waits only for the site comparison, which needs the lead's yes for a public name)
