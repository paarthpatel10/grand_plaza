# Version 1 Spec: Grand Plaza (Mall Tycoon)

**Status:** Draft, agreed on 2026-12-19. Nothing built yet.
**Covers:** milestones M0–M7 from `CLAUDE.md`.
**Read with:** `CLAUDE.md` (how we work, tech rules) and `PROJECT_VISION.md` (long-term vision).

> **All numbers in this document are starting guesses.** They live in data files and will change when we play-test. If a number feels wrong while playing, change the data file, not the code.

---

## 1. What version 1 is for

Version 1 answers one question:

> **Is it fun to watch shoppers in your mall, understand what they want, and fix their problems?**

If the answer is yes, we build the headline feature next ("run each shop yourself", M8). If the answer is no, we fix the core loop first. Version 1 is deliberately small so we find out quickly.

**Version 1 is done when** a friend can open the game in a web browser and do all of these without help:
- build shops
- watch customers shop
- read why a customer is unhappy
- hire a cleaner
- finish a few in-game days
- save the game and come back to it later

---

## 2. What the player experiences (a walk-through)

1. The game opens on a small, empty **two-floor mall in India**, seen from the side like a dollhouse. The top bar shows money, the day and clock, and mall happiness.
2. The player taps an **empty shop slot**, and a menu lists 4 shop types with prices. They pick a **Chai Stall**, and the money goes down.
3. **Customers** walk in through the entrance on the ground floor. Each has a small face showing their mood.
4. A customer who wants chai walks to the Chai Stall, buys a cup, and the shop shows a little "+20" as money goes up. Then they walk out.
5. Someone wants a phone, but there's no Phone Store. Their face turns sad. The player **taps them** and reads: *"Nothing I want here!"* and *"I came all this way for a phone…"* So the player builds a Phone Store.
6. Over time **litter** appears and nearby customers get grumpy ("Too dirty!"). The player taps **Staff** and hires a **Cleaner**, who walks around tidying up.
7. At **22:00** the mall closes, customers leave, and a **Day Summary** appears: income, wages, profit, happiness and the **top complaint of the day**. The player taps **Next Day**.
8. The game **autosaves**. The player can also export the save as text to keep it safe.

---

## 3. The mall

| Item | v1 rule |
|---|---|
| Setting | India (shop names, customer names and thought lines have Indian flavour) |
| Floors | 2: Ground floor and First floor |
| Shop slots | 4 per floor, 8 in total, all the same size |
| Stairs | One staircase at the right end, connecting both floors |
| Entrance / exit | Ground floor, left end |
| Layout on screen | Fits in 1280×720 with no scrolling: a top bar for information, the two floors in the middle, and a bottom bar for buttons |

**Walking (pathfinding).** Each floor is treated as a straight line, so a customer's position is "which floor + how far along".
- To reach a shop on another floor, a customer walks to the stairs, climbs (about 2 seconds), then walks along the new floor.
- This needs **no physics and no navigation meshes**, just simple code.
- Customers can overlap each other; that's normal in a side view.

---

## 4. Shops

### Shop types (v1)

| Shop | Category (what customers wish for) | Build cost | Item price | Capacity (customers at once) | Serve time | Litter chance |
|---|---|---|---|---|---|---|
| Chai Stall | drinks | 1,000 | 20 | 3 | 4 s | 40% |
| Sweet Shop | sweets | 1,500 | 40 | 3 | 5 s | 40% |
| Kurta Shop | clothes | 2,500 | 150 | 2 | 8 s | 10% |
| Phone Store | electronics | 4,000 | 400 | 2 | 10 s | 10% |

*Times are at 1× speed. "Litter chance" is the chance a customer drops litter after buying there.*

### Rules
- Tap an **empty slot**, and a build menu opens. Shops you can't afford are greyed out, with the reason shown ("Need 1,500").
- Tap a **built shop**, and a small panel shows its name, sales today and customers served today. In v1 the only action there is **Demolish** (with no refund). This panel is where shop management goes in M8.
- Every shop has `level = 1` in v1. The field exists so M8 can use it.
- Money can't go below zero by building: if you can't afford it, the button is disabled.

---

## 5. Customers

### What each customer has
| Field | Example | Notes |
|---|---|---|
| Name | Priya | Random, from a names data file |
| Wish | sweets | One of the 4 categories, chosen at random (weights in data) |
| Budget | 250 | Random within a range (e.g. 30–600) |
| Mood | 70 / 100 | Everyone starts at 70 |
| Mood reason | "Too dirty!" | The most recent thing that changed their mood |
| Thought | "Did someone drop a whole samosa here?" | A short, funny line that matches the mood reason |
| Current action | "Going to Sweet Shop" | Shown when tapped |

