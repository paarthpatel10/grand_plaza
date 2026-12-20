# M2 Customers: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Customers walk in, choose a matching shop (using the stairs when needed), get served or queue, pay, and leave. Money goes up, and a mood face shows above each customer.

**Architecture:**
- **Simulation (no drawing):** `CustomerSim` holds one customer's data. `CrowdSim` holds the rules: spawning, choosing a shop, walking, serving, queueing, paying. `WalkGeometry` turns "floor + distance along the walkway" into routes and walking times. The simulation advances in fixed **ticks** from a new `GameClock` autoload, so tests can step it exactly and M5's speed controls only change the clock.
- **Views (drawing only):** `CrowdView` creates one `CustomerView` per customer, places it with `Mall.walk_point()` every frame (smoothed between ticks), and shows the "+price" floats.
- **Layout:** `Mall` gains a walkway strip under each floor's shops.

**Tech Stack:** Godot 4.8 stable, GDScript, `Node2D._draw()` for placeholder figures, built-in `RandomNumberGenerator`, the existing home-made test runner.

**Spec:** `docs/specs/M2-customers.md` (big picture: `V1_SPEC.md` sections 3 and 5; art: `docs/references/mockup_C_style_reference.png`)

## Global Constraints

- **Engine:** Godot 4.8, **GDScript only**, Compatibility renderer, **no plugins**. Base size 1280×720, `canvas_items` / `expand`.
- **Numbers live in data files:** every number in the spec's Numbers table goes in `data/balance.json`; prices, capacity and serve time come from `data/shops.json`. No balance numbers in scripts.
- **Starting values:**
  - customers: spawn every **5 s**, max **30**, wish weights **1/1/1/1**, budget **30–600**, start mood **70**
  - mood changes: **+20** bought / **−30** nothing I want / **−15** too expensive / **−20** queue too long
  - faces: happy at **70+**, OK at **40–69**, angry **below 40**
  - timing: patience **10 s**, walk speed **120 px/s**, stairs **2 s**
- **Mood reasons** use exactly these strings: `"Loved it!"`, `"Nothing I want here!"`, `"Too expensive!"`, `"Queue too long!"`.
- **Taps:** customers never catch taps (Control nodes use `mouse_filter = IGNORE`; customer figures are `Node2D`). Every M1 behaviour and test keeps working.
- **No emoji glyphs:** the web export has no emoji font, so faces are **drawn** as small circles: green happy, yellow OK, red angry, each with dot eyes and a smile, flat or frown mouth. Placeholder colours come from mockup C's palette.
- **Debug only:** the debug panel (FPS counter and "+200 customers") shows only when `OS.is_debug_build()` is true.
- **Workflow:**
  - Work on branch `m2-customers`. Each task ends green and the game runs.
  - Commit the `.gd.uid` files.
  - Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
  - Short comments explain the *why*, for a first-time Godot developer.
- **Test command:** `"C:/Godot/Godot_v4.8-stable_win64_console.exe" --path . --scene res://tests/run_tests.tscn` (windowed, not headless). Add every new test file to `TEST_SCRIPTS` in `tests/run_tests.gd`.

## Review Focus

1. **Budget exactly equal to the price:** the customer buys, and their budget becomes 0 (test in Task 4).
2. **A shop built while customers are walking:** walkers keep their target; the next arrival can choose the new shop (test in Task 3).
3. **Queue order and timeouts:** the queue is first come, first served. Someone who gives up never takes a free place, and nobody is ever served twice (test in Task 4).
4. **Money stays exact under load:** after the 200-customer stress run, the money gained equals the sum of every `sale_made` amount (test in Task 6).
5. **At the maximum:** spawning pauses, then exactly one customer arrives when a place frees up, never a burst of several (test in Task 3).

---

### Task 1: GameClock, balance data, `Economy.earn`

**Files:**
- Create: `scripts/autoload/game_clock.gd`, `tests/test_game_clock.gd`
- Modify: `project.godot` (autoload `GameClock` after Economy), `data/balance.json`, `scripts/autoload/game_data.gd` (`BALANCE_INT_FIELDS`), `scripts/autoload/economy.gd`, `tests/test_economy.gd`, `tests/test_game_data.gd`, `tests/run_tests.gd`

