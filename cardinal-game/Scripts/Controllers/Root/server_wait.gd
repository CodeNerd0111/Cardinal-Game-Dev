extends Control

@onready var egg_icon = $Egg

func _ready() -> void:
	GDSync.start_multiplayer()
	Globals.previous_scene = name
	GDSync.connected.connect(get_tree().change_scene_to_file.bind("res://Scenes/Root/lobby_picker.tscn"))
	GDSync.connection_failed.connect(connection_failed)
	
	egg_icon.play("Cracking")

func connection_failed(error: int) -> void:
	match(error):
		ENUMS.CONNECTION_FAILED.INVALID_PUBLIC_KEY:
			push_error("The public or private key you entered were invalid.")
		ENUMS.CONNECTION_FAILED.TIMEOUT:
			push_error("Unable to connect, please check your internet connection.")
