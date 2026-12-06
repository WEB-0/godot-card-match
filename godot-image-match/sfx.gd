class_name Sfx
extends AudioStreamPlayer

@export var flip_sound: AudioStream
@export var match_sound: AudioStream
@export var miss_sound: AudioStream


func play_flip() -> void:
	play_sound(flip_sound)


func play_match() -> void:
	play_sound(match_sound)


func play_miss() -> void:
	play_sound(miss_sound)


func play_sound(sound: AudioStream) -> void:
	stream = sound
	play()
