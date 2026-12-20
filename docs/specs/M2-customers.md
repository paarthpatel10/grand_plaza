# Spec: Customers

| | |
|---|---|
| **Status** | Done |
| **Milestone** | M2 |
| **Related** | `CLAUDE.md` sections 6 and 10, `V1_SPEC.md` sections 2, 3 (walking), 5 and 10; `docs/specs/M1-building.md`; `VISUAL_STYLE_REFERENCE.md` |

## Goal
Bring the mall to life. Customers walk in, go to a shop that sells what they want, buy something and leave, and the money goes up. This is the first time the player sees their building choices pay off, and the first time the mall feels busy.

## Player story
As a player, I build a Chai Stall and watch customers who want chai walk over to it, buy a cup and leave, with my money going up each time. When customers turn away because I don't have the shop they want, I learn what to build next.

## Rules and behavior
**Arriving**
- A new customer appears at the **entrance** (ground floor, left end) every few seconds. No more than a set **maximum** are in the mall at once; at the maximum, nobody new arrives until someone leaves.
- Each customer gets a **wish** (drinks, sweets, clothes or electronics, picked at random using weights from the data file), a **budget** (a random whole number within a range) and a **mood** that starts at 70.

**Choosing a shop** (as soon as they enter)
- They look at every built shop whose category matches their wish.
- **No matching shop:** mood −30 (reason "Nothing I want here!"), and they walk back out.
- **Matching shops exist, but the item costs more than their budget:** mood −15 ("Too expensive!"), and they walk back out.
- Otherwise they give each matching shop a **score** and pick the best: **closer is better, and a shop with a queue scores lower.** On a tie, the shop that comes first wins (ground floor before first floor, then left to right). This scoring function is where M8 will later add marketing and shop level.
- Once chosen, a customer keeps that choice, even if the player builds a better shop meanwhile.

**Walking**
- Each floor is a straight **walkway** in front of the shops. Customers only walk left or right.
- To reach the other floor they walk to the **stairs** (right end), climb (about 2 s), then walk along the new floor. The same goes for the way out.
- Customers may overlap each other. That's normal in a side view.

**At the shop**
- A shop serves up to its **capacity** at once. A customer who gets a free place is served for the shop's **serve time**, then pays.
- **Paying:** the item price is added to the player's money; mood +20 ("Loved it!"). **One item per visit.**
- **Shop is full:** the customer waits in a short queue outside. If a place frees up within their **patience** (10 s), they go in. Otherwise mood −20 ("Queue too long!") and they leave.
- After buying (or giving up) they walk to the exit and disappear.

**Mood in M2**
- Mood is kept between 0 and 100, and a **face above the head** shows it: a green smile for 70 or more, a yellow flat face for 40–69, a red frown below 40. (Faces are drawn as small circles, not emoji, because the web version has no emoji font.)
- Every mood change stores its **reason**. Reasons and thoughts become visible when you tap a customer in **M5**.
- Litter, "So much walking!" and mall happiness come in **M4**.

**Other rules**
- There is no day clock yet: customers keep coming until you close the game (the day cycle is M3).
- Everything from M1 still works while customers walk about. Customers **never block taps** on slots or menus (tapping customers comes in M5).
- **Stress test:** a temporary **debug button** adds 200 customers at once, ignoring the maximum. It appears only in debug builds and is removed or hidden before M7.

## Numbers
*Starting values, to be tuned by playtesting. They live in data files, not in scripts.*

| Name | Starting value | Data file |
|---|---|---|
| Time between new customers | 5 s | `data/balance.json` |
| Maximum customers in the mall | 30 | `data/balance.json` |
| Wish weights (drinks / sweets / clothes / electronics) | 1 / 1 / 1 / 1 | `data/balance.json` |
| Budget range | 30–600 | `data/balance.json` |
| Starting mood | 70 | `data/balance.json` |
| Mood changes (bought / nothing I want / too expensive / queue too long) | +20 / −30 / −15 / −20 | `data/balance.json` |
| Face thresholds | green 70+, yellow 40–69, red below 40 | `data/balance.json` |
| Patience at a full shop | 10 s | `data/balance.json` |
| Walking speed | 120 px/s | `data/balance.json` |
| Time to climb the stairs | 2 s | `data/balance.json` |
| Item price, capacity and serve time | per shop (already there) | `data/shops.json` |

