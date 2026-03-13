extends CharacterBody2D
class_name FriendlyNpc

static var debug_group_enabled_cached: bool = false
static var debug_group_cache_frame: int = -1

enum NpcCondition {
	HEALTHY,
	WOUNDED,
	CRITICAL,
	DEAD
}

enum NpcBehaviorState {
	CALM,
	ALERT,
	CONFLICT
}

enum NpcCoverState {
	NONE,
	MEDIUM,
	HIGH
}

enum NpcTacticalState {
	PATROL,
	IDLE,
	INVESTIGATE,
	HOLD_ALERT,
	ADVANCE,
	SEEK_COVER,
	REPOSITION_FOR_LOS,
	HOLD_AND_FIRE,
	RETREAT_SHORT
}

const TARGET_MEMORY_SECONDS: float = 2.25
const INCOMING_FIRE_PRESSURE_SECONDS: float = 1.4
const STABLE_ENGAGEMENT_MAX_RATIO: float = 0.92
const RETREAT_DISTANCE_RATIO: float = 0.45
const HOLD_AND_FIRE_AIM_RELAX_MULTIPLIER: float = 1.35
const HOLD_AND_FIRE_ATTACK_INTERVAL_MULTIPLIER: float = 0.82
const OPEN_TACTICAL_COMMIT: float = -1.0

@export var pixels_per_meter: float = 64.0
@export var move_speed_mps: float = 0.9
@export var acceleration_mps2: float = 5.0
@export var deceleration_mps2: float = 7.0
@export var turn_reaction_time: float = 0.12
@export var patrol_radius_px: float = 220.0
@export var patrol_stop_distance_px: float = 18.0
@export var idle_time_min_seconds: float = 0.8
@export var idle_time_max_seconds: float = 1.9
@export var interaction_prompt_text: String = "E para hablar"
@export var dialogue_lines: PackedStringArray = PackedStringArray([
	"Hola, viajero.",
	"Escuche tiros cerca del campamento.",
	"Si rompes cajas, a veces sueltan loot util."
])
@export var dialogue_display_seconds: float = 2.8
@export var minimum_dialogue_seconds: float = 2.0
@export var blood_texture: Texture2D = preload("res://assets/Sprites/effect/blood.png")
@export var blood_particle_count: int = 13
@export var blood_spread_degrees: float = 26.0
@export var blood_particle_distance_min_px: float = 34.0
@export var blood_particle_distance_max_px: float = 128.0
@export var blood_particle_travel_time_min_seconds: float = 0.08
@export var blood_particle_travel_time_max_seconds: float = 0.2
@export var floor_stain_length_scale_min: float = 1.35
@export var floor_stain_length_scale_max: float = 2.4
@export var floor_stain_width_scale_min: float = 0.38
@export var floor_stain_width_scale_max: float = 0.82
@export var floor_stain_angle_jitter_degrees: float = 10.0
@export var object_stain_scale_min: float = 0.28
@export var object_stain_scale_max: float = 0.52
@export var stain_lifetime_seconds: float = 42.0
@export var stain_fade_seconds: float = 12.0
@export var spray_probe_distance_px: float = 120.0
@export var max_health: int = 9
@export var bullet_damage: int = 1
@export var bleed_threshold_ratio: float = 0.666667
@export var critical_threshold_ratio: float = 0.333333
@export var bleed_drop_interval_seconds: float = 0.55
@export var bleed_min_speed_pxps: float = 10.0
@export var wounded_move_speed_multiplier: float = 0.72
@export var wounded_turn_penalty_multiplier: float = 1.3
@export var critical_can_crawl: bool = false
@export var critical_move_speed_multiplier: float = 0.22
@export var critical_turn_penalty_multiplier: float = 1.8
@export var critical_bleedout_seconds: float = 12.0
@export var help_prompt_text: String = "E para ayudar"
@export var help_recover_health: int = 3
@export var faction_id: StringName = &"ally"
@export var can_help_allies: bool = true
@export var ally_help_detection_radius_px: float = 540.0
@export var ally_help_range_px: float = 52.0
@export var ally_scan_interval_seconds: float = 0.35
@export var ally_help_speed_multiplier: float = 1.05
@export var alert_duration_seconds: float = 7.0
@export var alert_move_speed_multiplier: float = 1.16
@export var alert_arrival_distance_px: float = 24.0
@export var conflict_detection_radius_px: float = 780.0
@export var conflict_attack_range_px: float = 420.0
@export var conflict_lost_target_seconds: float = 3.2
@export var conflict_move_speed_multiplier: float = 1.26
@export var conflict_can_attack: bool = true
@export var conflict_attack_interval_seconds: float = 0.9
@export_range(0.0, 1.0, 0.01) var conflict_attack_interval_jitter_ratio: float = 0.18
@export var conflict_attack_start_delay_min_seconds: float = 0.05
@export var conflict_attack_start_delay_max_seconds: float = 0.22
@export var require_line_of_sight_to_attack: bool = true
@export var attack_aim_tolerance_degrees: float = 14.0
@export var bullet_scene: PackedScene = preload("res://scenes/weapons/bullet.tscn")
@export var shot_spread_degrees: float = 5.0
@export_range(0.0, 1.0, 0.01) var aim_skill: float = 0.62
@export var low_aim_spread_multiplier: float = 2.4
@export var high_aim_spread_multiplier: float = 0.35
@export var muzzle_distance_px: float = 20.0
@export var muzzle_flash_duration_seconds: float = 0.05
@export var gunshot_pitch_min: float = 0.94
@export var gunshot_pitch_max: float = 1.06
@export var vulnerability_distance_px: float = 150.0
@export var cover_search_radius_px: float = 340.0
@export var cover_min_enemy_gain_px: float = 40.0
@export var cover_arrival_distance_px: float = 18.0
@export var cover_retry_seconds: float = 1.2
@export var cover_sample_radius_px: float = 16.0
@export var cover_medium_block_ratio: float = 0.34
@export var cover_high_block_ratio: float = 0.68
@export var cover_peek_distance_px: float = 42.0
@export var cover_medium_attack_interval_multiplier: float = 1.2
@export var cover_high_attack_interval_multiplier: float = 0.92
@export var engagement_distance_ratio: float = 0.85
@export var cautious_advance_speed_multiplier: float = 0.82
@export var force_los_reposition_seconds: float = 2.2
@export var covered_fire_commit_seconds: float = 1.35
@export var covered_fire_los_grace_seconds: float = 0.55
@export var covered_fire_max_distance_ratio: float = 1.15
@export var cover_stuck_timeout_seconds: float = 1.4
@export var cover_min_progress_pxps: float = 18.0
@export var cover_blacklist_seconds: float = 4.5
@export var barrel_cover_score_bonus: float = 26.0
@export var navigation_probe_distance_px: float = 96.0
@export var navigation_probe_step_degrees: float = 18.0
@export var navigation_probe_steps: int = 6
@export var debug_mode: bool = false
@export var debug_font_size: int = 13
@export var debug_text_offset: Vector2 = Vector2(-170.0, -184.0)
@export var ally_request_help_lines: PackedStringArray = PackedStringArray([
	"Estoy muy herido, necesito ayuda.",
	"No aguanto mucho, ayudenme.",
	"Aliado, veni rapido."
])
@export var ally_rescuer_start_lines: PackedStringArray = PackedStringArray([
	"Aguanta, ya voy.",
	"Te cubro, resisti.",
	"Voy para alla."
])
@export var ally_target_wait_lines: PackedStringArray = PackedStringArray([
	"Dale, apurate.",
	"No me dejes solo.",
	"Estoy aca, rapido."
])
@export var ally_helper_success_lines: PackedStringArray = PackedStringArray([
	"Listo, ya estas mejor.",
	"Tranquilo, ya paso.",
	"Volvemos al combate."
])
@export var ally_target_thanks_lines: PackedStringArray = PackedStringArray([
	"Gracias, me salvaste.",
	"Te debo una.",
	"Pense que no llegaba."
])
@export var hostile_detection_radius_px: float = 660.0
@export var hostile_notice_interval_seconds: float = 4.4
@export var hostile_notice_lines: PackedStringArray = PackedStringArray([
	"Enemigo a la vista.",
	"Bando hostil detectado.",
	"Nos quieren muertos, atentos."
])
@export var dead_sprite_options: Array[Texture2D] = [
	preload("res://assets/Sprites/character/NPC caido.png"),
	preload("res://assets/Sprites/character/NPC caido 2.png"),
	preload("res://assets/Sprites/character/NPC caido 3.png")
]
@export var dead_sprite_scale: Vector2 = Vector2(0.1102, 0.1102)

@onready var interaction_prompt: Label = $InteractionPrompt
@onready var dialogue_label: Label = $Dialogue
@onready var interaction_area: Area2D = $InteractionArea
@onready var body_collision_shape: CollisionShape2D = $CollisionShape2D
@onready var interaction_collision_shape: CollisionShape2D = $InteractionArea/CollisionShape2D
@onready var body_sprite: Sprite2D = $Body
@onready var muzzle_marker: Marker2D = $Muzzle
@onready var muzzle_flash: Polygon2D = $MuzzleFlash
@onready var gunshot_player: AudioStreamPlayer2D = $GunshotPlayer

var home_position: Vector2
var patrol_target: Vector2
var patrol_idle_timer: float = 0.0
var player_in_range: PlayerController
var dialogue_timer: float = 0.0
var next_dialogue_index: int = 0
var current_health: int = 1
var bleed_drop_timer: float = 0.0
var critical_bleedout_timer: float = 0.0
var condition: int = NpcCondition.HEALTHY
var condition_speed_multiplier: float = 1.0
var condition_turn_multiplier: float = 1.0
var behavior_state: int = NpcBehaviorState.CALM
var tactical_state: int = NpcTacticalState.PATROL
var tactical_commit_timer: float = 0.0
var assist_target: FriendlyNpc
var ally_scan_timer: float = 0.0
var has_requested_ally_help: bool = false
var hostile_notice_timer: float = 0.0
var hostile_target: FriendlyNpc
var visible_hostile_target: FriendlyNpc
var threat_is_visible: bool = false
var threat_confidence: float = 0.0
var target_memory_timer: float = 0.0
var pressure_timer: float = 0.0
var last_known_threat_position: Vector2
var alert_timer: float = 0.0
var conflict_lost_timer: float = 0.0
var conflict_attack_timer: float = 0.0
var muzzle_flash_timer: float = 0.0
var cover_target_position: Vector2 = Vector2.ZERO
var has_cover_target: bool = false
var cover_retry_timer: float = 0.0
var cover_state: int = NpcCoverState.NONE
var cover_target_node_id: int = 0
var cover_stuck_timer: float = 0.0
var cover_blacklist_timers: Dictionary = {}
var conflict_no_los_timer: float = 0.0
var covered_fire_active: bool = false
var covered_fire_hold_timer: float = 0.0
var covered_fire_los_timer: float = 0.0
var debug_draw_was_enabled: bool = false
var is_dead: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("friendly_npc")
	rng.randomize()
	current_health = maxi(max_health, 1)
	_refresh_condition(true)
	home_position = global_position
	patrol_target = global_position
	last_known_threat_position = global_position
	_pick_new_patrol_target()
	interaction_area.monitoring = true
	interaction_area.monitorable = true

	interaction_prompt.text = interaction_prompt_text
	interaction_prompt.visible = false
	dialogue_label.visible = false
	muzzle_flash.visible = false
	debug_draw_was_enabled = _is_group_debug_enabled()
	if debug_draw_was_enabled:
		queue_redraw()

	interaction_area.body_entered.connect(_on_interaction_body_entered)
	interaction_area.body_exited.connect(_on_interaction_body_exited)

func _physics_process(delta: float) -> void:
	_update_timers_and_status(delta)
	_update_perception_memory(delta)
	_update_behavior_state()
	_update_ally_support(delta)
	_update_hostile_awareness(delta)
	_update_tactical_state_if_needed()
	_execute_tactical_state(delta)
	_update_weapon_mount()
	_update_interaction()
	_update_dialogue(delta)
	_update_bleeding(delta)
	_update_critical_condition(delta)
	_update_muzzle_flash(delta)
	_update_debug_overlay()

func _update_debug_overlay() -> void:
	var debug_enabled_now: bool = _is_group_debug_enabled()
	if debug_enabled_now != debug_draw_was_enabled:
		debug_draw_was_enabled = debug_enabled_now
		queue_redraw()
		return

	if debug_enabled_now:
		queue_redraw()

