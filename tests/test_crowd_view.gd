extends "res://tests/test_case.gd"
## Tests for drawing customers on the main screen: one figure per customer, standing
## on the walkway, mood face colours, the "+20" sale float, and that customers
## never get in the way of tapping shops.

const TICK := 0.1

var main: Node
var crowd: CrowdSim
var layer: Control


func before_each() -> void:
	Economy.reset_money(50000)


## Starts the main screen with the simulation under the test's control:
## no random arrivals, and the real clock unplugged so only the test moves time.
func _start() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	Engine.get_main_loop().root.add_child(main)
	crowd = main.crowd
	crowd.max_customers = 0
	GameClock.tick.disconnect(crowd.step)
	layer = main.get_node("%CrowdLayer")
	await main.get_tree().process_frame
	await main.get_tree().process_frame


func _run(seconds: float) -> void:
	for i in roundi(seconds / TICK):
		crowd.step(TICK)


func _views() -> Array:
	return layer.get_children().filter(func(n: Node) -> bool: return n is CustomerView)


## Same real-click helper as test_build_flow: move, press, release in one go.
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


func test_view_per_customer() -> void:
	await _start()
	var a := crowd.spawn_customer("drinks", 100)
	crowd.spawn_customer("drinks", 100)
	crowd.spawn_customer("drinks", 100)
	check_eq(_views().size(), 3, "one figure per customer")
	var a_view: Node = _views()[0]
	crowd.remove_customer(a)
	check_eq(_views().size(), 2, "a figure disappears when its customer leaves")
	check(not a_view.is_inside_tree(), "the right figure was removed")
	main.free()


func test_view_on_walkway() -> void:
	await _start()
	main.mall_model.try_build(0, 3, "chai_stall")  # a long walk along the ground floor
	var c := crowd.spawn_customer("drinks", 100)
	_run(1.0)
	await main.get_tree().process_frame
	var view: Node2D = _views()[0]
	var spot: Vector2 = main.mall.walk_point(c.floor_index, c.x)
	check(view.global_position.distance_to(spot) < 0.5, "after a big jump the figure snaps to the spot (%s vs %s)" % [view.global_position, spot])
	crowd.step(TICK)
	await main.get_tree().process_frame
	spot = main.mall.walk_point(c.floor_index, c.x)
	check(view.global_position.distance_to(spot) <= 13.0, "within one tick of walking (%s vs %s)" % [view.global_position, spot])
	main.free()


func test_sale_float_appears() -> void:
	await _start()
	main.mall_model.try_build(0, 0, "chai_stall")
	crowd.spawn_customer("drinks", 100)
	var guard := 0
	while Economy.money < 49000 + 20 and guard < 200:  # build cost 1,000 was taken
		crowd.step(TICK)
		guard += 1
	var floats := layer.get_children().filter(func(n: Node) -> bool: return n is Label and n.text == "+20")
	check_eq(floats.size(), 1, "a green +20 floats above the stall")
	if floats.size() == 1:
		var slot_rect: Rect2 = main.mall.get_slot(0, 0).get_global_rect()
		var label: Label = floats[0]
		check(absf(label.get_global_rect().get_center().x - slot_rect.get_center().x) < 2.0, "centred over the stall")
		check_eq(label.mouse_filter, Control.MOUSE_FILTER_IGNORE, "the float never catches taps")
	main.free()


func test_customers_do_not_block_taps() -> void:
	await _start()
	main.mall_model.try_build(0, 1, "chai_stall")
	for i in 20:
		crowd.spawn_customer("drinks", 100)
	_run(3.0)  # they crowd around the stall's door
	await main.get_tree().process_frame
	# Tap the bottom edge of the slots, right where customers' heads overlap them.
	var empty_rect: Rect2 = main.mall.get_slot(0, 0).get_global_rect()
	await _click_at(Vector2(empty_rect.get_center().x, empty_rect.end.y - 5))
	check(main.get_node("%BuildMenu").visible, "tapping the empty slot still opens the build menu")
	check_eq([main.selected_floor, main.selected_slot], [0, 0], "for the right slot")
	var stall_rect: Rect2 = main.mall.get_slot(0, 1).get_global_rect()
	await _click_at(Vector2(stall_rect.get_center().x, stall_rect.end.y - 5))
	check(main.get_node("%ShopInfoPanel").visible, "tapping the busy stall still opens its info panel")
	main.free()


