# Project Brief: Grand Plaza: Mall Tycoon (working title)

This file explains what we are building, why, and how we work. Read it fully before making changes.

Related documents:
- `PROJECT_VISION.md`: the long-term vision and commercial ambitions.
- `V1_SPEC.md`: the detailed design of version 1, the version we are building now.
- `docs/specs/`: one spec per feature or milestone (start from `docs/specs/_TEMPLATE.md`).
- `docs/DEFINITION_OF_DONE.md`: the checklist every feature must pass.
- `docs/plans/`: one implementation plan per milestone (written in the Plan step).
- `VISUAL_STYLE_REFERENCE.md` and `docs/references/`: the art direction, approved mockups and inspiration images (see `docs/references/README.md`).

**Where we are now:** M0, M1 and M2 are done (M2 is merged once its pull request is). Next: **M3 (Economy and days)**, starting with its spec. Run the tests with F6 on `tests/run_tests.tscn`, or with `"C:/Godot/Godot_v4.8-stable_win64_console.exe" --path . --scene res://tests/run_tests.tscn`. Note: after adding a new `class_name` script, run `--headless --path . --import` once before running the tests from the command line.

---

## Development Workflow

- **Every feature has a spec in `docs/specs/` before any code is written.** `V1_SPEC.md` is the big picture; each milestone spec turns its part into specific, testable rules.
- **The loop is: Spec → Plan → Build → Verify → Playtest → Update.**
  - **Spec:** write or refine the spec with me, and ask me questions to fill gaps.
  - **Plan:** read the spec, explain your plan in simple words, and wait for my OK.
  - **Build:** work in small steps; the game must still run after each step.
  - **Verify:** tell me exactly how to check each acceptance criterion. I tick them myself.
  - **Playtest:** I play it, and we write playtest notes in the spec.
  - **Update:** fix issues, update the spec's change log and status, update the progress log, and commit.
- **Never start coding a feature whose spec status isn't "Ready".**
- Specs define rules and limits. Numbers are starting values to tune by playing, and playtest notes may change the spec. That's expected.
- Quick experiments are allowed without a spec, but **only when I ask for one**, and they don't get merged without a spec.
- A feature is done only when it passes **`docs/DEFINITION_OF_DONE.md`**.

### Git branches (simple "branch per milestone" flow)

- **`main` always holds a working, playable game.** Game code reaches `main` only after it passes the Definition of Done.
- **Each milestone or feature gets its own branch**, named like `m0-setup` or `m1-building`. Commit each small Build step there; a branch may be messy or half-finished.
- **When the work passes the Definition of Done**, merge it into `main` through a **pull request** on GitHub, with the ticked checklist in the pull request description. The spec's status becomes "Done" at the same moment.
- **Docs-only changes** (specs, CLAUDE.md, notes) may be committed straight to `main`.
- **Tag shared builds**, e.g. `v0.1-itch`, so we can always find exactly what testers played.
- No Git Flow (`develop` / `release` / `hotfix` branches): too much overhead for a solo project.
- Remote: `origin` → `github.com/paarthpatel10/grand_plaza`.

---

## Vision (agreed on 2026-12-19)

**Pitch:** Build a cozy mall in India and run every shop yourself (upgrade the grill, plan the marketing, choose the menu), then grow your mall business across the world.

