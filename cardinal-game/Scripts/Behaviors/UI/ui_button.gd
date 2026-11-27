extends Button

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hover_sound: AudioStreamPlayer = $HoverSound
@onready var click_sound: AudioStreamPlayer = $ClickSound

func _ready() -> void:
	mouse_entered.connect(hover_action)
	mouse_exited.connect(unhover_action)
	pressed.connect(click_action)

func hover_action() -> void:
	animation_player.play("hover")
	hover_sound.play()

func unhover_action() -> void:
	animation_player.play("unhover")

func click_action() -> void:
	animation_player.play("click")
	click_sound.play()
