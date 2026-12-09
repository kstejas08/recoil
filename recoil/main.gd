extends Node2D

const ENEMY_SCENE = preload("res://enemy.tscn")

const POWER_STEP_TIME: float = 8.0
const OVERDRIVE_TIME: float = 20.0

@onready var player: CharacterBody2D = $Player
@onready var health_label: Label = $HUD/HealthLabel
@onready var power_label: Label = $HUD/PowerLabel
@onready var game_over_label: Label = $HUD/GameOverLabel
@onready var restart_button: Button = $HUD/RestartButton

var elapsed: float = 0.0
var power_level: int = 1
var spawn_clock: float = 0.0
var game_over: bool = false


func _ready() -> void:
	health_label.position = Vector2(24, 18)
	health_label.add_theme_font_size_override("font_size", 24)

	power_label.position = Vector2(24, 52)
	power_label.add_theme_font_size_override("font_size", 22)

	game_over_label.position = Vector2(326, 250)
	game_over_label.size = Vector2(500, 60)
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 32)
	game_over_label.hide()

	restart_button.position = Vector2(496, 324)
	restart_button.size = Vector2(160, 48)
	restart_button.text = "Try Again"
	restart_button.process_mode = Node.PROCESS_MODE_ALWAYS
	restart_button.hide()

	player.connect("health_changed", _update_health)
	player.connect("died", _on_player_died)
	restart_button.pressed.connect(_restart_game)

	player.call("set_power_level", power_level)

	_update_health(int(player.get("health")))
	update_power_display()


func _process(delta: float) -> void:
	if game_over:
		return

	elapsed += delta

	var finish_time: float = (
		10.0 * POWER_STEP_TIME + OVERDRIVE_TIME
	)

	if elapsed >= finish_time:
		finish_game(true)
		return

	var next_level: int = mini(
		11,
		1 + floori(elapsed / POWER_STEP_TIME)
	)

	if next_level != power_level:
		power_level = next_level
		player.call("set_power_level", power_level)

	update_power_display()

	# Drones arrive more frequently as power increases.
	var spawn_interval: float = maxf(
		0.9,
		2.4 - float(power_level - 1) * 0.15
	)

	spawn_clock += delta

	if spawn_clock >= spawn_interval:
		spawn_clock = 0.0
		spawn_enemy()


func update_power_display() -> void:
	if power_level == 11:
		var remaining: int = maxi(
			0,
			ceili(
				10.0 * POWER_STEP_TIME
				+ OVERDRIVE_TIME
				- elapsed
			)
		)

		power_label.text = (
			"POWER 11 / 11 — OVERDRIVE! Survive %ds" % remaining
		)
		power_label.modulate = Color("#FFD166")
	else:
		var remaining: int = maxi(
			0,
			ceili(float(power_level) * POWER_STEP_TIME - elapsed)
		)

		power_label.text = (
			"POWER %d / 11 | Upgrade in %ds"
			% [power_level, remaining]
		)
		power_label.modulate = Color.WHITE


func spawn_enemy() -> void:
	var enemy_limit: int = 6 + power_level 

	if get_tree().get_nodes_in_group("enemies").size() >= enemy_limit:
		return

	var arena: Rect2 = get_viewport_rect().grow(-32.0)
	var spawn_position: Vector2 = Vector2.ZERO

	match randi_range(0, 3):
		0:
			spawn_position = Vector2(
				arena.position.x,
				randf_range(arena.position.y, arena.end.y)
			)
		1:
			spawn_position = Vector2(
				arena.end.x,
				randf_range(arena.position.y, arena.end.y)
			)
		2:
			spawn_position = Vector2(
				randf_range(arena.position.x, arena.end.x),
				arena.position.y
			)
		3:
			spawn_position = Vector2(
				randf_range(arena.position.x, arena.end.x),
				arena.end.y
			)

	if spawn_position.distance_to(player.global_position) < 180.0:
		return

	var enemy: CharacterBody2D = ENEMY_SCENE.instantiate()
	enemy.position = spawn_position

	# Unlock additional drone colours at powers 4, 7 and 10.
	var unlocked_variant: int = mini(
		3,
		floori(float(power_level - 1) / 3.0)
	)

	var variant: int = randi_range(0, unlocked_variant)

	var sprite: Sprite2D = enemy.get_node("Sprite2D") as Sprite2D
	sprite.frame = 8 + variant

	enemy.set(
		"speed",
		55.0 + float(power_level) * 3.0 + float(variant) * 8.0
	)

	# Orange drones need two hits.
	if variant == 1:
		enemy.set("health", 2)

	add_child(enemy)


func _update_health(current_health: int) -> void:
	health_label.text = "HEALTH: %d / 10" % current_health


func _on_player_died() -> void:
	finish_game(false)


func finish_game(won: bool) -> void:
	if game_over:
		return

	game_over = true

	if won:
		game_over_label.text = "YOU SURVIVED OVERDRIVE!"
	else:
		game_over_label.text = "GAME OVER"

	game_over_label.show()
	restart_button.show()

	get_tree().paused = true


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _draw() -> void:
	var screen: Rect2 = get_viewport_rect()

	draw_rect(screen, Color("#101925"))

	draw_rect(
		screen.grow(-8.0),
		Color("#527C91"),
		false,
		2.0
	)
