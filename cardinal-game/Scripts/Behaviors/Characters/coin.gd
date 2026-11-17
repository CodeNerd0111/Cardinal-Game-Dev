extends RigidBody2D

@onready var collision_area: Area2D = $Area2D

var disabled = false
var disabled_timer: Timer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GDSync.expose_func(queue_free)
	collision_area.body_entered.connect(collected)
	GDSync.expose_var(self, "disabled")

func wait_before_collectable(seconds: float) -> void:
	disabled = true
	GDSync.sync_var(self, "disabled")
	disabled_timer = Timer.new()
	add_child(disabled_timer)
	disabled_timer.start(seconds)
	disabled_timer.timeout.connect(
		func(): 
			disabled = false
			GDSync.sync_var(self, "disabled")
			disabled_timer.queue_free())

func collected(body: Node2D) -> void:
	if !GDSync.is_gdsync_owner(body) or disabled:
		return
	GDSync.call_func_all(queue_free)
	Events.coin_collected.emit(self)
