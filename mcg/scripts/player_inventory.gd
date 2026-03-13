extends Node
class_name PlayerInventory

signal item_added(item_id: StringName)
signal weapon_state_changed
signal inventory_layout_changed

const PISTOL_MAG_CAPACITY: int = 15
const PISTOL_INITIAL_RESERVE: int = 45
const PISTOL_RELOAD_SECONDS: float = 2.0
const BELT_SLOT_COUNT: int = 3
const BACKPACK_SLOT_COUNT: int = 8
const EMPTY_SLOT: StringName = &""

var items: Array[StringName] = []
var belt_slots: Array[StringName] = []
var backpack_slots: Array[StringName] = []
var selected_weapon_id: StringName = &""
var selected_weapon_ammo_in_mag: int = 0
var selected_weapon_ammo_reserve: int = 0
var pistol_reserve_pool: int = 0

func _ready() -> void:
	for _slot_index in range(BELT_SLOT_COUNT):
		belt_slots.append(EMPTY_SLOT)
	for _slot_index in range(BACKPACK_SLOT_COUNT):
		backpack_slots.append(EMPTY_SLOT)

func add_item(item_id: StringName) -> bool:
	if has_item(item_id):
		if item_id == &"pistol":
			pistol_reserve_pool += PISTOL_MAG_CAPACITY
			if selected_weapon_id == &"pistol":
				selected_weapon_ammo_reserve = pistol_reserve_pool
			weapon_state_changed.emit()
			return true
		return false

	if not _has_free_inventory_slot():
		return false

	items.append(item_id)
	_place_item_in_slot(item_id)
	item_added.emit(item_id)
	inventory_layout_changed.emit()

	if item_id == &"pistol":
		selected_weapon_id = &"pistol"
		selected_weapon_ammo_in_mag = PISTOL_MAG_CAPACITY
		pistol_reserve_pool += PISTOL_INITIAL_RESERVE
		selected_weapon_ammo_reserve = pistol_reserve_pool
		weapon_state_changed.emit()

	return true

func has_item(item_id: StringName) -> bool:
	return items.has(item_id)

func get_belt_slots() -> Array[StringName]:
	return belt_slots.duplicate()

func get_backpack_slots() -> Array[StringName]:
	return backpack_slots.duplicate()

func has_weapon_selected() -> bool:
	return selected_weapon_id != &""

func select_slot(slot_index: int) -> bool:
	if slot_index == 1:
		if selected_weapon_id == &"":
			return false
		selected_weapon_id = &""
		weapon_state_changed.emit()
		return true

	if slot_index == 2:
		if not has_item(&"pistol"):
			return false
		if selected_weapon_id == &"pistol":
			return false
		selected_weapon_id = &"pistol"
		selected_weapon_ammo_reserve = pistol_reserve_pool
		weapon_state_changed.emit()
		return true

	return false

func _has_free_inventory_slot() -> bool:
	if _find_first_empty_slot(belt_slots) != -1:
		return true
	if _find_first_empty_slot(backpack_slots) != -1:
		return true
	return false

func _place_item_in_slot(item_id: StringName) -> bool:
	var belt_slot_index: int = _find_first_empty_slot(belt_slots)
	if belt_slot_index != -1:
		belt_slots[belt_slot_index] = item_id
		return true

	var backpack_slot_index: int = _find_first_empty_slot(backpack_slots)
	if backpack_slot_index != -1:
		backpack_slots[backpack_slot_index] = item_id
		return true

	return false

func _find_first_empty_slot(slot_array: Array[StringName]) -> int:
	for slot_index in range(slot_array.size()):
		if slot_array[slot_index] == EMPTY_SLOT:
			return slot_index
	return -1

func get_selected_weapon_display_name() -> String:
	if selected_weapon_id == &"pistol":
		return "Pistola"
	return "Sin arma"

func get_selected_ammo_in_mag() -> int:
	return selected_weapon_ammo_in_mag

func get_selected_ammo_reserve() -> int:
	return selected_weapon_ammo_reserve

func can_fire_selected_weapon() -> bool:
	if selected_weapon_id == &"pistol":
		return selected_weapon_ammo_in_mag > 0
	return false

func consume_selected_round() -> bool:
	if not can_fire_selected_weapon():
		return false

	selected_weapon_ammo_in_mag -= 1
	weapon_state_changed.emit()
	return true

func add_ammo(weapon_id: StringName, amount: int) -> bool:
	if amount <= 0:
		return false

	if weapon_id == &"pistol":
		pistol_reserve_pool += amount
		if selected_weapon_id == &"pistol":
			selected_weapon_ammo_reserve = pistol_reserve_pool
			weapon_state_changed.emit()
		return true

	return false

func can_reload_selected_weapon() -> bool:
	if selected_weapon_id == &"pistol":
		return selected_weapon_ammo_in_mag < PISTOL_MAG_CAPACITY and selected_weapon_ammo_reserve > 0
	return false

func get_selected_weapon_reload_time() -> float:
	if selected_weapon_id == &"pistol":
		return PISTOL_RELOAD_SECONDS
	return 0.0

func reload_selected_weapon() -> bool:
	if not can_reload_selected_weapon():
		return false

	if selected_weapon_id == &"pistol":
		var needed: int = PISTOL_MAG_CAPACITY - selected_weapon_ammo_in_mag
		var rounds_loaded: int = mini(needed, selected_weapon_ammo_reserve)
		selected_weapon_ammo_in_mag += rounds_loaded
		selected_weapon_ammo_reserve -= rounds_loaded
		pistol_reserve_pool = selected_weapon_ammo_reserve
		weapon_state_changed.emit()
		return true

	return false
