extends CanvasLayer
class_name InventoryUI

@onready var backdrop: ColorRect = $Backdrop
@onready var panel: PanelContainer = $CenterContainer/Panel
@onready var belt_slots_container: HBoxContainer = $CenterContainer/Panel/MarginContainer/VBoxContainer/BeltSlots
@onready var backpack_slots_container: GridContainer = $CenterContainer/Panel/MarginContainer/VBoxContainer/BackpackSlots

var inventory: PlayerInventory
var belt_slot_labels: Array[Label] = []
var backpack_slot_labels: Array[Label] = []

func _ready() -> void:
	_bind_inventory()
	_build_slot_widgets()
	_set_inventory_visible(false)
	_refresh_slots()

func _unhandled_input(event: InputEvent) -> void:
	var key_event: InputEventKey = event as InputEventKey
	if key_event == null:
		return
	if key_event.echo:
		return
	if not key_event.pressed:
		return
	if key_event.keycode != KEY_TAB:
		return

	_set_inventory_visible(not panel.visible)
	_refresh_slots()
	get_viewport().set_input_as_handled()

func _bind_inventory() -> void:
	var player_node: Node = get_node_or_null("../Player")
	var player: PlayerController = player_node as PlayerController
	if player == null:
		return

	inventory = player.inventory
	if inventory == null:
		return

	if not inventory.inventory_layout_changed.is_connected(_on_inventory_layout_changed):
		inventory.inventory_layout_changed.connect(_on_inventory_layout_changed)

func _build_slot_widgets() -> void:
	_clear_children(belt_slots_container)
	_clear_children(backpack_slots_container)
	belt_slot_labels.clear()
	backpack_slot_labels.clear()

	var belt_count: int = PlayerInventory.BELT_SLOT_COUNT
	var backpack_count: int = PlayerInventory.BACKPACK_SLOT_COUNT

	for slot_index in range(belt_count):
		var slot_label: Label = _create_slot_widget(belt_slots_container, "C%s" % [slot_index + 1])
		belt_slot_labels.append(slot_label)

	for slot_index in range(backpack_count):
		var slot_label: Label = _create_slot_widget(backpack_slots_container, "M%s" % [slot_index + 1])
		backpack_slot_labels.append(slot_label)

func _create_slot_widget(parent: Control, fallback_text: String) -> Label:
	var slot_panel: PanelContainer = PanelContainer.new()
	slot_panel.custom_minimum_size = Vector2(110.0, 70.0)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	slot_panel.add_child(margin)

	var slot_label: Label = Label.new()
	slot_label.text = fallback_text
	slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	slot_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	slot_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(slot_label)

	parent.add_child(slot_panel)
	return slot_label

func _refresh_slots() -> void:
	if inventory == null:
		return

	var belt_slots: Array[StringName] = inventory.get_belt_slots()
	var backpack_slots: Array[StringName] = inventory.get_backpack_slots()

	for slot_index in range(mini(belt_slot_labels.size(), belt_slots.size())):
		belt_slot_labels[slot_index].text = _format_slot_text("C%s" % [slot_index + 1], belt_slots[slot_index])

	for slot_index in range(mini(backpack_slot_labels.size(), backpack_slots.size())):
		backpack_slot_labels[slot_index].text = _format_slot_text("M%s" % [slot_index + 1], backpack_slots[slot_index])

func _format_slot_text(slot_prefix: String, item_id: StringName) -> String:
	if item_id == PlayerInventory.EMPTY_SLOT:
		return "%s\nVacio" % slot_prefix
	return "%s\n%s" % [slot_prefix, _item_display_name(item_id)]

func _item_display_name(item_id: StringName) -> String:
	if item_id == &"pistol":
		return "Pistola"

	var raw_name: String = String(item_id)
	if raw_name.is_empty():
		return "?"
	return raw_name.capitalize()

func _set_inventory_visible(is_visible: bool) -> void:
	panel.visible = is_visible
	backdrop.visible = is_visible

func _clear_children(control: Control) -> void:
	for child in control.get_children():
		child.queue_free()

func _on_inventory_layout_changed() -> void:
	_refresh_slots()
