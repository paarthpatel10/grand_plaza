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
