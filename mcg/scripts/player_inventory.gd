extends Node
class_name PlayerInventory

signal item_added(item_id: StringName)
signal weapon_state_changed

const PISTOL_MAG_CAPACITY: int = 15
const PISTOL_INITIAL_RESERVE: int = 45
const PISTOL_RELOAD_SECONDS: float = 2.0

var items: Array[StringName] = []
var selected_weapon_id: StringName = &""
var selected_weapon_ammo_in_mag: int = 0
var selected_weapon_ammo_reserve: int = 0
var pistol_reserve_pool: int = 0

func add_item(item_id: StringName) -> bool:
	if has_item(item_id):
		if item_id == &"pistol":
			pistol_reserve_pool += PISTOL_MAG_CAPACITY
			if selected_weapon_id == &"pistol":
				selected_weapon_ammo_reserve = pistol_reserve_pool
			weapon_state_changed.emit()
			return true
		return false

	items.append(item_id)
	item_added.emit(item_id)

	if item_id == &"pistol":
		selected_weapon_id = &"pistol"
		selected_weapon_ammo_in_mag = PISTOL_MAG_CAPACITY
		pistol_reserve_pool += PISTOL_INITIAL_RESERVE
		selected_weapon_ammo_reserve = pistol_reserve_pool
		weapon_state_changed.emit()

	return true

func has_item(item_id: StringName) -> bool:
	return items.has(item_id)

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
