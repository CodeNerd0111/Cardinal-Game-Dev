extends Node

@warning_ignore_start("unused_signal")

signal player_bird_changed(bird_type_id: int)
signal coin_collected(coin: Node2D)
signal bird_bashed(basher_id: int, bashee_id: int, modifiers: Dictionary)

signal begin_match()
signal end_match()
