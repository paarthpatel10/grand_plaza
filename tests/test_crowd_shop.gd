extends "res://tests/test_case.gd"
## Tests for what happens at a shop: being served, queueing, giving up, paying,
## and leaving through the exit. Random arrivals are switched off (max 0), so only
## the customers each test adds are in the mall.

const TICK := 0.1

var model: MallModel
var geo: WalkGeometry
var crowd: CrowdSim
var sales: Array = []  # every sale_made, as [floor, slot, amount, customer_id_paid]


func before_each() -> void:
	Economy.reset_money(50000)
	model = MallModel.new(2, 4)
	geo = Mall.make_geometry(4)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	crowd = CrowdSim.new(model, geo, rng)
	crowd.max_customers = 0  # no random arrivals in these tests
	sales = []
	crowd.sale_made.connect(func(f: int, s: int, amount: int) -> void: sales.append([f, s, amount]))


func _run(seconds: float) -> void:
	for i in roundi(seconds / TICK):
		crowd.step(TICK)


## Builds a shop with free money, so the money tests only see sales.
func _build(f: int, s: int, id: String) -> void:
	model.try_build(f, s, id)
	Economy.reset_money(50000)


func test_buys_and_pays() -> void:
	_build(0, 0, "chai_stall")
	var c := crowd.spawn_customer("drinks", 100)
	var served_at := -1.0
	var paid_at := -1.0
	var t := 0.0
	for i in 200:
		crowd.step(TICK)
		t += TICK
		if served_at < 0.0 and c.state == CustomerSim.State.SERVED:
			served_at = t
		if paid_at < 0.0 and sales.size() > 0:
			paid_at = t
	check_eq(Economy.money, 50020, "money up by the Chai price, once")
	check_eq(sales, [[0, 0, 20]], "one sale_made")
	check(absf((paid_at - served_at) - 4.0) <= TICK + 0.001, "served for 4 s (took %s)" % (paid_at - served_at))
	check_eq(c.mood, 90, "mood 70 + 20")
	check_eq(c.mood_reason, "Loved it!", "reason")
	check_eq(c.budget, 80, "budget down by the price")


func test_exact_budget_buys() -> void:
	_build(0, 0, "chai_stall")
	var c := crowd.spawn_customer("drinks", 20)
	_run(10.0)
	check_eq(sales.size(), 1, "budget exactly the price: buys")
	check_eq(c.budget, 0, "budget now 0")


func test_capacity_never_exceeded() -> void:
	_build(0, 0, "chai_stall")  # capacity 3, serve time 4 s
	for i in 6:
		crowd.spawn_customer("drinks", 100)
	var most := 0
	for i in 200:
		crowd.step(TICK)
		most = maxi(most, crowd.serving_count(0, 0))
	check_eq(most, 3, "never more than 3 served at once")
	check_eq(sales.size(), 6, "all 6 paid (the 3 queueing waited about 4 s)")


func test_queue_times_out() -> void:
	_build(0, 0, "kurta_shop")  # capacity 2, serve time 8 s
	var group: Array[CustomerSim] = []
	for i in 6:
		group.append(crowd.spawn_customer("clothes", 600))
	var paid := {}
	crowd.sale_made.connect(func(_f: int, _s: int, _a: int) -> void:
		for c in group:
			if c.mood_reason == "Loved it!":
				paid[c.id] = true)
	_run(40.0)
	var gave_up := group.filter(func(c: CustomerSim) -> bool: return c.mood_reason == "Queue too long!")
	check_eq(sales.size(), 4, "2 served at once, then the first 2 in the queue")
	check_eq(gave_up.size(), 2, "the last 2 gave up after 10 s")
	for c in gave_up:
		check(not paid.has(c.id), "customer %d gave up and never paid" % c.id)
		check_eq(c.mood, 50, "mood 70 - 20")


func test_queue_fifo() -> void:
	_build(0, 0, "kurta_shop")  # capacity 2
	var first := crowd.spawn_customer("clothes", 600)
	_run(2.0)
	crowd.spawn_customer("clothes", 600)
	_run(0.5)
	var queued_first := crowd.spawn_customer("clothes", 600)
	_run(0.5)
	var queued_second := crowd.spawn_customer("clothes", 600)
	# Run until the very first customer has been served and leaves.
	var guard := 0
	while first.state != CustomerSim.State.WALK_TO_EXIT and guard < 300:
		crowd.step(TICK)
		guard += 1
	check(queued_first.state == CustomerSim.State.SERVED, "the one who queued first gets the free place")
	check(queued_second.state == CustomerSim.State.QUEUE, "the later one keeps waiting")
	check_eq(crowd.queue_count(0, 0), 1, "one left in the queue")


func test_queue_lowers_score() -> void:
	_build(0, 0, "chai_stall")
	_build(0, 1, "chai_stall")
	for i in 5:
		crowd.spawn_customer("drinks", 100)
	_run(2.0)  # all 5 chose the closer stall: 3 served, 2 queueing
	check_eq([crowd.serving_count(0, 0), crowd.queue_count(0, 0)], [3, 2], "busy stall")
	var newcomer := crowd.spawn_customer("drinks", 100)
	newcomer.x = geo.inside_x
	check(crowd.score_shop(newcomer, 0, 0) < crowd.score_shop(newcomer, 0, 1), "a queue makes a shop less attractive")
	check_eq(crowd.choose_shop(newcomer), Vector2i(0, 1), "so the newcomer walks a bit further")


func test_upstairs_trip() -> void:
	_build(1, 2, "chai_stall")
	var c := crowd.spawn_customer("drinks", 100)
	var removed := []
	crowd.customer_removed.connect(func(who: CustomerSim) -> void: removed.append(who))
	var climbed_up := false
	var reached_first_floor := false
	var climbed_down := false
	for i in 500:
		crowd.step(TICK)
		climbed_up = climbed_up or c.climbing_to == 1
		reached_first_floor = reached_first_floor or c.floor_index == 1
		climbed_down = climbed_down or (reached_first_floor and c.climbing_to == 0)
	check(climbed_up and reached_first_floor, "went up the stairs to the first floor")
	check_eq(sales, [[1, 2, 20]], "bought at the first-floor stall")
	check(climbed_down, "came back down the stairs")
	check_eq(removed, [c], "left through the exit, once")
	check(c.state == CustomerSim.State.GONE and crowd.customers.is_empty(), "gone from the mall")
