extends Button

@export var bird_type: String
@onready var sprite = $AnimatedSprite2D

func _ready() -> void:
	sprite.play(bird_type)
	pressed.connect(on_pressed)
	GDSync.player_data_changed.connect(update_option)

func on_pressed() -> void:
	GDSync.player_set_data("bird_type", bird_type)

func update_option(client_id: int, key: String, value: Variant) -> void:
	if (client_id == GDSync.get_client_id() and key == "bird_type" and value == bird_type):
		disabled = true
		print(str(client_id) + " is now a " + bird_type)
	elif (client_id == GDSync.get_client_id() and key == "bird_type" and value != bird_type):
		disabled = false
