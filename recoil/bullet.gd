extends Area2D

@export var speed: float = 1000.0
@export var lifetime: float = 2.0

var direction: Vector2 = Vector2.RIGHT
var age: float = 0.0


func _ready() -> void:
	rotation = direction.angle()

	# Layer 3 is for bullets; layer 2 will be for enemies.
	collision_layer = 4
	collision_mask = 2

	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

	age += delta

	if age >= lifetime:
		queue_free()
