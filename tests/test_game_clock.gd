extends "res://tests/test_case.gd"
## Tests for GameClock: it turns real time into fixed "ticks", the steps the
## simulation moves forward in. Each test makes its own clock (not the autoload),
## so the real game clock is never disturbed.

var clock: Node
var ticks: Array = []


func before_each() -> void:
	clock = load("res://scripts/autoload/game_clock.gd").new()
	clock.tick_length = 0.1
	ticks = []
	clock.tick.connect(func(dt: float) -> void: ticks.append(dt))


func _finish() -> void:
	clock.free()


func test_ticks_per_advance() -> void:
	clock.advance(0.25)
	check_eq(ticks.size(), 2, "0.25 s of real time gives 2 ticks of 0.1 s")
	check(ticks.size() == 2 and is_equal_approx(ticks[0], 0.1), "each tick carries dt = 0.1")
	check(is_equal_approx(clock.tick_fraction(), 0.5), "halfway into the next tick (got %s)" % clock.tick_fraction())
	_finish()


func test_speed_zero_no_ticks() -> void:
	clock.speed = 0.0
	clock.advance(1.0)
	check_eq(ticks.size(), 0, "paused clock sends no ticks")
	_finish()


func test_speed_doubles_ticks() -> void:
	clock.speed = 2.0
	clock.advance(0.2)
	check_eq(ticks.size(), 4, "2x speed: 0.2 s real time is 4 ticks")
	_finish()


func test_tick_cap() -> void:
	# After a long freeze (e.g. the browser tab was hidden) we don't try to catch up
	# hundreds of ticks in one frame; that would freeze the game again.
	clock.advance(10.0)
	check_eq(ticks.size(), 5, "at most 5 ticks per frame")
	check(clock.tick_fraction() < 1.0, "the leftover time was dropped")
	_finish()
