extends RefCounted
## Base for our tiny home-made tests (no plugin needed).
## A test script extends this file and adds functions named test_something().
## Inside a test, call check() or check_eq(); every failed check is recorded here.

var failures: Array[String] = []


## Runs before every single test, so each test starts from a clean state.
## Test scripts override this when they need setup.
func before_each() -> void:
	pass


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


## Strict compare: the TYPE must match too, so 1000 (int) and 1000.0 (float) count as different.
## That matters because JSON numbers arrive as floats and would show as "1000.0" on screen.
func check_eq(actual: Variant, expected: Variant, message: String) -> void:
	if typeof(actual) != typeof(expected) or actual != expected:
		failures.append("%s (expected %s, got %s)" % [message, var_to_str(expected), var_to_str(actual)])