func _draw() -> void:
	if not debug_draw_was_enabled:
		return

	var detection_color: Color = Color(0.25, 0.72, 1.0, 0.24)
	var attack_color: Color = Color(1.0, 0.66, 0.22, 0.28)
	var cover_color: Color = _debug_cover_color()
	var forward: Vector2 = _get_forward_direction()
	var aim_half_angle: float = deg_to_rad(clampf(attack_aim_tolerance_degrees, 1.0, 179.0))
	var cone_length: float = maxf(conflict_attack_range_px, 60.0)

	draw_arc(Vector2.ZERO, maxf(conflict_detection_radius_px, 10.0), 0.0, TAU, 64, detection_color, 1.2)
	draw_arc(Vector2.ZERO, maxf(conflict_attack_range_px, 10.0), 0.0, TAU, 64, attack_color, 1.2)
	draw_line(Vector2.ZERO, forward * cone_length, Color(1.0, 0.96, 0.4, 0.95), 1.6)
	draw_line(Vector2.ZERO, forward.rotated(-aim_half_angle) * cone_length * 0.9, Color(1.0, 0.9, 0.4, 0.56), 1.1)
	draw_line(Vector2.ZERO, forward.rotated(aim_half_angle) * cone_length * 0.9, Color(1.0, 0.9, 0.4, 0.56), 1.1)
	draw_arc(Vector2.ZERO, 7.0, 0.0, TAU, 20, cover_color, 2.2)

	if has_cover_target:
		var cover_local: Vector2 = to_local(cover_target_position)
		draw_line(Vector2.ZERO, cover_local, Color(0.15, 0.95, 1.0, 0.84), 2.0)
		draw_arc(cover_local, 12.0, 0.0, TAU, 20, Color(0.15, 0.95, 1.0, 0.84), 1.8)

	var debug_target: FriendlyNpc = _debug_get_hostile_target()
	if debug_target != null:
		var target_local: Vector2 = to_local(debug_target.global_position)
		var has_los: bool = _has_line_of_sight_to_target(debug_target)
		var los_color: Color = Color(1.0, 0.24, 0.24, 0.95) if has_los else Color(0.62, 0.12, 0.12, 0.78)
		draw_line(Vector2.ZERO, target_local, los_color, 2.0)
		draw_arc(target_local, 8.0, 0.0, TAU, 20, los_color, 2.0)

	_draw_debug_text(debug_target)

func _draw_debug_text(debug_target: FriendlyNpc) -> void:
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return

	var safe_font_size: int = maxi(debug_font_size, 10)
	var target_name: String = "-"
	var hostile_distance: float = 0.0
	var hostile_los: String = "N/A"
	if debug_target != null:
		target_name = debug_target.name
		hostile_distance = global_position.distance_to(debug_target.global_position)
		hostile_los = "SI" if _has_line_of_sight_to_target(debug_target) else "NO"

	var threat_mode: String = "VISIBLE" if threat_is_visible else "MEMORIA"
	if threat_confidence <= 0.0:
		threat_mode = "SIN AMENAZA"
	var debug_lines: Array[String] = [
		"%s | %s | %s" % [_debug_behavior_state_name(behavior_state), _debug_tactical_state_name(tactical_state), _debug_cover_state_name(cover_state)],
		"Cond: %s  HP: %d/%d" % [_debug_condition_name(condition), current_health, maxi(max_health, 1)],
		"Obj: %s  LoS: %s  Dist: %.0f  %s" % [target_name, hostile_los, hostile_distance, threat_mode],
		"Mem: %.2f  Pres: %.2f  Commit: %.2f" % [target_memory_timer, pressure_timer, maxf(tactical_commit_timer, 0.0)],
		"Vel: %.1f  Aim: +/-%.0f deg  Conf: %.2f" % [velocity.length(), attack_aim_tolerance_degrees, threat_confidence]
	]

	var line_height: float = float(safe_font_size + 4)
	var max_line_width: float = 0.0
	for line in debug_lines:
		var line_size: Vector2 = font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, safe_font_size)
		max_line_width = maxf(max_line_width, line_size.x)

	var panel_origin: Vector2 = debug_text_offset
	var panel_size: Vector2 = Vector2(max_line_width + 12.0, line_height * float(debug_lines.size()) + 8.0)
	draw_rect(Rect2(panel_origin, panel_size), Color(0.0, 0.0, 0.0, 0.5), true)

	for i in range(debug_lines.size()):
		var text_position: Vector2 = panel_origin + Vector2(6.0, line_height * float(i + 1))
		var color: Color = Color(0.9, 0.98, 1.0, 1.0)
		if i == 0:
			color = _debug_cover_color().lerp(Color(1.0, 1.0, 1.0, 1.0), 0.4)
		draw_string(font, text_position, debug_lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1.0, safe_font_size, color)

func _debug_behavior_state_name(state: int) -> String:
	match state:
		NpcBehaviorState.CALM:
			return "CALMADO"
		NpcBehaviorState.ALERT:
			return "ALERTA"
		NpcBehaviorState.CONFLICT:
			return "CONFLICTO"
	return "?"

func _debug_tactical_state_name(state: int) -> String:
	match state:
		NpcTacticalState.PATROL:
			return "PATRULLA"
		NpcTacticalState.IDLE:
			return "QUIETO"
		NpcTacticalState.INVESTIGATE:
			return "INVESTIGA"
		NpcTacticalState.HOLD_ALERT:
			return "VIGILA"
		NpcTacticalState.ADVANCE:
			return "AVANZA"
		NpcTacticalState.SEEK_COVER:
			return "BUSCA COVER"
		NpcTacticalState.REPOSITION_FOR_LOS:
			return "REPOSICIONA"
		NpcTacticalState.HOLD_AND_FIRE:
			return "FIJA Y DISPARA"
		NpcTacticalState.RETREAT_SHORT:
			return "RETROCEDE"
	return "TACTICA ?"

func _debug_condition_name(state: int) -> String:
	match state:
		NpcCondition.HEALTHY:
			return "SANO"
		NpcCondition.WOUNDED:
			return "HERIDO"
		NpcCondition.CRITICAL:
			return "MUY HERIDO"
		NpcCondition.DEAD:
			return "MUERTO"
	return "?"

func _debug_cover_state_name(state: int) -> String:
	match state:
		NpcCoverState.HIGH:
			return "COBERTURA ALTA"
		NpcCoverState.MEDIUM:
			return "COBERTURA MEDIA"
		NpcCoverState.NONE:
			return "COBERTURA NULA"
	return "COBERTURA ?"

func _debug_cover_color() -> Color:
	match cover_state:
		NpcCoverState.HIGH:
			return Color(0.18, 0.95, 0.35, 1.0)
		NpcCoverState.MEDIUM:
			return Color(1.0, 0.82, 0.24, 1.0)
		NpcCoverState.NONE:
			return Color(1.0, 0.24, 0.24, 1.0)
	return Color(0.8, 0.8, 0.8, 1.0)

func _debug_get_hostile_target() -> FriendlyNpc:
	if hostile_target == null:
		return null
	if not is_instance_valid(hostile_target):
		return null
	if hostile_target.is_dead:
		return null
	if not _is_hostile_to(hostile_target):
		return null
	return hostile_target

func _is_group_debug_enabled() -> bool:
	var frame: int = Engine.get_physics_frames()
	if debug_group_cache_frame == frame:
		return debug_group_enabled_cached

	debug_group_cache_frame = frame
	debug_group_enabled_cached = false
	var tree: SceneTree = get_tree()
	if tree == null:
		debug_group_enabled_cached = debug_mode
		return debug_group_enabled_cached

	for node in tree.get_nodes_in_group("friendly_npc"):
		var npc: FriendlyNpc = node as FriendlyNpc
		if npc == null:
			continue
		if npc.debug_mode:
			debug_group_enabled_cached = true
			break

	return debug_group_enabled_cached

func _input(event: InputEvent) -> void:
	if is_dead:
		return
	if player_in_range == null:
		return

	if event.is_action_pressed("interact"):
		_handle_interaction_trigger()
		return

	var key_event: InputEventKey = event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return

	var is_e_key: bool = key_event.keycode == KEY_E \
		or key_event.physical_keycode == KEY_E \
		or key_event.unicode == int("e".unicode_at(0)) \
		or key_event.unicode == int("E".unicode_at(0))
	if is_e_key:
		_handle_interaction_trigger()

func _handle_interaction_trigger() -> void:
	if condition == NpcCondition.CRITICAL:
		_help_critical_npc()
	else:
		_speak_next_line()

func _update_patrol(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	var speed_multiplier: float = 1.0
	var turn_multiplier: float = 1.0
	if condition == NpcCondition.WOUNDED:
		speed_multiplier = maxf(wounded_move_speed_multiplier, 0.1)
		turn_multiplier = maxf(wounded_turn_penalty_multiplier, 1.0)
	elif condition == NpcCondition.CRITICAL:
		if not critical_can_crawl:
			velocity = velocity.move_toward(Vector2.ZERO, deceleration_mps2 * pixels_per_meter * delta)
			move_and_slide()
			return
		speed_multiplier = maxf(critical_move_speed_multiplier, 0.05)
		turn_multiplier = maxf(critical_turn_penalty_multiplier, 1.0)

	if _has_active_conflict_target():
		_update_conflict_movement(delta, speed_multiplier, turn_multiplier)
		return

	if behavior_state == NpcBehaviorState.CONFLICT:
		_update_alert_movement(delta, speed_multiplier * 1.05, turn_multiplier * 1.08)
		return

	if behavior_state == NpcBehaviorState.ALERT:
		_update_alert_movement(delta, speed_multiplier, turn_multiplier)
		return

	if _has_valid_assist_target():
		_update_assist_movement(delta, speed_multiplier, turn_multiplier)
		return

	var acceleration: float = acceleration_mps2 * pixels_per_meter
	var deceleration: float = deceleration_mps2 * pixels_per_meter

	if patrol_idle_timer > 0.0:
		patrol_idle_timer = maxf(patrol_idle_timer - delta, 0.0)
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
		move_and_slide()
		if patrol_idle_timer <= 0.0:
			_pick_new_patrol_target()
		return

	var to_target: Vector2 = patrol_target - global_position
	if to_target.length() <= patrol_stop_distance_px:
		patrol_idle_timer = rng.randf_range(
			minf(idle_time_min_seconds, idle_time_max_seconds),
			maxf(idle_time_min_seconds, idle_time_max_seconds)
		)
		return

	var desired_velocity: Vector2 = to_target.normalized() * move_speed_mps * speed_multiplier * pixels_per_meter
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)
	move_and_slide()

	if velocity.length_squared() > 6.0:
		var target_rotation: float = velocity.angle() + PI * 0.5
		var safe_reaction_time: float = maxf(turn_reaction_time * turn_multiplier, 0.001)
		var blend: float = 1.0 - exp(-delta / safe_reaction_time)
		body_sprite.rotation = lerp_angle(body_sprite.rotation, target_rotation, blend)

func _update_weapon_mount() -> void:
	if muzzle_marker == null or muzzle_flash == null:
		return

	var forward: Vector2 = _get_forward_direction()
	var muzzle_world_position: Vector2 = global_position + forward * maxf(muzzle_distance_px, 0.0)
	muzzle_marker.global_position = muzzle_world_position
	muzzle_marker.global_rotation = forward.angle()

	if muzzle_flash_timer <= 0.0:
		muzzle_flash.global_position = muzzle_world_position + forward * 2.0
		muzzle_flash.global_rotation = forward.angle()

func _get_forward_direction() -> Vector2:
	var forward: Vector2 = Vector2.UP
	if body_sprite != null:
		forward = Vector2.UP.rotated(body_sprite.rotation)
	if forward.length_squared() <= 0.0001:
		return Vector2.UP
	return forward.normalized()

func _update_interaction() -> void:
	interaction_prompt.visible = (not is_dead) and player_in_range != null
	if not interaction_prompt.visible:
		return

	if condition == NpcCondition.CRITICAL:
		interaction_prompt.text = help_prompt_text
	else:
		interaction_prompt.text = interaction_prompt_text

func _update_dialogue(delta: float) -> void:
	if dialogue_timer <= 0.0:
		return

	dialogue_timer = maxf(dialogue_timer - delta, 0.0)
	if dialogue_timer <= 0.0:
		dialogue_label.visible = false

func _speak_next_line() -> void:
	if dialogue_lines.is_empty():
		return

	if next_dialogue_index >= dialogue_lines.size():
		next_dialogue_index = 0

	var line: String = dialogue_lines[next_dialogue_index]
	next_dialogue_index += 1
	_say_line(line)

