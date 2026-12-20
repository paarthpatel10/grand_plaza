extends "res://tests/test_case.gd"
## Tests for customers arriving and choosing a shop (CrowdSim + CustomerSim).
## No drawing here: the simulation is stepped by hand in 0.1 s ticks, with a fixed
## random seed, so every run gives exactly the same customers.

const TICK := 0.1

var model: MallModel
var geo: WalkGeometry
var crowd: CrowdSim


func before_each() -> void:
	Economy.reset_money(50000)
	model = MallModel.new(2, 4)
	geo = Mall.make_geometry(4)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	crowd = CrowdSim.new(model, geo, rng)


func _run(seconds: float) -> void:
	for i in roundi(seconds / TICK):
		crowd.step(TICK)


func test_first_spawn_after_interval() -> void:
	for i in 49:
		crowd.step(TICK)
	check_eq(crowd.customers.size(), 0, "nobody before 5 s")
	crowd.step(TICK)
	crowd.step(TICK)
	check_eq(crowd.customers.size(), 1, "one customer at 5 s")


func test_max_customers_hold_then_one() -> void:
	crowd.max_customers = 2
	model.try_build(1, 3, "chai_stall")  # far away, so these two stay in the mall
	crowd.spawn_customer("drinks", 100)
	crowd.spawn_customer("drinks", 100)
	_run(7.0)
	check_eq(crowd.customers.size(), 2, "full: nobody new arrives")
	crowd.remove_customer(crowd.customers[0])
	crowd.step(TICK)
	check_eq(crowd.customers.size(), 2, "a place freed up: exactly one arrives")
	crowd.step(TICK)
	check_eq(crowd.customers.size(), 2, "and not a second one straight after")


func test_budget_and_wish_in_range() -> void:
	var wishes := {}
	for i in 200:
		var c := crowd.spawn_customer()
		check(c.budget >= 30 and c.budget <= 600, "budget %d within 30..600" % c.budget)
		check(c.wish in ["drinks", "sweets", "clothes", "electronics"], "known wish '%s'" % c.wish)
		check_eq(c.mood, 70, "starting mood")
		wishes[c.wish] = true
	check_eq(wishes.size(), 4, "every kind of wish turns up")


func test_spawn_signal() -> void:
	var added := []
	crowd.customer_added.connect(func(c: CustomerSim) -> void: added.append(c))
	var c := crowd.spawn_customer("sweets", 50)
	check_eq(added, [c], "customer_added sent once")
	check_eq([c.floor_index, c.x], [0, geo.entrance_x], "starts at the entrance")


func test_walk_speed() -> void:
	var c := crowd.spawn_customer("drinks", 100)
	_run(0.4)
	check(c.state == CustomerSim.State.ENTER, "still walking in after 0.4 s")
	check(is_equal_approx(c.x, geo.entrance_x + 48.0), "48 px in 0.4 s at 120 px/s (x=%s)" % c.x)
	_run(0.1)
	check(c.state != CustomerSim.State.ENTER, "inside after 0.5 s (60 px), and has decided")


func test_no_shop_leaves_sad() -> void:
	var c := crowd.spawn_customer("drinks", 100)
	_run(0.6)
	check_eq(c.mood, 40, "mood 70 - 30")
	check_eq(c.mood_reason, "Nothing I want here!", "reason")
	check(c.state == CustomerSim.State.WALK_TO_EXIT, "heads for the exit")


func test_too_expensive_leaves() -> void:
	model.try_build(0, 0, "phone_store")
	var c := crowd.spawn_customer("electronics", 399)
	_run(0.6)
	check_eq(c.mood, 55, "mood 70 - 15")
	check_eq(c.mood_reason, "Too expensive!", "reason")
	check(c.state == CustomerSim.State.WALK_TO_EXIT, "heads for the exit")


func test_picks_closer_shop() -> void:
	model.try_build(0, 3, "chai_stall")
	model.try_build(1, 0, "chai_stall")
	var c := crowd.spawn_customer("drinks", 100)
	_run(0.6)
	check(c.state == CustomerSim.State.WALK_TO_SHOP, "going to a shop")
	check_eq([c.target_floor, c.target_slot], [0, 3], "the ground-floor stall is closer")


func test_tie_goes_first() -> void:
	model.try_build(0, 0, "chai_stall")
	model.try_build(0, 1, "chai_stall")
	var c := crowd.spawn_customer("drinks", 100)
	c.x = (geo.door_x[0] + geo.door_x[1]) / 2.0  # exactly halfway between the two
	check_eq(crowd.choose_shop(c), Vector2i(0, 0), "a tie goes to the first shop")


func test_built_later_keeps_target() -> void:
	model.try_build(1, 0, "chai_stall")
	var first := crowd.spawn_customer("drinks", 100)
	_run(0.6)
	check_eq([first.target_floor, first.target_slot], [1, 0], "only one stall at first")
	model.try_build(0, 0, "chai_stall")
	_run(0.5)
	check_eq([first.target_floor, first.target_slot], [1, 0], "keeps its choice")
	var second := crowd.spawn_customer("drinks", 100)
	_run(0.6)
	check_eq([second.target_floor, second.target_slot], [0, 0], "a newcomer picks the new, closer stall")


func test_face_thresholds() -> void:
	var c := CustomerSim.new()
	var faces := {}
	for mood in [70, 69, 40, 39]:
		c.mood = mood
		faces[mood] = c.face()
	check_eq(faces, {70: CustomerSim.Face.HAPPY, 69: CustomerSim.Face.OK, 40: CustomerSim.Face.OK, 39: CustomerSim.Face.ANGRY}, "faces")
	c.mood = 70
	c.change_mood(50, "Loved it!")
	check_eq(c.mood, 100, "mood stops at 100")
	c.change_mood(-200, "Queue too long!")
	check_eq(c.mood, 0, "mood stops at 0")
	check_eq(c.mood_reason, "Queue too long!", "remembers the latest reason")
