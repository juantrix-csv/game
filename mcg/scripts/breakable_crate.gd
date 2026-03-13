extends WorldProp
class_name BreakableCrate

@export var hit_points: int = 6
@export var fragment_scene: PackedScene
@export var fragment_count: int = 8
@export var fragment_impulse_min: float = 120.0
@export var fragment_impulse_max: float = 260.0
@export var fragment_spread_degrees: float = 14.0
@export var drop_chance: float = 0.65
@export var pistol_drop_weight: float = 0.35
@export var ammo_drop_weight: float = 0.65
@export var pistol_drop_scene: PackedScene = preload("res://scenes/items/pistol_pickup.tscn")
@export var ammo_drop_scene: PackedScene = preload("res://scenes/items/pistol_ammo_pickup.tscn")

var current_hits: int = 0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()

func apply_bullet_impact(_hit_position: Vector2, shot_direction: Vector2, _attacker: Node = null) -> void:
	current_hits += 1
	if current_hits < hit_points:
		return

	_break_apart(shot_direction)

func _break_apart(shot_direction: Vector2) -> void:
	if fragment_scene == null:
		queue_free()
		return

	var parent_node: Node = get_parent()
	if parent_node == null:
		queue_free()
		return

	var base_direction: Vector2 = shot_direction.normalized()
	if base_direction.length_squared() <= 0.0001:
		base_direction = Vector2.RIGHT

	for _i in range(fragment_count):
		var fragment_node: Node = fragment_scene.instantiate()
		var fragment: CrateFragment = fragment_node as CrateFragment
		if fragment == null:
			continue

		parent_node.add_child(fragment)
		var random_offset: Vector2 = Vector2(
			rng.randf_range(-18.0, 18.0),
			rng.randf_range(-18.0, 18.0)
		)
		fragment.global_position = global_position + random_offset
		fragment.rotation = rng.randf_range(-PI, PI)

		var spread_radians: float = deg_to_rad(fragment_spread_degrees)
		var impulse_direction: Vector2 = base_direction.rotated(rng.randf_range(-spread_radians, spread_radians))
		var impulse_strength: float = rng.randf_range(fragment_impulse_min, fragment_impulse_max)
		fragment.apply_central_impulse(impulse_direction * impulse_strength)
		fragment.angular_velocity = rng.randf_range(-8.0, 8.0)

	_spawn_drop(parent_node)
	queue_free()

func _spawn_drop(parent_node: Node) -> void:
	if rng.randf() > drop_chance:
		return

	var pistol_weight: float = maxf(pistol_drop_weight, 0.0)
	var ammo_weight: float = maxf(ammo_drop_weight, 0.0)
	var total_weight: float = pistol_weight + ammo_weight
	if total_weight <= 0.0:
		return

	var roll: float = rng.randf_range(0.0, total_weight)
	var selected_scene: PackedScene = null

	if roll <= pistol_weight and pistol_drop_scene != null:
		selected_scene = pistol_drop_scene
	elif ammo_drop_scene != null:
		selected_scene = ammo_drop_scene
	elif pistol_drop_scene != null:
		selected_scene = pistol_drop_scene

	if selected_scene == null:
		return

	var drop_node: Node = selected_scene.instantiate()
	parent_node.add_child(drop_node)

	var drop_2d: Node2D = drop_node as Node2D
	if drop_2d != null:
		drop_2d.global_position = global_position + Vector2(
			rng.randf_range(-14.0, 14.0),
			rng.randf_range(-14.0, 14.0)
		)