func _say_line(text: String, duration_seconds: float = -1.0) -> void:
	if text.is_empty():
		return

	dialogue_label.text = text
	dialogue_label.visible = true
	var min_duration: float = maxf(minimum_dialogue_seconds, 0.1)
	if duration_seconds <= 0.0:
		dialogue_timer = maxf(dialogue_display_seconds, min_duration)
	else:
		dialogue_timer = maxf(duration_seconds, min_duration)

func _pick_random_line(lines: PackedStringArray, fallback: String = "") -> String:
	if lines.is_empty():
		return fallback
	return String(lines[rng.randi_range(0, lines.size() - 1)])

func _pick_new_patrol_target() -> void:
	var safe_radius: float = maxf(patrol_radius_px, 40.0)
	var angle: float = rng.randf_range(0.0, TAU)
	var distance: float = rng.randf_range(42.0, safe_radius)
	patrol_target = home_position + Vector2.RIGHT.rotated(angle) * distance

func _set_behavior_state(new_state: int) -> void:
	var safe_state: int = clampi(new_state, NpcBehaviorState.CALM, NpcBehaviorState.CONFLICT)
	if behavior_state == safe_state:
		return

	behavior_state = safe_state
	tactical_commit_timer = 0.0
	if behavior_state == NpcBehaviorState.CALM:
		alert_timer = 0.0
		conflict_lost_timer = 0.0
		conflict_no_los_timer = 0.0
		_reset_covered_fire_state()
		hostile_target = null
		visible_hostile_target = null
		threat_is_visible = false
		threat_confidence = 0.0
		target_memory_timer = 0.0
		pressure_timer = 0.0
		cover_state = NpcCoverState.NONE
		_clear_cover_target()
	elif behavior_state == NpcBehaviorState.ALERT:
		alert_timer = maxf(alert_duration_seconds, 0.5)
		conflict_lost_timer = 0.0
		conflict_no_los_timer = 0.0
		_reset_covered_fire_state()
		cover_state = NpcCoverState.NONE
		_clear_cover_target()
	elif behavior_state == NpcBehaviorState.CONFLICT:
		conflict_lost_timer = maxf(conflict_lost_target_seconds, 0.2)
		conflict_no_los_timer = 0.0
		_reset_covered_fire_state()
		cover_state = NpcCoverState.NONE
		_clear_cover_target()
		cover_retry_timer = 0.0
		conflict_attack_timer = maxf(conflict_attack_timer, _roll_attack_start_delay_seconds())

func _reset_covered_fire_state() -> void:
	covered_fire_active = false
	covered_fire_hold_timer = 0.0
	covered_fire_los_timer = 0.0

func _update_cover_blacklist(delta: float) -> void:
	if cover_blacklist_timers.is_empty():
		return

	var keys_to_clear: Array = []
	for key in cover_blacklist_timers.keys():
		var remaining: float = float(cover_blacklist_timers.get(key, 0.0)) - delta
		if remaining <= 0.0:
			keys_to_clear.append(key)
		else:
			cover_blacklist_timers[key] = remaining

	for key in keys_to_clear:
		cover_blacklist_timers.erase(key)

func _mark_cover_node_unreachable(node_id: int) -> void:
	if node_id <= 0:
		return
	cover_blacklist_timers[node_id] = maxf(cover_blacklist_seconds, 0.5)

func _is_cover_blacklisted(node_id: int) -> bool:
	if node_id <= 0:
		return false
	return cover_blacklist_timers.has(node_id)

func _set_cover_target(node_id: int, target_position: Vector2) -> void:
	cover_target_node_id = node_id
	cover_target_position = target_position
	has_cover_target = true
	cover_stuck_timer = 0.0

func _abandon_current_cover(mark_unreachable: bool = true) -> void:
	if mark_unreachable and cover_target_node_id > 0:
		_mark_cover_node_unreachable(cover_target_node_id)
	_clear_cover_target()

func _update_cover_stuck_status(delta: float, previous_distance: float, current_distance: float) -> bool:
	if not has_cover_target:
		return false

	var progress_rate: float = (previous_distance - current_distance) / maxf(delta, 0.001)
	if progress_rate >= maxf(cover_min_progress_pxps, 0.1):
		cover_stuck_timer = 0.0
	else:
		cover_stuck_timer += delta

	return cover_stuck_timer >= maxf(cover_stuck_timeout_seconds, 0.2)

func _update_covered_fire_state(delta: float, has_line_of_sight: bool, hostile_distance: float, attack_radius: float) -> void:
	var can_enter_covered_fire: bool = cover_state != NpcCoverState.NONE \
		and has_line_of_sight \
		and hostile_distance <= attack_radius * maxf(covered_fire_max_distance_ratio, 0.4)

	if can_enter_covered_fire:
		covered_fire_active = true
		covered_fire_hold_timer = maxf(covered_fire_commit_seconds, 0.0)
		covered_fire_los_timer = 0.0
		return

	if not covered_fire_active:
		return

	covered_fire_hold_timer = maxf(covered_fire_hold_timer - delta, 0.0)
	if has_line_of_sight:
		covered_fire_los_timer = 0.0
	else:
		covered_fire_los_timer += delta

	var has_cover: bool = cover_state != NpcCoverState.NONE
	var keep_by_commit: bool = has_cover and covered_fire_hold_timer > 0.0
	var keep_by_los_grace: bool = has_cover and covered_fire_los_timer <= maxf(covered_fire_los_grace_seconds, 0.05)
	if keep_by_commit or keep_by_los_grace:
		return

	_reset_covered_fire_state()

func _update_timers_and_status(delta: float) -> void:
	_update_cover_blacklist(delta)
	conflict_attack_timer = maxf(conflict_attack_timer - delta, 0.0)
	if tactical_commit_timer > 0.0:
		tactical_commit_timer = maxf(tactical_commit_timer - delta, 0.0)
	target_memory_timer = maxf(target_memory_timer - delta, 0.0)
	pressure_timer = maxf(pressure_timer - delta, 0.0)
	conflict_lost_timer = maxf(conflict_lost_timer - delta, 0.0)
	alert_timer = maxf(alert_timer - delta, 0.0)

	condition_speed_multiplier = 1.0
	condition_turn_multiplier = 1.0
	if condition == NpcCondition.WOUNDED:
		condition_speed_multiplier = maxf(wounded_move_speed_multiplier, 0.1)
		condition_turn_multiplier = maxf(wounded_turn_penalty_multiplier, 1.0)
	elif condition == NpcCondition.CRITICAL:
		condition_speed_multiplier = maxf(critical_move_speed_multiplier, 0.05) if critical_can_crawl else 0.0
		condition_turn_multiplier = maxf(critical_turn_penalty_multiplier, 1.0)

func _update_perception_memory(delta: float) -> void:
	if is_dead:
		visible_hostile_target = null
		threat_is_visible = false
		threat_confidence = 0.0
		target_memory_timer = 0.0
		hostile_target = null
		conflict_no_los_timer = 0.0
		return

	if not _has_valid_hostile_target():
		hostile_target = null

	visible_hostile_target = _find_nearest_hostile_npc(conflict_detection_radius_px, true)
	threat_is_visible = visible_hostile_target != null
	if threat_is_visible:
		hostile_target = visible_hostile_target
		last_known_threat_position = visible_hostile_target.global_position
		target_memory_timer = TARGET_MEMORY_SECONDS
		threat_confidence = 1.0
		conflict_no_los_timer = 0.0
		conflict_lost_timer = maxf(conflict_lost_target_seconds, 0.2)
		return

	if _has_valid_hostile_target() and target_memory_timer > 0.0:
		threat_confidence = clampf(target_memory_timer / TARGET_MEMORY_SECONDS, 0.0, 1.0)
		if behavior_state == NpcBehaviorState.CONFLICT:
			conflict_no_los_timer += delta
		return

	visible_hostile_target = null
	threat_is_visible = false
	threat_confidence = 0.0
	hostile_target = null
	conflict_no_los_timer = 0.0

func _set_tactical_state(
	new_state: int,
	commit_min_seconds: float = 0.0,
	commit_max_seconds: float = 0.0,
	force: bool = false
) -> void:
	var safe_state: int = clampi(new_state, NpcTacticalState.PATROL, NpcTacticalState.RETREAT_SHORT)
	if tactical_state != safe_state or force:
		tactical_state = safe_state

	if commit_min_seconds < 0.0 or commit_max_seconds < 0.0:
		tactical_commit_timer = OPEN_TACTICAL_COMMIT
	elif force or tactical_state == safe_state:
		tactical_commit_timer = _roll_tactical_commit(commit_min_seconds, commit_max_seconds)

	covered_fire_active = tactical_state == NpcTacticalState.HOLD_AND_FIRE and cover_state != NpcCoverState.NONE

func _roll_tactical_commit(commit_min_seconds: float, commit_max_seconds: float) -> float:
	var safe_min: float = minf(commit_min_seconds, commit_max_seconds)
	var safe_max: float = maxf(commit_min_seconds, commit_max_seconds)
	if safe_max <= 0.0:
		return 0.0
	return rng.randf_range(maxf(safe_min, 0.0), safe_max)

func _has_reliable_threat() -> bool:
	return threat_is_visible or (_has_valid_hostile_target() and target_memory_timer > 0.0)

func _get_current_threat_position() -> Vector2:
	if threat_is_visible and visible_hostile_target != null and is_instance_valid(visible_hostile_target):
		return visible_hostile_target.global_position
	if _has_valid_hostile_target():
		return hostile_target.global_position
	return last_known_threat_position

func _get_safe_attack_range() -> float:
	return maxf(conflict_attack_range_px, 24.0)

func _get_stable_engagement_distance() -> float:
	return _get_safe_attack_range() * STABLE_ENGAGEMENT_MAX_RATIO

func _get_retreat_distance() -> float:
	return _get_safe_attack_range() * RETREAT_DISTANCE_RATIO

func _try_prepare_cover_target(enemy_position: Vector2) -> bool:
	if has_cover_target:
		return true
	if cover_retry_timer > 0.0:
		return false
	if _acquire_cover_target(enemy_position):
		return true
	cover_retry_timer = maxf(cover_retry_seconds, 0.1)
	return false

func _update_behavior_state() -> void:
	if is_dead:
		return

	if threat_is_visible and visible_hostile_target != null:
		hostile_target = visible_hostile_target
		last_known_threat_position = visible_hostile_target.global_position
		conflict_lost_timer = maxf(conflict_lost_target_seconds, 0.2)
		_set_behavior_state(NpcBehaviorState.CONFLICT)
		return

	if _has_valid_hostile_target() and target_memory_timer > 0.0:
		_set_behavior_state(NpcBehaviorState.ALERT)
		alert_timer = maxf(alert_timer, alert_duration_seconds * 0.5)
		return

	if behavior_state == NpcBehaviorState.CONFLICT:
		if conflict_lost_timer <= 0.0:
			_set_behavior_state(NpcBehaviorState.ALERT)
			alert_timer = maxf(alert_duration_seconds * 0.5, 1.0)
		return

	if behavior_state == NpcBehaviorState.ALERT:
		var arrived: bool = global_position.distance_to(last_known_threat_position) <= maxf(alert_arrival_distance_px, 8.0)
		if alert_timer <= 0.0 and arrived:
			_set_behavior_state(NpcBehaviorState.CALM)

func _update_tactical_state_if_needed() -> void:
	if is_dead:
		return

	if behavior_state == NpcBehaviorState.CALM:
		if patrol_idle_timer > 0.0:
			_set_tactical_state(NpcTacticalState.IDLE, 0.0, 0.0, true)
		else:
			_set_tactical_state(NpcTacticalState.PATROL, 0.0, 0.0, true)
		return

	if tactical_commit_timer > 0.0 or tactical_commit_timer < 0.0:
		return

	if behavior_state == NpcBehaviorState.ALERT:
		_decide_alert_tactic()
	elif behavior_state == NpcBehaviorState.CONFLICT:
		_decide_conflict_tactic()

func _decide_alert_tactic() -> void:
	var arrival_radius: float = maxf(alert_arrival_distance_px, 8.0)
	if global_position.distance_to(last_known_threat_position) > arrival_radius:
		_set_tactical_state(NpcTacticalState.INVESTIGATE, 0.8, 1.2, true)
		return
	_set_tactical_state(NpcTacticalState.HOLD_ALERT, 0.8, 1.4, true)