- **Working title:** **GRAND PLAZA** as the large logo text, **MALL TYCOON** as a smaller subtitle. ("Mall Tycoon" is also the name of an existing game series, so check the trademark before any public store release.)
- **Audience:** casual players and tycoon fans worldwide, on web and mobile. India is the first market and setting.
- **Headline feature:** **Run each shop yourself.** Every shop has the same core levers (Equipment, Marketing, Products, Level), plus one small unique twist per shop type. Players don't just place shops, they run them.
- **Other signature features:** readable customers (tap anyone to see what they think and why), and a real local flavour in each city.
- **Locations:** everyone starts in **India**. Growing the mall unlocks new cities (for example USA, London, Japan), each with its own shops, culture and events. All prototypes are built in India first.
- **Difficulty:** soft failure. There is no game over, but bad decisions hurt (money dips, customers leave unhappy, the mall rating drops).
- **Sessions:** fun in 5 minutes. After v1: a "While you were away" summary with small, capped offline earnings.
- **Tone and art:** cozy with light humour (funny customer thoughts), in **warm pixel art**: the whole mall on one screen as a side view, with visible shop interiors. See `VISUAL_STYLE_REFERENCE.md` and the approved mockup `docs/references/mockup_C_style_reference.png`. Until the core game works we keep simple placeholder art; the detailed art pass comes once only the art is left.
- **Money:** optional rewarded ads and cosmetics. **Never forced ads, never pay-to-win.** A paid PC/Steam version is possible later.
- **Constraints:** solo developer, first game, 10–20 hours per week, Windows only (no Mac yet).
- **6-month goal (around June 2027):** a polished web demo on itch.io or CrazyGames, played by real strangers who give feedback.

---

## 1. The idea in one paragraph

A 2D mall-management tycoon game. The player starts with an empty building, places shops on floors, hires staff, attracts customers, and grows a small mall into a busy multi-floor shopping centre. The fun comes from watching customers move around, reading why they are happy or unhappy, and making smart decisions to balance **customer happiness**, **staff**, and **profit**.

The game is **inspired by the genre** of classic browser mall builders (such as Shop Empire 2), but it is an **original game** with its own name, art, text, and improvements.

---

## 2. Originality rules (important)

We are making an original game in a well-known genre, **not a clone**.

- **Allowed:** general genre mechanics such as building floors, placing shops, hiring staff, cleanliness, power failures, shoplifters, customer satisfaction, and money management.
- **Never copy:** the name "Shop Empire", or any of its art, sprites, music, sound effects, in-game text, level designs, UI layouts, or code.
- **No reverse-engineering:** do not decompile or extract anything from Shop Empire or any other game. We learn from the genre by playing and observing, then design our own systems and numbers.
- **Avoid names that echo "Shop Empire"** (for example "Mall Empire").
- All names, art, and text in this project must be original. Placeholder art should be simple shapes or our own drawings.
- Reason: the game will be published on app stores, and Apple and Google reject copycat apps.

---

## 3. About the developer (how to help me)

- I am a **solo developer** and this is **my first game**.
- I am new to Godot and to game programming.
- So, please:
  - Explain what you are doing and **why**, in simple language.
  - Keep code simple and readable over clever. Add short comments.
  - Work in **small steps**. After each step the game should still run.
  - After each change, tell me **how to test it** in the Godot editor (what to press and what I should see).
  - If something needs to be done in the Godot editor by hand (creating nodes, setting properties), give me clear step-by-step instructions.
  - Do not add features outside the current milestone without asking me first.

---

## 4. Platforms and release plan

1. **Web browser first** for easy testing and sharing (itch.io).
2. **Web game portals** next (CrazyGames, Poki) to reach real players.
3. **Android (Google Play)** after that, with touch polish and monetization.
4. **iOS (App Store)** last. This needs a Mac for the final build, which I don't have yet.
5. **PC (Steam)**: maybe, later, as a paid version once players love the game. Not planned in detail yet.

The same Godot project must work for all of these. Do not build anything that only works on one platform without discussing it first.

---

## 5. Technical decisions (fixed unless I say otherwise)

