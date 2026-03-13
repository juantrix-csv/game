extends Line2D
class_name SkidMark

@export var lifetime_seconds: float = 20.0
@export var min_point_distance: float = 6.0
@export var fade_duration_seconds: float = 4.0

var life_timer: float = 0.0
var start_alpha: float = 1.0

func _ready() -> void:
	top_level = true
	global_position = Vector2.ZERO
	z_as_relative = false
	z_index = 1
	start_alpha = modulate.a

func _process(delta: float) -> void:
	life_timer += delta
	_update_fade()
	if life_timer >= lifetime_seconds:
		queue_free()

func append_world_point(world_point: Vector2) -> void:
	var local_point: Vector2 = world_point
	var point_count: int = get_point_count()
	if point_count == 0:
		add_point(local_point)
		return

	var last_point: Vector2 = get_point_position(point_count - 1)
	if last_point.distance_to(local_point) >= min_point_distance:
		add_point(local_point)

func _update_fade() -> void:
	var safe_lifetime: float = maxf(lifetime_seconds, 0.001)
	var safe_fade_duration: float = clampf(fade_duration_seconds, 0.0, safe_lifetime)
	var fade_start_time: float = safe_lifetime - safe_fade_duration

	if life_timer <= fade_start_time:
		modulate.a = start_alpha
		return

	var fade_progress: float = (life_timer - fade_start_time) / maxf(safe_fade_duration, 0.001)
	modulate.a = lerpf(start_alpha, 0.0, clampf(fade_progress, 0.0, 1.0))
