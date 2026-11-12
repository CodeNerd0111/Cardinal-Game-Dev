extends Button

@export var bird_type: String
@onready var sprite = $AnimatedSprite2D

func _ready() -> void:
	sprite.play(bird_type)
	pressed.connect(on_pressed)

func on_pressed() -> void:
	GDSync.player_set_data("bird_type", bird_type)
