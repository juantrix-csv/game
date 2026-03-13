extends CharacterBody2D
class_name VehicleBike

@export var acceleration_pxps2: float = 500.0
@export var brake_pxps2: float = 760.0
@export var coasting_pxps2: float = 260.0
@export var max_forward_speed_pxps: float = 620.0
@export var steering_speed_degrees: float = 190.0
@export var min_steer_speed_ratio: float = 0.2
@export var dismount_distance_px: float = 78.0
@export var rear_wheel_offset_px: float = 35.0
@export var skid_lifetime_seconds: float = 20.0
@export var skid_min_speed_pxps: float = 120.0
@export var skid_point_distance_px: float = 6.0
@export var skid_width_px: float = 5.0
@export var skid_color: Color = Color(0.08, 0.08, 0.08, 0.45)
@export var engine_idle_loop_start_seconds: float = 3.2
@export var engine_idle_loop_end_seconds: float = 16.2
@export var engine_idle_pitch: float = 0.95
@export var engine_max_pitch: float = 1.34
@export var engine_accel_pitch_boost: float = 0.07
@export var engine_pitch_response: float = 7.0
@export var engine_idle_volume_db: float = -6.0
@export var engine_max_volume_db: float = -1.5
@export var engine_accel_volume_boost_db: float = 0.6
@export var engine_volume_response: float = 5.0
@export var parked_texture: Texture2D
@export var mounted_texture: Texture2D
@export var parked_scale: Vector2 = Vector2(0.14, 0.14)
@export var mounted_scale: Vector2 = Vector2(0.14, 0.14)

@onready var body_sprite: Sprite2D = $Body
@onready var interaction_area: Area2D = $InteractionArea
@onready var interaction_prompt: Label = $InteractionArea/Prompt
@onready var engine_audio_player: AudioStreamPlayer2D = $EngineAudioPlayer

var driver: PlayerController
var player_in_range: PlayerController
var forward_speed_pxps: float = 0.0
var current_skid_mark: SkidMark

func _ready() -> void:
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	_refresh_visual()
	_refresh_prompt()

func _process(_delta: float) -> void:
	_update_engine_audio_loop()

	if Input.is_action_just_pressed("interact"):
		if driver != null:
			_dismount_driver()
			return
		if player_in_range != null:
			_mount_player(player_in_range)

func _physics_process(delta: float) -> void:
	var braking_input: bool = false
	if driver != null:
		braking_input = _apply_drive_input(delta)
	else:
		_apply_idle_drag(delta)

	velocity = Vector2.UP.rotated(rotation) * forward_speed_pxps
	move_and_slide()

	if get_slide_collision_count() > 0:
		forward_speed_pxps = minf(forward_speed_pxps, max_forward_speed_pxps * 0.35)

	_update_engine_audio_dynamics(delta)
	_update_skid_marks(braking_input)

func _apply_drive_input(delta: float) -> bool:
	var accelerating: bool = Input.is_action_pressed("move_up")
	var braking: bool = Input.is_action_pressed("move_down")
	var steering_axis: float = Input.get_axis("move_left", "move_right")

	if accelerating:
		forward_speed_pxps = minf(forward_speed_pxps + acceleration_pxps2 * delta, max_forward_speed_pxps)
	elif braking:
		forward_speed_pxps = maxf(forward_speed_pxps - brake_pxps2 * delta, 0.0)
	else:
		forward_speed_pxps = maxf(forward_speed_pxps - coasting_pxps2 * delta, 0.0)

	if forward_speed_pxps > 0.5 and absf(steering_axis) > 0.01:
		var speed_ratio: float = clampf(
			forward_speed_pxps / maxf(max_forward_speed_pxps, 1.0),
			min_steer_speed_ratio,
			1.0
		)
		rotation += deg_to_rad(steering_speed_degrees) * steering_axis * speed_ratio * delta

	return braking

func _apply_idle_drag(delta: float) -> void:
	forward_speed_pxps = maxf(forward_speed_pxps - coasting_pxps2 * delta, 0.0)

func _mount_player(player: PlayerController) -> void:
	if player == null:
		return
	driver = player
	player_in_range = null
	driver.mount_vehicle(self)
	_start_engine_audio()
	_refresh_visual()
	_refresh_prompt()

