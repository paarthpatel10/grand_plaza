extends "res://tests/test_case.gd"
## Tests for the scenes that draw the game: the mall, the shop slots, the money bar
## and the main screen layout. They can't judge how things LOOK (that's your job in
## the editor), but they check what's drawn and that taps reach the right places.


func before_each() -> void:
	Economy.reset_money(5000)


## The running game's window. Scenes must be added to it so their _ready() runs.
func _root() -> Window:
	return Engine.get_main_loop().root


## Every node under (and including) this one, as a flat list.
func _all_nodes(node: Node) -> Array:
	var found := [node]
	for child in node.get_children():
		found.append_array(_all_nodes(child))
	return found


func _make_mall(model: MallModel) -> Mall:
	var mall: Mall = load("res://scenes/mall.tscn").instantiate()
	_root().add_child(mall)
	mall.setup(model)
	return mall


func test_mall_draws_all_slots() -> void:
	var mall := _make_mall(MallModel.new(2, 4))
	for f in 2:
		for s in 4:
			var slot := mall.get_slot(f, s)
			check(slot != null, "slot (%d,%d) exists" % [f, s])
			if slot:
				check_eq([slot.floor_index, slot.slot_index], [f, s], "slot knows where it is")
				check_eq(slot.text, "+", "empty slot shows +")
				check(slot.custom_minimum_size.x >= 64 and slot.custom_minimum_size.y >= 64, "slot at least 64x64")
	mall.free()


func test_entrance_once_and_stairs_on_each_floor() -> void:
	var mall := _make_mall(MallModel.new(2, 4))
	var texts := []
	for node in _all_nodes(mall):
		if node is Label:
			texts.append(node.text)
	check_eq(texts.count("Entrance"), 1, "one Entrance")
	check_eq(texts.count("Stairs"), 2, "Stairs on both floors")
	mall.free()


func test_slot_redraws_after_build() -> void:
	var model := MallModel.new(2, 4)
	var mall := _make_mall(model)
	model.try_build(1, 2, "sweet_shop")
	check_eq(mall.get_slot(1, 2).text, "Sweet Shop", "built slot shows the shop name")
	check_eq(mall.get_slot(1, 1).text, "+", "neighbour still empty")
	mall.free()


func test_slot_tap_reports_floor_and_slot() -> void:
	var mall := _make_mall(MallModel.new(2, 4))
	var received := []
	mall.slot_tapped.connect(func(f: int, s: int) -> void: received.append([f, s]))
	mall.get_slot(0, 3).pressed.emit()  # pretend the player tapped it
	check_eq(received, [[0, 3]], "tap reports floor 0, slot 3")
	mall.free()


func test_hud_shows_money_and_floating_cost() -> void:
	var hud: Node = load("res://ui/hud.tscn").instantiate()
	_root().add_child(hud)
	var money_label: Label = hud.get_node("%MoneyLabel")
	check_eq(money_label.text, "5,000", "shows starting money")
	Economy.try_spend(1000)
	check_eq(money_label.text, "4,000", "updates after spending")
	var floating := []
	for node in _all_nodes(hud):
		if node is Label and node.text == "-1,000":
			floating.append(node)
	check_eq(floating.size(), 1, "a floating -1,000 appears")
	hud.free()


func test_only_buttons_and_background_catch_taps() -> void:
	# Layout nodes must let taps fall through to the Background (which will close
	# menus in step 5). Containers catch taps by default, so this guards against that.
	var main: Node = load("res://scenes/main.tscn").instantiate()
	_root().add_child(main)
	for node in _all_nodes(main):
		if not node is Control:
			continue
		var expected := Control.MOUSE_FILTER_IGNORE
		# Panels catch taps too, so tapping a menu's empty area doesn't close it.
		if node is Button or node.name in ["Background", "BuildMenu", "ShopInfoPanel"]:
			expected = Control.MOUSE_FILTER_STOP
		check_eq(node.mouse_filter, expected, "mouse_filter of %s" % main.get_path_to(node))
	main.free()


func test_layout_fits_base_size() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	_root().add_child(main)
	var needed: Vector2 = main.get_node("Layout").get_combined_minimum_size()
	check(needed.x <= 1280 and needed.y <= 720, "layout needs %s, must fit 1280x720" % needed)
	main.free()


func test_geometry_matches_layout() -> void:
	# The customers' idea of where each shop's door is (pure maths) must match where
	# the shop is actually drawn, or people would queue in front of the wrong shop.
	var main: Node = load("res://scenes/main.tscn").instantiate()
	_root().add_child(main)
	# Build every shop type, so a long shop name can't secretly widen a slot.
	var ids := ["chai_stall", "sweet_shop", "kurta_shop", "phone_store"]
	for s in 4:
		main.mall_model.try_build(1, s, ids[s])
	await Engine.get_main_loop().process_frame
	await Engine.get_main_loop().process_frame
	var geo := Mall.make_geometry(4)
	for f in 2:
		for s in 4:
			var slot_rect: Rect2 = main.mall.get_slot(f, s).get_global_rect()
			var door: Vector2 = main.mall.walk_point(f, geo.door_x[s])
			check(absf(door.x - slot_rect.get_center().x) <= 1.0, "door of (%d,%d) at slot centre (door %s, slot %s)" % [f, s, door.x, slot_rect.get_center().x])
			check(door.y > slot_rect.end.y, "walkway of floor %d is below its shops" % f)
	check(main.mall.walk_point(1, 0.0).y < main.mall.walk_point(0, 0.0).y, "first floor walkway is above the ground floor's")
	check(geo.entrance_x < geo.inside_x and geo.inside_x < geo.door_x[0], "entrance, then inside, then the first door")
	check(geo.stairs_x > geo.door_x[3], "stairs are right of the last shop")
	main.free()
