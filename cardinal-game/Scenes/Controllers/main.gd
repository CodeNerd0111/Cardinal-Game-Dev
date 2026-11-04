extends Node

func _ready() -> void:
	GDSync.connected.connect(connected)
	GDSync.connection_failed.connect(connection_failed)
	
	GDSync.start_multiplayer()
	
	Globals.state = Globals.GAME_STATES.LOADING
	Events.start_game.connect(start_game)

func connected() -> void:
	Globals.state = Globals.GAME_STATES.TITLE

func connection_failed(error: int) -> void:
	match(error):
		ENUMS.CONNECTION_FAILED.INVALID_PUBLIC_KEY:
			push_error("The public or private key you entered were invalid.")
		ENUMS.CONNECTION_FAILED.TIMEOUT:
			push_error("Unable to connect, please check your internet connection.")

func start_game(_game_mode: Globals.GAME_MODES, _duration: float):
	Globals.state = Globals.GAME_STATES.PLAYING
