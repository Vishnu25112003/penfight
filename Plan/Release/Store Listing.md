---
type: release
stage: Local game
---
# Store Listing

Drafts for Google Play: the store text, the privacy policy, the data safety answers and the age rating. **The lead approved all of them on 31 December 2026. Nothing has been sent to Google.** Written 29 December 2026 for the first release (local and solo play only, no online play).

**Stage:** Local game · **Part of:** [[Android Release]] · **Back to:** [[Start Here]]

## What the first release does with data

Checked in the code on 29 Dec 2026, for the answers below:

- **Permissions:** only `VIBRATE` (the aim gives a small buzz). No internet, no location, no contacts, no camera, no storage permission.
- **What it keeps, all on the phone only** (`user://`, Android's private app folder): the solo name the player types (`profile.json`), the names typed for local players with the drawn face and pen each one picked (`local_group.json`, checked again 31 Dec 2026), pens won (`pens.json`), solo progress and points (`solo.json`), a kept match, settings (sound, motion), the first-time tips seen, and the certificate picture when the player taps "Save picture".
- **Nothing is sent anywhere.** No accounts, no ads, no analytics, no crash reports, no purchases.
- Uninstalling the game deletes all of it, except certificate pictures: "Save picture" also puts a copy in the phone's gallery (since 31 Dec 2026), and that stays until the player deletes it.

When online play comes ([[Backend]], [[Sign In]]), the privacy policy and the data safety form must be written again **before** that version is uploaded.

## Store text (draft)

**Name:** Pen Fighters

**Short description** (80 letters at most):
> Flick your pen, knock theirs off the desk. The classroom game, on your phone.

**Full description:**
> Every classroom has one: the pen-fight champion. Now it's your turn.
>
> Flick your pen across the desk and knock your rivals' pens off the edge. The last pen standing wins the round. Pull back further for a harder flick, aim at the edge of a pen to spin it, and keep your own pen away from the edge.
>
> PLAY TOGETHER
> Pass one phone round the desk: 2 to 6 players, each with their own colour and pen.
>
> PLAY SOLO
> Eleven classmates stand between you and the title, from Lunchbox Lata to the class champion. Put a pen at stake: win, and their pen goes in your tin; lose, and yours goes in theirs. Beat all eleven to win the Triangle Crown and your certificate, then defend your title.
>
> • Real desk physics: every pen has its own weight, grip and spin
> • Win pens and keep them in your pen tin
> • Kept matches: leave in the middle and carry on later
> • No ads, no purchases, no account, no internet needed
> • Your name and your pens stay on your phone

**Category:** Games › Casual (or Sports). **Tags:** pen fight, flick, classroom, local multiplayer, offline.

**Contact e-mail:** waiting for the support address from the lead (see [[Info Pages]]).

## Privacy policy (draft)

Google Play needs a privacy policy at a web address, even for a game that collects nothing. The lead chooses where it lives (see [[Info Pages]]).

> **Pen Fighters: privacy policy**
> Last updated: (date of publishing)
>
> Pen Fighters is a game you play on your own phone. It does not collect, send or share any personal information.
>
> **What the game keeps on your phone.** You can type a name for yourself and for the friends who play on your phone, and pick a drawn face for each. You can leave the names empty. The game keeps those names and choices, the pens you have won, your progress and your settings in the game's own private folder on your phone. They never leave your phone, nobody else can see them, and uninstalling the game deletes them. If you tap "Save picture" on your certificate, a copy with your name on it also goes in your phone's gallery. It stays there until you delete it, and other apps you allow to see your pictures can see it.
>
> **What the game does not do.** It has no accounts, no ads, no in-app purchases, no analytics and no tracking. It does not use the internet. It does not ask for your location, contacts, camera, photos or microphone. The only permission it asks for is vibration, for a small buzz while you aim.
>
> **Children.** The game is made for players of all ages, including children. Because it collects nothing, it collects nothing from children either.
>
> **Changes.** If a later version adds online play, this policy will say what that version collects, and the change will be shown before you use it.
>
> **Contact.** (support address)

## Terms (draft)

Short, and only what this version needs. Not legal advice: the lead should have somebody who knows Indian law read it before publishing.

> **Pen Fighters: terms**
> Last updated: (date of publishing)
>
> **Who can play.** Everyone. The game is made for ages 6 and up. If you are under 18, ask a parent or guardian before you install it.
>
> **What you get.** You may install and play Pen Fighters on your own devices, for free and for fun. There is nothing to buy.
>
> **Please play fair.** Don't copy, sell or change the game, or take its pictures, sounds or code to use somewhere else. The fonts belong to their makers and have their own licences, listed on the Credits page.
>
> **Names.** Names you type stay on your phone. Please pick kind ones.
>
> **Pens at stake.** These are part of the game only. They are not worth money and cannot be bought, sold or swapped for anything.
>
> **Real pens.** The game is for the screen. Please don't flick real pens at people.
>
> **If something goes wrong.** We try to keep the game working well, but we cannot promise it will never have a fault. Your progress is kept only on your phone, so it is lost if you uninstall the game or lose the phone. Nothing here takes away rights the law gives you.
>
> **Changes.** If a later version adds something new, such as online play, these terms will be updated first.
>
> **Contact.** (support address)

## Data safety form (draft answers)

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | Not applicable (nothing is collected) |
| Do you provide a way for users to request that their data is deleted? | Not applicable; uninstalling deletes everything the game keeps; a certificate picture saved to the gallery is the player's own to delete |

Google counts data as "collected" only when it leaves the phone, so the names kept on the phone are not "collected".

## Age rating (draft answers for the IARC questionnaire)

| Topic | Answer |
|---|---|
| Category | Game |
| Violence | No: pens knocked off a desk; no characters are hurt |
| Fear, sex, language, drugs, gambling | None |
| Pens at stake in solo | Not gambling: no money and nothing bought; pens are won and lost only in play. Say so in the questionnaire's notes |
| Users can talk to each other or share content | No |
| Shares the user's location | No |
| Digital purchases | No |
| Expected result | Everyone / PEGI 3 / IARC 3+ |

**Target audience:** the game is about a classroom and will be played by children, so the Play Console's *target age* should include children (for example 6 and up). That puts the game under Google Play's **Families policy**: no ads that are not for families, no data collection from children, and the content rating above. The first release already meets those. The terms above say the same age.

## Screenshots

Taken on the test phone on 29 Dec 2026 from the real game: home, a match at the desk, the ladder, a rival's card and the Pen Box. Default names only ("player 1", "player 2"); no player names. Trimmed from 1080 × 2340 to **1080 × 2160**, because Google Play wants the long side at most twice the short side. In `Plan/Reference Images/store/` (`1_home.png` to `5_pen_box.png`).

## To-do

- [x] Store text drafted
- [x] Privacy policy drafted
- [x] Data safety answers drafted
- [x] Terms drafted (31 Dec 2026)
- [x] Age rating answers drafted
- [x] Phone-size screenshots from our own game (29 Dec 2026, five, on the Galaxy)
- [x] Screenshots taken again with the faces (31 Dec 2026)
- [x] Lead approves the privacy policy and the terms (31 Dec 2026). A change to their words needs a new yes
- [x] Lead approves the other drafts on this page: store text, data safety answers, age rating (31 Dec 2026). Sending them to Google still needs its own yes
- [ ] Put the privacy policy and terms on GitHub Pages (the lead said yes to GitHub Pages, 31 Dec 2026; the pages are ready to make with `tools/release/make_pages.py`). Waits for the support e-mail, and the repository owner turning Pages on
- [x] Feature graphic (1024 × 500) with the logo (`store/feature_graphic.png`, 31 Dec 2026)
- [x] `1_home.png` and `5_pen_box.png` taken again with the logo (31 Dec 2026)
