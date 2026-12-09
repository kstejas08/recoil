extends CharacterBody2D
const BULLET_SCENE = preload("res://bullet.tscn")
@export var recoil_strength: float = 180.0
@export var maximum_speed: float = 650.0
@export var drag: float = 90.0
@export var firing_interval: float = 0.25

@onready var gun_pivot: Node2D = $GunPivot
@onready var gun_sprite: Sprite2D = $GunPivot/GunSprite
@onready var muzzle: Marker2D = $GunPivot/Muzzle
var firing_cooldown: float = 0.0


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING


func _physics_process(delta: float) -> void:
	aim_gun()

	firing_cooldown = maxf(firing_cooldown - delta, 0.0)

	# Return the gun to its normal position after each kick.
	gun_sprite.position.x = move_toward(
		gun_sprite.position.x, 18.0, 60.0 * delta
	)

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if firing_cooldown <= 0.0:
			fire()

	velocity = velocity.move_toward(Vector2.ZERO, drag * delta)
	velocity = velocity.limit_length(maximum_speed)

	move_and_slide()
	bounce_at_edges()


func aim_gun() -> void:
	var aim: Vector2 = (
		get_global_mouse_position() - gun_pivot.global_position
	)

	if aim.length_squared() < 1.0:
		return

	# Rotate only the gun; the astronaut stays upright.
	gun_pivot.global_rotation = aim.angle()

	# Keep the gun from appearing upside down when aiming left.
	gun_sprite.flip_v = aim.x < 0.0

	# Draw the gun behind the astronaut when aiming upwards.
	if aim.y < 0.0:
		gun_pivot.z_index = -1
	else:
		gun_pivot.z_index = 1


func fire() -> void:
	var direction: Vector2 = Vector2.RIGHT.rotated(
		gun_pivot.global_rotation
	)

	# Create an independent bullet in the arena.
	var bullet: Area2D = BULLET_SCENE.instantiate()
	bullet.set("direction", direction)
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = muzzle.global_position

	# Push the astronaut backwards.
	velocity -= direction * recoil_strength
	firing_cooldown = firing_interval

	# Kick the gun backwards.
	gun_sprite.position.x = 14.0


func bounce_at_edges() -> void:
	var arena: Rect2 = get_viewport_rect().grow(-32.0)

	if position.x < arena.position.x:
		position.x = arena.position.x
		velocity.x = absf(velocity.x) * 0.8
	elif position.x > arena.end.x:
		position.x = arena.end.x
		velocity.x = -absf(velocity.x) * 0.8

	if position.y < arena.position.y:
		position.y = arena.position.y
		velocity.y = absf(velocity.y) * 0.8
	elif position.y > arena.end.y:
		position.y = arena.end.y
		velocity.y = -absf(velocity.y) * 0.8
