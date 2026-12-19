extends Control
## The main screen. It creates the mall's data (MallModel) and hands it to the
## Mall scene to draw. In step 5 this script also becomes the one place that
## decides what a tap does (open the build menu, the shop info panel, or close them).

var mall_model: MallModel

@onready var mall: Mall = %Mall


func _ready() -> void:
	# The mall's size comes from balance.json (2 floors × 4 slots for now).
	mall_model = MallModel.new(GameData.balance["floors"], GameData.balance["slots_per_floor"])
	mall.setup(mall_model)
	mall.slot_tapped.connect(_on_slot_tapped)


func _on_slot_tapped(floor_index: int, slot_index: int) -> void:
	# Temporary: just report the tap. Step 5 opens the build menu here.
	print("Tapped %s, slot %d" % [MallModel.floor_name(floor_index), slot_index + 1])