func test_face_matches_mood() -> void:
	await _start()
	var c := crowd.spawn_customer("drinks", 100)
	var view: CustomerView = _views()[0]
	check_eq(view.face_color(), CustomerView.HAPPY_COLOR, "mood 70: green face")
	c.mood = 50
	check_eq(view.face_color(), CustomerView.OK_COLOR, "mood 50: yellow face")
	c.mood = 30
	check_eq(view.face_color(), CustomerView.ANGRY_COLOR, "mood 30: red face")
	check_eq(CustomerView.ANGRY_COLOR, Color("#E2483D"), "the red from the style guide")
	main.free()


func test_long_queue_stays_on_walkway() -> void:
	# A long queue squeezes together instead of running off the end of the walkway.
	await _start()
	main.mall_model.try_build(0, 3, "phone_store")  # rightmost shop, serves only 2
	for i in 40:
		crowd.spawn_customer("electronics", 600)
	_run(8.0)
	check(crowd.queue_count(0, 3) > 30, "a long queue formed (%d)" % crowd.queue_count(0, 3))
	await main.get_tree().process_frame
	var geo := crowd.geometry
	var walkway_end: float = main.mall.walk_point(0, geo.stairs_x + Mall.SIDE_WIDTH / 2.0).x
	for view in _views():
		check(view.global_position.x <= walkway_end, "customer at x=%s stays on the walkway (ends at %s)" % [view.global_position.x, walkway_end])
	main.free()


func test_standing_customer_stays_still() -> void:
	# Bug report: customers being served shook quickly from side to side.
	# Walk the customer to the stall tick by tick with real frames in between (like
	# the real game), then check their figure doesn't move while they're served.
	await _start()
	main.mall_model.try_build(0, 0, "chai_stall")
	var c := crowd.spawn_customer("drinks", 100)
	var guard := 0
	while c.state != CustomerSim.State.SERVED and guard < 100:
		crowd.step(TICK)
		await main.get_tree().process_frame
		guard += 1
	check(c.state == CustomerSim.State.SERVED, "reached the stall")
	await main.get_tree().create_timer(0.2).timeout  # let the arrival slide finish
	var view: Node2D = _views()[0]
	var xs := []
	for i in 30:  # about half a second: several clock ticks
		await main.get_tree().process_frame
		xs.append(view.global_position.x)
	var spread: float = xs.max() - xs.min()
	check(spread < 0.5, "a customer being served stands still (moved %s px)" % spread)
	main.free()


func test_no_figure_ever_jumps() -> void:
	# With the real clock running, no figure may jump: people walk to their spot
	# in a queue, move up in it, and walk away when they give up.
	main = load("res://scenes/main.tscn").instantiate()
	Engine.get_main_loop().root.add_child(main)
	crowd = main.crowd
	crowd.max_customers = 0
	crowd.patience = 2.0  # so some give up within this short test
	layer = main.get_node("%CrowdLayer")
	await main.get_tree().process_frame
	main.mall_model.try_build(0, 0, "chai_stall")  # serves 3 at once
	for i in 8:
		crowd.spawn_customer("drinks", 100)
	var last := {}  # view -> position in the previous frame
	var worst := 0.0
	var timer := main.get_tree().create_timer(5.0)
	while timer.time_left > 0.0:
		await main.get_tree().process_frame
		for view in _views():
			if last.has(view):
				worst = maxf(worst, view.global_position.distance_to(last[view]))
			last[view] = view.global_position
	check(crowd.queue_count(0, 0) + crowd.serving_count(0, 0) < 8, "some were served or gave up during the test")
	check(worst <= 20.0, "no figure jumps more than 20 px in one frame (worst %s px)" % worst)
	main.free()
