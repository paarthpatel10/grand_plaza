class_name CrowdView
extends Control
## The layer that draws the crowd on top of the mall. It makes one CustomerView per
## customer, moves each figure to its spot on the walkway every frame, and shows a
## green "+20" over a shop when someone pays. It only reads the simulation.
##
## mouse_filter is IGNORE (set in main.tscn), so taps go straight through it.

const CustomerViewScene := preload("res://scenes/customer_view.tscn")

const SERVE_SPREAD := 16.0  # px between customers being served at the same shop
const QUEUE_STEP := 18.0    # px between customers in a queue
const STAIRS_SLANT := 30.0  # px sideways while climbing, so the stairs look diagonal
## A figure that would jump further than this in one frame (a new route, a window
## resize, a test stepping many ticks at once) snaps instead of sliding.
const SNAP_DISTANCE := 40.0

const FLOAT_COLOR := Color("#2E8B3E")
const FLOAT_DISTANCE := 40.0
const FLOAT_TIME := 0.8

var _crowd: CrowdSim
var _mall: Mall
var _views := {}  # CustomerSim -> CustomerView


func setup(crowd: CrowdSim, mall: Mall) -> void:
	_crowd = crowd
	_mall = mall
	crowd.customer_added.connect(_on_customer_added)
	crowd.customer_removed.connect(_on_customer_removed)
	crowd.sale_made.connect(_on_sale_made)
	for c in crowd.customers:
		_on_customer_added(c)


func _process(_delta: float) -> void:
	# Each tick moves customers a small step. Between ticks we slide the figure from
	# where it was drawn towards its new spot, so walking looks smooth, not jumpy.
	var fraction := GameClock.tick_fraction()
	for c in _views:
		var view: CustomerView = _views[c]
		var target := _screen_spot(c)
		if target != view.get_meta("to", Vector2.INF):
			var from: Vector2 = view.global_position
			if from.distance_to(target) > SNAP_DISTANCE:
				from = target
			view.set_meta("from", from)
			view.set_meta("to", target)
		view.global_position = (view.get_meta("from") as Vector2).lerp(target, fraction)


func _on_customer_added(c: CustomerSim) -> void:
	var view: CustomerView = CustomerViewScene.instantiate()
	add_child(view)
	view.setup(c)
	view.global_position = _screen_spot(c)
	view.set_meta("from", view.global_position)
	view.set_meta("to", view.global_position)
	_views[c] = view


func _on_customer_removed(c: CustomerSim) -> void:
	var view: CustomerView = _views.get(c)
	if view == null:
		return
	_views.erase(c)
	remove_child(view)
	view.queue_free()


## Where a customer's feet go on screen.
func _screen_spot(c: CustomerSim) -> Vector2:
	if c.climbing_to >= 0:
		# On the stairs: slide between the two floors' walkways, slanting sideways.
		var stairs_x := _crowd.geometry.stairs_x
		var a := _mall.walk_point(c.floor_index, stairs_x)
		var b := _mall.walk_point(c.climbing_to, stairs_x)
		var going_up := c.climbing_to > c.floor_index
		var slant := lerpf(-STAIRS_SLANT, STAIRS_SLANT, c.climb_t)
		return a.lerp(b, c.climb_t) + Vector2(slant if going_up else -slant, 0)
	var spot := _mall.walk_point(c.floor_index, c.x)
	if c.state == CustomerSim.State.SERVED or c.state == CustomerSim.State.QUEUE:
		spot.x += _line_offset(c)
	return spot


## Spreads people out at a shop: those being served stand around the door, and
## the queue lines up to the right.
func _line_offset(c: CustomerSim) -> float:
	var capacity := _crowd.capacity_at(Vector2i(c.target_floor, c.target_slot))
	var middle := (capacity - 1) / 2.0
	if c.line_pos < capacity:
		return (c.line_pos - middle) * SERVE_SPREAD
	# The queue lines up to the right. A long queue squeezes closer together so it
	# never runs past the end of the walkway (just right of the stairs).
	var start := middle * SERVE_SPREAD
	var queue_length := _crowd.queue_count(c.target_floor, c.target_slot)
	var walkway_end := _crowd.geometry.stairs_x + Mall.SIDE_WIDTH / 2.0 - 8.0
	var room := walkway_end - _crowd.geometry.door_x[c.target_slot] - start
	var step := minf(QUEUE_STEP, room / maxi(queue_length, 1))
	return start + (c.line_pos - capacity + 1) * step


## A green "+20" rises from the top of the shop and fades away.
func _on_sale_made(floor_index: int, slot_index: int, amount: int) -> void:
	var slot_rect := _mall.get_slot(floor_index, slot_index).get_global_rect()
	var label := Label.new()
	label.text = "+" + Economy.format_money(amount)
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", FLOAT_COLOR)
	label.add_theme_color_override("font_outline_color", Color.WHITE)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_font_size_override("font_size", 26)
	add_child(label)
	label.size = Vector2(120, 36)
	label.global_position = Vector2(slot_rect.get_center().x - 60, slot_rect.position.y - 8)
	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - FLOAT_DISTANCE, FLOAT_TIME)
	tween.tween_property(label, "modulate:a", 0.0, FLOAT_TIME)
	tween.chain().tween_callback(label.queue_free)
