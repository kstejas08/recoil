extends Control

const BACKGROUND = preload("res://assets/Recoil-Menu-Background.png")
const SPRITES = preload("res://assets/assets.png")

@onready var title: Label = $Title
@onready var instructions: Label = $Instructions
@onready var start_button: Button = $StartButton

var animation_time: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var screen_width: float = get_viewport_rect().size.x
	title.text = "RECOIL: BACKFIRE"
	title.position = Vector2(0, 120)
	title.size = Vector2(screen_width, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.modulate = Color("#38D9E6")

	instructions.text = (
		"Aim with your mouse. Hold LEFT CLICK to shoot.\n"
		+ "Shooting pushes you backwards - use recoil to move!\n\n"
		+ "Missed shots bounce back RED and can hurt you.\n"
		+ "Reach power 11, then survive 20 seconds of OVERDRIVE."
	)
	instructions.position = Vector2(40, 240)
	instructions.size = Vector2(screen_width - 80, 170)
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instructions.add_theme_font_size_override("font_size", 22)

	start_button.text = "START GAME"
	start_button.position = Vector2(screen_width / 2.0 - 110.0, 460)
	start_button.size = Vector2(220, 56)
	start_button.add_theme_font_size_override("font_size", 24)
	start_button.pressed.connect(_start_game)


func _process(delta: float) -> void:
	animation_time += delta
	queue_redraw()


func _start_game() -> void:
	get_tree().change_scene_to_file("res://main.tscn")


func _draw() -> void:
	draw_texture_rect(BACKGROUND, get_viewport_rect(), false)
	var screen_scale: Vector2 = get_viewport_rect().size / Vector2(1152, 648)
	draw_set_transform(Vector2.ZERO, 0.0, screen_scale)

	# Only a six-pixel float. The centre stays clear for the menu.
	var bob: float = sin(animation_time * 1.2) * 6.0
	_draw_frame(0, Vector2(100, 280 + bob), Vector2(128, 128))
	_draw_frame(4, Vector2(150, 330 + bob), Vector2(100, 100))
	_draw_frame(8, Vector2(970, 300 + sin(animation_time) * 3.0), Vector2(80, 80))
	_draw_frame(11, Vector2(1000, 450 + sin(animation_time + 1.7) * 3.0), Vector2(64, 64))

	# Three small stars brighten gently; there are no flashing effects.
	var stars: Array[Vector2] = [Vector2(112, 168), Vector2(328, 472), Vector2(808, 60)]
	for index in range(stars.size()):
		var alpha: float = 0.35 + 0.25 * sin(animation_time * 0.9 + float(index) * 2.0)
		var tint: Color = Color(0.72, 0.84, 0.91, alpha)
		draw_rect(Rect2(stars[index] - Vector2(1, 5), Vector2(2, 10)), tint)
		draw_rect(Rect2(stars[index] - Vector2(5, 1), Vector2(10, 2)), tint)
	draw_set_transform(Vector2.ZERO)


func _draw_frame(frame: int, sprite_position: Vector2, sprite_size: Vector2) -> void:
	var cell_size: Vector2 = SPRITES.get_size() / 4.0
	var cell_position: Vector2 = Vector2(float(frame % 4), floorf(float(frame) / 4.0))
	var source: Rect2 = Rect2(cell_position * cell_size, cell_size)
	draw_texture_rect_region(SPRITES, Rect2(sprite_position, sprite_size), source)
