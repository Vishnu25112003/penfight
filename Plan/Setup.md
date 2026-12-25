---
type: setup
---
# Setup

Do this page first, on every machine that will build the game. Back to [[Start Here]].

## Engine and tools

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

- [ ] Install Godot 4.8 and run `godot --version`
- [ ] Install the matching export templates (Editor > Manage Export Templates)
- [ ] Install Blender 5.3
- [ ] Install Git LFS and run `git lfs install`
- [ ] Install OpenJDK 17 and set its path in Godot's Editor Settings > Export > Android
- [ ] Set the Android SDK path in the same place

## MCP servers

These let Claude work inside Godot and Blender. Use Claude agents only.

```bash
claude mcp add godot -s user -e GODOT_PATH=/usr/bin/godot -- npx -y @coding-solo/godot-mcp
claude mcp add blender -s user -- uvx mcp-for-blender
claude mcp list
```

Change `GODOT_PATH` to the result of `which godot`.

**Blender needs its addon running every time:** open Blender, press N in the 3D view, open the "MCP for Blender" tab and press **Connect to MCP server**. If the tab is missing, install and enable the addon first.

- [ ] Godot MCP answers with version 4.8
- [ ] Blender addon installed and enabled
- [ ] Blender MCP answers with Blender open and connected (on 25 December it was configured, but Blender was closed, so this is **not yet tested**)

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

- [ ] Game skills installed in the project folder
- [ ] A new agent session can see `router` and `godot-physics`
- [ ] `orca-cli` works, or a normal browser is agreed

## Create the game project

- [ ] Create a Git repository in the project folder
- [ ] Create the Godot project in `game/`, following [[Project Structure]]
- [ ] Add LFS tracking for `*.blend *.glb *.png *.jpg *.wav *.ogg *.ttf`
- [ ] Confirm that an empty scene runs from the editor
- [ ] Confirm that an empty scene runs on a real Android phone
- [ ] Update [[Status]], [[Record]] and [[File Register]]
