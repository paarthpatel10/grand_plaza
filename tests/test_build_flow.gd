extends "res://tests/test_case.gd"
## Tests for the whole tap-to-build flow on the main screen: build menu, shop info
## panel, and the rules about what opens and closes. Each test starts a fresh main screen.

var main: Node
var menu: BuildMenu
var info: ShopInfoPanel


func before_each() -> void:
	Economy.reset_money(5000)


## Creates the main screen. Call at the start of each test (after setting money if needed).
func _start() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	Engine.get_main_loop().root.add_child(main)
	menu = main.get_node("%BuildMenu")
	info = main.get_node("%ShopInfoPanel")


func _tap_slot(floor_index: int, slot_index: int) -> void:
	main.mall.get_slot(floor_index, slot_index).pressed.emit()


func _selected_slots() -> Array:
	var found := []
	for f in 2:
		for s in 4:
			if main.mall.get_slot(f, s)._selected:
				found.append([f, s])
	return found


## A real simulated mouse click at a screen position: move there, press, release,
## sent through Godot's normal input system.
## (Needs a real window: without one, Godot doesn't deliver clicks to buttons.)
## All three are sent back-to-back with NO frame in between, so a movement of your
## real mouse can't slip between press and release and spoil the click.
func _click_at(pos: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	move.position = pos
	move.global_position = pos
	Input.parse_input_event(move)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = pos
		event.global_position = pos
		Input.parse_input_event(event)
	await main.get_tree().process_frame


func _center_of(control: Control) -> Vector2:
	return control.get_global_rect().get_center()


func test_nothing_open_at_start() -> void:
	_start()
	check(not menu.visible and not info.visible, "no menu or panel open at start")
	main.free()


func test_tap_empty_slot_opens_build_menu() -> void:
	_start()
	_tap_slot(0, 1)
	check(menu.visible, "build menu opens")
	check(not info.visible, "info panel stays closed")
	check_eq(menu.get_node("%Title").text, "Build on Ground floor, slot 2", "title names the slot")
	check_eq(_selected_slots(), [[0, 1]], "tapped slot is highlighted")
	main.free()


func test_menu_lists_all_shops_with_costs() -> void:
	_start()
	_tap_slot(0, 0)
	for shop in GameData.shops:
		var button := menu.get_shop_button(shop["id"])
		check(button != null, "%s has a button" % shop["id"])
		if button:
			check_eq(menu.get_cost_text(shop["id"]), Economy.format_money(shop["build_cost"]), "%s cost shown" % shop["id"])
			check(button.custom_minimum_size.y >= 64, "%s button at least 64 tall" % shop["id"])
	main.free()


func test_choose_shop_builds_in_that_slot_and_closes() -> void:
	_start()
	_tap_slot(1, 2)
	menu.get_shop_button("sweet_shop").pressed.emit()
	check_eq(main.mall_model.get_shop(1, 2), {"shop_id": "sweet_shop", "level": 1}, "built in the tapped slot")
	check_eq(Economy.money, 3500, "cost taken")
	check(not menu.visible, "menu closes")
	check_eq(_selected_slots(), [], "highlight cleared")
	main.free()


func test_unaffordable_shops_greyed_with_reason() -> void:
	Economy.reset_money(1200)
	_start()
	_tap_slot(0, 0)
	check(not menu.get_shop_button("chai_stall").disabled, "Chai Stall affordable")
	check_eq(menu.get_cost_text("chai_stall"), "1,000", "affordable shows the cost")
	for id in ["sweet_shop", "kurta_shop", "phone_store"]:
		check(menu.get_shop_button(id).disabled, "%s greyed out" % id)
	check_eq(menu.get_cost_text("sweet_shop"), "Need 1,500", "greyed shows the reason")
	main.free()


func test_menu_updates_when_money_changes() -> void:
	_start()
	_tap_slot(0, 0)
	Economy.reset_money(1200)
	check(menu.get_shop_button("phone_store").disabled, "Phone Store greys out as money drops")
	main.free()


func test_double_press_builds_once() -> void:
	_start()
	_tap_slot(0, 0)
	var button := menu.get_shop_button("chai_stall")
	button.pressed.emit()
	button.pressed.emit()
	check_eq(Economy.money, 4000, "charged once")
	main.free()


func test_tap_other_empty_slot_moves_menu() -> void:
	_start()
	_tap_slot(0, 1)
	_tap_slot(1, 3)
	check(menu.visible, "menu still open")
	check_eq(menu.get_node("%Title").text, "Build on First floor, slot 4", "title moved")
	check_eq(_selected_slots(), [[1, 3]], "highlight moved")
	check_eq(Economy.money, 5000, "nothing charged")
	main.free()


func test_tap_built_shop_opens_info_not_menu() -> void:
	_start()
	main.mall_model.try_build(0, 2, "kurta_shop")
	_tap_slot(0, 1)  # open the build menu first
	_tap_slot(0, 2)  # then tap the built shop
	check(info.visible, "info panel opens")
	check(not menu.visible, "build menu closes")
	check_eq(info.get_node("%NameLabel").text, "Kurta Shop", "shows the shop name")
	check_eq(_selected_slots(), [], "no slot highlighted")
	main.free()


func test_close_buttons_close() -> void:
	_start()
	_tap_slot(0, 0)
	menu.get_node("%CloseButton").pressed.emit()
	check(not menu.visible, "build menu Close works")
	main.mall_model.try_build(0, 0, "chai_stall")
	_tap_slot(0, 0)
	info.get_node("%CloseButton").pressed.emit()
	check(not info.visible, "info panel Close works")
	check_eq(Economy.money, 4000, "closing spends nothing")
	main.free()


func test_real_clicks_route_correctly() -> void:
	# Real simulated clicks, to prove taps reach the right node through the layout.
	if DisplayServer.get_name() == "headless":
		check(false, "this test needs a real window: run the tests without --headless (F6 in the editor is fine)")
		return
	Economy.reset_money(1200)
	_start()
	await main.get_tree().process_frame  # let Godot lay out the screen first
	await main.get_tree().process_frame

	await _click_at(_center_of(main.mall.get_slot(0, 0)))
	check(menu.visible, "clicking a slot opens the menu")

	await _click_at(_center_of(menu.get_shop_button("phone_store")))
	check(menu.visible, "clicking a greyed shop keeps the menu open")
	check_eq(Economy.money, 1200, "clicking a greyed shop spends nothing")

	await _click_at(_center_of(main.get_node("Layout/HUD")))
	check(not menu.visible, "clicking the top bar closes the menu")

	await _click_at(_center_of(main.mall.get_slot(0, 0)))
	check(menu.visible, "menu open again")
	await _click_at(main.get_node("%Mall").get_global_rect().position + Vector2(5, 5))  # a floor wall
	check(not menu.visible, "clicking a floor wall closes the menu")

	await _click_at(_center_of(main.mall.get_slot(1, 1)))
	await _click_at(_center_of(menu.get_shop_button("chai_stall")))
	check_eq(main.mall_model.get_shop(1, 1).get("shop_id"), "chai_stall", "clicking an affordable shop builds it")
	check_eq(Economy.money, 200, "and charges it once")
	main.free()
