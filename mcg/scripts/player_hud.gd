extends CanvasLayer
class_name PlayerHUD

@onready var panel: PanelContainer = $MarginContainer/Panel
@onready var weapon_icon: TextureRect = $MarginContainer/Panel/HBox/WeaponIcon
@onready var ammo_label: Label = $MarginContainer/Panel/HBox/AmmoLabel

var inventory: PlayerInventory

func _ready() -> void:
	_bind_inventory()
	_refresh_ui()

func _bind_inventory() -> void:
	var player_node: Node = get_node_or_null("../Player")
	var player: PlayerController = player_node as PlayerController
	if player == null:
		return

	inventory = player.inventory
	if inventory == null:
		return

	if not inventory.weapon_state_changed.is_connected(_on_weapon_state_changed):
		inventory.weapon_state_changed.connect(_on_weapon_state_changed)

func _on_weapon_state_changed() -> void:
	_refresh_ui()

func _refresh_ui() -> void:
	if inventory == null or not inventory.has_weapon_selected():
		panel.visible = false
		return

	panel.visible = true
	weapon_icon.visible = inventory.selected_weapon_id == &"pistol"
	ammo_label.text = "%d / %d" % [
		inventory.get_selected_ammo_in_mag(),
		inventory.get_selected_ammo_reserve()
	]
