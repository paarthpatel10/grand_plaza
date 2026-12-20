class_name CustomerSim
extends RefCounted
## CustomerSim: one customer's "brain", as plain data. It knows nothing about
## drawing: CustomerView (M2 step 5) reads these fields and draws the person.
## CrowdSim moves customers and makes their decisions.

## What the customer is doing right now.
enum State {
	ENTER,         # walking in a few steps before deciding where to go
	WALK_TO_SHOP,  # on the way to the chosen shop
	QUEUE,         # waiting outside a full shop
	SERVED,        # inside a shop's free place, being served
	WALK_TO_EXIT,  # leaving (happy or not)
	GONE,          # left the mall
}

## The face shown above their head.
enum Face { HAPPY, OK, ANGRY }

var id := 0
## What they came to buy: one of the shop categories ("drinks", "sweets", ...).
var wish := ""
var budget := 0
## 0..100. Starts at start_mood (70) and changes when things happen.
var mood := 0
## Why the mood last changed (shown when you tap a customer, in M5).
var mood_reason := ""
var state := State.ENTER

# --- Where they are: floor + distance along the walkway (see WalkGeometry). ---
var floor_index := 0
var x := 0.0
## Waypoints still to walk, each {"floor": int, "x": float}.
var path: Array[Dictionary] = []
## While on the stairs: the floor being climbed to (else -1), and progress 0..1.
var climbing_to := -1
var climb_t := 0.0

# --- Their shop. ---
var target_floor := -1
var target_slot := -1
## Their place at the shop: 0..capacity-1 while served, capacity + i while queueing.
var line_pos := 0

# --- Timers, in game seconds. ---
var wait_time := 0.0
var serve_left := 0.0
var serve_total := 0.0


## Changes the mood (kept within 0..100) and remembers why.
func change_mood(amount: int, reason: String) -> void:
	mood = clampi(mood + amount, 0, 100)
	mood_reason = reason


## The face for the current mood. Thresholds come from balance.json.
func face() -> Face:
	if mood >= GameData.balance["face_happy_min"]:
		return Face.HAPPY
	if mood >= GameData.balance["face_ok_min"]:
		return Face.OK
	return Face.ANGRY


## How far through being served, from 0 (just started) to 1 (done).
func serve_progress() -> float:
	if serve_total <= 0.0:
		return 0.0
	return clampf(1.0 - serve_left / serve_total, 0.0, 1.0)
