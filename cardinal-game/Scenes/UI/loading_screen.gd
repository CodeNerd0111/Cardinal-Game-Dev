extends Control

func _ready() -> void:
	GDSync.connected.connect(hide)
	
