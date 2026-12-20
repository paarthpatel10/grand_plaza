extends "res://tests/test_case.gd"
## Stress tests: the debug button that adds 200 customers, and a long busy run
## that checks the money stays exact (every coin earned matches a sale).


func before_each() -> void:
	Economy.reset_money(50000)


func test_debug_button_spawns_200() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	Engine.get_main_loop().root.add_child(main)
	GameClock.tick.disconnect(main.crowd.step)  # only the button adds customers here
	var panel: Control = main.get_node("%DebugPanel")
	check_eq(panel.visible, OS.is_debug_build(), "debug panel shows only in debug builds")
	var button: Button = panel.get_node("%AddCustomersButton")
	check(button.custom_minimum_size.y >= 64, "button is big enough to tap")
	button.pressed.emit()
	check_eq(main.crowd.customers.size(), 200, "200 customers added, ignoring the maximum of 30")
	main.free()


func test_money_exact_under_load() -> void:
	var model := MallModel.new(2, 4)
	var ids := ["chai_stall", "sweet_shop", "kurta_shop", "phone_store"]
	for f in 2:
		for s in 4:
			model.try_build(f, s, ids[s])
	Economy.reset_money(0)  # from here on, every coin must come from a sale
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var crowd := CrowdSim.new(model, Mall.make_geometry(4), rng)
	var sales_total := [0]  # an Array, so the lambda below can add to it
	crowd.sale_made.connect(func(_f: int, _s: int, amount: int) -> void: sales_total[0] += amount)
	for i in 200:
		crowd.spawn_customer()
	for i in 1200:  # 120 s of game time
		crowd.step(0.1)
	check(sales_total[0] > 0, "the crowd bought things")
	check_eq(Economy.money, sales_total[0], "money gained equals the sum of all sales")
	for c in crowd.customers:
		check(c.state != CustomerSim.State.GONE, "nobody still listed after leaving")
		check(c.mood >= 0 and c.mood <= 100, "mood within 0..100")
		check(c.budget >= 0, "nobody spent more than their budget")
	for f in 2:
		for s in 4:
			check(crowd.serving_count(f, s) <= crowd.capacity_at(Vector2i(f, s)), "shop (%d,%d) within capacity" % [f, s])
