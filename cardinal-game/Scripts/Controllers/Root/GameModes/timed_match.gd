extends Node

@onready var music_player = $MusicPlayer
@onready var match_timer: Timer = $MatchTimer
@onready var scene_transition_animation = $SceneTransitionAnimation/AnimationPlayer
@onready var time_progress_indicator = $UILayer/TimeProgress/TextureRect/Label
@onready var win_message = $UILayer/WinnerMessage/TextureRect/Label

var start_match_buffer_time_secs = 1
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

func _process(_delta: float) -> void:
	time_progress_indicator.text = "%d:%02d" % [int(match_timer.time_left / 60.0), int(match_timer.time_left) % 60]

func end_game() -> void:
	Events.end_match.emit()
	if GDSync.is_host():
		for coin in get_tree().get_nodes_in_group("coin"):
			GDSync.multiplayer_queue_free(coin)
	win_message.get_parent().get_parent().show()
	win_message.text = "%s won!" % get_winners()[0]
	await get_tree().create_timer(end_match_buffer_time_secs).timeout
	scene_transition_animation.play("Fade Out")
	await scene_transition_animation.animation_finished
	music_player.stop()
	Globals.previous_scene = name
	if GDSync.is_host():
		GDSync.change_scene("res://Scenes/Root/lobby.tscn")

func get_winners() -> Array[String]:
	var winner_score: int = 0
	var winners: Array[String] = []
	for id in GDSync.lobby_get_all_clients():
		var player = GDSync.player_get_username(id)
		var num_coins = GDSync.player_get_data(id, "coin", 0)
		if winner_score < num_coins:
			winners = [player]
			winner_score = num_coins
		elif winner_score == num_coins:
			winners.append(player)
	return winners
