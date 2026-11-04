extends Control

@onready var lobby_code_input: TextEdit = $UIContainer/JoinLobbyUI/LobbyCodeEdit
@onready var join_lobby_button: Button = $UIContainer/JoinLobbyUI/JoinLobbyButton
@onready var create_lobby_button: Button = $UIContainer/CreateLobbyButton
@onready var no_lobby_alert: Label = $UIContainer/JoinLobbyUI/LobbyCodeEdit/NoLobbyLabel

func _ready() -> void:
	join_lobby_button.pressed.connect(ui_join_lobby)
	create_lobby_button.pressed.connect(ui_create_lobby)
	lobby_code_input.focus_entered.connect(no_lobby_alert.hide)
	
	GDSync.connected.connect(show)
	
	GDSync.lobby_created.connect(lobby_created)
	GDSync.lobby_creation_failed.connect(lobby_creation_failed)
	
	GDSync.lobby_joined.connect(lobby_joined)
	GDSync.lobby_join_failed.connect(lobby_join_failed)

func ui_join_lobby() -> void:
	join_lobby_button.disabled = true
	create_lobby_button.disabled = true
	GDSync.lobby_join(lobby_code_input.text)

func ui_create_lobby() -> void:
	join_lobby_button.disabled = true
	create_lobby_button.disabled = true
	GDSync.lobby_create(str(GDSync.get_client_id()))

func lobby_created(lobby_name: String) -> void:
	GDSync.lobby_join(lobby_name)

func lobby_creation_failed(lobby_name: String, _error: int) -> void:
	join_lobby_button.disabled = false
	create_lobby_button.disabled = false
	print("Failed to create lobby ", lobby_name)

func lobby_joined(lobby_name: String) -> void:
	Globals.state = Globals.GAME_STATES.LOBBY
	hide()

func lobby_join_failed(lobby_name: String, _error: int) -> void:
	join_lobby_button.disabled = false
	create_lobby_button.disabled = false
	print("Lobby join failed ", lobby_name)
	no_lobby_alert.show()
