extends Node

@warning_ignore_start("unused_signal")

signal player_bird_changed(bird_type_id: int)
signal coin_collected(coin: Node2D)

signal start_game(game_type: Globals.GAME_MODES, duration: float)
