extends Node2D

@onready var collision_area: Area2D = $Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GDSync.expose_func(queue_free)
	collision_area.body_entered.connect(collected)

func collected(body: Node2D) -> void:
	if !GDSync.is_gdsync_owner(body):
		return
	GDSync.call_func_all(queue_free)
	Events.coin_collected.emit(self)
