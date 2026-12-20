class_name WalkGeometry
extends RefCounted
## WalkGeometry: where things are along the walkways, as plain numbers.
## A customer's position is "which floor + how far along" (x, in pixels from the
## left edge of a floor). Every floor has the same layout, so one list of door
## positions works for all floors. No drawing here: tests can build one by hand.

## Middle of the Entrance (ground floor). Customers appear and disappear here.
var entrance_x := 0.0
## A few steps inside the entrance, where a new customer decides where to go
## (so the player can see their face change before they turn around).
var inside_x := 0.0
## Middle of the Stairs, at the right end of every floor.
var stairs_x := 0.0
## door_x[slot] = middle of that shop slot, where customers stand to be served.
var door_x: Array[float] = []
## The right end of the walkway. Queues never stretch past it.
var walkway_end_x := 0.0

const SERVE_SPREAD := 16.0  # px between customers being served at the same shop
const QUEUE_STEP := 18.0    # px between customers in a queue (less if the queue is long)


## The waypoints to walk from one spot to another. Each is {"floor": int, "x": float}.
## Two waypoints in a row on different floors mean "climb the stairs between them".
func route(from_floor: int, _from_x: float, to_floor: int, to_x: float) -> Array[Dictionary]:
	var points: Array[Dictionary] = []
	if from_floor != to_floor:
		var step := 1 if to_floor > from_floor else -1
		# Walk to the stairs, then climb one floor at a time.
		var f := from_floor
		points.append({"floor": f, "x": stairs_x})
		while f != to_floor:
			f += step
			points.append({"floor": f, "x": stairs_x})
	points.append({"floor": to_floor, "x": to_x})
	return points


## Where a customer stands at a shop. Those being served (line_pos 0..capacity-1)
## stand side by side around the door; the queue (line_pos capacity, capacity+1, ...)
## lines up to the right, squeezing closer together if it would run past the
## walkway's end.
func line_spot_x(slot_index: int, line_pos: int, capacity: int, queue_length: int) -> float:
	var door := door_x[slot_index]
	var middle := (capacity - 1) / 2.0
	if line_pos < capacity:
		return door + (line_pos - middle) * SERVE_SPREAD
	var start := door + middle * SERVE_SPREAD
	var step := minf(QUEUE_STEP, (walkway_end_x - start) / maxi(queue_length, 1))
	return start + (line_pos - capacity + 1) * step


## How long the walk takes: horizontal distance / speed, plus stairs_time per floor.
## Used to score shops ("closer is better").
func walk_seconds(from_floor: int, from_x: float, to_floor: int, to_x: float,
		speed: float, stairs_time: float) -> float:
	if from_floor == to_floor:
		return absf(to_x - from_x) / speed
	var distance := absf(stairs_x - from_x) + absf(to_x - stairs_x)
	return distance / speed + stairs_time * absi(to_floor - from_floor)