**Interfaces:**
- Produces: autoload `GameClock` with:
  - `signal tick(dt: float)`
  - `var speed := 1.0` (0 = paused; used in M5)
  - `var tick_length: float` (= 1 / `ticks_per_second`)
  - `func advance(real_delta: float) -> void`: called from `_process`. It emits `tick` once per whole `tick_length` of `real_delta * speed`, at most **5 per call**; any extra time beyond that is dropped.
  - `func tick_fraction() -> float`: in 0..1, how far we are into the next tick, for smooth drawing.
- Produces: `Economy.earn(amount: int) -> void` adds money and emits `money_changed(money, +amount)`. It ignores `amount <= 0`. (The HUD already floats only negative changes, so sales don't flicker the top bar.)
- Produces these `balance.json` keys:
  - `spawn_interval` 5
  - `max_customers` 30
  - `wish_weights` `{"drinks":1,"sweets":1,"clothes":1,"electronics":1}`
  - `budget_min` 30, `budget_max` 600
  - `start_mood` 70
  - `mood_bought` 20, `mood_no_shop` -30, `mood_too_expensive` -15, `mood_queue_too_long` -20
  - `face_happy_min` 70, `face_ok_min` 40
  - `patience` 10, `walk_speed` 120, `stairs_time` 2
  - `queue_penalty` 8 (seconds of walking that one waiting person is "worth" when scoring)
  - `ticks_per_second` 10
- **Ints:** add the whole-number keys to `BALANCE_INT_FIELDS`.

- [ ] **Step 1: Write the failing tests.**
  - `test_game_clock.gd`:
    - `test_ticks_per_advance`: with tick 0.1, `advance(0.25)` emits 2 ticks of `dt == 0.1`, then `tick_fraction()` ≈ 0.5.
    - `test_speed_zero_no_ticks`: speed 0 emits nothing.
    - `test_tick_cap`: `advance(10.0)` emits exactly 5.
    - Each test builds a fresh clock with `load(path).new()`, not the autoload.
  - `test_economy.gd`:
    - `test_earn_adds_and_signals`: from 1,000, `earn(20)` gives 1,020 and the signal carries `change == 20`.
    - `test_earn_refuses_zero_and_negative`: the money is unchanged.
  - `test_game_data.gd`: `test_m2_balance_values` checks every key above, with ints typed as `TYPE_INT`.
- [ ] **Step 2: Run the tests.** Expected: the new tests FAIL (no `GameClock` script, no `earn`, keys missing).
- [ ] **Step 3: Implement** the clock, `earn`, the data keys and the autoload entry.
- [ ] **Step 4: Run the tests.** Expected: `ALL TESTS PASSED` (40 old + 6 new), and F5 still runs M1 unchanged.
- [ ] **Step 5: Commit** with the message "M2: game clock, M2 balance numbers, Economy.earn".

### Task 2: Walkways and WalkGeometry

**Files:**
- Create: `scripts/walk_geometry.gd`, `tests/test_walk_geometry.gd`
- Modify: `scripts/mall.gd`, `scenes/shop_slot.tscn` (min size **200×120**, was 200×160, so two floors plus walkways fit in 720 px), `tests/test_views.gd`

**Interfaces:**
- Produces: `WalkGeometry` (class_name, RefCounted):
  - Fields `entrance_x: float`, `inside_x: float` (= entrance_x + 60, where new customers decide), `stairs_x: float`, and `door_x: Array[float]` (one per slot index, the same on every floor). All values are in pixels from the left edge of a floor panel.
  - `func route(from_floor: int, from_x: float, to_floor: int, to_x: float) -> Array[Dictionary]`: waypoints `{"floor": int, "x": float}`. On the same floor the result is `[to]`. Otherwise it is `[stairs on from_floor, stairs on each floor in between, ..., to]`; consecutive waypoints on different floors mean climbing.
  - `func walk_seconds(from_floor, from_x, to_floor, to_x, speed: float, stairs_time: float) -> float`: horizontal distance ÷ speed, plus `stairs_time` per floor climbed.
- Produces on `Mall`:
  - `static func make_geometry(slots_per_floor: int) -> WalkGeometry`, computed from Mall's layout constants (margin, separation, `SIDE_WIDTH`, `SLOT_WIDTH = 200`). `entrance_x` is the middle of the Entrance box; `stairs_x` the middle of the Stairs box; `door_x[i]` the middle of slot i.
  - `func walk_point(floor_index: int, x: float) -> Vector2`: the **global** position of the walkway's baseline at `x` on that floor.
  - `const WALKWAY_HEIGHT := 64`: each floor panel becomes a VBox of the shop row plus a walkway strip in a slightly darker cream, with `mouse_filter = IGNORE`.

- [ ] **Step 1: Write the failing tests.**
  - `test_walk_geometry.gd` (geometry built by hand):
    - `test_route_same_floor`: one waypoint.
    - `test_route_upstairs`: from (0, 100) to (1, 500) with stairs at 1000 gives `[{0,1000},{1,1000},{1,500}]`.
    - `test_walk_seconds`: same floor, 240 px at 120 px/s → 2.0. Upstairs, (0,100) to (1,500) with stairs at 1000 → (900 + 500)/120 + 2.
  - `test_views.gd`:
    - `test_geometry_matches_layout`: start main, wait 2 frames. For every slot, `mall.walk_point(f, geometry.door_x[s]).x` is within 1 px of the slot's global centre x. The walkways lie below the slots.
    - The existing `test_layout_fits` must still pass at 1280×720.
- [ ] **Step 2: Run the tests.** Expected: the new tests FAIL.
- [ ] **Step 3: Implement** `WalkGeometry`, the walkway strips and the two Mall functions.
- [ ] **Step 4: Run the tests.** Expected: all pass. Take screenshots at 16:9, 20:9 and 4:3 with the scratch screenshot script: walkways visible, nothing cut off, slots ≥ 64 px.
- [ ] **Step 5: Commit** with the message "M2: walkway strips and walk geometry".

### Task 3: Customers arrive and choose a shop

**Files:**
- Create: `scripts/customer_sim.gd`, `scripts/crowd_sim.gd`, `tests/test_crowd_choice.gd`

**Interfaces:**
- Consumes: `MallModel.get_shop`, `GameData.balance`/`get_shop`, `WalkGeometry.route`/`walk_seconds`, `Economy.earn` (Task 4).
- Produces: `CustomerSim` (class_name, RefCounted):
  - `enum State { WALK_TO_SHOP, QUEUE, SERVED, WALK_TO_EXIT, GONE }` and `enum Face { HAPPY, OK, ANGRY }`.
  - **Who they are:** `id: int`, `wish: String`, `budget: int`, `mood: int`, `mood_reason: String`, `state`.
  - **Where they are:** `floor_index: int`, `x: float`, `path: Array[Dictionary]`, plus `climbing_to := -1` and `climb_t := 0.0` while on the stairs.
  - **Their shop:** `target_floor := -1`, `target_slot := -1`, `line_pos := 0` (their place at the shop: 0..capacity−1 while served, capacity+i in the queue).
  - **Timers:** `wait_time`, `serve_left`, `serve_total`.
  - **Functions:**
    - `change_mood(amount: int, reason: String)`, clamped to 0..100
    - `face() -> Face`, using `face_happy_min` and `face_ok_min`
    - `serve_progress() -> float`, 0..1
- Produces: `CrowdSim` (class_name, RefCounted):
  - **Signals:** `customer_added(c)`, `customer_removed(c)`, `sale_made(floor_index, slot_index, amount)`.
  - **Setup and state:** `_init(model: MallModel, geometry: WalkGeometry, rng: RandomNumberGenerator)` and `var customers: Array[CustomerSim]`.
  - **Moving time on:** `step(dt: float)`. The spawn timer adds a random customer once `spawn_interval` has passed **and** there are fewer than `max_customers`. At the maximum the timer holds at full, so exactly one customer arrives when a place frees up.
  - **Adding a customer directly:** `spawn_customer(wish := "", budget := -1) -> CustomerSim` ignores the maximum (used by tests and the debug button). Empty or −1 arguments mean random.
    - The customer starts on floor 0 at `entrance_x` with `path = [inside_x]`.
    - On reaching `inside_x` they **decide**:
      - no matching shop: −30 "Nothing I want here!" and walk to the exit
      - matching, but every price is over budget: −15 "Too expensive!" and exit
      - otherwise: target the best shop and route to its door
  - **Choosing:**
    - `func score_shop(c: CustomerSim, floor_index: int, slot_index: int) -> float` returns `-walk_seconds(from c's position to the door) - queue_penalty * (queue_count + (1 if serving_count >= capacity else 0))`. M8 adds marketing and level here.
    - The best score wins. Ties go to the first shop found, scanning floor 0 first, then left to right.
  - **Counts:** `serving_count(f, s) -> int` and `queue_count(f, s) -> int`.
  - **Testing:** spawns use the given `rng`, so a fixed seed gives the same customers every time.
  - **Settings:** the balance values are copied into public vars in `_init` (`spawn_interval`, `max_customers`, `patience`, `walk_speed`, `stairs_time`, `queue_penalty`, …), so a test can change one.
  - **Two more public functions:**
    - `choose_shop(c: CustomerSim) -> Vector2i` returns the best matching, affordable shop as (floor, slot), or (−1, −1). It is used at `inside_x`.
    - `remove_customer(c: CustomerSim)` sets the state to `GONE`, removes the customer from `customers` and emits `customer_removed`. It is used at the exit, and by tests.

- [ ] **Step 1: Write the failing tests** in `test_crowd_choice.gd`. Use seed 1, a fresh `MallModel(2,4)`, `Mall.make_geometry(4)`, money 50,000, and step in 0.1 s ticks.
  - `test_first_spawn_after_interval`: after 49 steps there are 0 customers; after 51 steps, exactly 1. (Allow for float rounding at 50.)
  - `test_max_customers_hold_then_one`:
    - Set `max_customers = 2`, build a Chai Stall at (1,3) (a long walk), then `spawn_customer("drinks")` twice.
    - Step 7 s → still 2 customers.
    - `remove_customer(customers[0])`, then 1 step → exactly 2 again.
    - One more step → still 2 (the timer restarted).
  - `test_budget_and_wish_in_range`: 200 random spawns all have budget within 30..600 and a wish from the 4 categories, and every category appears.
  - `test_no_shop_leaves_sad`: a drinks customer, no shops → after reaching `inside_x`, mood 40, reason `"Nothing I want here!"`, state `WALK_TO_EXIT`.
  - `test_too_expensive_leaves`: a Phone Store built, an electronics customer with budget 399 → mood 55, `"Too expensive!"`, `WALK_TO_EXIT`.
  - `test_picks_closer_shop`: Chai Stalls at (0,3) and (1,0) → the target is (0,3).
  - `test_queue_lowers_score`: Chai Stalls at (0,0) and (0,1). Send 5 drinks customers to (0,0) and step until 3 are served and 2 queue there. Then, for a new customer at `inside_x`, `score_shop` for (0,0) is below (0,1).
  - `test_tie_goes_first`: Chai Stalls at (0,0) and (0,1). Put a customer at x = the midpoint between the two doors → `choose_shop` gives (0,0).
  - `test_built_later_keeps_target`: a walker heading to (1,0); build a nearer Chai Stall at (0,0) → the walker keeps (1,0), and a new arrival picks (0,0).
  - `test_face_thresholds`: mood 70 → HAPPY, 69 → OK, 40 → OK, 39 → ANGRY; mood stays clamped between 0 and 100.
- [ ] **Step 2: Run the tests.** Expected: FAIL (classes missing).
- [ ] **Step 3: Implement** `CustomerSim` and the spawning and choosing parts of `CrowdSim`. Walking along `path` at `walk_speed`, and climbing (`stairs_time` per floor, `climb_t` from 0 to 1), go in `step` now, because choosing depends on reaching `inside_x`.
- [ ] **Step 4: Run the tests.** Expected: all pass.
- [ ] **Step 5: Commit** with the message "M2: customers spawn and choose a shop".

### Task 4: Serving, queueing, paying, leaving

**Files:**
- Modify: `scripts/crowd_sim.gd`
- Create: `tests/test_crowd_shop.gd`

**Interfaces:**
- Consumes: `Economy.earn`, `GameData.get_shop(id)["item_price" / "capacity" / "serve_time"]`.
- Produces these rules inside `step`:
  - **At the door:** go to `SERVED` if `serving_count < capacity`; otherwise `QUEUE` at the back. Keep `line_pos` up to date.
  - **SERVED:** count down `serve_left`. At zero:
    - `Economy.earn(price)`, budget −= price
    - mood +20 `"Loved it!"`
    - emit `sale_made`
    - free the place and move the **queue head** (first come, first served) into it
    - route to the exit
  - **QUEUE:** `wait_time += dt`. Once it passes `patience`: −20 `"Queue too long!"`, leave the queue (the others move up) and route to the exit.
  - **At the exit** (floor 0, `entrance_x`): state `GONE`, removed from `customers`, emit `customer_removed`.

- [ ] **Step 1: Write the failing tests** in `test_crowd_shop.gd` (same setup as Task 3).
  - `test_buys_and_pays`: a Chai Stall at (0,0), one drinks customer with budget 100.
    - The money rises by exactly 20, once.
    - Serving takes 4 s (±1 tick).
    - Afterwards: mood 90, `"Loved it!"`, budget 80, one `sale_made(0,0,20)`.
  - `test_exact_budget_buys`: budget 20 at a Chai Stall → buys, budget 0.
  - `test_capacity_never_exceeded`: one Chai Stall (capacity 3, serve time 4 s) and 6 drinks customers spawned at once.
    - On every step, `serving_count ≤ 3`.
    - All 6 pay, because the 3 who queue wait about 4 s, which is less than the 10 s patience.
  - `test_queue_times_out`: one Kurta Shop (capacity 2, serve time 8 s) and 6 clothes customers spawned at once, so they all arrive together.
    - The first 2 are served from t≈0 to 8. The first 2 in the queue get places at 8 s, having waited 8 s, which is within the 10 s patience. The last 2 would have to wait until 16 s, so they give up at 10 s.
    - Assert exactly **4** sales, exactly **2** customers with `"Queue too long!"`, and that neither of those 2 ever paid.
  - `test_queue_fifo`: the customer who queued first is served first.
  - `test_upstairs_trip`: a Chai Stall at (1,2) only.
    - While walking, the customer passes `climbing_to == 1`, then reaches floor 1.
    - After buying, they climb back to floor 0, reach `entrance_x` and are removed. `customer_removed` fires once.
  - `test_walk_speed`: from `entrance_x` to `inside_x` (60 px) takes 0.5 s at 120 px/s (±1 tick).
- [ ] **Step 2: Run the tests.** Expected: the new tests FAIL.
- [ ] **Step 3: Implement** the shop rules.
- [ ] **Step 4: Run the tests.** Expected: all pass.
- [ ] **Step 5: Commit** with the message "M2: serving, queues, paying and leaving".

### Task 5: Drawing customers and wiring the main screen

**Files:**
- Create: `scripts/customer_view.gd`, `scenes/customer_view.tscn` (Node2D root), `scripts/crowd_view.gd`, `tests/test_crowd_view.gd`
- Modify: `scenes/main.tscn` (add `CrowdLayer`, a full-rect Control with `mouse_filter = IGNORE`, **after** `Layout` so it draws on top), `scripts/main.gd`

**Interfaces:**
- Consumes: `CrowdSim` signals and fields, `Mall.walk_point`, `Mall.get_slot(f,s).get_global_rect()`, `GameClock.tick` and `tick_fraction()`.
- Produces: `main.crowd: CrowdSim`, created in `_ready` with a randomized `RandomNumberGenerator` and connected to `GameClock.tick`.
- Produces: `CrowdView.setup(crowd: CrowdSim, mall: Mall)`, which:
  - adds and frees a `CustomerView` on `customer_added` / `customer_removed`
  - sets each view's position every frame by lerping between the last two tick positions with `tick_fraction()`
  - spreads people out at the shop: served customers ±16 px around the door, queued ones to the right in steps of 18 px
- Produces: `CustomerView` (about 60 px tall) with `func setup(c: CustomerSim)`. It draws:
  - the figure: head, body with a random shirt colour from mockup C's accents (#E77C68, #E5B34E, #4F9E9B, #6FAAD0, #A68BC4, #D989A6, #6C9B61), and navy legs (#394C64)
  - the **face** circle above the head (green #4FBF55, yellow #F6C945, red #E2483D)
  - a 24×4 progress bar above the face while `SERVED`
  - It redraws only when the face or state changes.
- **Sale float:** on `sale_made`, a green "+20" label rises 40 px from the slot's top centre and fades over 0.8 s (the same feel as the HUD's cost float).

- [ ] **Step 1: Write the failing tests** in `test_crowd_view.gd` (start main, wait 2 frames, use `main.crowd`):
  - `test_view_per_customer`: `spawn_customer()` ×3 → 3 views. Step until one is removed → 2 views, and the freed view is gone.
  - `test_view_on_walkway`: a walking customer's view `global_position` is within 13 px (one tick of walking) of `mall.walk_point(c.floor_index, c.x)`.
  - `test_sale_float_appears`: a Chai Stall plus a drinks customer, stepped to the sale → a label with text "+20" exists under `CrowdLayer`.
  - `test_customers_do_not_block_taps`: 20 customers standing at the door of (0,1). A real `_click_at` on slot (0,0)'s centre and on (0,1)'s centre still opens the build menu or info panel exactly as in M1.
  - `test_face_matches_mood`: set `c.mood = 30` and wait a frame → `view.face_color()` is the red #E2483D. (`face_color()` reads `c.face()`; expose it for the test.)
- [ ] **Step 2: Run the tests.** Expected: the new tests FAIL.
- [ ] **Step 3: Implement** the views and the main wiring.
- [ ] **Step 4: Run the tests.** Expected: all pass, including every M1 test. Press F5: customers arrive about every 5 s; build a Chai Stall and watch sales.
- [ ] **Step 5: Commit** with the message "M2: draw customers, mood faces and sale floats".

### Task 6: Debug panel, stress test, web check

**Files:**
- Create: `ui/debug_panel.tscn`, `scripts/debug_panel.gd`, `tests/test_stress.gd`
- Modify: `scenes/main.tscn` (DebugPanel at the top right), `docs/specs/M2-customers.md` (status "In progress")

**Interfaces:**
- Produces: `DebugPanel`, which:
  - hides itself unless `OS.is_debug_build()`
  - shows `"FPS: %d"`, updated every 0.5 s
  - has a "+200 customers" `Button` (at least 64 px tall) that calls `main.crowd.spawn_customer()` 200 times, ignoring the maximum

- [ ] **Step 1: Write the failing tests** in `test_stress.gd`:
  - `test_debug_button_spawns_200`: in a debug run, pressing the button adds 200 customers, so the total can go beyond 30.
  - `test_money_exact_under_load`: a pure sim with all 4 shop types on both floors and seed 7. Spawn 200 customers, then step 120 s. **The money gained equals the sum of all `sale_made` amounts**, and every customer is either gone or in a valid state.
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement** the panel.
- [ ] **Step 4: Run the tests**, then check by hand:
  - Export to Web **with "Export With Debug" ticked** and open it in Chrome.
  - Press "+200" twice and check that the FPS stays at 50 or above.
  - Build shops while the mall is crowded.
  - Repeat at 16:9, 20:9 and 4:3.
- [ ] **Step 5: Commit** with the message "M2: debug panel and stress test", then hand over to the user's Verify step (the 13 acceptance criteria).

---

**Rulings in this plan (recorded so the spec stays the authority):**
- **Faces are drawn, not emoji:** the web build has no emoji font.
- **Shop occupancy lives in `CrowdSim`, not `MallModel`:** it is run-time data that isn't saved and belongs to the customers' rules.
- **New customers decide at `inside_x`:** they decide 60 px inside the entrance rather than right at the door, so the player can see their face change before they turn around.
- **Shop slots shrink to 200×120:** this frees room for the walkways within 720 px. Slots stay far above the 64 px tap minimum.
