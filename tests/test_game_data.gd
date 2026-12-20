extends "res://tests/test_case.gd"
## Tests for the GameData autoload, which reads data/shops.json and data/balance.json.


func test_four_shops_loaded() -> void:
	var ids := []
	for shop in GameData.shops:
		ids.append(shop["id"])
	check_eq(ids, ["chai_stall", "sweet_shop", "kurta_shop", "phone_store"], "shop ids in file order")


func test_costs_match_spec() -> void:
	check_eq(GameData.get_shop("chai_stall")["build_cost"], 1000, "Chai Stall cost")
	check_eq(GameData.get_shop("sweet_shop")["build_cost"], 1500, "Sweet Shop cost")
	check_eq(GameData.get_shop("kurta_shop")["build_cost"], 2500, "Kurta Shop cost")
	check_eq(GameData.get_shop("phone_store")["build_cost"], 4000, "Phone Store cost")


func test_numbers_are_ints() -> void:
	# JSON gives floats (1000.0); GameData must turn whole numbers into ints.
	for shop in GameData.shops:
		for key in ["build_cost", "item_price", "capacity", "serve_time"]:
			check(typeof(shop[key]) == TYPE_INT, "%s.%s should be an int" % [shop["id"], key])
	for key in ["starting_money", "floors", "slots_per_floor"]:
		check(typeof(GameData.balance[key]) == TYPE_INT, "balance.%s should be an int" % key)


func test_balance_values() -> void:
	check_eq(GameData.balance["starting_money"], 5000, "starting money")
	check_eq(GameData.balance["floors"], 2, "floors")
	check_eq(GameData.balance["slots_per_floor"], 4, "slots per floor")
	check_eq(GameData.balance["currency_symbol"], "", "currency symbol")


func test_unknown_shop_is_empty() -> void:
	expect_errors(1)  # this test logs one error on purpose
	check_eq(GameData.get_shop("nope"), {}, "unknown shop id gives {}")


func test_missing_file_returns_null() -> void:
	expect_errors(1)  # this test logs one error on purpose
	check_eq(GameData.load_json("res://data/missing.json"), null, "missing file gives null")


func test_m2_balance_values() -> void:
	var b: Dictionary = GameData.balance
	# Whole numbers: must be ints so they never show as "30.0".
	var ints := {"max_customers": 30, "budget_min": 30, "budget_max": 600, "start_mood": 70,
		"mood_bought": 20, "mood_no_shop": -30, "mood_too_expensive": -15, "mood_queue_too_long": -20,
		"face_happy_min": 70, "face_ok_min": 40, "ticks_per_second": 10}
	for key in ints:
		check_eq(b.get(key), ints[key], "balance.%s" % key)
	# Times and speeds stay floats, so they can be tuned to values like 2.5.
	var floats := {"spawn_interval": 5.0, "patience": 10.0, "walk_speed": 120.0, "stairs_time": 2.0, "queue_penalty": 8.0}
	for key in floats:
		check_eq(b.get(key), floats[key], "balance.%s" % key)
	check_eq(b.get("wish_weights"), {"drinks": 1.0, "sweets": 1.0, "clothes": 1.0, "electronics": 1.0}, "wish weights")
