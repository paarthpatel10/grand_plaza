class_name Mall
extends VBoxContainer
## Draws the mall: one row per floor (top floor first, like a dollhouse), each with
## the shop slots, plus the Entrance (ground floor, left) and the Stairs (right).
## The rows are built in code from the MallModel, so 2 floors × 4 slots comes from
## balance.json rather than being drawn by hand.
##
## Layout nodes here use mouse_filter = IGNORE so taps fall through to the background;
## only the slot buttons catch taps.

## Sent when any slot is tapped. main.gd listens and decides what happens.
signal slot_tapped(floor_index: int, slot_index: int)

const ShopSlotScene := preload("res://scenes/shop_slot.tscn")

const SIDE_WIDTH := 120  # width of the Entrance and Stairs areas
const WALL_COLOR := Color(0.98, 0.94, 0.86)      # warm cream wall
const FLOOR_COLOR := Color(0.55, 0.42, 0.33)     # brown floor slab under each row
const ENTRANCE_COLOR := Color(0.62, 0.82, 0.62)  # soft green
const STAIRS_COLOR := Color(0.78, 0.74, 0.7)     # light grey-brown

var _model: MallModel
var _slots: Array = []  # _slots[floor][slot] -> ShopSlot


## Builds the floors for this model and starts listening for new shops.
func setup(model: MallModel) -> void:
	_model = model
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 0)

	# Make the empty lists first, so _slots[floor] works in any order below.
	for f in model.floor_count:
		_slots.append([])

	# Highest floor first, so the ground floor ends up at the bottom of the screen.
	for f in range(model.floor_count - 1, -1, -1):
		add_child(_make_floor_row(f))

	model.shop_built.connect(_on_shop_built)


func get_slot(floor_index: int, slot_index: int) -> ShopSlot:
	return _slots[floor_index][slot_index]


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
	wall.set_content_margin_all(12)
	wall.content_margin_bottom = 20  # the 8 px slab + 12 px gap
	floor_panel.add_theme_stylebox_override("panel", wall)

	var row := HBoxContainer.new()
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	floor_panel.add_child(row)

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
