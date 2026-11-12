extends Player

func _ready() -> void:
	super()

func _physics_process(_delta: float) -> void:
	super(_delta)

func _process(_delta: float) -> void:
	_animated_sprite.play_synced("Blue Jay")

func calculate_velocity() -> Vector2:
	return super()

func get_bird_direction() -> int:
	return super()

func coin_collected(_coin: Node2D) -> void:
	super(_coin)

func get_coin_value(_coin: Node2D) -> int:
	return 1
