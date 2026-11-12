extends Player

func _ready() -> void:
	super()

func _physics_process(_delta: float) -> void:
	super(_delta)

func _process(_delta: float) -> void:
	_animated_sprite.play_synced("Cardinal")

func get_coin_value(_coin: Node2D) -> int:
	return 1
