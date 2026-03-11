extends RigidBody2D
class_name CrateFragment

@export var lifetime_seconds: float = 10.0
@export var fade_duration_seconds: float = 1.2
@export var min_vertices: int = 5
@export var max_vertices: int = 7
@export var min_radius_px: float = 8.0
@export var max_radius_px: float = 15.0

@onready var visual: Polygon2D = $Body
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var age_seconds: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	_apply_irregular_shape()

func _process(delta: float) -> void:
	age_seconds += delta

	if age_seconds >= lifetime_seconds:
		queue_free()
		return

	var fade_start_time: float = lifetime_seconds - fade_duration_seconds
	if age_seconds >= fade_start_time:
		var alpha: float = clampf(
			(lifetime_seconds - age_seconds) / maxf(fade_duration_seconds, 0.001),
			0.0,
			1.0
		)
		visual.modulate.a = alpha

func _apply_irregular_shape() -> void:
	var vertex_count: int = rng.randi_range(min_vertices, max_vertices)
	var polygon_points: PackedVector2Array = _build_irregular_polygon(vertex_count)

	visual.polygon = polygon_points
	var convex_shape: ConvexPolygonShape2D = collision_shape.shape as ConvexPolygonShape2D
	if convex_shape != null:
		convex_shape.points = polygon_points

func _build_irregular_polygon(vertex_count: int) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var angle_step: float = TAU / float(vertex_count)

	for i in range(vertex_count):
		var base_angle: float = float(i) * angle_step
		var angle_jitter: float = rng.randf_range(-angle_step * 0.22, angle_step * 0.22)
		var angle: float = base_angle + angle_jitter
		var radius: float = rng.randf_range(min_radius_px, max_radius_px)
		points.append(Vector2.RIGHT.rotated(angle) * radius)

	return points
