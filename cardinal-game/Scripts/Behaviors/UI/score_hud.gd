extends Control

@onready var coin_label: Label = $TextureRect/CoinLabel
@onready var scoreboard_usernames: VFlowContainer = $Scoreboard/Usernames
@onready var scoreboard_scores:VFlowContainer = $Scoreboard/Scores

var player_scores: Dictionary[String, int]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.end_match.connect(hide)
	GDSync.player_data_changed.connect(update_scores)
	GDSync.client_left.connect(remove_player)
	for client_id in GDSync.lobby_get_all_clients():
		player_scores.set(GDSync.player_get_username(client_id), 0)
		update_scoreboard()

func update_scores(client_id: int, key: String, value: Variant) -> void:
	if key == "coins":
		player_scores.set(GDSync.player_get_username(client_id), int(value))
		update_scoreboard()
		if client_id == GDSync.get_client_id():
			coin_label.text = str(value)

func remove_player(client_id: int) -> void:
	player_scores.erase(GDSync.player_get_username(client_id))

func update_scoreboard() -> void:
	var usernames = player_scores.keys()
	usernames.sort_custom(
		func(x: String, y: String) -> bool: return player_scores[x] > player_scores[y]
		)
	for index in range(len(usernames)):
		var username_label: Label
		var score_label: Label
		if index < scoreboard_usernames.get_child_count():
			username_label = scoreboard_usernames.get_child(index)
			score_label = scoreboard_scores.get_child(index)
		else:
			username_label = Label.new()
			score_label = Label.new()
			score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			scoreboard_usernames.add_child(username_label)
			scoreboard_scores.add_child(score_label)
		username_label.text = usernames.get(index)
		score_label.text = str(player_scores.get(usernames.get(index)))
