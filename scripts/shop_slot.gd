class_name ShopSlot
extends Button
## One space on a floor where a shop can go. It's a Button, so mouse clicks and
## finger taps both work the same way. It only DRAWS the slot and reports taps;
## main.gd decides what a tap does.

## Sent when the player taps this slot.
signal slot_tapped(floor_index: int, slot_index: int)

var floor_index: int = 0
var slot_index: int = 0

const EMPTY_FILL := Color(1, 1, 1, 0.35)
const EMPTY_BORDER := Color(0.35, 0.4, 0.45)
const SELECTED_BORDER := Color(1.0, 0.8, 0.1)  # bright yellow

# Remembered so set_selected() can redraw with the same colours.
var _fill := EMPTY_FILL
var _border := EMPTY_BORDER
var _selected := false


func _ready() -> void:
	pressed.connect(func() -> void: slot_tapped.emit(floor_index, slot_index))


## Draws an empty, tappable slot: an outlined box with a big "+".
func show_empty() -> void:
	text = "+"
	add_theme_font_size_override("font_size", 56)
	_set_text_color(EMPTY_BORDER)
	_fill = EMPTY_FILL
	_border = EMPTY_BORDER
	_apply_style()


## Draws a built shop: filled with the shop's colour and showing its name.
func show_shop(shop_def: Dictionary) -> void:
	text = shop_def["name"]
	add_theme_font_size_override("font_size", 24)
	var color := Color.html(shop_def["color"])
	# Dark text on light colours, white text on dark colours, so the name is always readable.
	_set_text_color(Color(0.1, 0.1, 0.1) if color.get_luminance() > 0.5 else Color.WHITE)
	_fill = color
	_border = color.darkened(0.3)
	_apply_style()


## Thick yellow outline while the build menu is open for this slot.
func set_selected(on: bool) -> void:
	_selected = on
	_apply_style()


func _set_text_color(color: Color) -> void:
	# Same colour in every state, so nothing changes on hover (touch screens have no hover).
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		add_theme_color_override(state, color)


func _apply_style() -> void:
	var border := SELECTED_BORDER if _selected else _border
	var width := 6 if _selected else 3
	var normal := _make_box(_fill, border, width)
	# A darker box while the finger/mouse is held down, so every tap shows it registered.
	var pressed_box := _make_box(_fill.darkened(0.2), border, width)
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", normal)  # no hover-only look
	add_theme_stylebox_override("pressed", pressed_box)
	add_theme_stylebox_override("hover_pressed", pressed_box)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _make_box(fill: Color, border: Color, width: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(8)
	return box