func _decide_conflict_tactic() -> void:
	if not _has_valid_hostile_target():
		_set_tactical_state(NpcTacticalState.HOLD_ALERT, 0.8, 1.4, true)
		return

	var enemy_position: Vector2 = hostile_target.global_position
	last_known_threat_position = enemy_position
	cover_state = _evaluate_cover_state_against(hostile_target)
	var hostile_distance: float = global_position.distance_to(enemy_position)
	var has_line_of_sight: bool = _has_line_of_sight_to_target(hostile_target)
	var has_cover_here: bool = cover_state != NpcCoverState.NONE
	var seek_cover_due_to_pressure: bool = pressure_timer > 0.0 and not has_cover_here and _should_seek_cover(enemy_position)
	var seek_cover_due_to_los: bool = conflict_no_los_timer >= maxf(force_los_reposition_seconds * 0.5, 0.25)

	if hostile_distance <= _get_retreat_distance():
		_set_tactical_state(NpcTacticalState.RETREAT_SHORT, 0.5, 0.9, true)
		return

	if seek_cover_due_to_pressure and _try_prepare_cover_target(enemy_position):
		_set_tactical_state(NpcTacticalState.SEEK_COVER, OPEN_TACTICAL_COMMIT, OPEN_TACTICAL_COMMIT, true)
		return

	if hostile_distance > _get_stable_engagement_distance():
		if has_cover_target:
			_clear_cover_target()
		_set_tactical_state(NpcTacticalState.ADVANCE, 0.6, 1.0, true)
		return

	if has_line_of_sight:
		_set_tactical_state(
			NpcTacticalState.HOLD_AND_FIRE,
			1.0 if has_cover_here else 0.7,
			1.8 if has_cover_here else 1.3,
			true
		)
		return

	if (seek_cover_due_to_los or pressure_timer > 0.0) and _should_seek_cover(enemy_position) and _try_prepare_cover_target(enemy_position):
		_set_tactical_state(NpcTacticalState.SEEK_COVER, OPEN_TACTICAL_COMMIT, OPEN_TACTICAL_COMMIT, true)
		return

	if seek_cover_due_to_los:
		_set_tactical_state(NpcTacticalState.REPOSITION_FOR_LOS, 0.4, 0.8, true)
		return

	_set_tactical_state(NpcTacticalState.HOLD_AND_FIRE, 0.8, 1.4, true)

func _execute_tactical_state(delta: float) -> void:
	if is_dead:
		velocity = Vector2.ZERO
		return

	if condition == NpcCondition.CRITICAL and not critical_can_crawl:
		var deceleration: float = deceleration_mps2 * pixels_per_meter
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
		move_and_slide()
		return

	if behavior_state == NpcBehaviorState.CALM and _has_valid_assist_target():
		_execute_assist_state(delta)
		return

	match tactical_state:
		NpcTacticalState.PATROL:
			_execute_patrol_state(delta)
		NpcTacticalState.IDLE:
			_execute_idle_state(delta)
		NpcTacticalState.INVESTIGATE:
			_execute_investigate_state(delta)
		NpcTacticalState.HOLD_ALERT:
			_execute_hold_alert_state(delta)
		NpcTacticalState.ADVANCE:
			_execute_advance_state(delta)
		NpcTacticalState.SEEK_COVER:
			_execute_seek_cover_state(delta)
		NpcTacticalState.REPOSITION_FOR_LOS:
			_execute_reposition_for_los_state(delta)
		NpcTacticalState.HOLD_AND_FIRE:
			_execute_hold_and_fire_state(delta)
		NpcTacticalState.RETREAT_SHORT:
			_execute_retreat_short_state(delta)

func _execute_patrol_state(delta: float) -> void:
	var to_target: Vector2 = patrol_target - global_position
	if to_target.length() <= patrol_stop_distance_px:
		patrol_idle_timer = rng.randf_range(
			minf(idle_time_min_seconds, idle_time_max_seconds),
			maxf(idle_time_min_seconds, idle_time_max_seconds)
		)
		_set_tactical_state(NpcTacticalState.IDLE, 0.0, 0.0, true)
		return

	var desired_velocity: Vector2 = to_target.normalized() * move_speed_mps * maxf(condition_speed_multiplier, 0.05) * pixels_per_meter
	var acceleration: float = acceleration_mps2 * pixels_per_meter
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)
	move_and_slide()

	if velocity.length_squared() > 6.0:
		var target_rotation: float = velocity.angle() + PI * 0.5
		var safe_reaction_time: float = maxf(turn_reaction_time * maxf(condition_turn_multiplier, 0.2), 0.001)
		var blend: float = 1.0 - exp(-delta / safe_reaction_time)
		body_sprite.rotation = lerp_angle(body_sprite.rotation, target_rotation, blend)

func _execute_idle_state(delta: float) -> void:
	patrol_idle_timer = maxf(patrol_idle_timer - delta, 0.0)
	var deceleration: float = deceleration_mps2 * pixels_per_meter
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	move_and_slide()
	if patrol_idle_timer <= 0.0:
		_pick_new_patrol_target()
		_set_tactical_state(NpcTacticalState.PATROL, 0.0, 0.0, true)

func _execute_investigate_state(delta: float) -> void:
	var arrival_radius: float = maxf(alert_arrival_distance_px, 8.0)
	if global_position.distance_to(last_known_threat_position) <= arrival_radius:
		_set_tactical_state(NpcTacticalState.HOLD_ALERT, 0.8, 1.4, true)
		return

	_move_toward_position(
		last_known_threat_position,
		delta,
		maxf(condition_speed_multiplier, 0.05) * maxf(alert_move_speed_multiplier, 0.2),
		maxf(condition_turn_multiplier, 0.2) * 1.08
	)

func _execute_hold_alert_state(delta: float) -> void:
	var deceleration: float = deceleration_mps2 * pixels_per_meter
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	move_and_slide()
	if global_position.distance_squared_to(last_known_threat_position) > 1.0:
		_rotate_toward_point(last_known_threat_position, delta, maxf(condition_turn_multiplier, 0.2) * 1.02)

func _execute_advance_state(delta: float) -> void:
	var threat_position: Vector2 = _get_current_threat_position()
	if _has_valid_hostile_target():
		var hostile_distance: float = global_position.distance_to(hostile_target.global_position)
		if threat_is_visible and hostile_distance <= _get_stable_engagement_distance() and _has_line_of_sight_to_target(hostile_target):
			cover_state = _evaluate_cover_state_against(hostile_target)
			_set_tactical_state(
				NpcTacticalState.HOLD_AND_FIRE,
				1.0 if cover_state != NpcCoverState.NONE else 0.7,
				1.8 if cover_state != NpcCoverState.NONE else 1.3,
				true
			)
			return

	_advance_toward_threat(
		threat_position,
		delta,
		maxf(condition_speed_multiplier, 0.05) * maxf(conflict_move_speed_multiplier, 0.2) * maxf(cautious_advance_speed_multiplier, 0.2),
		maxf(condition_turn_multiplier, 0.2) * 1.04
	)

func _execute_seek_cover_state(delta: float) -> void:
	if not _has_valid_hostile_target():
		_clear_cover_target()
		tactical_commit_timer = 0.0
		return

	var enemy_position: Vector2 = hostile_target.global_position
	if not has_cover_target and not _try_prepare_cover_target(enemy_position):
		_set_tactical_state(
			NpcTacticalState.REPOSITION_FOR_LOS if conflict_no_los_timer > 0.0 else NpcTacticalState.ADVANCE,
			0.4 if conflict_no_los_timer > 0.0 else 0.6,
			0.8 if conflict_no_los_timer > 0.0 else 1.0,
			true
		)
		return

	var arrival_radius: float = maxf(cover_arrival_distance_px, 8.0)
	var distance_before_move: float = global_position.distance_to(cover_target_position)
	if distance_before_move <= arrival_radius:
		_clear_cover_target()
		cover_state = _evaluate_cover_state_against(hostile_target)
		_set_tactical_state(
			NpcTacticalState.HOLD_AND_FIRE,
			1.0 if cover_state != NpcCoverState.NONE else 0.7,
			1.8 if cover_state != NpcCoverState.NONE else 1.3,
			true
		)
		return

	_move_toward_position(
		cover_target_position,
		delta,
		maxf(condition_speed_multiplier, 0.05) * maxf(conflict_move_speed_multiplier, 0.2),
		maxf(condition_turn_multiplier, 0.2) * 1.2
	)

	var distance_after_move: float = global_position.distance_to(cover_target_position)
	if _update_cover_stuck_status(delta, distance_before_move, distance_after_move):
		_abandon_current_cover(true)
		tactical_commit_timer = 0.0
		return

	if _has_line_of_sight_to_target(hostile_target) and global_position.distance_to(enemy_position) <= _get_stable_engagement_distance():
		_clear_cover_target()
		cover_state = _evaluate_cover_state_against(hostile_target)
		_set_tactical_state(
			NpcTacticalState.HOLD_AND_FIRE,
			1.0 if cover_state != NpcCoverState.NONE else 0.7,
			1.8 if cover_state != NpcCoverState.NONE else 1.3,
			true
		)

func _execute_reposition_for_los_state(delta: float) -> void:
	var threat_position: Vector2 = _get_current_threat_position()
	if _has_valid_hostile_target() and _has_line_of_sight_to_target(hostile_target):
		cover_state = _evaluate_cover_state_against(hostile_target)
		_set_tactical_state(
			NpcTacticalState.HOLD_AND_FIRE,
			1.0 if cover_state != NpcCoverState.NONE else 0.7,
			1.8 if cover_state != NpcCoverState.NONE else 1.3,
			true
		)
		return

	if not _reposition_for_line_of_sight(
		threat_position,
		delta,
		maxf(condition_speed_multiplier, 0.05) * maxf(conflict_move_speed_multiplier, 0.2),
		maxf(condition_turn_multiplier, 0.2) * 1.08
	):
		_advance_toward_threat(
			threat_position,
			delta,
			maxf(condition_speed_multiplier, 0.05) * maxf(conflict_move_speed_multiplier, 0.2) * 0.9,
			maxf(condition_turn_multiplier, 0.2)
		)

	if _has_valid_hostile_target() and _has_line_of_sight_to_target(hostile_target):
		cover_state = _evaluate_cover_state_against(hostile_target)
		_set_tactical_state(
			NpcTacticalState.HOLD_AND_FIRE,
			1.0 if cover_state != NpcCoverState.NONE else 0.7,
			1.8 if cover_state != NpcCoverState.NONE else 1.3,
			true
		)

func _execute_hold_and_fire_state(delta: float) -> void:
	var deceleration: float = deceleration_mps2 * pixels_per_meter
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	move_and_slide()

	if not _has_valid_hostile_target():
		if global_position.distance_squared_to(last_known_threat_position) > 1.0:
			_rotate_toward_point(last_known_threat_position, delta, maxf(condition_turn_multiplier, 0.2))
		tactical_commit_timer = 0.0
		covered_fire_active = false
		return

	var enemy_position: Vector2 = hostile_target.global_position
	cover_state = _evaluate_cover_state_against(hostile_target)
	covered_fire_active = cover_state != NpcCoverState.NONE
	_rotate_toward_point(enemy_position, delta, maxf(condition_turn_multiplier, 0.2) * 0.9)

	if not _has_line_of_sight_to_target(hostile_target):
		return

	_try_conflict_attack(
		delta,
		hostile_target,
		cover_state,
		HOLD_AND_FIRE_AIM_RELAX_MULTIPLIER,
		HOLD_AND_FIRE_ATTACK_INTERVAL_MULTIPLIER
	)

func _execute_retreat_short_state(delta: float) -> void:
	if not _has_valid_hostile_target():
		tactical_commit_timer = 0.0
		return

	var enemy_position: Vector2 = hostile_target.global_position
	_retreat_from_threat(
		enemy_position,
		delta,
		maxf(condition_speed_multiplier, 0.05) * maxf(conflict_move_speed_multiplier, 0.2),
		maxf(condition_turn_multiplier, 0.2) * 1.05
	)
	_rotate_toward_point(enemy_position, delta, maxf(condition_turn_multiplier, 0.2) * 0.9)

	if global_position.distance_to(enemy_position) < _get_retreat_distance() + 42.0:
		return

	cover_state = _evaluate_cover_state_against(hostile_target)
	if pressure_timer > 0.0 and cover_state == NpcCoverState.NONE and _should_seek_cover(enemy_position) and _try_prepare_cover_target(enemy_position):
		_set_tactical_state(NpcTacticalState.SEEK_COVER, OPEN_TACTICAL_COMMIT, OPEN_TACTICAL_COMMIT, true)
		return
	if _has_line_of_sight_to_target(hostile_target):
		_set_tactical_state(
			NpcTacticalState.HOLD_AND_FIRE,
			1.0 if cover_state != NpcCoverState.NONE else 0.7,
			1.8 if cover_state != NpcCoverState.NONE else 1.3,
			true
		)
		return
	tactical_commit_timer = 0.0

