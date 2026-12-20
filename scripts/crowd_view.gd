class_name CrowdView
extends Control
## The layer that draws the crowd on top of the mall. It makes one CustomerView per
## customer, moves each figure to its spot on the walkway every frame, and shows a
## green "+20" over a shop when someone pays. It only reads the simulation.
##
## mouse_filter is IGNORE (set in main.tscn), so taps go straight through it.

const CustomerViewScene := preload("res://scenes/customer_view.tscn")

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
	# Connected AFTER main.gd connected crowd.step, so on each tick the crowd moves
	# first and then we read the new spots.
	GameClock.tick.connect(_on_tick)
	for c in crowd.customers:
		_on_customer_added(c)


## Each tick moves customers one small step. Every figure then slides from the spot
## of the previous tick ("from") to the spot of this tick ("to") until the next tick,
## so walking looks smooth instead of jumping 10 times a second. A customer standing
## still gets from == to, so they don't move at all.
func _on_tick(_dt: float) -> void:
	for c in _views:
		var view: CustomerView = _views[c]
		var from: Vector2 = view.get_meta("to")
		var to := _screen_spot(c)
		if from.distance_to(to) > SNAP_DISTANCE:
			from = to
		view.set_meta("from", from)
		view.set_meta("to", to)


func _process(_delta: float) -> void:
	var fraction := GameClock.tick_fraction()
	for c in _views:
		var view: CustomerView = _views[c]
		var target := _screen_spot(c)
		if target != view.get_meta("to"):
			# The spot changed outside a tick (the window was resized, or a test
			# stepped the crowd by hand): slide from where the figure is now.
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
	# Everywhere else (walking, queueing, being served) the simulation already
	# knows the exact spot, including each person's place in line.
	return _mall.walk_point(c.floor_index, c.x)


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
