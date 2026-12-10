extends Node

const MUSIC = preload("res://assets/sounds/SpacyLoop.ogg")
const SHOT = preload("res://assets/sounds/laserSmall_000.ogg")
const HURT = preload("res://assets/sounds/impactMetal_000.ogg")

var music: AudioStreamPlayer
var shot: AudioStreamPlayer
var hurt: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var loop: AudioStreamOggVorbis = MUSIC.duplicate()
	loop.loop = true
	music = add_sound(loop, -24.0)
	shot = add_sound(SHOT, -18.0, 4)
	hurt = add_sound(HURT, -10.0)
	shot.process_mode = Node.PROCESS_MODE_PAUSABLE
	music.play()


func add_sound(stream: AudioStream, volume: float, voices: int = 1) -> AudioStreamPlayer:
	var sound = AudioStreamPlayer.new()
	sound.stream = stream
	sound.volume_db = volume
	sound.max_polyphony = voices
	add_child(sound)
	return sound


func play_shot() -> void:
	shot.play()


func play_hurt() -> void:
	hurt.play()
