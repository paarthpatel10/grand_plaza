class_name CrowdSim
extends RefCounted
## CrowdSim: the rules for all customers. It spawns them, lets them choose a shop,
## walks them along the walkways and stairs, serves or queues them at the shop,
## takes their money, and sends them out again. Plain GDScript with no drawing, moved forward by step(dt) once
## per GameClock tick, so tests can run it exactly.

signal customer_added(customer: CustomerSim)
signal customer_removed(customer: CustomerSim)
## A customer paid `amount` at the shop in that slot.
signal sale_made(floor_index: int, slot_index: int, amount: int)

## Everyone in the mall right now.
var customers: Array[CustomerSim] = []

# Balance numbers, copied from balance.json when the crowd is created.
# They're public so a test (or later a debug tool) can change one.
var spawn_interval: float
var max_customers: int
var wish_weights: Dictionary
var budget_min: int
var budget_max: int
var start_mood: int
var mood_bought: int
var mood_no_shop: int
var mood_too_expensive: int
var mood_queue_too_long: int
var patience: float
var walk_speed: float
var stairs_time: float
var queue_penalty: float

## Where things are along the walkways (read by the crowd view too).
var geometry: WalkGeometry

var _model: MallModel
var _rng: RandomNumberGenerator
var _spawn_timer := 0.0
var _next_id := 1
# Who is at each shop. Keys are Vector2i(floor, slot); values are Arrays of CustomerSim.
var _serving := {}
var _queue := {}


func _init(model: MallModel, geometry: WalkGeometry, rng: RandomNumberGenerator) -> void:
	_model = model
	self.geometry = geometry
	_rng = rng
	var b: Dictionary = GameData.balance
	spawn_interval = b["spawn_interval"]
	max_customers = b["max_customers"]
	wish_weights = b["wish_weights"]
	budget_min = b["budget_min"]
	budget_max = b["budget_max"]
	start_mood = b["start_mood"]
	mood_bought = b["mood_bought"]
	mood_no_shop = b["mood_no_shop"]
	mood_too_expensive = b["mood_too_expensive"]
	mood_queue_too_long = b["mood_queue_too_long"]
	patience = b["patience"]
	walk_speed = b["walk_speed"]
	stairs_time = b["stairs_time"]
	queue_penalty = b["queue_penalty"]


## Moves the whole crowd forward by dt game seconds (one tick).
func step(dt: float) -> void:
	_spawn_timer += dt
	if _spawn_timer >= spawn_interval:
		if customers.size() < max_customers:
			spawn_customer()
			_spawn_timer -= spawn_interval
		else:
			# Mall is full: hold the timer at "ready", so exactly one customer
			# arrives as soon as a place frees up (not a burst of several).
			_spawn_timer = spawn_interval
	# A copy, because customers can leave (be removed) during the loop.
	for c in customers.duplicate():
		_step_customer(c, dt)


## Adds a customer at the entrance. Empty wish / budget -1 mean "pick at random".
## Ignores max_customers (the spawn timer checks that), so tests and the debug
## button can add as many as they like.
func spawn_customer(wish := "", budget := -1) -> CustomerSim:
	var c := CustomerSim.new()
	c.id = _next_id
	_next_id += 1
	c.wish = wish if wish != "" else _random_wish()
	c.budget = budget if budget >= 0 else _rng.randi_range(budget_min, budget_max)
	c.mood = start_mood
	c.state = CustomerSim.State.ENTER
	c.floor_index = 0
	c.x = geometry.entrance_x
	# Walk a few steps in before deciding, so the player sees them arrive.
	c.path = geometry.route(0, c.x, 0, geometry.inside_x)
	customers.append(c)
	customer_added.emit(c)
	return c


## Takes a customer out of the mall (at the exit, or in tests).
func remove_customer(c: CustomerSim) -> void:
	for key in _serving:
		_serving[key].erase(c)
	for key in _queue:
		_queue[key].erase(c)
	c.state = CustomerSim.State.GONE
	customers.erase(c)
	customer_removed.emit(c)


