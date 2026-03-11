extends Area2D
class_name ItemPickup

enum PickupMode {
	WEAPON,
	AMMO
}

@export var item_id: StringName = &"pistol"
@export var pickup_mode: PickupMode = PickupMode.WEAPON
@export var ammo_amount: int = 0
@export var pickup_prompt_text: String = "E para recoger"

var player_in_range: PlayerController

@onready var prompt_label: Label = $Prompt

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	prompt_label.text = pickup_prompt_text
	prompt_label.visible = false

func _process(_delta: float) -> void:
	if player_in_range == null:
		return

	if Input.is_action_just_pressed("interact"):
		var was_added: bool = false
		if pickup_mode == PickupMode.WEAPON:
			was_added = player_in_range.try_add_item(item_id)
		elif pickup_mode == PickupMode.AMMO:
			was_added = player_in_range.try_add_ammo(item_id, ammo_amount)

		if was_added:
			queue_free()

func _on_body_entered(body: Node) -> void:
	if body is PlayerController:
		player_in_range = body as PlayerController
		prompt_label.visible = true

func _on_body_exited(body: Node) -> void:
	if body == player_in_range:
		player_in_range = null
		prompt_label.visible = false
