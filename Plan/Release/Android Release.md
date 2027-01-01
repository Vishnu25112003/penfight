---
type: release
stage: Local game
---
# Android Release

Get the game onto Google Play.

**Stage:** Local game · **Needs first:** [[Test Plan]], [[Phone Performance]], [[Info Pages]] · **Back to:** [[Start Here]]

## Details

The signing key is the one file that must never be lost or shared. Keep it out of Git.

## To-do

- [x] Check that the name Pen Fighters is free on Google Play, the App Store and as a trademark (29 Dec 2026, web search: no app called exactly "Pen Fighters" on either store; near names exist: "Pen fight" on Google Play, "Cyber Pen Fight" on the App Store. No trademark "Pen Fighters" found; "PENCIL FIGHTERS" (US, toys) is abandoned. A search is not legal advice: the lead may want the official trademark search before publishing)
- [x] Team suggests a package ID, and the lead approves it (`com.penfighters.game`, decided 26 Dec 2026; the release export uses it, debug builds stay `com.penfighters.dev`)
- [x] Create the signing key. **New key, 1 Jan 2027, made on the Windows machine because the lead asked for it** (RSA 4096, valid to 2076, alias `pen_fighters`, certificate SHA-256 starts `59:AA:CB:E0`). It is outside the project, in the lead's Documents folder under `Games/Pen Fighters signing key`, with its password; never in Git. It replaces the key of 31 Dec 2026 (`2F:DD:5A:D8`), which was never used for an upload: do not use that one. A bundle signed with the new key has not been built yet
- [ ] Store two safe copies of the key folder (**the lead is doing this**: lose it and the game cannot be updated)
- [x] Export preset for a signed AAB (29 Dec 2026: preset "Android release", Gradle build, AAB, arm64, `com.penfighters.game`, version 0.1, code 1. `tools/release/build_aab.sh` builds `game/builds/pen_fighters.aab`; tried with a throwaway test key, since deleted: **38.4 MB**, signature verified. Gradle's folder `game/android/` (1.1 GB) is left out of Git and made again when missing. Both exports now ask for the vibration permission, which the aim's buzz needs; the only permission)
- [ ] Privacy policy and data safety form (drafts on [[Store Listing]]: the first release collects nothing; the policy is approved, 31 Dec 2026; the data safety answers too; waiting for a support e-mail and a web address for the policy)
- [ ] Age rating, with the same answer in our terms (draft answers on [[Store Listing]]: expected Everyone / PEGI 3; children in the target age bring in Google Play's Families policy)
- [x] Store text and screenshots from our own game (text drafted and five phone screenshots on [[Store Listing]], 29 Dec 2026; the lead approves them with the other drafts)
- [ ] Five new players try the game without help, before the first release (moved here from Foundation, 31 Dec 2026). Write down where they get stuck, and check: a sensible shot within three tries ([[Flick and Aim]]; watch whether they pull hard enough), and telling the pens apart without names ([[Pen Physics]]; watch Gel Gundu against Steel Sir) Sheet to fill in: [[New Player Test]]
- [ ] Internal test, then closed test
- [ ] Lead approves publishing

## Done when

- [ ] The Play version installs and updates on two different phones

## Close this page

- [ ] Checked against the reference image or the live site
- [ ] Works on a real phone
- [ ] New files added to [[File Register]]
- [ ] Doubts and answers added to [[Decisions and Doubts]]
- [ ] Entry written in [[Record]]
- [ ] [[Status]] changed to **done**
