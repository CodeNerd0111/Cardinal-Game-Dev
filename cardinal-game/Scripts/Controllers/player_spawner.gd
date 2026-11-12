extends Node

@export var player_scene: PackedScene

func _ready() -> void:
	GDSync.client_left.connect(client_left)
	for client_id in GDSync.lobby_get_all_clients():
		add_player(client_id)

func add_player(client_id: int) -> void:
	var player: Node2D = player_scene.instantiate()
	add_child(player)
	player.name = str(client_id)
	GDSync.set_gdsync_owner(player, client_id)

func client_left(client_id: int) -> void:
	var player: Node2D = get_node_or_null(str(client_id))
	if player != null:
		player.queue_free()
