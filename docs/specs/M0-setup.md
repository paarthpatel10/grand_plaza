# Spec: Project Setup

| | |
|---|---|
| **Status** | Draft |
| **Milestone** | M0 |
| **Related** | `CLAUDE.md` sections 5 and 10, `V1_SPEC.md` section 11 |

## Goal
Create an empty Godot project with all the technical settings from `CLAUDE.md`, so every later milestone starts from a solid base that already runs in a web browser. Getting the web export working on day one means we find any browser problems early, while the project is tiny.

## Player story
As a player, I can open the game in my browser and see a title screen, so I know the game loads and runs.
*(This is really a developer story: "As the developer, I have a project that runs in the editor and in the browser.")*

## Rules and behavior
- **Engine:** Godot 4.x, the latest stable **standard** build (not .NET). GDScript only.
- **Renderer:** Compatibility (`rendering/renderer/rendering_method = gl_compatibility`). This is the only renderer that runs on the web.
- **Window:** base size 1280×720, landscape.
- **Stretch:** mode `canvas_items`, aspect `expand`, so the game scales to any screen and uses extra space on wide phones.
- **Folders:** `scenes/`, `scripts/`, `data/`, `ui/`, `assets/art/`, `assets/audio/`, `assets/fonts/`. Empty folders get a `.gitkeep` file so Git keeps them.
- **Main scene:** a full-screen background colour and a centred label showing the working title.
- **Web export preset:** named "Web", with **Thread Support off** (single-threaded) so it works on itch.io without special server settings. Builds go to `build/web/`, which Git ignores.

## Numbers
*Not balance numbers; these are fixed technical settings.*

| Name | Value |
|---|---|
| Base resolution | 1280×720 |
| Background colour | A calm, light colour (exact value: see Open questions) |

## UI and feedback
- One screen: background colour plus the title label, centred and readable on both phone and desktop.
- No buttons yet.

## Edge cases
- **Browser window resized:** the label stays centred and the background still fills the screen.
- **Very wide or tall screens** (phone 20:9, tablet 4:3): no black bars cut through the label, and nothing is cut off.
- **Browser blocks the game** (old browser without WebGL 2): Godot shows its own error page. That's acceptable for M0.

## Out of scope
- Any gameplay, buttons, sound, saving, or uploading to itch.io (that's M7).

## Acceptance criteria
- [ ] Godot (standard, not .NET) is installed, and **Help → About** shows a 4.x stable version.
- [ ] The project opens in Godot with **no errors** in the Output panel.
- [ ] **Project Settings** show: renderer Compatibility; viewport 1280×720; stretch mode `canvas_items`; stretch aspect `expand`; orientation landscape.
- [ ] All folders from `CLAUDE.md` exist.
- [ ] Pressing **F5** runs the main scene: the background fills the window and the title label is centred.
- [ ] Resizing the game window keeps the label centred and the background filling the window.
- [ ] Export templates are installed, and a **Web** export preset exists with Thread Support **off**.
- [ ] The web build runs in Chrome or Firefox, using **Remote Debug / Run in Browser** in the editor, or by exporting to `build/web/` and serving it locally.
- [ ] In the browser's device view (F12 → device toolbar, e.g. a phone in landscape), the label is still centred and readable.
- [ ] The project is committed to Git, and `.godot/` and `build/` are **not** in the commit.

## Technical notes
- Scene: `scenes/main.tscn` (root `Control` or `Node2D`, with a full-screen `ColorRect` and a centred `Label`).
- Settings live in `project.godot`; the export preset lives in `export_presets.cfg`. Both are committed (Godot 4.1+ keeps secrets out of `export_presets.cfg`).
- Touch works automatically: Godot turns taps into mouse clicks by default.

## Open questions
- **Title text on the label:** "Project Mall" (from the workflow instructions), or "Grand Plaza" (the working title agreed in the vision interview and now in `CLAUDE.md`)?
- **Background colour:** pick now, or use any calm placeholder colour until the art pass?
- **Godot version:** which exact 4.x version to standardise on. We'll record it here after installing.

## Playtest notes
-

## Change log
| Date | Change |
|---|---|
| 2026-12-19 | Spec created (Draft). M0 has not started; Godot is not installed yet. |