| Topic | Decision |
|---|---|
| Engine | **Godot 4.x**, latest stable version (4.3 or newer) |
| Language | **GDScript only.** No C#, because C# can't export to web in Godot 4. |
| Renderer | **Compatibility** renderer (required for web, and good for low-end phones) |
| Web export | Single-threaded export (default since Godot 4.3), so it works on itch.io without special headers |
| View | 2D side view (cross-section) of the mall, like a dollhouse |
| Orientation | **Landscape** |
| Base resolution | 1280×720, with stretch mode `canvas_items` and aspect `expand` |
| Input | **Touch-first.** Large buttons. No features that need hover or right-click. Mouse clicks act like taps. |
| Saving | Save to `user://` as JSON. Also include **Export save / Import save** (copy as text) because browser storage can be cleared. |
| Data | Shop types, prices, staff, and balance numbers live in **data files** (Godot Resources or JSON), not hard-coded in scripts, so balancing is easy. |
| Plugins | Prefer built-in Godot features. Ask before adding any plugin. |
| Size | Keep the download small: compressed images and short audio loops. |

**Development machine:** Windows laptop, 16 GB RAM, GTX 1650 4 GB. No Mac.

### Suggested folder structure
```
res://
  scenes/        # .tscn scene files (mall, floor, shop, customer, ui)
  scripts/       # .gd scripts
  data/          # shop definitions, balance values
  ui/            # UI scenes and themes
  assets/
    art/
    audio/
    fonts/
docs/
  DEFINITION_OF_DONE.md   # checklist every feature must pass
  specs/                  # one spec per feature/milestone
    _TEMPLATE.md
```

---

## 6. Core gameplay loop

1. Player **builds** shops on floor slots (costs money).
2. **Customers** arrive with a budget and a shopping wish (e.g. chai, sweets, clothes, a phone).
3. Customers **walk** to shops that match their wish, **buy** things, and the shop earns money.
4. Customers produce **litter** and can get **unhappy** (dirty mall, long walk, nothing they want, too crowded).
5. The player **hires staff** (e.g. cleaners) and, after v1, **runs and upgrades** each shop to keep customers happy.
6. Happy customers mean more visitors and more money, so the player can **expand** (more shops, more floors).
7. Each in-game **day** ends with a summary: income, expenses, customer happiness.

---

## 7. Version 1 scope (MVP): build this first

Keep version 1 small. The goal is a fun, playable core. The full details are in **`V1_SPEC.md`**.

**Included in v1:**
- One building in **India** with **2 floors** connected by stairs.
- A grid of **shop slots** on each floor. Tap a slot to build a shop.
- **4 shop types with Indian flavour:** Chai Stall, Sweet Shop, Kurta Shop and Phone Store. Each has a build cost, item price and capacity.
- **Customers** that spawn at the entrance, have a budget and a wish, walk to a matching shop, buy, and leave.
- **Money** shown at the top of the screen. Shops earn money and staff cost wages.
- **Day cycle:** for example, a day lasts about 3 real minutes, followed by an end-of-day summary.
- **Litter and a Cleaner** staff member who walks around and cleans.
- **Customer happiness:** a simple score shown with a face or emoji above each customer, plus a mall-wide average.
- **Tap a customer** to see their name, wish, budget, and mood reason (e.g. "Too dirty!"). This is one of our key improvements.
- **Speed controls:** Pause, 1×, 2×, 3×.
- **Save and load**, including export and import of the save.
- Placeholder art (colored rectangles and simple shapes are fine).

**Not in v1** (see the later list):
the "run each shop yourself" system (it comes right after v1), shop upgrades beyond level 1, offline earnings, other cities, elevators, power failures, security, shoplifters, events, monetization, sound polish.

**Prepare for what comes next, without building it yet:** shops are stored as data with a `level` field, and customers pick shops with a simple scoring function. That way the shop-management system can plug in later without a rewrite.

---

## 8. Later features (after v1 is fun)