## UI and feedback
- **Layout change:** each floor gets a **walkway strip** below its row of shops, where customers walk. Each shop has a "door spot" on the walkway in front of it. This follows the approved art direction (mockup C) with simple placeholder shapes:
  ```
  [ENTRANCE] [Chai ] [Sweet] [Kurta] [Phone] [STAIRS]
  ===== walkway: o  o     o    o o  =========  /
  ```
- **Customer (placeholder):** a simple figure about **60 px tall** (head, body and legs as coloured shapes), with a random shirt colour from mockup C's palette and a small face icon above it. Customers on the stairs move diagonally.
- **Being served:** the customer stands at the shop's door spot with a small progress bar or dots above them. Extra customers queue next to the door.
- **On a sale:** a green "+20" (the item price) floats up from the shop and fades. The money in the top bar updates. No floating number at the money for sales, so the top bar doesn't flicker when the mall is busy.
- **Turning away:** the face changes on the spot, and the customer turns around and walks out.
- **Debug:** an FPS counter and the debug button, top right, in debug builds only.
- No sound in M2.

## Edge cases
- **No shops built:** every customer enters, turns sad and leaves. Money doesn't change.
- **Exactly enough budget** (budget equals the price): they can buy.
- **Shop built while a customer is walking:** that customer keeps their choice; newcomers can pick the new shop.
- **Two matching shops on different floors:** the closer one wins unless it has a queue (see scoring).
- **Shop full and queue growing:** the queue can get long; each customer leaves when their own patience runs out.
- **The 200-customer stress test:** the game stays smooth, building still works, and money is still correct.
- **Different screen shapes** (16:9, 20:9, 4:3): customers stay on the walkways and nothing gets cut off.
- **Building while customers are on screen:** the build menu and info panel work as in M1.

