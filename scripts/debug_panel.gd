extends HBoxContainer
## A small developer-only panel, top right: the frames per second (FPS) and a
## button that adds 200 customers at once, to test that the game stays smooth.
## It hides itself in release builds, so players never see it. Remove before M7.

## Sent when the "+200 customers" button is tapped. main.gd adds the customers.
signal add_customers_requested(count: int)

const ADD_COUNT := 200
const FPS_UPDATE_TIME := 0.5  # seconds between FPS updates, so the number is readable

@onready var fps_label: Label = %FpsLabel
@onready var add_button: Button = %AddCustomersButton

var _since_update := 0.0


func _ready() -> void:
	visible = OS.is_debug_build()
	add_button.pressed.connect(func() -> void: add_customers_requested.emit(ADD_COUNT))


func _process(delta: float) -> void:
	_since_update += delta
	if _since_update >= FPS_UPDATE_TIME:
		_since_update = 0.0
		fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
