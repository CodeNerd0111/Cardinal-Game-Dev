extends Node

@onready var music_player = $MusicPlayer
@onready var match_timer: Timer = $MatchTimer
@onready var scene_transition_animation = $SceneTransitionAnimation/AnimationPlayer


var start_match_buffer_time_secs = 1.5
var end_match_buffer_time_secs = 10

var music_wait_secs = 1.5

func _ready() -> void:
	scene_transition_animation.get_parent().get_node("CanvasLayer/Effect").color.a = 255
	await get_tree().create_timer(start_match_buffer_time_secs).timeout
	scene_transition_animation.play("Fade In")
	await scene_transition_animation.animation_finished
	
	music_player.finished.connect(music_player.play)
	get_tree().create_timer(music_wait_secs).timeout.connect(music_player.play)
	
	Events.begin_match.emit()
	match_timer.start(float(GDSync.lobby_get_tag("duration")))
	match_timer.timeout.connect(end_game)

func end_game() -> void:
	Events.end_match.emit()
	if GDSync.is_host():
		for coin in get_tree().get_nodes_in_group("coin"):
			GDSync.multiplayer_queue_free(coin)
	music_player.stop()
	await get_tree().create_timer(end_match_buffer_time_secs).timeout
	scene_transition_animation.play("Fade Out")
	await scene_transition_animation.animation_finished
	Globals.previous_scene = name
	if GDSync.is_host():
		GDSync.change_scene("res://Scenes/Root/lobby.tscn")
