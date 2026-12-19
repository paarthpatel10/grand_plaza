extends "res://tests/test_case.gd"
## Tests for MallModel: the plain record of which shop is in which slot,
## and the one safe rule for building.

var mall: MallModel


func before_each() -> void:
	mall = MallModel.new(2, 4)
	Economy.reset_money(5000)


func test_all_slots_start_empty() -> void:
	for f in 2:
		for s in 4:
			check(mall.is_empty(f, s), "slot (%d,%d) starts empty" % [f, s])
			check_eq(mall.get_shop(f, s), {}, "empty slot (%d,%d) gives {}" % [f, s])


func test_build_places_and_charges() -> void:
	check_eq(mall.try_build(0, 1, "chai_stall"), true, "build succeeds")
	check_eq(Economy.money, 4000, "cost taken")
	check_eq(mall.get_shop(0, 1), {"shop_id": "chai_stall", "level": 1}, "shop stored at level 1")
	check(mall.is_empty(0, 0) and mall.is_empty(0, 2) and mall.is_empty(1, 1), "other slots still empty")


func test_build_twice_same_slot_charges_once() -> void:
	# This is what protects against a fast double-tap.
	mall.try_build(0, 1, "chai_stall")
	check_eq(mall.try_build(0, 1, "chai_stall"), false, "second build on the same slot refused")
	check_eq(Economy.money, 4000, "charged only once")


func test_cannot_afford_changes_nothing() -> void:
	Economy.reset_money(1200)
	check_eq(mall.try_build(0, 0, "phone_store"), false, "can't afford a Phone Store")
	check(mall.is_empty(0, 0), "slot still empty")
	check_eq(Economy.money, 1200, "money unchanged")


func test_exact_money_builds() -> void:
	Economy.reset_money(1000)
	check_eq(mall.try_build(0, 0, "chai_stall"), true, "exactly enough money builds")
	check_eq(Economy.money, 0, "money is 0")


func test_duplicate_types_allowed() -> void:
	check_eq(mall.try_build(0, 0, "chai_stall"), true, "first Chai Stall")
	check_eq(mall.try_build(1, 2, "chai_stall"), true, "second Chai Stall")
	check_eq(Economy.money, 3000, "each charged separately")


func test_out_of_range_and_unknown_refused() -> void:
	# An error line for the unknown shop id is expected in the output.
	check_eq(mall.try_build(2, 0, "chai_stall"), false, "floor 2 doesn't exist")
	check_eq(mall.try_build(0, 4, "chai_stall"), false, "slot 4 doesn't exist")
	check_eq(mall.try_build(-1, 0, "chai_stall"), false, "negative floor refused")
	check_eq(mall.try_build(0, 0, "nope"), false, "unknown shop refused")
	check_eq(Economy.money, 5000, "no money taken")
	check(mall.is_empty(0, 0), "slot still empty")


func test_signal_emitted() -> void:
	var received := []
	mall.shop_built.connect(func(f: int, s: int) -> void: received.append([f, s]))
	mall.try_build(1, 3, "kurta_shop")
	mall.try_build(1, 3, "kurta_shop")  # refused, so no second signal
	check_eq(received, [[1, 3]], "one shop_built signal with floor and slot")


func test_floor_names() -> void:
	check_eq(MallModel.floor_name(0), "Ground floor", "floor 0")
	check_eq(MallModel.floor_name(1), "First floor", "floor 1")
	check_eq(MallModel.floor_name(2), "Floor 2", "floor 2")
