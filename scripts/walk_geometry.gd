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


## How long the walk takes: horizontal distance / speed, plus stairs_time per floor.
## Used to score shops ("closer is better").
func walk_seconds(from_floor: int, from_x: float, to_floor: int, to_x: float,
		speed: float, stairs_time: float) -> float:
	if from_floor == to_floor:
		return absf(to_x - from_x) / speed
	var distance := absf(stairs_x - from_x) + absf(to_x - stairs_x)
	return distance / speed + stairs_time * absi(to_floor - from_floor)
