class_name MallModel
extends RefCounted
## MallModel: the plain record of the mall. Which shop is in which slot, and nothing
## about how it looks. Keeping the data separate from the drawing means that later
## systems (customers in M2, saving in M6, running shops in M8) can read and change
## the mall without touching any scene.
##
## Floors are numbered from 0 (Ground floor). Slots are numbered from 0, left to right.

## Sent after a shop is built, so the mall picture can redraw that one slot.
signal shop_built(floor_index: int, slot_index: int)

var floor_count: int
var slots_per_floor: int

# _slots[floor][slot] is {} for an empty slot, or {"shop_id": "chai_stall", "level": 1}.
var _slots: Array = []


func _init(new_floor_count: int, new_slots_per_floor: int) -> void:
	floor_count = new_floor_count
	slots_per_floor = new_slots_per_floor
	for f in floor_count:
		var row := []
		for s in slots_per_floor:
			row.append({})
		_slots.append(row)


func is_empty(floor_index: int, slot_index: int) -> bool:
	return get_shop(floor_index, slot_index).is_empty()


## Returns what's in a slot: {} if it's empty (or doesn't exist),
## otherwise {"shop_id": ..., "level": ...}.
func get_shop(floor_index: int, slot_index: int) -> Dictionary:
	if not _is_valid_slot(floor_index, slot_index):
		return {}
	return _slots[floor_index][slot_index]


## The ONE way to build a shop. Checks everything first and only then takes the money,
## so a failed build never costs anything. Returns true if the shop was built.
func try_build(floor_index: int, slot_index: int, shop_id: String) -> bool:
	if not _is_valid_slot(floor_index, slot_index):
		return false
	# An occupied slot is refused BEFORE paying; this is what stops a double-tap charging twice.
	if not is_empty(floor_index, slot_index):
		return false
	var shop_def := GameData.get_shop(shop_id)
	if shop_def.is_empty():
		return false
	if not Economy.try_spend(shop_def["build_cost"]):
		return false
	# Every shop starts at level 1. The level field is here so M8 (running shops) can raise it.
	_slots[floor_index][slot_index] = {"shop_id": shop_id, "level": 1}
	shop_built.emit(floor_index, slot_index)
	return true


## Player-facing name of a floor.
static func floor_name(floor_index: int) -> String:
	match floor_index:
		0:
			return "Ground floor"
		1:
			return "First floor"
		_:
			return "Floor %d" % floor_index


func _is_valid_slot(floor_index: int, slot_index: int) -> bool:
	return floor_index >= 0 and floor_index < floor_count \
		and slot_index >= 0 and slot_index < slots_per_floor
