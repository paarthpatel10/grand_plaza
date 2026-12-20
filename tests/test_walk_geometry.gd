extends "res://tests/test_case.gd"
## Tests for WalkGeometry: customers walk along a straight walkway on each floor,
## and use the stairs (right end) to change floor. Positions are "floor + x".

var geo: WalkGeometry


func before_each() -> void:
	# Built by hand, so these tests don't depend on the screen layout.
	geo = WalkGeometry.new()
	geo.entrance_x = 50.0
	geo.inside_x = 110.0
	geo.stairs_x = 1000.0
	geo.door_x = [200.0, 400.0, 600.0, 800.0]


func test_route_same_floor() -> void:
	check_eq(geo.route(0, 100.0, 0, 600.0), [{"floor": 0, "x": 600.0}], "same floor: walk straight there")


func test_route_upstairs() -> void:
	var expected := [{"floor": 0, "x": 1000.0}, {"floor": 1, "x": 1000.0}, {"floor": 1, "x": 500.0}]
	check_eq(geo.route(0, 100.0, 1, 500.0), expected, "walk to the stairs, climb, walk to the shop")


func test_route_downstairs() -> void:
	var expected := [{"floor": 1, "x": 1000.0}, {"floor": 0, "x": 1000.0}, {"floor": 0, "x": 50.0}]
	check_eq(geo.route(1, 600.0, 0, 50.0), expected, "back down to the exit")


func test_walk_seconds() -> void:
	check(is_equal_approx(geo.walk_seconds(0, 100.0, 0, 340.0, 120.0, 2.0), 2.0), "240 px at 120 px/s is 2 s")
	var upstairs := geo.walk_seconds(0, 100.0, 1, 500.0, 120.0, 2.0)
	check(is_equal_approx(upstairs, (900.0 + 500.0) / 120.0 + 2.0), "upstairs adds the climb (got %s)" % upstairs)
