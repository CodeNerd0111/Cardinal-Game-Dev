extends CellRandomizer

@export var coin_instantiator: NodeInstantiator

@onready var spawn_timer: Timer = Timer.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	initialize_grid(Vector2(Globals.AREA_WIDTH, Globals.AREA_HEIGHT), Vector2(8, 5), Vector2(50, 50))
	add_child(spawn_timer)
	Events.start_game.connect(start_game)

func start_game(_game_type: Globals.GAME_MODES, _duration: float) -> void:
	spawn_timer.timeout.connect(spawn_coins.bind(GDSync.lobby_get_player_count()))
	spawn_coins(GDSync.lobby_get_player_count())

func spawn_coins(n: int) -> void:
	if !GDSync.is_host():
		return
	var new_coin_positions = get_random_positions(n, get_all_coins())
	for pos in new_coin_positions:
		var coin: Node2D = coin_instantiator.instantiate_node()
		coin.position.x = pos.x
		coin.position.y = pos.y
	spawn_timer.start(randf_range(4, 10))

func get_all_coins() -> Array[Node2D]:
	var coins: Array[Node2D] = []
	for child in get_children():
		if child.is_in_group("coin"):
			coins.append(child)
	return coins
