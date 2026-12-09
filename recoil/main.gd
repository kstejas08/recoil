extends Node2D

const ENEMY_SCENE = preload("res://enemy.tscn")

@onready var player: CharacterBody2D = $Player
@onready var health_label: Label = $HUD/HealthLabel
@onready var game_over_label: Label = $HUD/GameOverLabel
@onready var restart_button: Button = $HUD/RestartButton

var spawn_clock: float = 0.0
var spawn_interval: float = 1.5
var game_over: bool = false


func _ready() -> void:
	# Set up the health display.
	health_label.position = Vector2(24, 18)
	health_label.add_theme_font_size_override("font_size", 24)

	# Set up the game-over controls.
	game_over_label.position = Vector2(460, 250)
	game_over_label.text = "GAME OVER"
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

	_update_health(int(player.get("health")))


func _process(delta: float) -> void:
	if game_over:
		return

	spawn_clock += delta

	if spawn_clock >= spawn_interval:
		spawn_clock = 0.0
		spawn_enemy()


func spawn_enemy() -> void:
	# Keep the first test manageable.
	if get_tree().get_nodes_in_group("enemies").size() >= 12:
		return

	var arena: Rect2 = get_viewport_rect().grow(-32.0)
	var spawn_position: Vector2 = Vector2.ZERO

	# Pick one of the four edges.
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
	add_child(enemy)


func _update_health(current_health: int) -> void:
	health_label.text = "HEALTH: %d / 3" % current_health


func _on_player_died() -> void:
	if game_over:
		return

	game_over = true
	game_over_label.show()
	restart_button.show()
	get_tree().paused = true


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
func _draw() -> void:
	var screen: Rect2 = get_viewport_rect()

	draw_rect(screen, Color("#101925"))

	var boundary: Rect2 = screen.grow(-8.0)

	draw_rect(
		boundary,
		Color("#527C91"),
		false,
		2.0
	)