func _execute_assist_state(delta: float) -> void:
	_update_assist_movement(delta, condition_speed_multiplier, condition_turn_multiplier)

func _has_valid_hostile_target() -> bool:
	if hostile_target == null:
		return false
	if not is_instance_valid(hostile_target):
		hostile_target = null
		return false
	if hostile_target.is_dead:
		hostile_target = null
		return false
	if not _is_hostile_to(hostile_target):
		hostile_target = null
		return false
	return true

func _has_active_conflict_target() -> bool:
	if behavior_state != NpcBehaviorState.CONFLICT:
		return false
	if not _has_valid_hostile_target():
		return false
	last_known_threat_position = hostile_target.global_position
	return true

func _update_alert_movement(delta: float, speed_multiplier: float, turn_multiplier: float) -> void:
	_move_toward_position(
		last_known_threat_position,
		delta,
		speed_multiplier * maxf(alert_move_speed_multiplier, 0.2),
		turn_multiplier * 1.08
	)

func _update_conflict_movement(delta: float, speed_multiplier: float, turn_multiplier: float) -> void:
	if not _has_valid_hostile_target():
		return

	var enemy_position: Vector2 = hostile_target.global_position
	last_known_threat_position = enemy_position
	var attack_radius: float = maxf(conflict_attack_range_px, 24.0)
	var hostile_distance: float = global_position.distance_to(enemy_position)
	var desired_engagement_distance: float = attack_radius * clampf(engagement_distance_ratio, 0.45, 1.0)

	if hostile_distance > desired_engagement_distance:
		_reset_covered_fire_state()
		conflict_no_los_timer = 0.0
		if has_cover_target:
			_clear_cover_target()
		_advance_toward_threat(
			enemy_position,
			delta,
			speed_multiplier * maxf(conflict_move_speed_multiplier, 0.2) * maxf(cautious_advance_speed_multiplier, 0.2),
			turn_multiplier * 1.04
		)
		return

	if _should_seek_cover(enemy_position):
		_update_cover_state_against(hostile_target)
	else:
		cover_state = NpcCoverState.MEDIUM
		_clear_cover_target()

	if cover_state == NpcCoverState.NONE:
		if not has_cover_target and cover_retry_timer <= 0.0:
			if not _acquire_cover_target(enemy_position):
				cover_retry_timer = maxf(cover_retry_seconds, 0.1)

		if has_cover_target:
			var cover_arrival_radius: float = maxf(cover_arrival_distance_px, 8.0)
			var distance_before_move: float = global_position.distance_to(cover_target_position)
			if distance_before_move > cover_arrival_radius:
				_move_toward_position(
					cover_target_position,
					delta,
					speed_multiplier * maxf(conflict_move_speed_multiplier, 0.2),
					turn_multiplier * 1.2
				)
				var distance_after_move: float = global_position.distance_to(cover_target_position)
				if _update_cover_stuck_status(delta, distance_before_move, distance_after_move):
					_abandon_current_cover(true)
					if _acquire_cover_target(enemy_position):
						return
					cover_retry_timer = maxf(cover_retry_seconds * 0.6, 0.1)
				return

			if cover_retry_timer <= 0.0 and _acquire_cover_target(enemy_position):
				return
			_abandon_current_cover(true)
			cover_retry_timer = maxf(cover_retry_seconds, 0.1)

		if hostile_distance <= attack_radius * 1.05 and _has_line_of_sight_to_target(hostile_target):
			var short_deceleration: float = deceleration_mps2 * pixels_per_meter
			velocity = velocity.move_toward(Vector2.ZERO, short_deceleration * delta)
			move_and_slide()
			_rotate_toward_point(enemy_position, delta, turn_multiplier)
			_try_conflict_attack(delta, hostile_target, NpcCoverState.NONE)
			return

		_advance_toward_threat(
			enemy_position,
			delta,
			speed_multiplier * maxf(conflict_move_speed_multiplier, 0.2) * maxf(cautious_advance_speed_multiplier, 0.2),
			turn_multiplier * 1.12
		)
		return

	if cover_state == NpcCoverState.MEDIUM and has_cover_target:
		var support_arrival_radius: float = maxf(cover_arrival_distance_px, 8.0)
		if global_position.distance_to(cover_target_position) > support_arrival_radius:
			_move_toward_position(
				cover_target_position,
				delta,
				speed_multiplier * maxf(conflict_move_speed_multiplier, 0.2),
				turn_multiplier * 1.1
			)
			return

	var has_line_of_sight: bool = _has_line_of_sight_to_target(hostile_target)
	_update_covered_fire_state(delta, has_line_of_sight, hostile_distance, attack_radius)
	if covered_fire_active:
		conflict_no_los_timer = 0.0
		if not has_line_of_sight:
			_rotate_toward_point(enemy_position, delta, turn_multiplier * 0.95)
			return

		var hold_deceleration: float = deceleration_mps2 * pixels_per_meter
		velocity = velocity.move_toward(Vector2.ZERO, hold_deceleration * delta)
		move_and_slide()
		_rotate_toward_point(enemy_position, delta, turn_multiplier * 0.9)
		_try_conflict_attack(delta, hostile_target, cover_state)
		return

	if has_line_of_sight:
		conflict_no_los_timer = 0.0
	elif require_line_of_sight_to_attack:
		conflict_no_los_timer += delta
		var forced_reposition_seconds: float = maxf(force_los_reposition_seconds, 0.2)
		if conflict_no_los_timer >= forced_reposition_seconds:
			_clear_cover_target()
			cover_state = NpcCoverState.MEDIUM
			_advance_toward_threat(
				enemy_position,
				delta,
				speed_multiplier * maxf(conflict_move_speed_multiplier, 0.2),
				turn_multiplier * 1.15
			)
			return

		if _reposition_for_line_of_sight(
			enemy_position,
			delta,
			speed_multiplier * maxf(conflict_move_speed_multiplier, 0.2),
			turn_multiplier * 1.08
		):
			return

		_advance_toward_threat(
			enemy_position,
			delta,
			speed_multiplier * maxf(conflict_move_speed_multiplier, 0.2) * maxf(cautious_advance_speed_multiplier, 0.2),
			turn_multiplier
		)
		return

	var deceleration: float = deceleration_mps2 * pixels_per_meter
	velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
	move_and_slide()
	_rotate_toward_point(enemy_position, delta, turn_multiplier * 0.9)
	_try_conflict_attack(delta, hostile_target, cover_state)

func _retreat_from_threat(threat_position: Vector2, delta: float, speed_multiplier: float, turn_multiplier: float) -> void:
	var away_direction: Vector2 = global_position - threat_position
	if away_direction.length_squared() <= 0.0001:
		away_direction = Vector2.RIGHT.rotated(rng.randf_range(0.0, TAU))
	else:
		away_direction = away_direction.normalized()

	var retreat_target: Vector2 = global_position + away_direction * 120.0
	_move_toward_position(retreat_target, delta, speed_multiplier, turn_multiplier)

func _advance_toward_threat(threat_position: Vector2, delta: float, speed_multiplier: float, turn_multiplier: float) -> void:
	var to_threat: Vector2 = threat_position - global_position
	if to_threat.length_squared() <= 0.0001:
		return

	var forward: Vector2 = to_threat.normalized()
	var side: Vector2 = forward.orthogonal().normalized()
	var approach_distance: float = minf(110.0, to_threat.length())
	var lateral_offset: float = minf(maxf(cover_peek_distance_px, 12.0), to_threat.length() * 0.2)
	var side_sign: float = -1.0 if int(get_instance_id()) % 2 == 0 else 1.0
	var advance_target: Vector2 = global_position + forward * approach_distance + side * lateral_offset * side_sign
	_move_toward_position(advance_target, delta, speed_multiplier, turn_multiplier)

func _try_conflict_attack(
	delta: float,
	target: FriendlyNpc,
	active_cover_state: int,
	aim_tolerance_multiplier: float = 1.0,
	attack_interval_multiplier: float = 1.0
) -> void:
	if not conflict_can_attack:
		return
	if target == null:
		return
	if not is_instance_valid(target):
		return
	if target.is_dead:
		return
	if not _is_hostile_to(target):
		return
	var safe_attack_range: float = maxf(conflict_attack_range_px, 24.0)
	if global_position.distance_to(target.global_position) > safe_attack_range * 1.08:
		return
	if require_line_of_sight_to_attack and not _has_line_of_sight_to_target(target):
		return
	if not _is_target_within_aim(target, aim_tolerance_multiplier):
		return

	if conflict_attack_timer > 0.0:
		return

	var safe_interval_multiplier: float = maxf(attack_interval_multiplier, 0.05)
	conflict_attack_timer = maxf(_roll_attack_interval_for_cover(active_cover_state) * safe_interval_multiplier, 0.08)
	_fire_conflict_shot(target)

func _get_attack_interval_for_cover(active_cover_state: int) -> float:
	var base_interval: float = maxf(conflict_attack_interval_seconds, 0.1)
	if active_cover_state == NpcCoverState.HIGH:
		return base_interval * maxf(cover_high_attack_interval_multiplier, 0.1)
	if active_cover_state == NpcCoverState.MEDIUM:
		return base_interval * maxf(cover_medium_attack_interval_multiplier, 0.1)
	return base_interval * 1.5

func _roll_attack_interval_for_cover(active_cover_state: int) -> float:
	var base_interval: float = _get_attack_interval_for_cover(active_cover_state)
	var jitter_ratio: float = clampf(conflict_attack_interval_jitter_ratio, 0.0, 0.95)
	if jitter_ratio <= 0.0:
		return base_interval

	var interval_multiplier: float = rng.randf_range(1.0 - jitter_ratio, 1.0 + jitter_ratio)
	return maxf(base_interval * interval_multiplier, 0.08)

func _roll_attack_start_delay_seconds() -> float:
	var safe_min: float = maxf(minf(conflict_attack_start_delay_min_seconds, conflict_attack_start_delay_max_seconds), 0.0)
	var safe_max: float = maxf(conflict_attack_start_delay_min_seconds, conflict_attack_start_delay_max_seconds)
	if safe_max <= 0.0:
		return 0.0
	return rng.randf_range(safe_min, safe_max)

func _get_spread_radians_by_skill() -> float:
	var clamped_skill: float = clampf(aim_skill, 0.0, 1.0)
	var low_multiplier: float = maxf(low_aim_spread_multiplier, 0.05)
	var high_multiplier: float = maxf(high_aim_spread_multiplier, 0.05)
	var spread_multiplier: float = lerpf(low_multiplier, high_multiplier, clamped_skill)
	var spread_degrees: float = maxf(shot_spread_degrees * spread_multiplier, 0.0)
	return deg_to_rad(spread_degrees)

func _fire_conflict_shot(target: FriendlyNpc) -> void:
	if target == null or not is_instance_valid(target):
		return

	_update_weapon_mount()

	var spawn_position: Vector2 = global_position + _get_forward_direction() * maxf(muzzle_distance_px, 0.0)
	if muzzle_marker != null:
		spawn_position = muzzle_marker.global_position

	var shot_direction: Vector2 = (target.global_position - spawn_position).normalized()
	if shot_direction.length_squared() <= 0.0001:
		shot_direction = _get_forward_direction()

	var spread_radians: float = _get_spread_radians_by_skill()
	shot_direction = shot_direction.rotated(rng.randf_range(-spread_radians, spread_radians)).normalized()

	var fired_projectile: bool = false
	if bullet_scene != null:
		var bullet_node: Node = bullet_scene.instantiate()
		var bullet: BulletProjectile = bullet_node as BulletProjectile
		if bullet != null:
			var scene_root: Node = get_tree().current_scene
			if scene_root == null:
				scene_root = get_tree().root
			scene_root.add_child(bullet)
			bullet.setup(spawn_position, shot_direction, self)
			fired_projectile = true

	if not fired_projectile:
		var fallback_hit_position: Vector2 = target.global_position + Vector2(
			rng.randf_range(-8.0, 8.0),
			rng.randf_range(-8.0, 8.0)
		)
		target.apply_bullet_impact(fallback_hit_position, shot_direction, self)

	_trigger_muzzle_flash(shot_direction)
	_play_gunshot_sound()

