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
	GDSync.lobby_received.connect(lobby_received)
	GDSync.lobby_join_failed.connect(lobby_join_failed)

func ui_join_lobby() -> void:
	join_lobby_button.disabled = true
	create_lobby_button.disabled = true
	GDSync.get_public_lobby(lobby_code_input.text)

func lobby_received(lobby: Dictionary) -> void:
	if lobby and lobby.get("Tags").get("in_lobby"):
		GDSync.lobby_join(lobby.get("Name"))
		GDSync.lobby_received.disconnect(lobby_received)
	else:
		lobby_join_failed()

func ui_create_lobby() -> void:
	join_lobby_button.disabled = true
	create_lobby_button.disabled = true
	GDSync.lobby_create(str(GDSync.get_client_id()))

func lobby_created(lobby_name: String) -> void:
	if Globals.state != Globals.GAME_STATES.TITLE:
		return
	GDSync.lobby_join(lobby_name)
	GDSync.lobby_set_tag("in_lobby", true)
	GDSync.lobby_created.disconnect(lobby_created)

func lobby_creation_failed(lobby_name: String, _error: int) -> void:
	join_lobby_button.disabled = false
	create_lobby_button.disabled = false
	print("Failed to create lobby ", lobby_name)

func lobby_joined(_lobby_name: String) -> void:
	Globals.state = Globals.GAME_STATES.LOBBY
	hide()
	GDSync.lobby_joined.disconnect(lobby_joined)

func lobby_join_failed(lobby_name: String = "", _error: int = 0) -> void:
	join_lobby_button.disabled = false
	create_lobby_button.disabled = false
	print("Lobby join failed ", lobby_name)
	no_lobby_alert.show()