### What a customer does (a simple state machine)
```
ENTER → CHOOSE_SHOP → WALK_TO_SHOP → WAIT (if shop is full) → BUY → WALK_TO_EXIT → LEAVE
                 └─ no matching shop / can't afford ───────────────────────┘
```
- **Choosing a shop:** the customer looks at every shop that sells what they want and gives each one a **score**. In v1 the score is "closer is better, and full shops score lower". This scoring function is where M8 will plug in marketing and shop level.
- **Waiting:** if the shop is full, they wait up to **10 seconds** (their patience). After that they leave unhappy.
- **Buying:** one item per visit in v1. Money goes to the player, and the budget goes down by the item price.

### Mood rules (starting guesses)
| What happens | Mood change | Mood reason shown |
|---|---|---|
| Bought what they wanted | +20 | "Loved it!" |
| Standing near litter (each second) | −1 | "Too dirty!" |
| No shop sells what they want | −30, then they leave | "Nothing I want here!" |
| Can't afford the item | −15, then they leave | "Too expensive!" |
| Waited too long at a full shop | −20, then they leave | "Queue too long!" |
| Walked a long way (over 20 s in total) | −10 (once) | "So much walking!" |

- **Face above the head:** 😀 for 70 or more, 😐 for 40–69, 😠 below 40.
- If mood drops **below 20**, the customer gives up and heads for the exit.
- **Thought lines** for each reason live in a data file, with 2–3 cozy, lightly funny lines per reason. All text must be original.

### How many customers come
- One new customer about every **5 seconds** at 1× speed.
- **Mall happiness** changes this: yesterday's average happiness makes visitors come **slower when it's low and faster when it's high**, from about 0.6× to 1.4×. This is the main **soft-failure** pressure: a messy, unhappy mall slowly gets quieter.
- No new customers arrive after 21:00, giving the mall time to empty before it closes.

---

## 6. Litter and the Cleaner

- **Litter** appears on the floor where a customer drops it, using the shop's litter chance. It's a simple shape that's easy to see.
- Customers **near** litter lose mood (see the table above).
- **Hiring:** a **Staff** button in the bottom bar opens a panel with "Hire Cleaner" (hiring cost: free) and a list of current cleaners with **Fire** buttons. Maximum 3 cleaners in v1.
- **Wage:** 300 per cleaner per day, paid at the end of the day.
- **Behaviour:** a cleaner walks to the **nearest litter** (using the stairs if needed), cleans it in 2 seconds, then looks for the next one. With nothing to clean, they stroll slowly.
- **Tap a cleaner** to see their name, wage and current task ("Cleaning near Chai Stall").

---

## 7. Money and days

| Item | v1 rule |
|---|---|
| Starting money | 5,000 |
| Income | Every item sold |
| Expenses | Building shops (immediately), cleaner wages (at day end) |
| Day length | About 3 real minutes at 1× speed |
| Opening hours | 10:00–22:00, shown as a clock in the top bar (1 in-game hour ≈ 15 real seconds) |
| Negative money | Can happen when wages are paid. There's **no game over**: you just can't build or hire until money is above zero again. The summary shows a friendly warning. |
| Currency symbol | Not decided yet (see open questions). Show plain numbers for now. |

### Day Summary screen (at closing time)
- Income, wages and **profit** (shown in green or red)
- Customers served, and customers who left unhappy
- Average happiness, with a face
- **Top complaint today**, e.g. "Most common complaint: Too dirty! (14 customers)". *This is the readability pillar in action: it tells the player what to fix.*
- A **Next Day** button

---

## 8. Controls and screens

Everything works with **taps** (mouse clicks count as taps). There are no hover effects, no right-click, and every button is big enough for a finger.

| Screen / element | Contents |
|---|---|
| **Top bar** | Money · Day number and clock · Mall happiness (face + %) |
| **Bottom bar** | Speed buttons: ⏸ 1× 2× 3× · **Staff** · **Menu** |
| **Build menu** | Opens when you tap an empty slot: the 4 shops with cost, greyed out if you can't afford one |
| **Shop panel** | Opens when you tap a built shop: stats and Demolish |
| **Info panel** | Opens when you tap a customer or cleaner. Shows the details above and **follows them** until you close it |
| **Staff panel** | Hire and fire cleaners |
| **Day Summary** | At day end, as described above |
| **Menu** | Save · Load · Export save · Import save · Restart |

Only one panel is open at a time. Tapping outside a panel closes it.

---

## 9. Saving

