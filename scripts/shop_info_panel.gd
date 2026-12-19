class_name ShopInfoPanel
extends PanelContainer
## The small panel that opens when you tap a built shop. For now it shows the
## shop's name and where it is. Later this becomes the shop's own screen: sales in
## M3, and running the shop (upgrades, marketing, products) in M8.

signal close_requested

@onready var name_label: Label = %NameLabel
@onready var where_label: Label = %WhereLabel
@onready var close_button: Button = %CloseButton


func _ready() -> void:
	close_button.pressed.connect(func() -> void: close_requested.emit())


func open_for(floor_index: int, slot_index: int, shop_def: Dictionary) -> void:
	name_label.text = shop_def["name"]
	where_label.text = "%s, slot %d" % [MallModel.floor_name(floor_index), slot_index + 1]
	show()