## Out of scope
- Day clock, closing time, wages and Day Summary (M3)
- Litter, the cleaner, "Too dirty!" and mall happiness affecting visitors (M4)
- Tapping customers, names, thought lines, speed controls and pause (M5)
- Saving customers (M6)
- Shop stats ("sales today"), demolish and shop upgrades
- Elevators and escalators (stairs only)
- Final art and animation (placeholder shapes in mockup C's palette only)

## Acceptance criteria
- [x] With no shops built, customers appear at the entrance about every 5 s, turn sad and walk back out. Money doesn't change.
- [x] After building a Chai Stall, customers who want drinks walk to it, wait about 4 s, and money goes up by exactly 20 per customer, with a "+20" floating above the stall.
- [x] Customers who want something no shop sells, or can't afford, leave without buying, and their face changes.
- [x] A customer whose shop is on the first floor walks to the stairs, climbs them, walks to the shop, and comes back down the stairs to leave.
- [x] A shop never serves more customers at once than its capacity; extra customers queue outside, and leave sad if they wait more than 10 s.
- [x] With two matching shops, customers usually pick the closer one, unless it has a queue.
- [x] The number of customers in the mall never goes above the maximum (except with the debug button).
- [x] The face above each customer matches their mood (green smile / yellow flat / red frown).
- [x] Changing the spawn time, budget range or a shop's price in the data files changes the game, with no script edits.
- [x] Building shops, the build menu and the info panel still work as in M1 while customers walk around, and customers never block a tap.
- [x] **Stress test:** in the web export in Chrome, the debug button adds 200 customers and the FPS counter stays at 50 or above.
- [x] Works at 16:9, 20:9 and 4:3 window shapes, with mouse in the editor and touch in the browser's device view.
- [x] No errors or warnings in the Output panel during any of the above.

## Technical notes
- **Simulation vs view** (`V1_SPEC.md` section 10):
  - The customer "brain" (`CustomerSim`: wish, budget, mood, state, position as floor plus distance) is plain GDScript with no drawing.
  - A `CustomerView` scene only reads it and draws it.
  - Decisions run on a slow **tick** (a few times per second). Only the smooth walking runs every frame.
- **Shop run-time data** (people being served, queue) lives in `CrowdSim`, not `MallModel`: it isn't saved and belongs to the customers' rules. Shop choice is one function, `score_shop()`, ready for M8.
- **Economy:** a new `earn(amount)` adds money and emits `money_changed`.
- **Data:** new numbers go in `data/balance.json`, and the existing `shops.json` fields (price, capacity, serve time) start being used.
- **Ticks:** a simple `GameClock` autoload now owns the tick, so speed controls in M5 only need to change how often it runs.
- **Customer views:** use `mouse_filter = IGNORE` until M5.
- **Debug button:** shown only when `OS.is_debug_build()` is true.
- **Tests:** the existing home-made test runner gets tests for spawning limits, shop choice, capacity and queues, patience, paying, and mood rules.

## Open questions
*None. Decided 2026-12-20:*
- Mood faces show in M2 (😀 / 😐 / 😠); tapping a customer for the reason comes in M5.
- Each floor gets a walkway strip under its row of shops, following mockup C, drawn with simple shapes.
- Customers being served stand at the shop's door with a progress indicator; extra customers queue beside them.
- At most 30 customers in the mall at once (the debug button ignores this).

## Playtest notes
- 2026-12-20: Developer checked all 13 acceptance criteria in the editor (F5) and in the debug web export in Chrome, including the +200 stress test at 50 FPS or more, and touch in the browser's device view. All passed.
- **Found while playing:** customers being served shook quickly from side to side. Cause: the smooth-walking code restarted from their last walking spot every tick. Fixed, with a regression test (`test_standing_customer_stays_still`).
- **Found by the final code review:** queueing customers teleported into line, and back to the door when giving up. Queue spots now live in the simulation, so people walk into line and move up. Guarded by `test_no_figure_ever_jumps` (real clock, no figure may move more than 20 px in a frame).
- **Performance** (Windows build, GTX 1650): 144 FPS with about 150 customers, about 95 FPS with about 300.
- Automated tests: 80 passing (`tests/run_tests.tscn`, F6 in the editor).
- **Known small issues, left for later:**
  - Patience is effectively 10.1 s, because of float rounding.
  - A customer promoted from the queue can be served 0.1 s faster than the others.
  - A spawn interval below 0.1 s would break the spawn timer (not reachable with current data).
  - When 200 customers arrive at once they all pick the same shop per wish, because people still walking don't count as a queue yet.
  - The "+20" float on the top floor rises into the money bar.
  - Customers are small and the faces of people being served overlap a little. Revisit sizes in the art pass.
- **For M5:** remove or hide the debug panel before M7. Speed controls only need to change `GameClock.speed`.

### Definition of Done
- [x] All acceptance criteria pass
- [x] No errors or warnings in the Output panel
- [x] Works in the Godot editor
- [x] Works in the web export (desktop browser)
- [x] Works with touch: checked in the browser's device view
- [x] Balance numbers in data files: all customer numbers are in `data/balance.json`, and shop prices, capacity and serve time in `data/shops.json`
- [x] Save and load still work: N/A until M6
- [x] Code readable with short comments explaining the why
- [ ] A new player can understand it: not yet tested with someone new (developer-only playtest so far)
- [x] Spec status, playtest notes and change log updated
- [x] Progress log in `CLAUDE.md` updated
- [ ] Committed to Git, and merged to `main` through a pull request (pull request opened)

## Change log
| Date | Change |
|---|---|
| 2026-12-20 | Spec created (Draft) from `V1_SPEC.md` section 5. |
| 2026-12-20 | Open questions answered (faces in M2, walkway strips, stand at door with progress, max 30). Status: Ready. |
| 2026-12-20 | Build: faces drawn as coloured circles instead of emoji (no emoji font on web); long queues squeeze to stay on the walkway; customers walk into their place in line. Status: In progress. |
| 2026-12-20 | Verified by the developer (all criteria pass). Shaking and queue-teleport bugs fixed. Status: Done. |
