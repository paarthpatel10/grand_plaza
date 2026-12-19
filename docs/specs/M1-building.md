# Spec: Building Shops

| | |
|---|---|
| **Status** | Done |
| **Milestone** | M1 |
| **Related** | `CLAUDE.md` sections 7 and 10, `V1_SPEC.md` sections 3, 4 and 8 |

## Goal
Show the mall for the first time and let the player build shops in it. Building is the player's main decision in the game, so it has to feel quick, clear and satisfying: tap a slot, pick a shop, watch it appear and the money go down.

## Player story
As a player, I tap an empty space in my mall, choose a shop I can afford, and see it appear straight away with my money going down, so I can start shaping my mall.

## Rules and behavior
- The mall has **2 floors** (Ground and First) with **4 shop slots each** (8 in total).
- The **stairs** (right end) and the **entrance** (left end of the ground floor) are drawn but do nothing yet.
- Every slot is either **empty** or holds **one shop**.
- Tapping an **empty slot** opens the **build menu** for that slot, listing every shop type with its name and cost.
- Choosing a shop you **can afford** builds it at once, **with no confirmation step**: the slot shows the shop, the cost is taken from your money, and the menu closes. (If mis-taps become a problem in playtesting, we revisit this.)
- A shop you **cannot afford** is greyed out with a reason ("Need 1,500"), and tapping it does nothing.
- Money can **never go below zero** by building.
- Shops are placed instantly (no construction time) and start at `level = 1`.
- You can build the **same shop type more than once** (e.g. two Chai Stalls).
- Tapping an **occupied slot** opens a small **shop info panel** showing the shop's name, with a **Close** button. No demolish yet.
- **Only one menu or panel is open at a time.** Tapping outside it, or its **Close** button, closes it.
- Tapping **another empty slot** while the build menu is open **moves the menu** to the newly tapped slot.
- Building **works while the game is paused** (pause itself arrives in M5).
- Mall state is **not saved** yet; closing the game resets it (saving arrives in M6).

## Numbers
*Starting values, to be tuned by playtesting.*

| Name | Starting value | Data file |
|---|---|---|
| Starting money | 5,000 | `data/balance.json` |
| Chai Stall cost | 1,000 | `data/shops.json` |
| Sweet Shop cost | 1,500 | `data/shops.json` |
| Kurta Shop cost | 2,500 | `data/shops.json` |
| Phone Store cost | 4,000 | `data/shops.json` |
| Slots per floor / floors | 4 / 2 | `data/balance.json` |
| Currency symbol | "" (empty, so plain numbers) | `data/balance.json` |

## UI and feedback
- **Top bar:** money as a plain number with thousands separators (e.g. "5,000"). The symbol comes from the currency setting in the data file, so ₹ or a game coin can be added later without code changes.
- **Empty slot:** a clearly tappable outlined box, perhaps with a "+" in it.
- **Build menu:** one large button per shop, showing a colour swatch, name and cost. Unaffordable shops are greyed out, with "Need X" in place of or under the cost.
- **On build:** the slot fills with the shop's colour and name; the money updates immediately, with a short red "−1,000" floating above the money.
- **Touch-friendly:** every tappable thing is at least **64×64 px** at the 1280×720 base size. No hover-only effects, no right-click. A pressed state shows on tap.
- No sound in M1.

## Edge cases
- **Can't afford anything:** the menu still opens, all shops are greyed out, and nothing can be built.
- **Exactly enough money:** building is allowed, and the money becomes 0.
- **Tapping an occupied slot:** opens the shop info panel, never the build menu.
- **Double-tapping a shop button quickly:** builds **once** and charges **once**.
- **Tapping a different empty slot while the menu is open:** the menu moves to the new slot, and nothing is built or charged.
- **Tapping an occupied slot while the build menu is open:** the build menu closes and that shop's info panel opens.
- **Game paused:** building still works and money updates immediately. Pause doesn't exist until M5, so this is **tested in M5**.
- **Different screen shapes** (16:9 desktop, 20:9 phone, 4:3 tablet): the whole mall and the top bar are visible, nothing is cut off, and the slots are still big enough to tap.
- **Mouse vs touch:** both behave the same. A tap is a click.

## Out of scope
- Customers, sales or income (M2)
- Demolishing or moving shops (later)
- A pause button (M5)
- Shop upgrades and levels above 1
- More floors
- Scrolling or zooming
- Saving
- Sounds
- Final art

