extends Control

@onready var LobbyCodeInput: TextEdit = $UIContainer/JoinLobbyUI/LobbyCodeEdit
@onready var JoinLobbyButton: Button = $UIContainer/JoinLobbyUI/JoinLobbyButton
@onready var CreateLobbyButton: Button = $UIContainer/CreateLobbyButton
@onready var NoLobbyAlert: Label = $UIContainer/JoinLobbyUI/LobbyCodeEdit/NoLobbyLabel

func _ready() -> void:
	JoinLobbyButton.pressed.connect(ui_join_lobby)
	CreateLobbyButton.pressed.connect(ui_create_lobby)
	LobbyCodeInput.focus_entered.connect(NoLobbyAlert.hide)
	
	GDSync.connected.connect(show)
	
	GDSync.lobby_created.connect(lobby_created)
	GDSync.lobby_creation_failed.connect(lobby_creation_failed)
	
	GDSync.lobby_joined.connect(lobby_joined)
	GDSync.lobby_join_failed.connect(lobby_join_failed)

func ui_join_lobby() -> void:
	GDSync.lobby_join(LobbyCodeInput.text)

func ui_create_lobby() -> void:
	GDSync.lobby_create(str(GDSync.get_client_id()))

func lobby_created(lobby_name: String) -> void:
	print("Created lobby ", lobby_name)
	GDSync.lobby_join(lobby_name)
	hide()

func lobby_creation_failed(lobby_name: String, _error: int) -> void:
	print("Failed to create lobby ", lobby_name)

func lobby_joined(lobby_name: String) -> void:
	print("Joined lobby ", lobby_name)
	hide()

func lobby_join_failed(lobby_name: String, _error: int) -> void:
	print("Lobby join failed ", lobby_name)
	NoLobbyAlert.show()
