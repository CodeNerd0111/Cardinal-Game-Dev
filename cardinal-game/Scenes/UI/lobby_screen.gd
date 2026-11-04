extends Control

@onready var player_options = $PlayerOptions
@onready var host_options = $HostOptions
@onready var begin_match_button = $HostOptions/BeginMatchButton
@onready var game_mode_selector = $HostOptions/GameModeOptions
@onready var time_duration_selector = $HostOptions/TimeSelector
@onready var time_duration_label = $HostOptions/TimeSelector/TimeLabel
@onready var lobby_label = $LobbyIDLabel

func _ready() -> void:
	GDSync.expose_signal(Events.start_game)
	GDSync.lobby_joined.connect(init)
	GDSync.host_changed.connect(host_changed)
	
	for index in range(player_options.get_child_count()):
		var bird_option_button: Button = player_options.get_child(index)
		bird_option_button.pressed.connect(ui_player_bird_changed.bind(index))
	
	game_mode_selector.item_selected.connect(game_mode_selected)
	time_duration_selector.value_changed.connect(round_duration_changed)
	begin_match_button.pressed.connect(ui_start_game)
	
	Events.start_game.connect(func(_gm, _d): hide())

func init(lobby_name: String) -> void:
	show()
	lobby_label.text = "Lobby ID: %s" % lobby_name
	GDSync.lobby_joined.disconnect(init)

func host_changed(is_host : bool, _new_host_id : int):
	host_options.visible = is_host
	if (is_host):
		print("You are now the host!")

func ui_player_bird_changed(button_index: int):
	for index in range(player_options.get_child_count()):
		var bird_option_button: Button = player_options.get_child(index)
		bird_option_button.disabled = button_index == index
	Events.player_bird_changed.emit(button_index)

func game_mode_selected(index: int) -> void:
	time_duration_selector.visible = index == 0

func round_duration_changed(value: int) -> void:
	time_duration_label.text = "Round Duration: %02d:%02d" % [value / 60.0, value % 60]

func ui_start_game() -> void:
	hide()
	GDSync.lobby_set_tag("in_lobby", false)
	match game_mode_selector.selected:
		0:
			GDSync.emit_signal_remote_all(Events.start_game, Globals.GAME_MODES.TIMED, time_duration_selector.value)
