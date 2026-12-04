extends Control

@onready var player_options = $PlayerOptions
@onready var host_options = $HostOptions
@onready var begin_match_button = $HostOptions/BeginMatchButton
@onready var game_mode_selector = $HostOptions/GameModeOptions
@onready var time_duration_selector = $HostOptions/TimeSelector
@onready var time_duration_label = $HostOptions/TimeSelector/TimeLabel
@onready var lobby_label = $LobbyIDLabel
@onready var scene_transition_animation = $SceneTransitionAnimation/AnimationPlayer

var gamemode_scenes = {
	"timed": "res://Scenes/Root/GameModes/timed_match.tscn"
}

func _ready() -> void:
	print(Globals.previous_scene)
	if Globals.previous_scene.contains("LobbyPicker"):
		scene_transition_animation.get_parent().get_node("CanvasLayer/Effect").color.a = 0
	else:
		scene_transition_animation.get_parent().get_node("CanvasLayer/Effect").color.a = 255
		scene_transition_animation.play("Fade In")
		await scene_transition_animation.animation_finished
	
	GDSync.host_changed.connect(host_changed)
	
	game_mode_selector.item_selected.connect(game_mode_selected)
	time_duration_selector.value_changed.connect(round_duration_changed)
	begin_match_button.pressed.connect(ui_start_game)
	
	player_options.get_children().pick_random().pressed.emit()
	
	lobby_label.text = "Lobby ID: %s" % GDSync.lobby_get_name()
	host_options.visible = GDSync.is_host()
	
	GDSync.lobby_tag_changed.connect(start_match_synced)

func host_changed(is_host : bool, _new_host_id : int):
	host_options.visible = is_host
	if (is_host):
		print("You are now the host!")

func game_mode_selected(index: int) -> void:
	time_duration_selector.visible = index == 0

func round_duration_changed(value: int) -> void:
	time_duration_label.text = "Round Duration: %02d:%02d" % [value / 60.0, value % 60]

func ui_start_game() -> void:
	GDSync.lobby_set_tag("in_lobby", false)
	match game_mode_selector.selected:
		0:
			GDSync.lobby_set_tag("duration", time_duration_selector.value)
			GDSync.lobby_set_tag("game_mode", "timed")

func start_match_synced(lobby_data_key: String, lobby_data_value: Variant) -> void:
	if lobby_data_key != "game_mode":
		return
	var scene_path = gamemode_scenes.get(String(lobby_data_value), null)
	if scene_path == null:
		return
	
	scene_transition_animation.play("Fade Out")
	await scene_transition_animation.animation_finished
	Globals.previous_scene = name
	get_tree().change_scene_to_file(scene_path)
	