Roughly in priority order:
1. **Run each shop yourself** (the headline feature, milestone M8). Each shop has shared levers: **Equipment** upgrades, **Marketing** to attract more customers, **Products** to choose what it sells, and **Level** for an overall boost. Each shop type also gets one unique twist. Customer thoughts react to upgrades (e.g. "This new grill makes amazing burgers!").
2. Offline earnings: a "While you were away" summary, small and capped (e.g. 2–4 hours at reduced income)
3. More floors, escalators and elevators
4. Technicians and power failures
5. Security staff and shoplifters
6. Customer personalities and traits (budget shopper, window shopper, VIP)
7. Events and seasons (festival rush such as a Diwali sale, monsoon days)
8. Stock and suppliers (shops can run out of stock)
9. New cities unlocked by growing the mall (e.g. USA, London, Japan), each with its own shops, culture and events
10. Decorations that affect happiness
11. Achievements
12. Sound effects and music
13. Monetization for the Android release: cosmetics and **optional** rewarded ads only. **Never forced ads, no pay-to-win.**
14. Cloud saves

---

## 9. Design pillars (use these to make decisions)

1. **Readable at a glance:** the player should always see *why* something is happening.
2. **Short sessions:** fun in 5 minutes, satisfying over weeks.
3. **Calm but busy:** lively mall, no stressful fail states early on.
4. **Fair:** never pressure the player to pay.
5. **Works everywhere:** web, Android, iOS from the same project.
6. **You run the shops, not just place them:** every shop should offer meaningful choices, but they must fit on one simple screen.

---

## 10. Milestones

Each milestone should end with something I can play.

- **M0. Setup:** Godot project created with the settings above, folder structure, and an empty main scene that runs in the browser.
- **M1. Building:** mall background, 2 floors, shop slots, tap to build a shop, money goes down.
- **M2. Customers:** customers spawn, walk to a matching shop, buy, leave, and money goes up.
- **M3. Economy and days:** day timer, wages, end-of-day summary screen.
- **M4. Cleanliness:** litter appears, cleaner staff, happiness affected by dirt.
- **M5. Info and controls:** tap a customer for details, speed controls, basic UI polish.
- **M6. Save system:** save, load, export and import.
- **M7. Web release:** export to web and upload to itch.io for friends to test.

*Version 1 is complete after M7.*

- **M8. Run each shop yourself (first version):** a shop panel with the shared levers, starting with one or two shop types. This milestone tests the game's headline promise, so we get to it quickly after v1 and plan it in detail first.

---

## 11. Open questions (to decide later)

- Trademark check on "Mall Tycoon" before any public store release
- Currency shown in game (₹ for India, or one neutral in-game currency for all cities)
- Each shop type's unique twist (decide while planning M8)
- Offline earnings cap and the goals that unlock each new city
- Which cities come after India, and in what order
- Exact numbers for prices, wages and day length (we will tune these by playing)

---

## 12. Progress log

Update this section at the end of each work session.

- **2026-12-19:** Research and planning only, no code yet.
  - Reviewed `PROJECT_VISION.md`: feasibility, risks and architecture.
  - Ran a vision interview, which set the working title, India-first setting, headline feature, art style and tone.
  - Wrote `V1_SPEC.md`.
  - Godot is **not installed yet**: get the standard (non-.NET) build from godotengine.org.
  - Next step: M0, once Godot is installed.
- **2026-12-19 (later):** Set up the spec-driven workflow, still no game code.
  - Created the Git repository and `.gitignore`.
  - Added `docs/DEFINITION_OF_DONE.md` and `docs/specs/_TEMPLATE.md`.
  - Wrote specs for M0 and M1, answered all their open questions, and moved both to **Ready**.
  - Pushed to GitHub (`paarthpatel10/grand_plaza`) and added the branch-per-milestone rules.
  - Next step: install Godot, then Plan M0 on branch `m0-setup`.