func _trigger_muzzle_flash(shot_direction: Vector2) -> void:
	if muzzle_flash == null:
		return

	var safe_direction: Vector2 = shot_direction.normalized()
	if safe_direction.length_squared() <= 0.0001:
		safe_direction = _get_forward_direction()

	var muzzle_world_position: Vector2 = global_position + _get_forward_direction() * maxf(muzzle_distance_px, 0.0)
	if muzzle_marker != null:
		muzzle_world_position = muzzle_marker.global_position

	muzzle_flash_timer = maxf(muzzle_flash_duration_seconds, 0.01)
	muzzle_flash.visible = true
	muzzle_flash.global_position = muzzle_world_position + safe_direction * 2.0
	muzzle_flash.global_rotation = safe_direction.angle()
	var scale_jitter: float = rng.randf_range(0.82, 1.22)
	muzzle_flash.scale = Vector2(scale_jitter, scale_jitter)

func _update_muzzle_flash(delta: float) -> void:
	if muzzle_flash == null:
		return
	if muzzle_flash_timer <= 0.0:
		muzzle_flash.visible = false
		return

	muzzle_flash_timer = maxf(muzzle_flash_timer - delta, 0.0)
	if muzzle_flash_timer <= 0.0:
		muzzle_flash.visible = false

func _play_gunshot_sound() -> void:
	if gunshot_player == null:
		return
	if gunshot_player.stream == null:
		return

	var pitch_min: float = minf(gunshot_pitch_min, gunshot_pitch_max)
	var pitch_max: float = maxf(gunshot_pitch_min, gunshot_pitch_max)
	gunshot_player.pitch_scale = rng.randf_range(pitch_min, pitch_max)
	gunshot_player.play()

func _has_line_of_sight_to_target(target: FriendlyNpc) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if target.is_dead:
		return false

	var from_point: Vector2 = global_position
	var to_point: Vector2 = target.global_position
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from_point, to_point)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid()]

	var result: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return false

	var collider: Object = result.get("collider")
	return collider == target

func _is_target_within_aim(target: FriendlyNpc, tolerance_multiplier: float = 1.0) -> bool:
	if target == null or not is_instance_valid(target):
		return false

	var to_target: Vector2 = target.global_position - global_position
	if to_target.length_squared() <= 0.5:
		return true

	var target_dir: Vector2 = to_target.normalized()
	var forward: Vector2 = Vector2.UP.rotated(body_sprite.rotation)
	if forward.length_squared() <= 0.0001:
		forward = target_dir

	var safe_tolerance_degrees: float = clampf(
		attack_aim_tolerance_degrees * maxf(tolerance_multiplier, 0.1),
		1.0,
		179.0
	)
	var aim_cos: float = cos(deg_to_rad(safe_tolerance_degrees))
	return forward.dot(target_dir) >= aim_cos

func _move_toward_position(target_position: Vector2, delta: float, speed_multiplier: float, turn_multiplier: float) -> void:
	var acceleration: float = acceleration_mps2 * pixels_per_meter
	var to_target: Vector2 = target_position - global_position
	if to_target.length_squared() <= 0.5:
		return

	var base_direction: Vector2 = to_target.normalized()
	var steering_direction: Vector2 = _compute_navigation_direction(base_direction, target_position)
	var desired_velocity: Vector2 = steering_direction * move_speed_mps * maxf(speed_multiplier, 0.05) * pixels_per_meter
	var frame_start_position: Vector2 = global_position
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)
	move_and_slide()

	if global_position.distance_squared_to(frame_start_position) <= 0.36 and get_slide_collision_count() > 0:
		var collision: KinematicCollision2D = get_slide_collision(0)
		if collision != null:
			var tangent: Vector2 = collision.get_normal().orthogonal().normalized()
			if tangent.length_squared() > 0.0001:
				if tangent.dot(steering_direction) < 0.0:
					tangent *= -1.0
				var recover_speed: float = move_speed_mps * maxf(speed_multiplier, 0.05) * pixels_per_meter * 0.66
				velocity = tangent * recover_speed
				move_and_slide()

	if velocity.length_squared() > 6.0:
		var target_rotation: float = velocity.angle() + PI * 0.5
		var safe_reaction_time: float = maxf(turn_reaction_time * maxf(turn_multiplier, 0.2), 0.001)
		var blend: float = 1.0 - exp(-delta / safe_reaction_time)
		body_sprite.rotation = lerp_angle(body_sprite.rotation, target_rotation, blend)

func _compute_navigation_direction(base_direction: Vector2, target_position: Vector2) -> Vector2:
	if base_direction.length_squared() <= 0.0001:
		return Vector2.RIGHT

	var max_probe_distance: float = maxf(navigation_probe_distance_px, 20.0)
	var probe_distance: float = clampf(global_position.distance_to(target_position), 20.0, max_probe_distance)
	var base_clearance: float = _measure_static_clearance(base_direction, probe_distance)
	if base_clearance >= probe_distance * 0.96:
		return base_direction

	var step_angle: float = deg_to_rad(maxf(navigation_probe_step_degrees, 4.0))
	var step_total: int = maxi(navigation_probe_steps, 1)
	var best_direction: Vector2 = base_direction
	var best_score: float = -INF

	for step in range(1, step_total + 1):
		var angle_offset: float = step_angle * float(step)
		for sign in [-1.0, 1.0]:
			var candidate: Vector2 = base_direction.rotated(angle_offset * sign).normalized()
			var clearance: float = _measure_static_clearance(candidate, probe_distance)
			var alignment: float = clampf(candidate.dot(base_direction), -1.0, 1.0)
			var clearance_ratio: float = clearance / probe_distance
			var score: float = alignment * 0.65 + clearance_ratio * 1.35
			if clearance < probe_distance * 0.3:
				score -= 1.2
			if score > best_score:
				best_score = score
				best_direction = candidate

	if best_score <= -0.5:
		var side: Vector2 = Vector2(-base_direction.y, base_direction.x).normalized()
		var left_clearance: float = _measure_static_clearance(side, probe_distance)
		var right_clearance: float = _measure_static_clearance(-side, probe_distance)
		best_direction = side if left_clearance >= right_clearance else -side

	return best_direction

func _measure_static_clearance(direction: Vector2, max_distance: float) -> float:
	var safe_direction: Vector2 = direction.normalized()
	if safe_direction.length_squared() <= 0.0001:
		return 0.0

	var safe_max_distance: float = maxf(max_distance, 1.0)
	var from_point: Vector2 = global_position
	var to_point: Vector2 = from_point + safe_direction * safe_max_distance
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from_point, to_point)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid()]

	var result: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return safe_max_distance

	var collider: Object = result.get("collider")
	if not (collider is StaticBody2D):
		return safe_max_distance

	var hit_point: Vector2 = result.get("position", to_point)
	return from_point.distance_to(hit_point)

func _rotate_toward_point(target_point: Vector2, delta: float, turn_multiplier: float) -> void:
	var to_target: Vector2 = target_point - global_position
	if to_target.length_squared() <= 0.5:
		return

	var target_rotation: float = to_target.angle() + PI * 0.5
	var safe_reaction_time: float = maxf(turn_reaction_time * maxf(turn_multiplier, 0.2), 0.001)
	var blend: float = 1.0 - exp(-delta / safe_reaction_time)
	body_sprite.rotation = lerp_angle(body_sprite.rotation, target_rotation, blend)

func _should_seek_cover(_enemy_position: Vector2) -> bool:
	if condition == NpcCondition.CRITICAL and not critical_can_crawl:
		return false
	return true

func _update_cover_state_against(enemy: FriendlyNpc) -> void:
	cover_state = _evaluate_cover_state_against(enemy)

func _evaluate_cover_state_against(enemy: FriendlyNpc) -> int:
	if enemy == null or not is_instance_valid(enemy):
		return NpcCoverState.NONE

	var to_self: Vector2 = global_position - enemy.global_position
	if to_self.length_squared() <= 0.25:
		return NpcCoverState.NONE

	var sample_radius: float = maxf(cover_sample_radius_px, 6.0)
	var toward_self: Vector2 = to_self.normalized()
	var side: Vector2 = toward_self.orthogonal().normalized()
	var sample_offsets: Array[Vector2] = [
		Vector2.ZERO,
		side * sample_radius,
		-side * sample_radius,
		toward_self * (sample_radius * 0.7),
		(toward_self + side).normalized() * (sample_radius * 0.8),
		(toward_self - side).normalized() * (sample_radius * 0.8)
	]

	var blocked_samples: int = 0
	var total_samples: int = sample_offsets.size()
	for offset in sample_offsets:
		if _is_cover_sample_blocked(enemy, global_position + offset):
			blocked_samples += 1

	var blocked_ratio: float = float(blocked_samples) / float(maxi(total_samples, 1))
	var high_threshold: float = clampf(cover_high_block_ratio, 0.1, 1.0)
	var medium_threshold: float = clampf(cover_medium_block_ratio, 0.01, high_threshold - 0.01)
	if blocked_ratio >= high_threshold:
		return NpcCoverState.HIGH
	if blocked_ratio >= medium_threshold:
		return NpcCoverState.MEDIUM
	return NpcCoverState.NONE

func _is_cover_sample_blocked(enemy: FriendlyNpc, sample_point: Vector2) -> bool:
	if enemy == null or not is_instance_valid(enemy):
		return false

	var to_sample: Vector2 = sample_point - enemy.global_position
	if to_sample.length_squared() <= 0.25:
		return false

	var from_point: Vector2 = enemy.global_position + to_sample.normalized() * 8.0
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from_point, sample_point)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid(), enemy.get_rid()]

	var result: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return false

	var collider: Object = result.get("collider")
	return collider is StaticBody2D

func _reposition_for_line_of_sight(enemy_position: Vector2, delta: float, speed_multiplier: float, turn_multiplier: float) -> bool:
	var to_enemy: Vector2 = enemy_position - global_position
	if to_enemy.length_squared() <= 0.25:
		return false

	var side: Vector2 = to_enemy.normalized().orthogonal().normalized()
	var peek_distance: float = clampf(to_enemy.length() * 0.22, maxf(cover_peek_distance_px, 12.0), 180.0)
	var left_peek: Vector2 = global_position + side * peek_distance
	var right_peek: Vector2 = global_position - side * peek_distance

	var left_score: float = _line_of_sight_fraction(left_peek, enemy_position)
	var right_score: float = _line_of_sight_fraction(right_peek, enemy_position)
	var best_score: float = maxf(left_score, right_score)
	if best_score < 0.45:
		return false

	var chosen_peek: Vector2 = left_peek if left_score >= right_score else right_peek
	_move_toward_position(chosen_peek, delta, speed_multiplier * 0.9, turn_multiplier)
	return true

func _line_of_sight_fraction(from_point: Vector2, to_point: Vector2) -> float:
	var to_target: Vector2 = to_point - from_point
	var total_distance: float = maxf(to_target.length(), 0.001)
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		from_point + to_target.normalized() * 2.0,
		to_point
	)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid()]

	if hostile_target != null and is_instance_valid(hostile_target):
		query.exclude.append(hostile_target.get_rid())

	var result: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return 1.0

	var hit_point: Vector2 = result.get("position", to_point)
	return clampf(from_point.distance_to(hit_point) / total_distance, 0.0, 1.0)

func _estimate_cover_block_ratio_from_enemy(enemy_position: Vector2, cover_position: Vector2) -> float:
	var to_cover: Vector2 = cover_position - enemy_position
	if to_cover.length_squared() <= 0.25:
		return 0.0

	var sample_radius: float = maxf(cover_sample_radius_px, 6.0)
	var toward_cover: Vector2 = to_cover.normalized()
	var side: Vector2 = toward_cover.orthogonal().normalized()
	var sample_points: Array[Vector2] = [
		cover_position,
		cover_position + side * sample_radius,
		cover_position - side * sample_radius,
		cover_position + toward_cover * (sample_radius * 0.5),
		cover_position + (toward_cover + side).normalized() * (sample_radius * 0.7),
		cover_position + (toward_cover - side).normalized() * (sample_radius * 0.7)
	]

	var blocked: int = 0
	for point in sample_points:
		if _is_cover_line_blocked_from_enemy(enemy_position, point):
			blocked += 1

	return float(blocked) / float(maxi(sample_points.size(), 1))

func _is_cover_line_blocked_from_enemy(enemy_position: Vector2, sample_point: Vector2) -> bool:
	var to_sample: Vector2 = sample_point - enemy_position
	if to_sample.length_squared() <= 0.25:
		return false

	var from_point: Vector2 = enemy_position + to_sample.normalized() * 8.0
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from_point, sample_point)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid()]
	if hostile_target != null and is_instance_valid(hostile_target):
		query.exclude.append(hostile_target.get_rid())

	var result: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return false

	var collider: Object = result.get("collider")
	return collider is StaticBody2D

