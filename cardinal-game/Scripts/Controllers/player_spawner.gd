extends Node2D

@export var player_scenes: Dictionary[String, PackedScene]

func _ready() -> void:
	GDSync.client_left.connect(client_left)
	for client_id in GDSync.lobby_get_all_clients():
		add_player(client_id)

func add_player(client_id: int) -> void:
	var bird_type = GDSync.player_get_data(client_id, "bird_type")
	print(str(client_id) + " is being added as a " + bird_type)
	if bird_type != null and bird_type in player_scenes.keys():
		var player_scene = player_scenes[bird_type]
		var player: Node2D = player_scene.instantiate()
		add_child(player)
		player.name = str(client_id)
		player.position = Vector2(randi_range(100, Globals.AREA_WIDTH - 100), Globals.AREA_HEIGHT - 100)
		GDSync.set_gdsync_owner(player, client_id)
		print(str(client_id) + " has spawned.")

func client_left(client_id: int) -> void:
	var player: Node2D = get_node_or_null(str(client_id))
	if player != null:
		player.queue_free()
		print(str(client_id) + " has left.")

func get_players() -> Array[Node2D]:
	var players: Array[Node2D] = []
	for player in get_children():
		players.append(player)
	return players
