---
type: map
---
# Start Here

This vault is the full plan for **Pen Fighters**, a classroom pen-flicking game in **Godot 4.8**, with 3D models made in **Blender**. It connects every other file.

**The look:** a 3D classroom with a fixed camera (2.5D), and paper-style menus on top.
**Reference:** https://www.penfight.xyz, for looking at in a browser only. Everything in our game is made by us.
**This vault contains the plan only.** No game code has been written yet.

## Read in this order

1. [[Rules for the Team]]: how to work, and what needs the lead's approval
2. [[Setup]]: engine, tools, MCP servers and skills
3. [[Decisions and Doubts]]: open questions for the lead
4. [[Game Rules]], [[Look and Feel]] and [[Project Structure]]
5. [[Status]]: choose the next page

## Files that control the project

| File | Use it to |
|---|---|
| [[Status]] | see what is done, in progress or blocked |
| [[Record]] | write what was finished, and when |
| [[File Register]] | list every file in the plan and the game |
| [[Decisions and Doubts]] | ask questions and keep the answers |
| [[Site Reference Guide]] | check the live site when unsure |

## Screens, one file each

- [[Loading Screen]]: The first thing a player sees while the classroom loads
- [[Home Screen]]: The main menu: a notebook page lying over the classroom
- [[Home Menu]]: The paper drop-down under ≡
- [[Local Players]]: "Who's playing?" Set up 2 to 6 people on one device
- [[Player Card]]: Add a name and face for one player
- [[Pen Picker]]: Each player chooses a pen
- [[Match Desk]]: The game itself
- [[Match Moments]]: Big moments during a match
- [[Pause Menu]]: Opened by ≡ during a match
- [[Result Screen]]: Shown after a match
- [[Match Review]]: Details of the finished match
- [[Solo Entry]]: The entry sheet for the class championship
- [[Solo Championship]]: Eleven rivals in order, with pens at stake
- [[Pen Box]]: The orange tin that holds the player's pens
- [[Corridor Rooms]]: Extra rooms that open after the championship
- [[Friend Desk]]: Play a friend on another device
- [[Instant Match]]: Play somebody who is online now
- [[Class Ranking]]: The public ranking
- [[Sign In]]: Keep pens and progress on any device
- [[Tournaments]]: Tournament home page
- [[League Pages]]: Everything inside a league season
- [[Info Pages]]: How to play, terms, privacy, support and credits

## Systems

- [[Flick and Aim]]: Touch your pen, pull back, release
- [[Pen Physics]]: How pens slide, spin, hit and fall
- [[Turn and Round Flow]]: The order of a match, written as plain code
- [[Camera]]: A fixed view that sells the 2.5D look
- [[Rivals]]: Computer players for solo
- [[Save]]: Keep progress on the device
- [[Sound]]: Room, pens and crowd
- [[Online Play]]: Keep every device showing the same match
- [[Backend]]: Accounts, ranking, rooms and tournaments

## Art, made in Blender or 2D

- [[Classroom]]: The 3D room behind every screen
- [[Desk]]: The playing surface and the most-seen object
- [[Pens]]: The stars of the game
- [[Pen Box Model]]: The orange tin
- [[Faces]]: Portraits for players and rivals
- [[Paper and Icons]]: Flat art for menus

## Testing and release

- [[Test Plan]]: How we check the game
- [[Phone Performance]]: Keep it smooth and small
- [[Android Release]]: Get the game onto Google Play
- [[iPhone Release]]: Get the game onto the App Store

## Message to give Claude

Use **Claude agents only** on this project.

> Read `Plan/Start Here.md` and `Plan/Rules for the Team.md`. Open `Plan/Status.md` and take the first page that is not started and whose "Needs first" pages are done. Build only that page. Load the matching skills listed in `Plan/Setup.md`. If anything is unclear, open the live site in the browser with the `orca-cli` skill and look at that part before building. Look only: never download or read the site's files, code or data. Recreate everything as our own work, with no real brands. Test in the running game, tick each to-do only when it works, then complete "Close this page".
