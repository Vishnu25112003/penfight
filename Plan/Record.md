---
type: record
---
# Record

What was done, newest first. Back to [[Start Here]]. Add one entry each time a page is finished or work stops.

## Copy this for a new entry

```text
### Page name, date
- By:
- Finished:
- Files added or changed:
- Tested on:
- Compared with reference: yes / no, differences:
- Left to do or known problems:
```

## Entries

### Project Structure, 25 December 2026
- By: Claude
- Finished: all to-dos. Created the folders. `project.godot` now sets the Mobile renderer, Jolt, 120 Hz physics, physics interpolation, gravity 98, the physics layers desk/pens/floor/room, and stretch (1080 x 1920, canvas_items, expand). Added the App screen switcher with one empty screen, and a headless test runner (24 checks)
- Files added or changed: see [[File Register]]. Also Project Structure, Status, Record
- Tested on: this Linux machine. Tests pass with exit 0. Breaking one check on purpose gave exit 1, then it was restored. The main scene ran headless and in a window (540 x 960 window, 1080 x 1920 UI) with no script errors. The skill's project checker found 0 errors
- Compared with reference: does not apply
- Left to do or known problems: Godot cannot report the running physics engine, so Jolt is checked through its setting only. Windowed runs here use OpenGL until a Vulkan driver is installed

### Setup (in progress), Blender, 25 December 2026
- By: Claude
- Finished: installed Blender 5.3.1 (SHA-256 checked). Installed and enabled the MCP for Blender addon (its outside-asset options are off by default). Added the Blender MCP with telemetry turned off. Tested it live: Blender answered a scene query
- Files added or changed: Setup, Decisions and Doubts, Record, Status
- Tested on: this Linux machine
- Compared with reference: does not apply
- Left to do or known problems: the Android checks are on the lead machine only. The Vulkan driver question is still open

### Setup (in progress), 25 December 2026
- By: Claude
- Finished: installed Godot 4.8 stable (SHA-512 checked against the official list), Git LFS 3.8.1 and uv 0.14 into `~/.local/bin`. Ran `git lfs install`. Added the Godot MCP, which answers. Created `game/` with an empty scene that runs headless and in a window
- Files added or changed: `.gitattributes`, `game/project.godot`, `game/main.tscn`, `game/.gitignore`, `game/CREDITS.md`, Setup, Status, Decisions and Doubts, File Register
- Tested on: this Linux machine (Intel UHD 730). No phone yet
- Compared with reference: does not apply
- Left to do or known problems: Blender and the Blender MCP, Android SDK, export templates and the phone test. There is no Vulkan driver, so windowed runs fall back to OpenGL. Questions are in [[Decisions and Doubts]]

### New rules from the lead, 25 December 2026
- By: project lead, with Claude
- Finished: added the name Pen Fighters, Claude agents only, no real brands, look-only use of the site, and questions for the team about Android phones
- Files added or changed: Start Here, Rules for the Team, Setup, Site Reference Guide, Look and Feel, Project Structure, Decisions and Doubts, Pens, Pen Box Model, Paper and Icons, Flick and Aim, Phone Performance, Android Release, and seven reference images
- Tested on: links checked
- Compared with reference: does not apply
- Left to do or known problems: during the first review, Claude also read some of the site's public page files. The colours taken from them were replaced with our own, the downloaded copies were deleted, and player names in the images were blurred

### Plan, 25 December 2026
- By: project lead, with Claude
- Finished: reviewed the live site, played one full local match, wrote this vault, installed the game skills in the project folder
- Files added or changed: everything in `Plan`, `.claude/skills` and `skills-lock.json`
- Tested on: Godot MCP answered with version 4.8. Blender MCP is configured but not tested, because Blender was closed
- Compared with reference: does not apply
- Left to do or known problems: solo matches, online matches, sign-in and the extra rooms were not seen. See [[Site Reference Guide]]