func _is_barrel_cover_node(node: Node) -> bool:
	if node == null:
		return false
	if String(node.name).to_lower().contains("barrel"):
		return true

	var world_prop: WorldProp = node as WorldProp
	if world_prop == null:
		return false
	return String(world_prop.prop_name).to_lower().contains("barrel")

func _acquire_cover_target(enemy_position: Vector2) -> bool:
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root

	var props_node: Node = scene_root.get_node_or_null("Props")
	if props_node == null:
		return false

	var search_radius_sq: float = pow(maxf(cover_search_radius_px, 64.0), 2.0)
	var current_enemy_distance: float = global_position.distance_to(enemy_position)
	var minimum_gain: float = maxf(cover_min_enemy_gain_px, 0.0)
	var desired_engagement_distance: float = maxf(
		conflict_attack_range_px * clampf(engagement_distance_ratio, 0.45, 1.0),
		32.0
	)
	var found: bool = false
	var best_score: float = -INF
	var best_position: Vector2 = Vector2.ZERO
	var best_cover_node_id: int = 0

	for child in props_node.get_children():
		var cover_node: StaticBody2D = child as StaticBody2D
		if cover_node == null:
			continue
		var node_id: int = cover_node.get_instance_id()
		if _is_cover_blacklisted(node_id):
			continue

		var self_distance_sq: float = global_position.distance_squared_to(cover_node.global_position)
		if self_distance_sq > search_radius_sq:
			continue

		var enemy_distance: float = enemy_position.distance_to(cover_node.global_position)
		var gain: float = enemy_distance - current_enemy_distance
		if current_enemy_distance <= desired_engagement_distance:
			if gain < minimum_gain:
				continue
		elif gain > minimum_gain:
			continue

		var cover_block_ratio: float = _estimate_cover_block_ratio_from_enemy(enemy_position, cover_node.global_position)
		if cover_block_ratio < maxf(cover_medium_block_ratio * 0.6, 0.08):
			continue

		var engagement_error: float = abs(enemy_distance - desired_engagement_distance)
		var score: float = -engagement_error * 0.42 - sqrt(self_distance_sq) * 0.14 + cover_block_ratio * 62.0
		if current_enemy_distance <= desired_engagement_distance:
			score += gain * 0.35
		else:
			score += (-gain) * 0.35
		if _is_barrel_cover_node(cover_node):
			score += maxf(barrel_cover_score_bonus, 0.0)
		if score <= best_score:
			continue

		best_score = score
		var away_direction: Vector2 = (cover_node.global_position - enemy_position).normalized()
		if away_direction.length_squared() <= 0.0001:
			away_direction = Vector2.RIGHT.rotated(rng.randf_range(0.0, TAU))
		best_position = cover_node.global_position + away_direction * 18.0
		best_cover_node_id = node_id
		found = true

	if not found:
		return false

	_set_cover_target(best_cover_node_id, best_position)
	return true

func _clear_cover_target() -> void:
	has_cover_target = false
	cover_target_position = Vector2.ZERO
	cover_target_node_id = 0
	cover_stuck_timer = 0.0

func _is_same_faction_with(other: FriendlyNpc) -> bool:
	if other == null:
		return false
	var relation: int = FactionDiplomacy.get_relation(faction_id, other.faction_id)
	return FactionDiplomacy.can_support(relation)

func _is_hostile_to(other: FriendlyNpc) -> bool:
	if other == null:
		return false
	var relation: int = FactionDiplomacy.get_relation(faction_id, other.faction_id)
	return FactionDiplomacy.is_hostile(relation)

func _can_assist_allies() -> bool:
	if not can_help_allies:
		return false
	if is_dead:
		return false
	if behavior_state != NpcBehaviorState.CALM:
		return false
	if tactical_state != NpcTacticalState.PATROL and tactical_state != NpcTacticalState.IDLE:
		return false
	return condition != NpcCondition.CRITICAL and condition != NpcCondition.DEAD

func _can_receive_help_from_faction(helper_faction: StringName) -> bool:
	if is_dead:
		return false
	if condition != NpcCondition.CRITICAL:
		return false
	var relation: int = FactionDiplomacy.get_relation(helper_faction, faction_id)
	return FactionDiplomacy.can_support(relation)

func needs_ally_help() -> bool:
	return _can_receive_help_from_faction(faction_id)

func receive_ally_help(helper: FriendlyNpc) -> bool:
	if helper == null:
		return false
	if not _can_receive_help_from_faction(helper.faction_id):
		return false

	_recover_from_critical(_pick_random_line(ally_target_thanks_lines, "Me ayudo un aliado."))
	return true

func _update_ally_support(delta: float) -> void:
	if not _can_assist_allies():
		assist_target = null
		ally_scan_timer = 0.0
		return

	if _has_valid_assist_target():
		return

	ally_scan_timer = maxf(ally_scan_timer - delta, 0.0)
	if ally_scan_timer > 0.0:
		return

	ally_scan_timer = maxf(ally_scan_interval_seconds, 0.05)
	var target_to_help: FriendlyNpc = _find_nearest_ally_to_help()
	if target_to_help == null:
		return

	assist_target = target_to_help
	_on_assist_target_acquired(target_to_help)

func _on_assist_target_acquired(target_to_help: FriendlyNpc) -> void:
	if target_to_help == null:
		return

	var helper_line: String = _pick_random_line(ally_rescuer_start_lines, "Aguanta, ya voy.")
	_say_line(helper_line, minf(dialogue_display_seconds, 1.9))

	var target_line: String = target_to_help._pick_random_line(
		target_to_help.ally_target_wait_lines,
		"Dale, apurate."
	)
	target_to_help._say_line(target_line, minf(target_to_help.dialogue_display_seconds, 1.7))

func _update_hostile_awareness(delta: float) -> void:
	if is_dead:
		return
	if condition == NpcCondition.CRITICAL:
		return

	hostile_notice_timer = maxf(hostile_notice_timer - delta, 0.0)
	if hostile_notice_timer > 0.0:
		return

	if visible_hostile_target == null:
		return

	hostile_notice_timer = maxf(hostile_notice_interval_seconds, 0.8)
	_say_line(_pick_random_line(hostile_notice_lines, "Enemigo a la vista."), minf(dialogue_display_seconds, 2.2))

func _find_nearest_hostile_npc(detection_radius_px: float = -1.0, require_line_of_sight: bool = false) -> FriendlyNpc:
	var nearest_visible: FriendlyNpc
	var best_visible_score: float = INF
	var nearest_hidden: FriendlyNpc
	var best_hidden_score: float = INF
	var safe_radius: float = hostile_detection_radius_px
	if detection_radius_px > 0.0:
		safe_radius = detection_radius_px
	var detection_radius_sq: float = pow(maxf(safe_radius, 64.0), 2.0)

	for node in get_tree().get_nodes_in_group("friendly_npc"):
		var npc: FriendlyNpc = node as FriendlyNpc
		if npc == null or npc == self:
			continue
		if npc.is_dead:
			continue
		if not _is_hostile_to(npc):
			continue

		var distance_sq: float = global_position.distance_squared_to(npc.global_position)
		if distance_sq > detection_radius_sq:
			continue
		var has_line_of_sight: bool = _has_line_of_sight_to_target(npc)
		if require_line_of_sight and not has_line_of_sight:
			continue

		var score: float = distance_sq
		if npc == hostile_target:
			score *= 0.78

		if has_line_of_sight:
			score *= 0.9
			if score < best_visible_score:
				best_visible_score = score
				nearest_visible = npc
		elif score < best_hidden_score:
			best_hidden_score = score
			nearest_hidden = npc

	if nearest_visible != null:
		return nearest_visible
	return nearest_hidden

func _find_nearest_ally_to_help() -> FriendlyNpc:
	var nearest: FriendlyNpc
	var best_distance_sq: float = INF
	var detection_radius_sq: float = pow(maxf(ally_help_detection_radius_px, 32.0), 2.0)

	for node in get_tree().get_nodes_in_group("friendly_npc"):
		var ally: FriendlyNpc = node as FriendlyNpc
		if ally == null or ally == self:
			continue
		if not _is_same_faction_with(ally):
			continue
		if not ally._can_receive_help_from_faction(faction_id):
			continue

		var distance_sq: float = global_position.distance_squared_to(ally.global_position)
		if distance_sq > detection_radius_sq:
			continue
		if distance_sq < best_distance_sq:
			best_distance_sq = distance_sq
			nearest = ally

	return nearest

func _has_valid_assist_target() -> bool:
	if assist_target == null:
		return false
	if not is_instance_valid(assist_target):
		assist_target = null
		return false
	if assist_target == self:
		assist_target = null
		return false
	if not _is_same_faction_with(assist_target):
		assist_target = null
		return false
	if not assist_target._can_receive_help_from_faction(faction_id):
		assist_target = null
		return false

	var leash_radius_sq: float = pow(maxf(ally_help_detection_radius_px * 1.4, 64.0), 2.0)
	if global_position.distance_squared_to(assist_target.global_position) > leash_radius_sq:
		assist_target = null
		return false
	return true

func _update_assist_movement(delta: float, speed_multiplier: float, turn_multiplier: float) -> void:
	if not _has_valid_assist_target():
		return

	var acceleration: float = acceleration_mps2 * pixels_per_meter
	var deceleration: float = deceleration_mps2 * pixels_per_meter
	var to_target: Vector2 = assist_target.global_position - global_position

	if to_target.length() <= maxf(ally_help_range_px, 12.0):
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)
		move_and_slide()
		if assist_target.receive_ally_help(self):
			_say_line(_pick_random_line(ally_helper_success_lines, "Listo, ya estas mejor."), minf(dialogue_display_seconds, 1.8))
			assist_target = null
			ally_scan_timer = maxf(ally_scan_interval_seconds, 0.05)
			patrol_idle_timer = rng.randf_range(0.25, 0.6)
		return

	var assist_speed_pxps: float = move_speed_mps * maxf(speed_multiplier, 0.05)
	assist_speed_pxps *= maxf(ally_help_speed_multiplier, 0.3) * pixels_per_meter
	var desired_velocity: Vector2 = to_target.normalized() * assist_speed_pxps
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)
	move_and_slide()

	if velocity.length_squared() > 6.0:
		var target_rotation: float = velocity.angle() + PI * 0.5
		var safe_reaction_time: float = maxf(turn_reaction_time * turn_multiplier, 0.001)
		var blend: float = 1.0 - exp(-delta / safe_reaction_time)
		body_sprite.rotation = lerp_angle(body_sprite.rotation, target_rotation, blend)

func _on_interaction_body_entered(body: Node) -> void:
	if is_dead:
		return
	if body is PlayerController:
		player_in_range = body as PlayerController

func _on_interaction_body_exited(body: Node) -> void:
	if body == player_in_range:
		player_in_range = null
		interaction_prompt.visible = false

func apply_bullet_impact(hit_position: Vector2, shot_direction: Vector2, attacker: Node = null) -> void:
	if is_dead:
		return

	var safe_direction: Vector2 = shot_direction.normalized()
	if safe_direction.length_squared() <= 0.0001:
		safe_direction = Vector2.RIGHT

	_register_incoming_attack(attacker, hit_position - safe_direction * 120.0)
	_apply_bullet_damage()
	_spawn_floor_stain(hit_position, safe_direction)
	_spawn_blood_particles(hit_position, safe_direction)
	_spray_forward_stain(hit_position, safe_direction)

func _register_incoming_attack(attacker: Node, fallback_threat_position: Vector2) -> void:
	pressure_timer = INCOMING_FIRE_PRESSURE_SECONDS
	tactical_commit_timer = 0.0

	var attacker_npc: FriendlyNpc = attacker as FriendlyNpc
	if attacker_npc != null \
		and attacker_npc != self \
		and is_instance_valid(attacker_npc) \
		and not attacker_npc.is_dead \
		and _is_hostile_to(attacker_npc):
		hostile_target = attacker_npc
		visible_hostile_target = attacker_npc if _has_line_of_sight_to_target(attacker_npc) else null
		threat_is_visible = visible_hostile_target != null
		last_known_threat_position = attacker_npc.global_position
		target_memory_timer = TARGET_MEMORY_SECONDS
		threat_confidence = 1.0
		conflict_lost_timer = maxf(conflict_lost_target_seconds, 0.2)
		_set_behavior_state(NpcBehaviorState.CONFLICT)
		return

	last_known_threat_position = fallback_threat_position
	target_memory_timer = TARGET_MEMORY_SECONDS
	threat_confidence = maxf(threat_confidence, 0.7)
	visible_hostile_target = null
	threat_is_visible = false
	if behavior_state == NpcBehaviorState.CONFLICT:
		conflict_lost_timer = maxf(conflict_lost_timer, maxf(conflict_lost_target_seconds * 0.5, 0.5))
		return
	if behavior_state == NpcBehaviorState.ALERT:
		alert_timer = maxf(alert_timer, alert_duration_seconds * 0.6)
		return
	_set_behavior_state(NpcBehaviorState.ALERT)

