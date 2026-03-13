extends CharacterBody2D
class_name PlayerController

@export var pixels_per_meter := 64.0
@export var forward_walk_speed_mps := 1.4
@export var strafe_walk_speed_mps := 1.1
@export var backward_walk_speed_mps := 0.8
@export var sprint_multiplier := 2.4
@export var acceleration_mps2 := 7.0
@export var deceleration_mps2 := 9.0
@export var look_reaction_time := 0.09
@export var aim_move_speed_multiplier := 0.666667
@export var weapon_hold_distance_px := 20.0
@export var fire_cooldown_seconds := 0.12
@export var spread_degrees := 3.0
@export var muzzle_flash_duration_seconds := 0.045
@export var gunshot_pitch_min: float = 0.94
@export var gunshot_pitch_max: float = 1.06
@export var footstep_speed_threshold_pxps: float = 22.0
@export var footstep_distance_meters: float = 0.666667
@export var footstep_pitch_min: float = 0.94
@export var footstep_pitch_max: float = 1.08
@export var bullet_scene: PackedScene
@export var player_idle_texture: Texture2D
@export var player_aim_texture: Texture2D
@export var player_idle_scale: Vector2 = Vector2(1.4, 1.4)
@export var player_aim_scale: Vector2 = Vector2(1.4, 1.4)

@onready var inventory: PlayerInventory = $Inventory
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var body_sprite: Sprite2D = $Body
@onready var muzzle_marker: Marker2D = $Muzzle
@onready var muzzle_flash: Polygon2D = $MuzzleFlash
@onready var gunshot_player: AudioStreamPlayer2D = $GunshotPlayer
@onready var reload_player: AudioStreamPlayer2D = $ReloadPlayer
@onready var footstep_player: AudioStreamPlayer2D = $FootstepPlayer

var is_aiming: bool = false
var aim_direction: Vector2 = Vector2.UP
var fire_cooldown_timer: float = 0.0
var fire_requested: bool = false
var muzzle_flash_timer: float = 0.0
var is_reloading: bool = false
var reload_timer: float = 0.0
var footstep_distance_accumulator_px: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var mounted_vehicle: VehicleBike

func _ready() -> void:
	add_to_group("player")
	rng.randomize()
	if player_idle_texture != null:
		body_sprite.texture = player_idle_texture
	body_sprite.scale = player_idle_scale
	muzzle_flash.visible = false

func try_add_item(item_id: StringName) -> bool:
	return inventory.add_item(item_id)

func has_item(item_id: StringName) -> bool:
	return inventory.has_item(item_id)

func try_add_ammo(weapon_id: StringName, amount: int) -> bool:
	return inventory.add_ammo(weapon_id, amount)

func is_riding_vehicle() -> bool:
	return mounted_vehicle != null

func mount_vehicle(vehicle: VehicleBike) -> void:
	if vehicle == null:
		return

	mounted_vehicle = vehicle
	velocity = Vector2.ZERO
	global_position = vehicle.global_position
	rotation = vehicle.rotation
	is_aiming = false
	fire_requested = false
	is_reloading = false
	reload_timer = 0.0
	muzzle_flash.visible = false
	muzzle_flash_timer = 0.0
	collision_shape.disabled = true
	body_sprite.visible = false

func unmount_vehicle(exit_position: Vector2, exit_rotation: float) -> void:
	mounted_vehicle = null
	velocity = Vector2.ZERO
	global_position = exit_position
	rotation = exit_rotation
	collision_shape.disabled = false
	body_sprite.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if is_riding_vehicle():
		return

	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event != null and mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
		fire_requested = true
		return

	var key_event: InputEventKey = event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return

	if key_event.keycode == KEY_1:
		inventory.select_slot(1)
	elif key_event.keycode == KEY_2:
		inventory.select_slot(2)

func _physics_process(delta: float) -> void:
	if is_riding_vehicle():
		global_position = mounted_vehicle.global_position
		rotation = mounted_vehicle.rotation
		velocity = Vector2.ZERO
		return

	var input_vector: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_direction: Vector2 = input_vector.normalized()
	var has_pistol_equipped: bool = inventory.selected_weapon_id == &"pistol"
	is_aiming = has_pistol_equipped and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

	var is_sprinting: bool = Input.is_key_pressed(KEY_SHIFT)
	var forward_direction: Vector2 = Vector2.UP.rotated(rotation)
	var alignment: float = move_direction.dot(forward_direction)
	var target_speed_mps: float = strafe_walk_speed_mps

	if alignment > 0.5:
		target_speed_mps = forward_walk_speed_mps
	elif alignment < -0.5:
		target_speed_mps = backward_walk_speed_mps

	if is_sprinting:
		target_speed_mps *= sprint_multiplier

	if is_aiming:
		target_speed_mps *= aim_move_speed_multiplier

	var target_velocity: Vector2 = input_vector * target_speed_mps * pixels_per_meter
	var acceleration: float = acceleration_mps2 * pixels_per_meter
	var deceleration: float = deceleration_mps2 * pixels_per_meter

	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)

	var frame_start_position: Vector2 = global_position
	move_and_slide()
	var frame_distance_moved: float = global_position.distance_to(frame_start_position)

	var mouse_direction: Vector2 = get_global_mouse_position() - global_position
	if mouse_direction.length_squared() > 0.0001:
		aim_direction = mouse_direction.normalized()
		var target_rotation: float = aim_direction.angle() + PI * 0.5
		var safe_reaction_time: float = maxf(look_reaction_time, 0.001)
		var blend: float = 1.0 - exp(-delta / safe_reaction_time)
		rotation = lerp_angle(rotation, target_rotation, blend)

	_update_weapon_visual()

	fire_cooldown_timer = maxf(fire_cooldown_timer - delta, 0.0)
	_update_muzzle_flash(delta)
	_update_footsteps(frame_distance_moved)
	_update_reload(delta)
	_try_manual_reload()
	_handle_fire_input()

