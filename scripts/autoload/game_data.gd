extends Node
## GameData: reads our data files once at startup, so every other script can use
## the shop list and balance numbers. It's an "autoload": Godot creates it before
## any scene, and any script can reach it by the name GameData.
##
## Keeping numbers in data files (not in code) means you can rebalance the game
## by editing JSON, with no script changes.

const SHOPS_PATH := "res://data/shops.json"
const BALANCE_PATH := "res://data/balance.json"

# Fields that must be whole numbers. JSON reads every number as a float
# (1000 becomes 1000.0), which would show as "1000.0" on screen, so we convert these.
const SHOP_INT_FIELDS := ["build_cost", "item_price", "capacity", "serve_time"]
# Times and speeds (spawn_interval, patience, walk_speed, ...) are NOT here on purpose:
# they stay floats so they can be tuned to values like 2.5.
const BALANCE_INT_FIELDS := ["starting_money", "floors", "slots_per_floor",
	"max_customers", "budget_min", "budget_max", "start_mood",
	"mood_bought", "mood_no_shop", "mood_too_expensive", "mood_queue_too_long",
	"face_happy_min", "face_ok_min", "ticks_per_second"]

## Every shop type, in the same order as shops.json. Each is a Dictionary like
## {"id": "chai_stall", "name": "Chai Stall", "build_cost": 1000, ...}.
var shops: Array = []

## Balance numbers from balance.json, e.g. balance["starting_money"].
var balance: Dictionary = {}


func _ready() -> void:
	var shop_data = load_json(SHOPS_PATH)
	if shop_data is Array:
		for shop in shop_data:
			_convert_to_ints(shop, SHOP_INT_FIELDS)
			shops.append(shop)
	else:
		push_error("GameData: %s should contain a list of shops." % SHOPS_PATH)

	var balance_data = load_json(BALANCE_PATH)
	if balance_data is Dictionary:
		_convert_to_ints(balance_data, BALANCE_INT_FIELDS)
		balance = balance_data
	else:
		push_error("GameData: %s should contain an object of balance values." % BALANCE_PATH)


## Returns the shop type with this id, or {} if there is none.
func get_shop(id: String) -> Dictionary:
	for shop in shops:
		if shop["id"] == id:
			return shop
	push_error("GameData: unknown shop id '%s'." % id)
	return {}


## Reads a JSON file. Returns the parsed data, or null (with a clear error) if the
## file is missing or isn't valid JSON.
func load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("GameData: data file not found: %s" % path)
		return null
	var text := FileAccess.get_file_as_string(path)
	var data = JSON.parse_string(text)
	if data == null:
		push_error("GameData: %s is not valid JSON (check for a missing comma or bracket)." % path)
	return data


func _convert_to_ints(dict: Dictionary, fields: Array) -> void:
	for field in fields:
		if dict.has(field):
			dict[field] = int(dict[field])
		else:
			push_error("GameData: missing field '%s'." % field)
