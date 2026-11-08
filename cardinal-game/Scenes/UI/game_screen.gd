extends Control

@onready var coin_label: Label = $CoinLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.start_game.connect(func(_gm,_d): show())
	GDSync.player_data_changed.connect(update_scoreboard)

func update_scoreboard(client_id: int, key: String, value: Variant) -> void:
	if client_id == GDSync.get_client_id() and key == "coins":
		coin_label.text = "Coins: %s" % str(value)
