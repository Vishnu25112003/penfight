---
type: decisions
---
# Decisions and Doubts

Back to [[Start Here]]. When a question is answered, write the answer and date here and update the page it affects.

## Waiting for the lead

| Question | Suggested answer | Needed before |
|---|---|---|
| Are the three rule choices right? | Yes, as written | [[Game Rules]] |
| May we enter a public name to study Solo on the site? | Use a made-up name | [[Solo Championship]] |
| Which backend, and what monthly budget? | Compare first | [[Backend]] |
| Do we run tournaments? | Decide after the first release | [[Tournaments]] |

| When will the logo be ready? | Use plain text until then | [[Android Release]] |
| Are the seven pen names right? | Yes, after a name search | [[Pens]] |
| Will a lawyer check the finished game? | Yes. A very close copy of the format can still be reported, even when every file is ours | [[Android Release]] |

## Waiting for the team

| Question | Suggested answer | Needed before |
|---|---|---|
| Which Android phone is the test phone? | One mid-range phone that somebody on the team has | [[Phone Performance]] |
| Which Android phones and versions can each person test on? | List them all | [[Test Plan]] |
| What is the lowest Android version we support? | Decide from that list | [[Android Release]] |

## Decided

| Decision | Date |
|---|---|
| The game is called **Pen Fighters**. The lead supplies the logo later | 25 December 2026 |
| No real brands anywhere. We use our own pen names and designs | 25 December 2026 |
| Match the reference format as exactly as possible, with everything in it made by us | 25 December 2026 |
| Look at the site in a browser only. Never take its files, code or data | 25 December 2026 |
| Claude agents only | 25 December 2026 |
| Build with Godot, and Blender for 3D models | 25 December 2026 |
| 3D world with a fixed camera, for the 2.5D look | 25 December 2026 |
| The team builds. This vault is the plan | 25 December 2026 |
| Plain file names, without numbers | 25 December 2026 |

## Doubts during building

| Date | Page | Question | Checked on the live site? | Answer |
|---|---|---|---|---|
| This machine has no Vulkan driver, so Godot uses OpenGL instead of the Mobile renderer. Install `vulkan-intel` (needs sudo)? | Yes: `sudo pacman -S vulkan-intel vulkan-icd-loader` | [[Look and Feel]] and [[Classroom]], so the look matches phones |

## Answered

| Question | Answer | Date |
|---|---|---|
| Install Blender 5.3 on the second machine? | Yes. Installed 5.3.1 in `~/.local/opt` | 25 Dec 2026 |
| Android SDK and export templates on the second machine? | No. Android builds and phone tests happen on the lead machine | 25 Dec 2026 |
