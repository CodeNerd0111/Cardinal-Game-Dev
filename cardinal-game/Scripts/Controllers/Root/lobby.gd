extends Control

@onready var host_options = $HostOptions
@onready var begin_match_button = $HostOptions/BeginMatchButton
@onready var game_mode_selector = $HostOptions/GameModeOptions
@onready var time_duration_selector = $HostOptions/TimeSelector
@onready var time_duration_label = $HostOptions/TimeSelector/TimeLabel
@onready var lobby_label = $LobbyBanner/LobbyIDLabel
@onready var scene_transition_animation = $SceneTransitionAnimation/AnimationPlayer
@onready var bird_selection_left: Button = $BirdPaginator/BirdSelectLeft
@onready var bird_selection_right: Button = $BirdPaginator/BirdSelectRight
@onready var bird_sprite_container: Control = $BirdPaginator/BirdContainer
@onready var bird_sprite: AnimatedSprite2D = $BirdPaginator/BirdContainer/BirdSelection

var current_bird_selection: int

var gamemode_scenes = {
	"timed": "res://Scenes/Root/GameModes/timed_match.tscn"
}

func _ready() -> void:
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
	
	lobby_label.text = "Lobby ID: %s" % GDSync.lobby_get_name()
	host_options.visible = GDSync.is_host()
	
	current_bird_selection = randi_range(0, len(Globals.BIRD_TYPES) - 1)
	bird_sprite_container.tooltip_text = Globals.BIRD_TYPES[current_bird_selection]
	bird_sprite.animation = Globals.BIRD_TYPES[current_bird_selection]
	
	bird_selection_left.pressed.connect(ui_bird_changed.bind(-1))
	bird_selection_right.pressed.connect(ui_bird_changed.bind(1))
	
	GDSync.lobby_tag_changed.connect(start_match_synced)

func _process(_delta: float) -> void:
	bird_sprite.play()

func ui_bird_changed(pagination_direction: int) -> void:
	current_bird_selection = ((current_bird_selection + pagination_direction) + len(Globals.BIRD_TYPES)) % len(Globals.BIRD_TYPES)
	GDSync.player_set_data("bird_type", Globals.BIRD_TYPES[current_bird_selection])
	bird_sprite_container.tooltip_text = Globals.BIRD_TYPES[current_bird_selection]
	bird_sprite.animation = Globals.BIRD_TYPES[current_bird_selection]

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
	
