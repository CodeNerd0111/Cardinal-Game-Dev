extends Node

@onready var music_player = $MusicPlayer

func _ready() -> void:
	music_player.finished.connect(music_player.play)
