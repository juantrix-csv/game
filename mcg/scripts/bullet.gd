extends CharacterBody2D
class_name BulletProjectile

@export var speed_pxps: float = 1800.0
@export var max_distance_px: float = 2200.0

var direction: Vector2 = Vector2.RIGHT
var distance_traveled: float = 0.0
var shooter: PhysicsBody2D

func setup(spawn_position: Vector2, shot_direction: Vector2, shooter: PhysicsBody2D) -> void:
	global_position = spawn_position
	self.shooter = shooter
	direction = shot_direction.normalized()
	rotation = direction.angle()
	add_collision_exception_with(shooter)

func _physics_process(delta: float) -> void:
	var movement: Vector2 = direction * speed_pxps * delta
	var collision: KinematicCollision2D = move_and_collide(movement)

	if collision != null:
		var collider: Object = collision.get_collider()
		if collider != null and collider.has_method("apply_bullet_impact"):
			collider.call("apply_bullet_impact", collision.get_position(), direction, shooter)
		queue_free()
		return

	distance_traveled += movement.length()
	if distance_traveled >= max_distance_px:
		queue_free()