## The best shop for this customer: one that sells what they want at a price they
## can afford, with the highest score. Returns Vector2i(floor, slot), or (-1, -1).
## Shops are scanned ground floor first, left to right, and only a strictly better
## score replaces the current best, so a tie goes to the first shop found.
func choose_shop(c: CustomerSim) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_score := -INF
	for f in _model.floor_count:
		for s in _model.slots_per_floor:
			var shop_def := _shop_def_at(f, s)
			if shop_def.is_empty() or shop_def["category"] != c.wish:
				continue
			if shop_def["item_price"] > c.budget:
				continue
			var score := score_shop(c, f, s)
			if score > best_score:
				best_score = score
				best = Vector2i(f, s)
	return best


## How attractive a shop is to this customer (higher is better).
## v1: closer is better, and every person waiting (plus one if the shop is full)
## costs queue_penalty seconds. M8 will add marketing and shop level here.
func score_shop(c: CustomerSim, floor_index: int, slot_index: int) -> float:
	var walk := geometry.walk_seconds(c.floor_index, c.x, floor_index, geometry.door_x[slot_index],
		walk_speed, stairs_time)
	var waiting := queue_count(floor_index, slot_index)
	var capacity: int = _shop_def_at(floor_index, slot_index).get("capacity", 0)
	if serving_count(floor_index, slot_index) >= capacity:
		waiting += 1
	return -walk - queue_penalty * waiting


## How many customers are being served at that shop right now.
func serving_count(floor_index: int, slot_index: int) -> int:
	return _serving.get(Vector2i(floor_index, slot_index), []).size()


## How many customers are queueing outside that shop.
func queue_count(floor_index: int, slot_index: int) -> int:
	return _queue.get(Vector2i(floor_index, slot_index), []).size()


func _step_customer(c: CustomerSim, dt: float) -> void:
	match c.state:
		CustomerSim.State.ENTER, CustomerSim.State.WALK_TO_SHOP, CustomerSim.State.WALK_TO_EXIT:
			if _move(c, dt):
				_arrived(c)
		CustomerSim.State.SERVED:
			_move(c, dt)  # still stepping into their spot at the shop
			c.serve_left -= dt
			if c.serve_left <= 0.0001:  # tiny margin: 40 x 0.1 isn't exactly 4.0 in floats
				_finish_serving(c)
		CustomerSim.State.QUEUE:
			_move(c, dt)  # walking to (or moving up to) their place in the queue
			c.wait_time += dt
			if c.wait_time >= patience:
				_give_up(c)


## Walks the customer along their path for dt seconds. Returns true once the
## path is finished. Two waypoints on different floors mean climbing the stairs,
## which takes stairs_time per floor.
func _move(c: CustomerSim, dt: float) -> bool:
	var time_left := dt
	while time_left > 0.0 and not c.path.is_empty():
		var next: Dictionary = c.path[0]
		if next["floor"] != c.floor_index:
			# On the stairs.
			c.climbing_to = next["floor"]
			var needed := (1.0 - c.climb_t) * stairs_time
			if time_left >= needed:
				time_left -= needed
				c.floor_index = next["floor"]
				c.x = next["x"]
				c.climbing_to = -1
				c.climb_t = 0.0
				c.path.pop_front()
			else:
				c.climb_t += time_left / stairs_time
				time_left = 0.0
		else:
			# Along the walkway.
			var distance := absf(next["x"] - c.x)
			var reach := walk_speed * time_left
			if reach >= distance:
				c.x = next["x"]
				time_left -= distance / walk_speed
				c.path.pop_front()
			else:
				c.x += signf(next["x"] - c.x) * reach
				time_left = 0.0
	return c.path.is_empty()


## Called when a customer reaches the end of their path.
func _arrived(c: CustomerSim) -> void:
	match c.state:
		CustomerSim.State.ENTER:
			_decide(c)
		CustomerSim.State.WALK_TO_SHOP:
			_arrive_at_shop(c)
		CustomerSim.State.WALK_TO_EXIT:
			remove_customer(c)


## Just inside the entrance: pick a shop, or turn around.
func _decide(c: CustomerSim) -> void:
	var best := choose_shop(c)
	if best.x >= 0:
		c.target_floor = best.x
		c.target_slot = best.y
		c.state = CustomerSim.State.WALK_TO_SHOP
		c.path = geometry.route(c.floor_index, c.x, best.x, geometry.door_x[best.y])
	elif _has_shop_for(c.wish):
		c.change_mood(mood_too_expensive, "Too expensive!")
		_go_to_exit(c)
	else:
		c.change_mood(mood_no_shop, "Nothing I want here!")
		_go_to_exit(c)