| Item | v1 rule |
|---|---|
| Format | JSON in `user://`, with a **`"version": 1` field from day one** so future updates can upgrade old saves |
| What's saved | Money, day number, shops (slot, type, level), cleaners, litter, settings |
| What's not saved | Customers in the mall at that moment. After loading, the mall starts empty and fills up again. |
| When | **Autosave** at every Day Summary, plus a manual **Save** in the Menu |
| Export / Import | Export shows the save as text with a **Copy** button; Import has a text box to paste into. This protects players if their browser clears its storage. |
| Bad imports | Show a friendly error ("That save code doesn't look right") and change nothing |

---

## 10. How the code is organised (short version)

The main rule is that the **simulation is separate from the visuals**. A customer's "brain" (data and decisions) is plain GDScript and knows nothing about drawing. Its "body" (a scene with shapes) reads the brain and draws it.

```
Autoloads (global helpers)
  GameClock   – simulation ticks, day timer, speed (pause/1×/2×/3×)
  EventBus    – shared signals: shop_built, sale_made, day_ended, ...
  GameData    – loads the data files at start-up
  Economy     – money, income, wages, daily report

Simulation (no visuals)
  MallModel, CustomerSim, StaffSim, SaveSystem

Views (visuals only)
  MallView, ShopView, CustomerView, StaffView, HUD, panels
```

**Why it's built this way:**
- Speed controls just run the simulation more often.
- Saving is easy because all the important state is plain data.
- Economy and customer rules can be tested on their own.
- Decisions (which shop to choose, mood changes) run on a slow tick, a few times per second. Only the smooth walking runs every frame. That keeps the game fast on phones and in browsers.

**Data files** (in `res://data/`, JSON recommended because it's easy to read and edit):
- `shops.json`: the shop table from section 4
- `balance.json`: starting money, spawn rate, mood numbers, wages, day length
- `thoughts.json`: thought lines for each mood reason
- `names.json`: customer and cleaner names

---

## 11. Milestones and "done when" checks

Each milestone ends with something playable. Its "done when" check is how we know it's finished.

| Milestone | Done when… |
|---|---|
| **M0. Setup** | The project opens in Godot, shows a background and a "Grand Plaza" label at 1280×720, and the web export runs in a browser. |
| **M1. Building** | Two floors and 8 slots are visible. Tapping a slot opens the build menu, building a shop places it and reduces money, and you can't build what you can't afford. |
| **M2. Customers** | Customers enter, choose a matching shop (using the stairs when needed), buy, money goes up, and they leave. Customers with no matching shop leave. **Stress test:** a temporary debug button spawns 200 customers, and the game stays smooth in the browser. |
| **M3. Economy and days** | The clock runs from 10:00 to 22:00, the mall empties, wages are paid, and the Day Summary appears. Next Day starts a new day. |
| **M4. Cleanliness** | Litter appears, customers near it lose mood with the reason "Too dirty!", cleaners can be hired and fired and clean litter, and happiness changes visitor numbers. |
| **M5. Info and controls** | Tapping a customer or cleaner shows the info panel with mood reason and thought, speed controls work, and the top complaint shows in the summary. |
| **M6. Save system** | Save, load, autosave, export and import all work. A bad import is rejected safely. The save has a version field. |
| **M7. Web release** | The game runs on itch.io in Chrome, Firefox and a phone browser, and friends can play a full day without help. |

**Tip:** upload a private test build to itch.io as early as M2. Problems that only happen in the browser are easier to fix when they're small.

---

## 12. Not in version 1

The following are not in version 1, on purpose:
- **Running each shop** (equipment, marketing, products, levels): this is M8, right after v1
- Shop levels above 1
- Offline earnings
- Other cities
- More than 2 floors
- Elevators and escalators
- Power failures and technicians
- Security and shoplifters
- Customer personalities
- Events and festivals
- Stock and suppliers
- Decorations
- Achievements
- Music and sound polish
- Ads and purchases
- Cloud saves
- Final art

---

## 13. How version 1 prepares for M8 (without building it)

| Hook in v1 | Used in M8 for |
|---|---|
| Every shop has a `level` field (always 1) | Shop levels and overall boosts |
| Customers choose shops with a **score** function | Marketing and level add to the score, so better shops attract more customers |
| The shop panel exists (stats + Demolish) | It becomes the "run your shop" screen with Equipment, Marketing, Products and Level |
| Thought lines come from a data file | New lines can react to upgrades ("This new grill makes amazing burgers!") |
| Shop numbers come from a data file | Upgrades change capacity, serve time and price |

---

## 14. Still open (decide before or during v1)

- **Currency:** ₹ for India, or one neutral in-game currency for all cities? (Needed by M7 for display.)
- **Trademark check** on "Mall Tycoon" before any public store release (not needed for itch.io friend tests).
- **Balance numbers:** we'll tune these by playing (M2 onwards).
- **Placeholder look:** simple shapes in mockup C's layout and palette (`docs/references/`) until the core works. The detailed pixel-art pass comes after the core game is done.
