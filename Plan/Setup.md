---
type: setup
---
# Setup

Do this page first, on every machine that will build the game. Back to [[Start Here]].

## Engine and tools

**Second machine (25 December 2026):** Godot 4.8 (checksum checked), Git LFS 3.8.1 and uv 0.14 were installed into `~/.local/bin` without sudo. OpenJDK 17, Node and ffmpeg were already there. Blender 5.3.1 was installed into `~/.local/opt` (checksum checked), with the MCP for Blender addon enabled. Android builds were first planned for the lead machine only; on 26 December 2026 debug builds were set up here too: export templates in `~/.local/share/godot/export_templates/4.8.stable/` (checksum checked), the Android SDK in `~/.local/share/godot/android-sdk` (command-line tools, platform-tools, build-tools 36.1.0, platform 36), OpenJDK 17 and a debug key in `~/.local/share/godot/keystores/`. The test phone connects by wireless debugging; use the SDK's `adb`, not `/usr/bin/adb`. There is no Vulkan driver, so Godot falls back to OpenGL here. See [[Decisions and Doubts]].

**Third machine (Windows 11, 1 January 2027):** Godot 4.8 from winget; export templates, Android SDK, OpenJDK 17 and a debug key are in `%APPDATA%\Godot`. No Python and no Blender found on the PATH, so `probe.sh` and `make_pages.py` do not run here yet. In Git Bash set `GODOT` to the `..._console.exe` file, then the scripts in `tools/` and `game/tests/run_tests.sh` work.

"Lead machine" is what was found on the lead's computer on 25 December 2026.

| Tool | Version to use | Lead machine | Needed for |
|---|---|---|---|
| Godot (standard build, not .NET) | 4.8 stable | installed | the game |
| Godot export templates | 4.8 stable, exact match | Android only | builds. Add the full set for desktop or web |
| Blender | 5.3 | installed, 5.3.1 | desk, pens, room, props |
| Node.js and npx | current | installed | Godot MCP, skill installer |
| uv and uvx | current | installed | Blender MCP |
| ffmpeg | current | installed | sound and image conversion |
| Git | current | installed | version control |
| Git LFS | current | **missing** | `.blend`, `.glb`, `.png`, `.wav` files |
| OpenJDK | 17 | **missing** | Android builds |
| Android SDK | platform-tools, build-tools, platform | installed | Android builds |
| Mac with Xcode | current | not available | iPhone builds only |
| Obsidian | current | installed | reading this plan |

The lead machine has Intel UHD 730 graphics and 15 GB of memory. It is fine for this game, but close Blender while profiling Godot.

- [x] Install Godot 4.8 and run `godot --version`
- [x] Install the matching export templates (Editor > Manage Export Templates). Done on the second machine, 26 Dec 2026
- [x] Install Blender 5.3
- [x] Install Git LFS and run `git lfs install`
- [x] Install OpenJDK 17 and set its path in Godot's Editor Settings > Export > Android. Done on the second machine, 26 Dec 2026
- [x] Set the Android SDK path in the same place. Done on the second machine, 26 Dec 2026

## MCP servers

These let Claude work inside Godot and Blender. Use Claude agents only.

```bash
claude mcp add godot -s user -e GODOT_PATH=/usr/bin/godot -- npx -y @coding-solo/godot-mcp
claude mcp add blender -s user -e DISABLE_TELEMETRY=true -- uvx mcp-for-blender
claude mcp list
```

Change `GODOT_PATH` to the result of `which godot`.

**Blender needs its addon running every time:** open Blender, press N in the 3D view, open the "MCP for Blender" tab and press **Connect to MCP server**. If the tab is missing, install and enable the addon first. Keep its outside-asset options (Poly Haven, Sketchfab, Hyper3D, Hunyuan3D, Tripo) and telemetry consent **off**: every model is made by us.

- [x] Godot MCP answers with version 4.8
- [x] Blender addon installed and enabled
- [x] Blender MCP answers with Blender open and connected (tested 25 December on the second machine: the scene query answered)

## Skills

Run inside the project folder. Already done on the lead machine.

```bash
npx skills add gamedev-skills/awesome-gamedev-agent-skills -a claude-code -y
```

It installs 83 skills for many engines. **Use only these:**

| Work | Skills |
|---|---|
| Choosing a skill | `router` |
| Code and scenes | `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-resources` |
| 3D scene and materials | `godot-3d-essentials`, `godot-shaders`, `game-visuals`, `create-game-assets` |
| Flick and collisions | `godot-physics`, `physics-tuning`, `input-systems` |
| Screens | `godot-ui-control`, `game-ui-ux` |
| Motion and camera | `godot-animation`, `game-feel`, `camera-systems` |
| Sound | `godot-audio`, `audio-design` |
| Rivals | `game-ai` |
| Saving | `save-systems` |
| Online | `godot-multiplayer` |
| Tests, speed, builds | `godot-gdscript-headless-testing`, `performance-optimization`, `godot-export` |

Do not load the Unity, Unreal, Roblox, Phaser or other engine skills.

**Use `orca-cli` often.** It opens the reference site in a browser so you can look at a screen. It needs the Orca app. Anyone without Orca can use a normal browser. See [[Site Reference Guide]].

- [x] Game skills installed in the project folder
- [x] A new agent session can see `router` and `godot-physics`
- [x] `orca-cli` works, or a normal browser is agreed

## Create the game project

- [x] Create a Git repository in the project folder
- [x] Create the Godot project in `game/`, following [[Project Structure]]
- [x] Add LFS tracking for `*.blend *.glb *.png *.jpg *.wav *.ogg *.ttf`
- [x] Confirm that an empty scene runs from the editor
- [x] Confirm that an empty scene runs on a real Android phone. The classroom runs at 90 fps on the Galaxy F17 5G, 26 Dec 2026
- [x] Update [[Status]], [[Record]] and [[File Register]]
