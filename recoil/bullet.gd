extends Area2D

@export var speed: float = 1000.0
@export var return_speed: float = 400.0
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT
var age: float = 0.0
var has_bounced: bool = false


func _ready() -> void:
	rotation = direction.angle()

	collision_layer = 4
	collision_mask = 2

	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group("bullets")


func _physics_process(delta: float) -> void:
	var arena: Rect2 = get_viewport_rect().grow(-8.0)

	# Keep shots spawned near an edge inside the arena.
	global_position = global_position.clamp(
		arena.position, arena.end
	)

	var next_position: Vector2 = (
		global_position + direction * speed * delta
	)

	var touches_x: bool = (
		next_position.x < arena.position.x
		or next_position.x > arena.end.x
	)

	var touches_y: bool = (
		next_position.y < arena.position.y
		or next_position.y > arena.end.y
	)

	var end_position: Vector2 = next_position.clamp(
		arena.position, arena.end
	)

	# Outgoing bullets detect enemies only.
	# Returning bullets detect enemies AND the player.
	var hit_mask: int = 2

	if has_bounced:
		hit_mask = 3

	var query: PhysicsRayQueryParameters2D = (
		PhysicsRayQueryParameters2D.create(
			global_position,
			end_position,
			hit_mask
		)
	)
	query.hit_from_inside = true

	var hit: Dictionary = (
		get_world_2d().direct_space_state.intersect_ray(query)
	)

	if not hit.is_empty():
		var body: Node = hit["collider"] as Node

		if is_instance_valid(body):
			if body.has_method("take_damage"):
				body.call("take_damage", 1)

		queue_free()
		return

	global_position = end_position

	if touches_x or touches_y:
		# A second boundary hit removes the bullet.
		if has_bounced:
			queue_free()
			return

		if touches_x:
			direction.x *= -1.0

		if touches_y:
			direction.y *= -1.0

		activate_return()

	age += delta

	if age >= lifetime:
		queue_free()


func activate_return() -> void:
	has_bounced = true
	speed = return_speed

	# Give the returning shot a fresh lifetime.
	age = 0.0
	rotation = direction.angle()

	# Reuse the same sprite, tinted red.
	modulate = Color(1.0, 0.2, 0.2)
