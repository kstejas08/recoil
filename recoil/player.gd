extends CharacterBody2D
signal health_changed(current_health: int)
signal died
const BULLET_SCENE = preload("res://bullet.tscn")
@export var recoil_strength: float = 180.0
@export var maximum_speed: float = 650.0
@export var drag: float = 90.0
@export var firing_interval: float = 0.25

@onready var gun_pivot: Node2D = $GunPivot
@onready var gun_sprite: Sprite2D = $GunPivot/GunSprite
@onready var muzzle: Marker2D = $GunPivot/Muzzle
var firing_cooldown: float = 0.0
var health: int = 10
var invulnerability_left: float = 0.0

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	add_to_group("player")


func _physics_process(delta: float) -> void:
	invulnerability_left = maxf(invulnerability_left - delta, 0.0)

	if invulnerability_left > 0.0:
		$Body.modulate = Color(1.0, 0.4, 0.4)
	else:
		$Body.modulate = Color.WHITE
	aim_gun()

	firing_cooldown = maxf(firing_cooldown - delta, 0.0)

	# part 1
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

	gun_pivot.global_rotation = aim.angle()
	gun_sprite.flip_v = aim.x < 0.0

	gun_pivot.z_index = 1
func fire() -> void:
	var direction: Vector2 = Vector2.RIGHT.rotated(
		gun_pivot.global_rotation
	)

	var sideways: Vector2 = Vector2(-direction.y, direction.x)

	for index in range(bullet_count):
		var centered_index: float = (
			float(index) - float(bullet_count - 1) / 2.0)

		var spread_angle: float = deg_to_rad(
			centered_index * 10.0)

		var bullet_direction: Vector2 = direction.rotated(
			spread_angle)

		var bullet: Area2D = BULLET_SCENE.instantiate()
		bullet.set("direction", bullet_direction)

		get_tree().current_scene.add_child(bullet)

		bullet.global_position = (
			muzzle.global_position
			+ sideways * centered_index * 6.0
		)

	velocity -= direction * recoil_strength
	firing_cooldown = firing_interval
	gun_sprite.position.x = 14.0
	get_node("/root/GameAudio").call("play_shot")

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
func take_damage(amount: int = 1) -> void:
	if health <= 0 or invulnerability_left > 0.0:
		return

	health = maxi(health - amount, 0)
	get_node("/root/GameAudio").call("play_hurt")
	invulnerability_left = 1.8
	health_changed.emit(health)

	if health == 0:
		died.emit()
var power_level: int = 1
var bullet_count: int = 1
func set_power_level(new_level: int) -> void:
	power_level = clampi(new_level, 1, 11)

	recoil_strength = 180.0 + float(power_level - 1) * 20.0
	maximum_speed = 650.0 + float(power_level - 1) * 15.0

	firing_interval = maxf(
		0.13,
		0.30 - float(power_level - 1) * 0.017)

	if power_level <= 3:
		gun_sprite.frame = 4
		bullet_count = 1
	elif power_level <= 6:
		gun_sprite.frame = 5
		bullet_count = 1
	elif power_level <= 9:
		gun_sprite.frame = 6
		bullet_count = 2
	else:
		gun_sprite.frame = 7
		bullet_count = 3
