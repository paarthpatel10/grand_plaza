# Definition of Done

A feature counts as **done** only when every item below is ticked. Copy this checklist into the feature's spec (under Playtest notes, or in the pull request or commit) and tick items as you check them.

If an item truly doesn't apply yet, write **N/A** and the reason. For example: "Save/load: N/A, the save system doesn't exist until M6."

## Checklist

**The feature works**
- [ ] All acceptance criteria in the feature's spec pass.
- [ ] No errors or warnings in Godot's **Output** panel (bottom of the editor) while playing the feature.
- [ ] Works when run in the Godot editor (press **F5**).
- [ ] Works in the **web export** in a desktop browser (Chrome or Firefox).
- [ ] Works with **touch**: tested in the browser's mobile/device view (F12 → device toolbar) or on a real phone.

**It's built the right way**
- [ ] Balance numbers (costs, prices, speeds, timings) live in **data files**, not hard-coded in scripts.
- [ ] **Save and load** still work, once the save system exists (M6 onwards).
- [ ] Code is **readable**, with short comments explaining the *why*.

**It's good for players**
- [ ] A **new player** can understand the feature without help. Ideally, test this by watching someone who hasn't seen it.

**The paperwork is finished**
- [ ] The spec's **Status** is set to Done and its **Playtest notes** are filled in.
- [ ] The spec's **Change log** records what changed.
- [ ] The **Progress log** in `CLAUDE.md` is updated.
- [ ] Changes are **committed to Git** with a clear message (e.g. "M1: tap a slot to build a shop").