func _dismount_driver() -> void:
	if driver == null:
		return

	var previous_driver: PlayerController = driver
	driver = null
	current_skid_mark = null
	_stop_engine_audio()
	var dismount_offset: Vector2 = Vector2.RIGHT.rotated(rotation) * dismount_distance_px
	previous_driver.unmount_vehicle(global_position + dismount_offset, rotation)
	_refresh_visual()
	_refresh_prompt()

func _start_engine_audio() -> void:
	if engine_audio_player == null:
		return
	if engine_audio_player.stream == null:
		return
	engine_audio_player.stop()
	engine_audio_player.pitch_scale = engine_idle_pitch
	engine_audio_player.volume_db = engine_idle_volume_db
	engine_audio_player.play(0.0)

func _stop_engine_audio() -> void:
	if engine_audio_player == null:
		return
	if engine_audio_player.playing:
		engine_audio_player.stop()

func _update_engine_audio_loop() -> void:
	if driver == null:
		return
	if engine_audio_player == null:
		return
	if engine_audio_player.stream == null:
		return
	if not engine_audio_player.playing:
		return

	var loop_start: float = maxf(engine_idle_loop_start_seconds, 0.0)
	var loop_end: float = maxf(engine_idle_loop_end_seconds, loop_start + 0.05)
	var stream_length: float = engine_audio_player.stream.get_length()
	if stream_length > 0.0:
		var capped_end: float = maxf(stream_length - 0.01, loop_start + 0.05)
		loop_end = minf(loop_end, capped_end)

	if engine_audio_player.get_playback_position() >= loop_end:
		engine_audio_player.seek(loop_start)

func _update_engine_audio_dynamics(delta: float) -> void:
	if driver == null:
		return
	if engine_audio_player == null:
		return
	if not engine_audio_player.playing:
		return

	var speed_ratio: float = clampf(
		forward_speed_pxps / maxf(max_forward_speed_pxps, 1.0),
		0.0,
		1.0
	)
	var target_pitch: float = lerpf(engine_idle_pitch, engine_max_pitch, speed_ratio)
	var target_volume_db: float = lerpf(engine_idle_volume_db, engine_max_volume_db, speed_ratio)

	if Input.is_action_pressed("move_up"):
		target_pitch += engine_accel_pitch_boost
		target_volume_db += engine_accel_volume_boost_db

	target_pitch = clampf(target_pitch, 0.2, 4.0)
	target_volume_db = minf(target_volume_db, 2.0)

	var pitch_blend: float = clampf(delta * engine_pitch_response, 0.0, 1.0)
	var volume_blend: float = clampf(delta * engine_volume_response, 0.0, 1.0)
	engine_audio_player.pitch_scale = lerpf(engine_audio_player.pitch_scale, target_pitch, pitch_blend)
	engine_audio_player.volume_db = lerpf(engine_audio_player.volume_db, target_volume_db, volume_blend)

func _update_skid_marks(braking_input: bool) -> void:
	var should_draw: bool = driver != null and braking_input and forward_speed_pxps >= skid_min_speed_pxps
	if not should_draw:
		current_skid_mark = null
		return

	if current_skid_mark == null:
		current_skid_mark = _create_skid_mark()
		if current_skid_mark == null:
			return

	current_skid_mark.append_world_point(_get_rear_wheel_world_position())

func _create_skid_mark() -> SkidMark:
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root

	var skid_mark: SkidMark = SkidMark.new()
	skid_mark.lifetime_seconds = skid_lifetime_seconds
	skid_mark.min_point_distance = skid_point_distance_px
	skid_mark.width = skid_width_px
	skid_mark.default_color = skid_color
	scene_root.add_child(skid_mark)
	return skid_mark

func _get_rear_wheel_world_position() -> Vector2:
	return global_position - (Vector2.UP.rotated(rotation) * rear_wheel_offset_px)

func _refresh_visual() -> void:
	if driver != null:
		if mounted_texture != null:
			body_sprite.texture = mounted_texture
		body_sprite.scale = mounted_scale
		return

	if parked_texture != null:
		body_sprite.texture = parked_texture
	body_sprite.scale = parked_scale

func _refresh_prompt() -> void:
	interaction_prompt.visible = driver == null and player_in_range != null

func _on_body_entered(body: Node) -> void:
	if driver != null:
		return

	var player: PlayerController = body as PlayerController
	if player == null:
		return

	player_in_range = player
	_refresh_prompt()

func _on_body_exited(body: Node) -> void:
	if body != player_in_range:
		return

	player_in_range = null
	_refresh_prompt()
