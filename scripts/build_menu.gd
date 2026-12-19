class_name BuildMenu
extends PanelContainer
## The build menu in the bottom bar. One big button per shop type, made from
## data/shops.json, so a new shop type or a new price needs no code change.
## Shops you can't afford are greyed out and show "Need X".
##
## It only reports choices (shop_chosen / close_requested); main.gd does the building.

signal shop_chosen(shop_id: String)
signal close_requested

const BUTTON_SIZE := Vector2(260, 96)
const TEXT_COLOR := Color(0.15, 0.18, 0.22)
const NEED_COLOR := Color(0.75, 0.2, 0.2)  # red-ish "Need 1,500"

@onready var title_label: Label = %Title
@onready var close_button: Button = %CloseButton
@onready var shop_row: HBoxContainer = %ShopRow

var _buttons := {}      # shop id -> its Button
var _cost_labels := {}  # shop id -> the Label showing its cost or "Need X"


func _ready() -> void:
	close_button.pressed.connect(func() -> void: close_requested.emit())
	for shop in GameData.shops:
		shop_row.add_child(_make_shop_button(shop))
	# Money can change while the menu is open (from M2, customers pay while you browse).
	Economy.money_changed.connect(func(_new_money: int, _change: int) -> void: _refresh())
	_refresh()


## Shows the menu for one slot.
func open_for(floor_index: int, slot_index: int) -> void:
	# Slots count from 1 for players ("slot 2"), from 0 in code.
	title_label.text = "Build on %s, slot %d" % [MallModel.floor_name(floor_index), slot_index + 1]
	_refresh()
	show()


func get_shop_button(shop_id: String) -> Button:
	return _buttons.get(shop_id)


func get_cost_text(shop_id: String) -> String:
	return _cost_labels[shop_id].text


## Greys out the shops you can't afford, and shows the cost or "Need X" on each.
func _refresh() -> void:
	for shop in GameData.shops:
		var id: String = shop["id"]
		var cost: int = shop["build_cost"]
		var affordable := Economy.can_afford(cost)
		var button: Button = _buttons[id]
		# A disabled button ignores taps, so a greyed shop can't be built.
		button.disabled = not affordable
		button.modulate.a = 1.0 if affordable else 0.45
		var cost_label: Label = _cost_labels[id]
		cost_label.text = Economy.format_money(cost) if affordable else "Need " + Economy.format_money(cost)
		cost_label.add_theme_color_override("font_color", TEXT_COLOR if affordable else NEED_COLOR)


func _make_shop_button(shop: Dictionary) -> Button:
	var id: String = shop["id"]
	var button := Button.new()
	button.name = "Shop_" + id
	button.custom_minimum_size = BUTTON_SIZE
	button.focus_mode = Control.FOCUS_NONE
	_style_button(button)
	button.pressed.connect(func() -> void: shop_chosen.emit(id))

	# Inside the button: [colour swatch] [name / cost]. These ignore taps so the button gets them.
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)

	var swatch := ColorRect.new()
	swatch.color = Color.html(shop["color"])
	swatch.custom_minimum_size = Vector2(44, 44)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(swatch)

	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(texts)

	var name_label := Label.new()
	name_label.text = shop["name"]
	name_label.add_theme_font_size_override("font_size", 24)
	name_label.add_theme_color_override("font_color", TEXT_COLOR)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(name_label)

	var cost_label := Label.new()
	cost_label.add_theme_font_size_override("font_size", 22)
	cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(cost_label)

	_buttons[id] = button
	_cost_labels[id] = cost_label
	return button


## White card with a border; darker while held down. Same look on hover (touch has no hover).
func _style_button(button: Button) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1, 1, 1)
	normal.border_color = Color(0.6, 0.64, 0.68)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	var pressed_box := normal.duplicate()
	pressed_box.bg_color = Color(0.85, 0.87, 0.9)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed_box)
	button.add_theme_stylebox_override("hover_pressed", pressed_box)
	button.add_theme_stylebox_override("disabled", normal)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
