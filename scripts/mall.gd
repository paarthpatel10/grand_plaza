class_name Mall
extends VBoxContainer
## Draws the mall: one row per floor (top floor first, like a dollhouse), each with
## the shop slots, plus the Entrance (ground floor, left) and the Stairs (right).
## Under each row of shops is a walkway strip, where customers walk.
## The rows are built in code from the MallModel, so 2 floors × 4 slots comes from
## balance.json rather than being drawn by hand.
##
## Layout nodes here use mouse_filter = IGNORE so taps fall through to the background;
## only the slot buttons catch taps.

## Sent when any slot is tapped. main.gd listens and decides what happens.
signal slot_tapped(floor_index: int, slot_index: int)

const ShopSlotScene := preload("res://scenes/shop_slot.tscn")

const SIDE_WIDTH := 120  # width of the Entrance and Stairs areas
const SLOT_WIDTH := 200  # must match the shop slot's minimum width (shop_slot.tscn)
const MARGIN := 12       # space between the floor's edge and its contents
const GAP := 12          # space between neighbouring boxes in a row
const WALKWAY_HEIGHT := 64
const FEET_ABOVE_BOTTOM := 8  # customers stand this far above the walkway's bottom edge
## How far inside the entrance new customers walk before deciding where to go.
const INSIDE_STEPS := 60.0
const WALL_COLOR := Color(0.98, 0.94, 0.86)      # warm cream wall
const FLOOR_COLOR := Color(0.55, 0.42, 0.33)     # brown floor slab under each row
const ENTRANCE_COLOR := Color(0.62, 0.82, 0.62)  # soft green
const STAIRS_COLOR := Color(0.78, 0.74, 0.7)     # light grey-brown
const WALKWAY_COLOR := Color(0.906, 0.851, 0.757) # tiled walkway, a little darker than the wall

var _model: MallModel
var _slots: Array = []  # _slots[floor][slot] -> ShopSlot
var _floor_panels: Array = []  # _floor_panels[floor] -> the panel drawing that floor
var _walkways: Array = []      # _walkways[floor] -> that floor's walkway strip


## Builds the floors for this model and starts listening for new shops.
func setup(model: MallModel) -> void:
	_model = model
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 0)

	# Make the empty lists first, so _slots[floor] works in any order below.
	for f in model.floor_count:
		_slots.append([])
		_floor_panels.append(null)
		_walkways.append(null)

	# Highest floor first, so the ground floor ends up at the bottom of the screen.
	for f in range(model.floor_count - 1, -1, -1):
		add_child(_make_floor_row(f))

	model.shop_built.connect(_on_shop_built)


func get_slot(floor_index: int, slot_index: int) -> ShopSlot:
	return _slots[floor_index][slot_index]


## Where customers walk, as plain numbers (pixels from a floor's left edge).
## Worked out from the same constants that lay out the rows, so the doors line up
## with the shops on screen (a test checks this).
static func make_geometry(slots_per_floor: int) -> WalkGeometry:
	var geo := WalkGeometry.new()
	geo.entrance_x = MARGIN + SIDE_WIDTH / 2.0
	geo.inside_x = geo.entrance_x + INSIDE_STEPS
	var first_slot_left := MARGIN + SIDE_WIDTH + GAP
	for s in slots_per_floor:
		geo.door_x.append(first_slot_left + s * (SLOT_WIDTH + GAP) + SLOT_WIDTH / 2.0)
	var stairs_left := first_slot_left + slots_per_floor * (SLOT_WIDTH + GAP)
	geo.stairs_x = stairs_left + SIDE_WIDTH / 2.0
	geo.walkway_end_x = stairs_left + SIDE_WIDTH - 8.0
	return geo


## The point on screen (global position) where a customer's feet are when they
## stand at x on that floor's walkway.
func walk_point(floor_index: int, x: float) -> Vector2:
	var panel: Control = _floor_panels[floor_index]
	var walkway: Control = _walkways[floor_index]
	var feet_y := walkway.global_position.y + walkway.size.y - FEET_ABOVE_BOTTOM
	return Vector2(panel.global_position.x + x, feet_y)


## Highlights one slot (yellow outline); pass -1, -1 to clear the highlight.
func set_selected_slot(floor_index: int, slot_index: int) -> void:
	for f in _slots.size():
		for s in _slots[f].size():
			_slots[f][s].set_selected(f == floor_index and s == slot_index)


func _make_floor_row(floor_index: int) -> Control:
	# The floor: a cream wall with a thick brown floor slab along the bottom.
	var floor_panel := PanelContainer.new()
	floor_panel.name = "Floor%d" % floor_index
	floor_panel.mouse_filter = MOUSE_FILTER_IGNORE
	var wall := StyleBoxFlat.new()
	wall.bg_color = WALL_COLOR
	wall.border_color = FLOOR_COLOR
	wall.border_width_bottom = 8
	wall.set_content_margin_all(MARGIN)
	wall.content_margin_bottom = 8  # just the slab: the walkway sits right on it
	floor_panel.add_theme_stylebox_override("panel", wall)
	_floor_panels[floor_index] = floor_panel

	# Shops on top, walkway underneath.
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 0)
	floor_panel.add_child(column)

	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", GAP)
	column.add_child(row)

	# The walkway: a plain strip. Customers are drawn on top of it by the crowd layer.
	var walkway := ColorRect.new()
	walkway.name = "Walkway"
	walkway.color = WALKWAY_COLOR
	walkway.custom_minimum_size.y = WALKWAY_HEIGHT
	walkway.mouse_filter = MOUSE_FILTER_IGNORE  # taps fall through to the background
	column.add_child(walkway)
	_walkways[floor_index] = walkway

	# Left end: the Entrance on the ground floor, an empty space on other floors
	# (so the slots line up vertically).
	if floor_index == 0:
		row.add_child(_make_side_panel("Entrance", ENTRANCE_COLOR))
	else:
		var spacer := Control.new()
		spacer.custom_minimum_size.x = SIDE_WIDTH
		spacer.mouse_filter = MOUSE_FILTER_IGNORE
		row.add_child(spacer)

	for s in _model.slots_per_floor:
		var slot: ShopSlot = ShopSlotScene.instantiate()
		slot.floor_index = floor_index
		slot.slot_index = s
		slot.slot_tapped.connect(func(f: int, i: int) -> void: slot_tapped.emit(f, i))
		row.add_child(slot)
		_slots[floor_index].append(slot)
		_draw_slot(floor_index, s)

	# Right end: the Stairs, on every floor. They do nothing yet (customers use them in M2).
	row.add_child(_make_side_panel("Stairs", STAIRS_COLOR))
	return floor_panel


## A coloured box with a label, for the Entrance and the Stairs.
func _make_side_panel(label_text: String, color: Color) -> Control:
	var panel := PanelContainer.new()
	panel.name = label_text
	panel.custom_minimum_size.x = SIDE_WIDTH
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", box)

	var label := Label.new()
	label.text = label_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Color(0.2, 0.22, 0.25))
	label.add_theme_font_size_override("font_size", 20)
	label.mouse_filter = MOUSE_FILTER_IGNORE
	panel.add_child(label)
	return panel


func _draw_slot(floor_index: int, slot_index: int) -> void:
	var slot := get_slot(floor_index, slot_index)
	var shop := _model.get_shop(floor_index, slot_index)
	if shop.is_empty():
		slot.show_empty()
	else:
		slot.show_shop(GameData.get_shop(shop["shop_id"]))


func _on_shop_built(floor_index: int, slot_index: int) -> void:
	_draw_slot(floor_index, slot_index)
