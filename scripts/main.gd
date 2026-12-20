extends Control
## The main screen. It creates the mall's data (MallModel), hands it to the Mall
## scene to draw, and is the ONE place that decides what a tap does:
##   - tap an empty slot   -> open the build menu for it
##   - tap a built shop    -> open that shop's info panel
##   - tap anywhere else   -> close whatever is open
## Keeping these rules in one place is how "only one menu or panel at a time" stays true.

var mall_model: MallModel
## The customers' simulation. Moved forward by GameClock ticks.
var crowd: CrowdSim

# The slot the build menu is open for. -1 means "none".
var selected_floor := -1
var selected_slot := -1

@onready var mall: Mall = %Mall
@onready var crowd_layer: CrowdView = %CrowdLayer
@onready var build_menu: BuildMenu = %BuildMenu
@onready var info_panel: ShopInfoPanel = %ShopInfoPanel
@onready var background: ColorRect = $Background


func _ready() -> void:
	# The mall's size comes from balance.json (2 floors × 4 slots for now).
	mall_model = MallModel.new(GameData.balance["floors"], GameData.balance["slots_per_floor"])
	mall.setup(mall_model)

	# Customers: a fresh random seed each game, moved forward on every clock tick.
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	crowd = CrowdSim.new(mall_model, Mall.make_geometry(mall_model.slots_per_floor), rng)
	GameClock.tick.connect(crowd.step)
	crowd_layer.setup(crowd, mall)
	# Developer-only stress test button (hidden in release builds).
	%DebugPanel.add_customers_requested.connect(_on_add_customers_requested)

	mall.slot_tapped.connect(_on_slot_tapped)
	build_menu.shop_chosen.connect(_on_shop_chosen)
	build_menu.close_requested.connect(close_panels)
	info_panel.close_requested.connect(close_panels)
	# Every tap that isn't on a button or a panel falls through to the background.
	background.gui_input.connect(_on_background_input)
	close_panels()


## Debug: adds many customers at once, ignoring the usual maximum.
func _on_add_customers_requested(count: int) -> void:
	for i in count:
		crowd.spawn_customer()


func _on_slot_tapped(floor_index: int, slot_index: int) -> void:
	close_panels()  # whatever was open, close it first: only one thing open at a time
	if mall_model.is_empty(floor_index, slot_index):
		selected_floor = floor_index
		selected_slot = slot_index
		mall.set_selected_slot(floor_index, slot_index)
		build_menu.open_for(floor_index, slot_index)
	else:
		var shop_id: String = mall_model.get_shop(floor_index, slot_index)["shop_id"]
		info_panel.open_for(floor_index, slot_index, GameData.get_shop(shop_id))


func _on_shop_chosen(shop_id: String) -> void:
	if selected_floor < 0:
		return  # no slot selected (e.g. a late second tap after the menu closed)
	# try_build checks the slot and the money; if anything fails, nothing happens.
	if mall_model.try_build(selected_floor, selected_slot, shop_id):
		close_panels()


## Closes the build menu and the info panel, and clears the highlighted slot.
func close_panels() -> void:
	build_menu.hide()
	info_panel.hide()
	selected_floor = -1
	selected_slot = -1
	mall.set_selected_slot(-1, -1)


func _on_background_input(event: InputEvent) -> void:
	# Only a left click / finger tap closes; the mouse wheel and right-click don't.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close_panels()