func _update_weapon_visual() -> void:
	if is_aiming and player_aim_texture != null:
		body_sprite.texture = player_aim_texture
		body_sprite.scale = player_aim_scale
	elif player_idle_texture != null:
		body_sprite.texture = player_idle_texture
		body_sprite.scale = player_idle_scale

	if not is_aiming:
		muzzle_flash.visible = false
		muzzle_flash_timer = 0.0
		return

	var muzzle_position: Vector2 = global_position + (aim_direction * weapon_hold_distance_px)
	muzzle_marker.global_position = muzzle_position
	muzzle_marker.global_rotation = aim_direction.angle()
	muzzle_flash.global_position = muzzle_position + (aim_direction * 2.0)
	muzzle_flash.global_rotation = aim_direction.angle()

func _update_muzzle_flash(delta: float) -> void:
	if muzzle_flash_timer <= 0.0:
		muzzle_flash.visible = false
		return

	muzzle_flash_timer = maxf(muzzle_flash_timer - delta, 0.0)
	if muzzle_flash_timer <= 0.0:
		muzzle_flash.visible = false

func _trigger_muzzle_flash() -> void:
	muzzle_flash_timer = muzzle_flash_duration_seconds
	muzzle_flash.visible = true
	var scale_jitter: float = rng.randf_range(0.85, 1.2)
	muzzle_flash.scale = Vector2(scale_jitter, scale_jitter)

func _play_gunshot_sound() -> void:
	if gunshot_player == null:
		return
	if gunshot_player.stream == null:
		return

	var pitch_min: float = minf(gunshot_pitch_min, gunshot_pitch_max)
	var pitch_max: float = maxf(gunshot_pitch_min, gunshot_pitch_max)
	gunshot_player.pitch_scale = rng.randf_range(pitch_min, pitch_max)
	gunshot_player.play()

func _play_reload_sound() -> void:
	if reload_player == null:
		return
	if reload_player.stream == null:
		return
	reload_player.pitch_scale = 1.0
	reload_player.play()

func _update_footsteps(distance_moved_px: float) -> void:
	if footstep_player == null or footstep_player.stream == null:
		return

	var current_speed: float = velocity.length()
	if current_speed < footstep_speed_threshold_pxps or distance_moved_px <= 0.001:
		return

	var step_distance_px: float = maxf(footstep_distance_meters * pixels_per_meter, 1.0)
	footstep_distance_accumulator_px += distance_moved_px

	while footstep_distance_accumulator_px >= step_distance_px:
		var pitch_min: float = minf(footstep_pitch_min, footstep_pitch_max)
		var pitch_max: float = maxf(footstep_pitch_min, footstep_pitch_max)
		footstep_player.pitch_scale = rng.randf_range(pitch_min, pitch_max)
		footstep_player.play()
		footstep_distance_accumulator_px -= step_distance_px


func _handle_fire_input() -> void:
	if not fire_requested:
		return
	fire_requested = false

	if not is_aiming:
		return
	if is_reloading:
		return
	if bullet_scene == null:
		return
	if fire_cooldown_timer > 0.0:
		return
	if not inventory.consume_selected_round():
		_start_reload_if_needed()
		return

	var bullet_node: Node = bullet_scene.instantiate()
	var bullet: BulletProjectile = bullet_node as BulletProjectile
	if bullet == null:
		return

	var spread_radians: float = deg_to_rad(spread_degrees)
	var spread_offset: float = rng.randf_range(-spread_radians, spread_radians)
	var shot_direction: Vector2 = aim_direction.rotated(spread_offset)

	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root
	scene_root.add_child(bullet)
	bullet.setup(muzzle_marker.global_position, shot_direction, self)
	_trigger_muzzle_flash()
	_play_gunshot_sound()
	if inventory.get_selected_ammo_in_mag() <= 0:
		_start_reload_if_needed()
	fire_cooldown_timer = fire_cooldown_seconds

func _try_manual_reload() -> void:
	if Input.is_key_pressed(KEY_R):
		_start_reload_if_needed(true)

func _start_reload_if_needed(force_manual: bool = false) -> void:
	if is_reloading:
		return
	if not force_manual and inventory.get_selected_ammo_in_mag() > 0:
		return
	if not inventory.can_reload_selected_weapon():
		return

	var reload_seconds: float = inventory.get_selected_weapon_reload_time()
	if reload_seconds <= 0.0:
		return

	is_reloading = true
	reload_timer = reload_seconds
	_play_reload_sound()

func _update_reload(delta: float) -> void:
	if not is_reloading:
		return

	reload_timer = maxf(reload_timer - delta, 0.0)
	if reload_timer > 0.0:
		return

	is_reloading = false
	reload_timer = 0.0
	inventory.reload_selected_weapon()
