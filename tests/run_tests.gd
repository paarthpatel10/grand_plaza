extends Node
## Runs every test script listed below, prints PASS/FAIL for each test,
## then quits the game: exit code 0 means all passed, 1 means something failed.
##
## Run it from a terminal in the project folder:
##   C:/Godot/Godot_v4.8-stable_win64_console.exe --path . --scene res://tests/run_tests.tscn
## (No --headless: the click tests need a real window. A window flashes open and closes.)
## (Running it as a scene means our autoloads, like GameData, exist during the tests.)

const TEST_SCRIPTS := [
	"res://tests/test_game_data.gd",
	"res://tests/test_economy.gd",
	"res://tests/test_game_clock.gd",
	"res://tests/test_mall_model.gd",
	"res://tests/test_walk_geometry.gd",
	"res://tests/test_crowd_choice.gd",
	"res://tests/test_crowd_shop.gd",
	"res://tests/test_views.gd",
	"res://tests/test_build_flow.gd",
	"res://tests/test_crowd_view.gd",
	"res://tests/test_stress.gd",
]


const ErrorCounter := preload("res://tests/error_counter.gd")

var _errors := ErrorCounter.new()


func _ready() -> void:
	# Count every error Godot logs, so a test that crashes or logs an unexpected
	# error is reported as FAIL instead of a false PASS.
	OS.add_logger(_errors)
	# Wait until Godot has finished setting up the window. Until then it refuses
	# new scenes, and the scene tests need to add their scenes to it.
	_run_all.call_deferred()


func _run_all() -> void:
	var passed := 0
	var failed := 0

	for path in TEST_SCRIPTS:
		print(path)
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			# The script didn't load, usually a typo or a missing class/autoload.
			print("  FAIL could not load %s (see the error above)" % path)
			failed += 1
			continue

		for method in script.get_script_method_list():
			var test_name: String = method["name"]
			if not test_name.begins_with("test_"):
				continue
			# A fresh object per test, so tests can't affect each other.
			var test = script.new()
			var nodes_before := get_tree().root.get_children()
			var errors_before := _errors.error_count()
			test.before_each()
			# "await" lets a test wait for frames (e.g. for the layout); normal tests finish at once.
			await test.call(test_name)

			# A test must log exactly the errors it announced with expect_errors().
			var new_errors := _errors.messages_since(errors_before)
			if new_errors.size() != test.expected_errors:
				test.failures.append("logged %d error(s), expected %d:" % [new_errors.size(), test.expected_errors])
				for message in new_errors:
					test.failures.append("    " + message)

			# Remove any scene a test left behind (e.g. it crashed before freeing it),
			# so it can't affect the next test.
			for node in get_tree().root.get_children():
				if not node in nodes_before:
					node.free()

			if test.failures.is_empty():
				passed += 1
				print("  PASS %s" % test_name)
			else:
				failed += 1
				print("  FAIL %s" % test_name)
				for failure in test.failures:
					print("       - %s" % failure)

	if failed == 0:
		print("ALL TESTS PASSED (%d)" % passed)
	else:
		print("%d FAILED, %d passed" % [failed, passed])
	get_tree().quit(1 if failed > 0 else 0)
