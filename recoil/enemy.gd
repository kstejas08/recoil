extends CharacterBody2D

@export var speed: float = 100.0
@export var health: int = 1

var target: Node2D


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 2
	collision_mask = 0

	add_to_group("enemies")

	target = get_tree().get_first_node_in_group("player") as Node2D


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(target):
		return

	var direction: Vector2 = global_position.direction_to(
		target.global_position
	)

	velocity = direction * speed
	move_and_slide()

	if global_position.distance_to(target.global_position) < 28.0:
		if target.has_method("take_damage"):
			target.call("take_damage", 1)


func take_damage(amount: int) -> void:
	if health <= 0:
		return

	health -= amount

	if health <= 0:
		queue_free()
