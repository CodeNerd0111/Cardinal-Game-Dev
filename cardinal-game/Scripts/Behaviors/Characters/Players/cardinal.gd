extends Player

func _ready() -> void:
	super()
	bird_type = "Cardinal"

func _physics_process(_delta: float) -> void:
	super(_delta)

func get_coin_value(_coin: Node2D) -> int:
	return 1