## At the shop's door: go in if there's a free place, otherwise join the queue.
func _arrive_at_shop(c: CustomerSim) -> void:
	var key := Vector2i(c.target_floor, c.target_slot)
	var serving: Array = _serving.get_or_add(key, [])
	var queue: Array = _queue.get_or_add(key, [])
	if serving.size() < capacity_at(key):
		_start_serving(c, key)
	else:
		c.state = CustomerSim.State.QUEUE
		c.wait_time = 0.0
		queue.append(c)
	_update_lines(key)


func _start_serving(c: CustomerSim, key: Vector2i) -> void:
	_serving[key].append(c)
	c.state = CustomerSim.State.SERVED
	c.serve_total = _shop_def_at(key.x, key.y)["serve_time"]
	c.serve_left = c.serve_total


## Served: pay, cheer up, free the place for the next in the queue, and leave.
func _finish_serving(c: CustomerSim) -> void:
	var key := Vector2i(c.target_floor, c.target_slot)
	var price: int = _shop_def_at(key.x, key.y)["item_price"]
	Economy.earn(price)
	c.budget -= price
	c.change_mood(mood_bought, "Loved it!")
	_serving[key].erase(c)
	sale_made.emit(key.x, key.y, price)
	_fill_free_places(key)
	_update_lines(key)
	_go_to_exit(c)


## Waited longer than their patience: leave the queue unhappy.
func _give_up(c: CustomerSim) -> void:
	var key := Vector2i(c.target_floor, c.target_slot)
	_queue[key].erase(c)
	c.change_mood(mood_queue_too_long, "Queue too long!")
	_update_lines(key)
	_go_to_exit(c)


## Moves people from the front of the queue into free places: first come, first served.
func _fill_free_places(key: Vector2i) -> void:
	var queue: Array = _queue[key]
	while _serving[key].size() < capacity_at(key) and not queue.is_empty():
		_start_serving(queue.pop_front(), key)


## Gives each customer at a shop their place (0..capacity-1 while served,
## capacity + i in the queue) and sends them walking to that spot. So people
## really walk into line and move up in it, instead of jumping.
func _update_lines(key: Vector2i) -> void:
	var capacity := capacity_at(key)
	var serving: Array = _serving.get(key, [])
	var queue: Array = _queue.get(key, [])
	var everyone: Array = serving + queue
	for i in everyone.size():
		var c: CustomerSim = everyone[i]
		c.line_pos = i if i < serving.size() else capacity + (i - serving.size())
		var spot := geometry.line_spot_x(key.y, c.line_pos, capacity, queue.size())
		c.path = [{"floor": key.x, "x": spot}]


## How many customers that shop can serve at once (0 for an empty slot).
func capacity_at(key: Vector2i) -> int:
	return _shop_def_at(key.x, key.y).get("capacity", 0)


func _go_to_exit(c: CustomerSim) -> void:
	c.state = CustomerSim.State.WALK_TO_EXIT
	c.path = geometry.route(c.floor_index, c.x, 0, geometry.entrance_x)


func _has_shop_for(wish: String) -> bool:
	for f in _model.floor_count:
		for s in _model.slots_per_floor:
			var shop_def := _shop_def_at(f, s)
			if not shop_def.is_empty() and shop_def["category"] == wish:
				return true
	return false


## The shop type in a slot ({} if the slot is empty).
func _shop_def_at(floor_index: int, slot_index: int) -> Dictionary:
	var shop := _model.get_shop(floor_index, slot_index)
	if shop.is_empty():
		return {}
	return GameData.get_shop(shop["shop_id"])


## Picks a wish at random, using the weights from balance.json.
func _random_wish() -> String:
	var total := 0.0
	for wish in wish_weights:
		total += wish_weights[wish]
	var roll := _rng.randf() * total
	for wish in wish_weights:
		roll -= wish_weights[wish]
		if roll < 0.0:
			return wish
	return wish_weights.keys().back()  # only reached through rounding