- **2026-12-19 (evening): M0 done ✅**
  - Installed Godot **4.8.stable** at `C:\Godot\` (checksum verified). Only the Web export templates are installed so far.
  - Moved the project from OneDrive to **`C:\Dev\grand_plaza`**.
  - Built M0 on branch `m0-setup`: project settings, folders, main scene with the "Grand Plaza" title, and the Web preset (single-threaded).
  - Verified in the editor, the browser and the phone view. The Definition of Done passed, and it was merged to `main` through a pull request.
  - Next step: **M1 (Building)**. The spec is Ready, so we start with the Plan step on branch `m1-building`.
- **2026-12-19/20: M1 done ✅** (branch `m1-building`, pull request to `main`)
  - Plan: `docs/plans/2026-12-19-M1-building.md`. Built in 6 small steps.
  - **Data and logic:** data files (`data/shops.json`, `data/balance.json`); autoloads `GameData` and `Economy`; `MallModel` with one safe `try_build()` rule.
  - **Screen:** mall and slot scenes, money bar with a floating cost, build menu, shop info panel. All tap rules live in `scripts/main.gd`.
  - **Tests:** a home-made runner, `tests/run_tests.tscn`, with 40 tests. Run it **with a window** (F6 in the editor), because headless Godot doesn't deliver clicks. A test that crashes or logs an unexpected error fails.
  - **Web export fixes:** the `data/*.json` files are included, and `build/` and `tests/` are left out. `build/.gdignore` stops old builds being packed into new ones.
  - Added the Godot MCP server (`godot`, local scope) for running the game and reading errors. It can't take screenshots or run fast-closing scenes, so tests run from the command line.
  - Small known issues are listed in the M1 spec's playtest notes. **For M5:** pausing must not block taps.
  - Next step: **art-style session** (pick an original look from reference games), then Spec/Plan **M2 (Customers)**.
- **2026-12-20: Art-style session done** (docs only, committed to `main`)
  - Chose **mockup C**: warm pixel art from `VISUAL_STYLE_REFERENCE.md`, the whole mall on one screen, shops with visible interiors, and small people (about 22 px) with a bigger tap area.
  - Saved the references in `docs/references/`: the concept image, mockup A (an earlier option) and mockup C (chosen).
  - Reference screenshots of other games stay local in `refrence images/`, which is gitignored and must never be committed or shipped.
  - The detailed art pass waits until the core game is done. Until then: placeholder shapes in C's palette and layout.
  - To fix before release: the tagline "MAKE IT AN EMPIRE" in the style document echoes "Shop Empire".
  - Wrote the **M2 (Customers)** spec and marked it **Ready**. The answers: mood faces show in M2, a walkway strip under each floor, customers stand at the door while served, at most 30 customers at once.
  - Tidied the docs: the art references have clear names and an index (`docs/references/README.md`), `docs/` is hidden from Godot so its images stay out of the web build, and the older docs now say pixel art instead of flat 2D.
  - Next step: **Plan M2** on branch `m2-customers`.
- **2026-12-20: M2 done ✅** (branch `m2-customers`, pull request to `main`)
  - Plan: `docs/plans/2026-12-20-M2-customers.md`. Built in 6 steps, then one final review.
  - **Simulation:**
    - `GameClock` autoload: 10 ticks per second, `speed` ready for M5.
    - `CustomerSim`: one customer's data.
    - `CrowdSim`: spawning, choosing a shop with `score_shop()`, walking and stairs, serving, queues, patience, paying.
    - `WalkGeometry`: routes and queue spots.
    - `Economy.earn`.
  - **Screen:**
    - Walkway strips under each floor.
    - `CustomerView`: placeholder figures with drawn mood faces (no emoji on web) and a progress bar while being served.
    - `CrowdView`: smooth movement and the green "+price" floats.
    - Debug panel (FPS, +200 customers), shown only in debug builds.
  - **Tests:** 80 passing.
  - **Bugs fixed while verifying:**
    - Customers being served shook. Found by the developer.
    - Queueing customers teleported. Found by the final review.
  - **Performance:** 144 FPS with about 150 customers, about 95 FPS with about 300.
  - **Lesson:** never stop processes by port. The Godot editor's Run-in-Browser server uses port 8060.
  - Next step: **Spec M3 (Economy and days)**.
