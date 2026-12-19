extends Control
## The top bar. For now it shows the money, and a short red "-1,000" that floats
## up and fades whenever money is spent, so the player sees exactly what it cost.

const SPEND_COLOR := Color(0.85, 0.15, 0.15)
const FLOAT_DISTANCE := 40.0  # pixels the cost floats up
const FLOAT_TIME := 0.8       # seconds until it has faded away

@onready var money_label: Label = %MoneyLabel
@onready var float_anchor: Control = %FloatAnchor


func _ready() -> void:
	Economy.money_changed.connect(_on_money_changed)
	money_label.text = Economy.format_money(Economy.money)


func _on_money_changed(new_money: int, change: int) -> void:
	money_label.text = Economy.format_money(new_money)
	if change < 0:
		_show_floating_cost(-change)


func _show_floating_cost(amount: int) -> void:
	var label := Label.new()
	# A plain "-" (not the typographic minus) so the default font can always draw it.
	label.text = "-" + Economy.format_money(amount)
	label.add_theme_color_override("font_color", SPEND_COLOR)
	label.add_theme_font_size_override("font_size", 28)
	label.mouse_filter = MOUSE_FILTER_IGNORE
	# FloatAnchor is an invisible marker that the top bar keeps just after the money,
	# so the cost always starts next to the money, wherever the layout puts it.
	float_anchor.add_child(label)
	label.position = Vector2(4, 12)
	# Drift up and fade out at the same time, then remove the label.
	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - FLOAT_DISTANCE, FLOAT_TIME)
	tween.tween_property(label, "modulate:a", 0.0, FLOAT_TIME)
	tween.chain().tween_callback(label.queue_free)
