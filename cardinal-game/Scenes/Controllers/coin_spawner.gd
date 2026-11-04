extends Node2D

@export var coin_instantiator: NodeInstantiator

@onready var spawn_timer: Timer = Timer.new()
@onready var spawn_cells: Array[Rect2] = [
	Rect2(0, 0, 50, 50)
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_child(spawn_timer)
	spawn_timer.timeout.connect(spawn_coins)
	Events.start_game.connect(start_game)

func start_game(_game_type: Globals.GAME_MODES, _duration: float) -> void:
	spawn_timer.start(randf_range(5, 10))
	for i in range(25):
		spawn_coins()

func spawn_coins() -> void:
	if !GDSync.is_host():
		return
	var coin: Node2D = coin_instantiator.instantiate_node()
	coin.position.x = randf_range(10, 3446)
	coin.position.y = randf_range(10, 1934)
	spawn_timer.start(randf_range(5, 10))
