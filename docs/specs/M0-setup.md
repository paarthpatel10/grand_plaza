# Spec: Project Setup

| | |
|---|---|
| **Status** | Done |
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
- **Main scene:** a full-screen background colour and a centred label reading **"Grand Plaza"** (the working title).
- **Web export preset:** named "Web", with **Thread Support off** (single-threaded) so it works on itch.io without special server settings. Builds go to `build/web/`, which Git ignores.

## Numbers
*Not balance numbers; these are fixed technical settings.*

| Name | Value |
|---|---|
| Base resolution | 1280×720 |
| Background colour | Any calm, light placeholder colour, chosen during the build (the real look comes with the art pass) |
| Godot version | **4.8.stable.official** (`6b1d9928d`), installed at `C:\Godot\` |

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
- [x] Godot (standard, not .NET) is installed, and **Help → About** shows a 4.x stable version.
- [x] The project opens in Godot with **no errors** in the Output panel.
- [x] **Project Settings** show: renderer Compatibility; viewport 1280×720; stretch mode `canvas_items`; stretch aspect `expand`; orientation landscape.
- [x] All folders from `CLAUDE.md` exist.
- [x] Pressing **F5** runs the main scene: the background fills the window and the title label is centred.
- [x] Resizing the game window keeps the label centred and the background filling the window.
- [x] Export templates are installed, and a **Web** export preset exists with Thread Support **off**.
- [x] The web build runs in Chrome or Firefox, using **Remote Debug / Run in Browser** in the editor, or by exporting to `build/web/` and serving it locally.
- [x] In the browser's device view (F12 → device toolbar, e.g. a phone in landscape), the label is still centred and readable.
- [x] The project is committed to Git, and `.godot/` and `build/` are **not** in the commit.

## Technical notes
- Scene: `scenes/main.tscn` (root `Control` or `Node2D`, with a full-screen `ColorRect` and a centred `Label`).
- Settings live in `project.godot`; the export preset lives in `export_presets.cfg`. Both are committed (Godot 4.1+ keeps secrets out of `export_presets.cfg`).
- Touch works automatically: Godot turns taps into mouse clicks by default.

## Open questions
*None. Decided 2026-12-19:*
- The label reads "Grand Plaza".
- The background is any calm placeholder colour.
- Godot is the latest stable 4.x at install time, with the exact version recorded under Numbers. We stay on it until there's a good reason to upgrade.

## Playtest notes
- 2026-12-19: Developer checked every acceptance criterion in the editor, in the browser (Run in Browser) and in the browser's phone view. All passed.
- Export templates: only **Web** installed for now. Android comes later, in the Google Play phase.
- A command-line web export (`--export-debug "Web" build/web/index.html`) also works with no errors, and Git ignores `build/`.
- Nothing to play yet, so there's no gameplay feedback.

### Definition of Done
- [x] All acceptance criteria pass
- [x] No errors or warnings in the Output panel
- [x] Works in the Godot editor
- [x] Works in the web export (desktop browser)
- [x] Works with touch: the layout was checked in the browser's device view. There's nothing to tap yet.
- [x] Balance numbers in data files: N/A, there are no balance numbers in M0
- [x] Save and load still work: N/A until M6
- [x] Code readable with comments: N/A, no scripts yet (only settings and one scene)
- [x] A new player can understand it: N/A, title screen only
- [x] Spec status, playtest notes and change log updated
- [x] Progress log in `CLAUDE.md` updated
- [x] Committed to Git, and merged to `main` through a pull request

## Change log
| Date | Change |
|---|---|
| 2026-12-19 | Spec created (Draft). M0 has not started; Godot is not installed yet. |
| 2026-12-19 | Decided: the label reads "Grand Plaza", the background is a placeholder colour, Godot is the latest stable. Status → Ready. |
| 2026-12-19 | Build started on branch `m0-setup`. Godot 4.8 installed (checksum verified). Created `project.godot`, folders, `scenes/main.tscn` and the Web preset. Headless import and run: no errors. Status → In progress. |
| 2026-12-19 | All acceptance criteria verified by the developer, and the Definition of Done passed. Status → Done. |
