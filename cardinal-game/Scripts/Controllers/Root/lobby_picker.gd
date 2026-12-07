extends Control

@onready var username_input: LineEdit = $ButtonsContainer/UsernameInput
@onready var create_lobby_button: Button = $ButtonsContainer/CreateLobbyButton
@onready var join_code_input: LineEdit = $ButtonsContainer/JoinCodeInput
@onready var join_lobby_button: Button = $ButtonsContainer/JoinLobbyButton
@onready var settings_button: Button = $ButtonsContainer/SettingsButton
@onready var credits_button: Button = $ButtonsContainer/CreditsButton
@onready var cancel_button: Button = $ButtonsContainer/CancelButton
@onready var no_lobby_alert: Label = $LobbyDoesNotExist
@onready var lobby_unjoinable_alert: Label = $LobbyCannotBeJoined
@onready var misc_error: Label = $MiscError

func _ready() -> void:
	join_lobby_button.pressed.connect(ui_join_lobby)
	create_lobby_button.pressed.connect(ui_create_lobby)
	join_code_input.focus_entered.connect(no_lobby_alert.hide)
	join_code_input.focus_entered.connect(lobby_unjoinable_alert.hide)
	join_code_input.focus_entered.connect(misc_error.hide)
	join_code_input.text_changed.connect(func(id): join_lobby_button.disabled = (id == ""))
	join_code_input.text_submitted.connect(func(_t): ui_join_lobby())
	cancel_button.pressed.connect(cancel)
	
	GDSync.lobby_created.connect(lobby_created)
	GDSync.lobby_creation_failed.connect(lobby_creation_failed)
	
	GDSync.lobby_joined.connect(lobby_joined)
	GDSync.lobby_received.connect(lobby_received)
	GDSync.lobby_join_failed.connect(lobby_join_failed)

func ui_join_lobby() -> void:
	if join_code_input.visible:
		join_lobby_button.disabled = true
		join_code_input.editable = false
		
		GDSync.get_public_lobby(join_code_input.text)
	else:
		join_lobby_button.disabled = true
		create_lobby_button.visible = false
		join_code_input.visible = true
		settings_button.visible = true
		credits_button.visible = false
		cancel_button.visible = true
		join_code_input.editable = true
		join_code_input.grab_focus()

func cancel() -> void:
	create_lobby_button.visible = true
	create_lobby_button.disabled = false
	join_code_input.visible = false
	join_lobby_button.visible = true
	join_lobby_button.disabled = false
	settings_button.visible = true
	credits_button.visible = true
	cancel_button.visible = false
	no_lobby_alert.hide()
	lobby_unjoinable_alert.hide()
	misc_error.hide()

func lobby_received(lobby: Dictionary) -> void:
	print(lobby)
	if lobby:
		if lobby.get("Open"):
			GDSync.lobby_join(lobby.get("Name"))
		else:
			join_lobby_button.disabled = false
			join_code_input.editable = true
			lobby_unjoinable_alert.show()
	else:
		join_lobby_button.disabled = false
		join_code_input.editable = true
		no_lobby_alert.show()

func ui_create_lobby() -> void:
	join_lobby_button.disabled = true
	create_lobby_button.disabled = true
	GDSync.lobby_create(str(GDSync.get_client_id()), "", true, 30)

func lobby_created(lobby_name: String) -> void:
	GDSync.lobby_get_player_limit()
	GDSync.lobby_join(lobby_name)

func lobby_creation_failed(lobby_name: String, _error: int) -> void:
	join_lobby_button.disabled = false
	create_lobby_button.disabled = false
	print("Failed to create lobby ", lobby_name)

func lobby_joined(_lobby_name: String) -> void:
	GDSync.player_set_username(username_input.text)
	Globals.previous_scene = name
	get_tree().change_scene_to_file("res://Scenes/Root/lobby.tscn")

func lobby_join_failed(_lobby_name: String, _error: int) -> void:
	join_lobby_button.disabled = false
	join_code_input.editable = true
	misc_error.show() 