func _apply_bullet_damage() -> void:
	var safe_damage: int = maxi(bullet_damage, 1)
	current_health = maxi(current_health - safe_damage, 0)
	_refresh_condition()

func _refresh_condition(force: bool = false) -> void:
	var previous: int = condition
	if current_health <= 0:
		condition = NpcCondition.DEAD
	else:
		var safe_max_health: int = maxi(max_health, 1)
		var health_ratio: float = float(current_health) / float(safe_max_health)
		var wounded_threshold: float = clampf(bleed_threshold_ratio, 0.05, 0.95)
		var critical_threshold: float = clampf(critical_threshold_ratio, 0.01, wounded_threshold - 0.01)

		if health_ratio <= critical_threshold:
			condition = NpcCondition.CRITICAL
		elif health_ratio <= wounded_threshold:
			condition = NpcCondition.WOUNDED
		else:
			condition = NpcCondition.HEALTHY

	if condition == NpcCondition.CRITICAL and (force or previous != NpcCondition.CRITICAL):
		critical_bleedout_timer = maxf(critical_bleedout_seconds, 0.1)
		if not force and not has_requested_ally_help:
			_say_line(_pick_random_line(ally_request_help_lines, "Necesito ayuda."), minf(dialogue_display_seconds, 1.9))
			has_requested_ally_help = true
	elif condition != NpcCondition.CRITICAL:
		critical_bleedout_timer = 0.0
		has_requested_ally_help = false

	if condition == NpcCondition.DEAD and not is_dead:
		_die()

func _is_bleeding() -> bool:
	if is_dead:
		return false
	return condition == NpcCondition.WOUNDED or condition == NpcCondition.CRITICAL

func _update_bleeding(delta: float) -> void:
	if not _is_bleeding():
		bleed_drop_timer = 0.0
		return

	var is_critical_static: bool = condition == NpcCondition.CRITICAL and not critical_can_crawl
	if not is_critical_static and velocity.length() < bleed_min_speed_pxps:
		return

	bleed_drop_timer = maxf(bleed_drop_timer - delta, 0.0)
	if bleed_drop_timer > 0.0:
		return

	var interval: float = maxf(bleed_drop_interval_seconds, 0.05)
	if condition == NpcCondition.CRITICAL:
		interval *= 0.7
	bleed_drop_timer = interval

	var move_direction: Vector2 = Vector2.RIGHT.rotated(rng.randf_range(0.0, TAU))
	if velocity.length_squared() > 1.0:
		move_direction = velocity.normalized()

	var bleed_position: Vector2 = global_position - move_direction * rng.randf_range(4.0, 14.0)
	if is_critical_static:
		bleed_position = global_position + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-10.0, 10.0))
	bleed_position += Vector2(rng.randf_range(-6.0, 6.0), rng.randf_range(-6.0, 6.0))
	_spawn_floor_stain(bleed_position, move_direction)

func _update_critical_condition(delta: float) -> void:
	if is_dead or condition != NpcCondition.CRITICAL:
		return

	critical_bleedout_timer = maxf(critical_bleedout_timer - delta, 0.0)
	if critical_bleedout_timer > 0.0:
		return

	current_health = 0
	_refresh_condition()

func _help_critical_npc() -> void:
	if condition != NpcCondition.CRITICAL or is_dead:
		return

	_recover_from_critical("Gracias, me salvaste.")

func _recover_from_critical(ack_text: String) -> void:
	var safe_max_health: int = maxi(max_health, 1)
	var wounded_threshold: float = clampf(bleed_threshold_ratio, 0.05, 0.95)
	var critical_threshold: float = clampf(critical_threshold_ratio, 0.01, wounded_threshold - 0.01)
	var minimum_to_escape_critical: int = maxi(int(ceil(float(safe_max_health) * critical_threshold)) + 1, 1)
	var recovered_health: int = maxi(current_health + maxi(help_recover_health, 1), minimum_to_escape_critical)
	current_health = mini(recovered_health, safe_max_health)
	_refresh_condition()

	_say_line(ack_text, minf(dialogue_display_seconds, 1.8))

func _die() -> void:
	if is_dead:
		return

	is_dead = true
	condition = NpcCondition.DEAD
	current_health = 0
	bleed_drop_timer = 0.0
	critical_bleedout_timer = 0.0
	velocity = Vector2.ZERO
	behavior_state = NpcBehaviorState.CALM
	tactical_state = NpcTacticalState.IDLE
	tactical_commit_timer = 0.0
	hostile_target = null
	visible_hostile_target = null
	threat_is_visible = false
	threat_confidence = 0.0
	target_memory_timer = 0.0
	pressure_timer = 0.0
	conflict_attack_timer = 0.0
	_clear_cover_target()
	cover_retry_timer = 0.0
	assist_target = null
	ally_scan_timer = 0.0
	muzzle_flash_timer = 0.0
	cover_state = NpcCoverState.NONE
	conflict_no_los_timer = 0.0
	_reset_covered_fire_state()
	player_in_range = null
	interaction_prompt.visible = false
	dialogue_label.visible = false
	muzzle_flash.visible = false
	interaction_area.monitoring = false
	interaction_area.monitorable = false
	if interaction_collision_shape != null:
		interaction_collision_shape.disabled = true
	if body_collision_shape != null:
		body_collision_shape.disabled = true
	collision_layer = 0
	collision_mask = 0

	var dead_textures: Array[Texture2D] = []
	for texture_option in dead_sprite_options:
		var tex: Texture2D = texture_option as Texture2D
		if tex != null:
			dead_textures.append(tex)

	if not dead_textures.is_empty():
		body_sprite.texture = dead_textures[rng.randi_range(0, dead_textures.size() - 1)]

	body_sprite.scale = dead_sprite_scale
	body_sprite.rotation = 0.0

func _spawn_blood_particles(origin: Vector2, direction: Vector2) -> void:
	if blood_texture == null:
		return

	var blood_layer: Node2D = _get_or_create_blood_layer()
	var spread_radians: float = deg_to_rad(maxf(blood_spread_degrees, 0.0))
	var particle_total: int = maxi(blood_particle_count, 0)

	for _i in range(particle_total):
		var droplet: Sprite2D = Sprite2D.new()
		droplet.texture = blood_texture
		droplet.global_position = origin + Vector2(
			rng.randf_range(-4.0, 4.0),
			rng.randf_range(-4.0, 4.0)
		)
		droplet.rotation = rng.randf_range(-PI, PI)

		var start_scale: float = rng.randf_range(0.1, 0.24)
		droplet.scale = Vector2.ONE * start_scale
		droplet.modulate = Color(0.95, 0.12, 0.12, rng.randf_range(0.45, 0.72))
		droplet.z_index = 2
		blood_layer.add_child(droplet)

		var spray_direction: Vector2 = direction.rotated(rng.randf_range(-spread_radians, spread_radians))
		var distance_px: float = rng.randf_range(
			minf(blood_particle_distance_min_px, blood_particle_distance_max_px),
			maxf(blood_particle_distance_min_px, blood_particle_distance_max_px)
		)
		var travel_seconds: float = rng.randf_range(
			minf(blood_particle_travel_time_min_seconds, blood_particle_travel_time_max_seconds),
			maxf(blood_particle_travel_time_min_seconds, blood_particle_travel_time_max_seconds)
		)
		var destination: Vector2 = origin + spray_direction * distance_px + Vector2(
			rng.randf_range(-6.0, 6.0),
			rng.randf_range(-6.0, 6.0)
		)

		var tween: Tween = droplet.create_tween()
		tween.tween_property(droplet, "global_position", destination, maxf(travel_seconds, 0.03))\
			.set_trans(Tween.TRANS_QUAD)\
			.set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(
			droplet,
			"scale",
			Vector2.ONE * (start_scale * rng.randf_range(0.38, 0.68)),
			maxf(travel_seconds, 0.03)
		)
		tween.tween_property(droplet, "modulate:a", 0.0, 0.26)
		tween.tween_callback(Callable(droplet, "queue_free"))

func _spawn_floor_stain(world_position: Vector2, direction: Vector2) -> void:
	if blood_texture == null:
		return

	var safe_direction: Vector2 = direction.normalized()
	if safe_direction.length_squared() <= 0.0001:
		safe_direction = Vector2.RIGHT

	var blood_layer: Node2D = _get_or_create_blood_layer()
	var stain: Sprite2D = Sprite2D.new()
	stain.texture = blood_texture
	stain.global_position = world_position + Vector2(
		rng.randf_range(-6.0, 6.0),
		rng.randf_range(-5.0, 5.0)
	)
	var angle_jitter: float = deg_to_rad(maxf(floor_stain_angle_jitter_degrees, 0.0))
	stain.rotation = safe_direction.angle() + rng.randf_range(-angle_jitter, angle_jitter)

	var stain_length_scale: float = rng.randf_range(
		minf(floor_stain_length_scale_min, floor_stain_length_scale_max),
		maxf(floor_stain_length_scale_min, floor_stain_length_scale_max)
	)
	var stain_width_scale: float = rng.randf_range(
		minf(floor_stain_width_scale_min, floor_stain_width_scale_max),
		maxf(floor_stain_width_scale_min, floor_stain_width_scale_max)
	)
	stain.scale = Vector2(
		maxf(stain_length_scale, 0.05),
		maxf(stain_width_scale, 0.05)
	)
	stain.modulate = Color(0.82, 0.1, 0.1, rng.randf_range(0.34, 0.56))
	stain.z_index = 1
	blood_layer.add_child(stain)
	_schedule_stain_cleanup(stain)

func _spawn_object_stain(target: Node2D, world_position: Vector2) -> void:
	if blood_texture == null or target == null:
		return
	if target is PlayerController:
		return

	var stain_parent: Node2D = target
	if target == self and body_sprite != null:
		stain_parent = body_sprite

	var stain: Sprite2D = Sprite2D.new()
	stain.texture = blood_texture
	stain.position = stain_parent.to_local(world_position)
	stain.rotation = rng.randf_range(-PI, PI)

	var stain_scale: float = rng.randf_range(
		minf(object_stain_scale_min, object_stain_scale_max),
		maxf(object_stain_scale_min, object_stain_scale_max)
	)
	stain.scale = Vector2.ONE * maxf(stain_scale, 0.01)
	stain.modulate = Color(0.78, 0.08, 0.08, rng.randf_range(0.32, 0.52))
	stain.z_as_relative = true
	stain.z_index = 6
	stain_parent.add_child(stain)
	_schedule_stain_cleanup(stain)

func _spray_forward_stain(origin: Vector2, direction: Vector2) -> void:
	var probe_distance: float = maxf(spray_probe_distance_px, 20.0)
	var from_point: Vector2 = origin + direction * 8.0
	var to_point: Vector2 = from_point + direction * probe_distance

	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from_point, to_point)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid()]

	var result: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		_spawn_floor_stain(
			origin + direction * rng.randf_range(32.0, probe_distance),
			direction
		)
		return

	var hit_position: Vector2 = result.get("position", to_point)
	var collider: Node2D = result.get("collider") as Node2D
	if collider != null and not (collider is PlayerController):
		_spawn_object_stain(collider, hit_position)
	else:
		_spawn_floor_stain(hit_position, direction)

func _get_or_create_blood_layer() -> Node2D:
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root

	var blood_layer: Node2D = scene_root.get_node_or_null("BloodLayer") as Node2D
	if blood_layer == null:
		blood_layer = Node2D.new()
		blood_layer.name = "BloodLayer"
		blood_layer.z_index = 1
		scene_root.add_child(blood_layer)

	return blood_layer

func _schedule_stain_cleanup(stain: CanvasItem) -> void:
	if stain == null:
		return

	var safe_lifetime: float = maxf(stain_lifetime_seconds, 0.2)
	var safe_fade: float = clampf(stain_fade_seconds, 0.05, safe_lifetime)
	var tween: Tween = stain.create_tween()
	tween.tween_interval(maxf(safe_lifetime - safe_fade, 0.0))
	tween.tween_property(stain, "modulate:a", 0.0, safe_fade)
	tween.tween_callback(Callable(stain, "queue_free"))