## Acceptance criteria
- [x] On start, the mall shows 2 floors with 4 empty slots each, plus the stairs and the entrance.
- [x] The top bar shows **5,000** on start, read from `data/balance.json`.
- [x] Tapping an empty slot opens the build menu listing all 4 shops with names and costs from `data/shops.json`.
- [x] Choosing an affordable shop places it in **that** slot, reduces money by exactly its cost, and closes the menu.
- [x] With 1,200 money, Chai Stall can be built, and Sweet Shop, Kurta Shop and Phone Store are greyed out showing "Need …". Tapping a greyed shop changes nothing.
- [x] With exactly 1,000 money, a Chai Stall can be built and the money shows 0.
- [x] Money never shows a negative number after any sequence of taps.
- [x] Double-tapping a shop button quickly builds one shop and charges once.
- [x] Tapping an occupied slot opens a small panel with that shop's name and a Close button, and **not** the build menu.
- [x] Building two shops of the same type (e.g. two Chai Stalls) works, and each is charged separately.
- [x] With the build menu open for one slot, tapping another empty slot moves the menu to the new slot, and money doesn't change.
- [x] Tapping outside the menu, or its Close button, closes it without spending money.
- [x] Only one menu or panel is ever open at a time.
- [x] Changing a cost in `data/shops.json` and re-running changes the cost in the game, with **no** script edits.
- [x] Everything above works with a **mouse** in the editor (F5) and in the web export.
- [x] Everything above works with **touch** in the browser's device view (or on a phone): buttons are easy to hit, and there are no hover-only effects.
- [x] At 16:9, 20:9 and 4:3 window shapes, the whole mall and the money are visible and nothing overlaps.
- [x] No errors or warnings in the Output panel during any of the above.

## Technical notes
- **Data files:** `data/shops.json` (id, name, category, colour, build cost, plus price, capacity and serve time for M2) and `data/balance.json` (starting money, floors, slots per floor).
- **Autoloads:**
  - `GameData` loads the JSON files.
  - `Economy` owns the money and emits `money_changed`. Its `try_spend(amount)` returns true or false, so a shop can never be built without paying.
- **Simulation vs view:** `MallModel` (plain data: floors, slots, which shop is in each) is separate from `scenes/mall.tscn` and `scenes/shop_slot.tscn`, which only draw. UI lives in `ui/hud.tscn` and `ui/build_menu.tscn`.
- Use `Button` / `Control` nodes for anything tappable; they handle mouse and touch the same way.

## Open questions
*None. Decided 2026-12-19:*
- Occupied slot → info panel (name + Close).
- Building is allowed while paused (tested in M5).
- Tapping another empty slot moves the menu there.
- Duplicate shop types are allowed.
- No confirmation step when building.
- Money shows as plain numbers; the symbol is a data setting. (The long-term currency choice is still open in `CLAUDE.md`.)

## Playtest notes
- 2026-12-20: Developer checked every acceptance criterion in the editor (F5), in the browser (Run in Browser), and in the browser's device view (phone landscape for touch; 20:9 phone and 4:3 tablet shapes). All passed.
- Automated tests: 40 passing (`tests/run_tests.tscn`, run without `--headless`; F6 in the editor). They cover the data files, money rules, the build rule, the drawn mall, and the whole tap flow, including real simulated mouse clicks.
- A fresh whole-branch code review found no critical issues. Its one important finding (the test runner reported a crashed test as PASS) was fixed.
- Known small issues, left for later:
  - The red floating cost rises far enough that its top is slightly cut off by the window edge while it fades.
  - Long shop names don't wrap or clip in slots and menu buttons.
  - Close-button styles are duplicated in two scenes; a shared Theme can fix this during the art pass.
  - Badly broken shops.json entries give a generic error instead of a clear GameData message.
- **For M5:** pausing must not block taps (building works while paused). The UI will need process_mode Always.
- Art: the developer wants a richer genre look (references: Shop Empire 2, Mega Mall Story). An original art-style session is planned before M2.

### Definition of Done
- [x] All acceptance criteria pass
- [x] No errors or warnings in the Output panel
- [x] Works in the Godot editor
- [x] Works in the web export (desktop browser)
- [x] Works with touch: checked in the browser's device view
- [x] Balance numbers in data files: costs, starting money and mall size are in `data/shops.json` and `data/balance.json`
- [x] Save and load still work: N/A until M6
- [x] Code readable with short comments explaining the why
- [ ] A new player can understand it: not yet tested with someone new (developer-only playtest so far)
- [x] Spec status, playtest notes and change log updated
- [x] Progress log in `CLAUDE.md` updated
- [ ] Committed to Git, and merged to `main` through a pull request (pull request opened)

## Change log
| Date | Change |
|---|---|
| 2026-12-19 | Spec created (Draft). |
| 2026-12-19 | Decided: occupied-slot info panel, building while paused, menu moves between slots, duplicates allowed. Added matching acceptance criteria. |
| 2026-12-19 | Decided: no confirmation step, plain-number money with the symbol set in data. Status → Ready. |
| 2026-12-19 | Plan written (`docs/plans/2026-12-19-M1-building.md`) and approved. Build started on branch `m1-building`. Status → In progress. |
| 2026-12-20 | All acceptance criteria verified by the developer. Fresh code review done and its important finding fixed. Status → Done (merged through a pull request). |
