extends Player

func _ready() -> void:
	super()
	bird_type = "Cardinal"

func _physics_process(delta: float) -> void:
	super(delta)

func _process(delta: float) -> void:
	super(delta)

func get_coin_value(_coin: Node2D) -> int:
	return 1
