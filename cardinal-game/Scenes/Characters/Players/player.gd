extends CharacterBody2D

@onready var _animated_sprite: SynchronizedAnimatedSprite2D = $AnimatedSprite2D
@onready var _collision_shape: CollisionPolygon2D = $CollisionShape2D
@onready var _camera: Camera2D = $Camera2D

@export var speed: float
@export var bird_type: String
var bird_direction: int = 1

var bird_types: Array[String] = ["Cardinal", "Blue Jay", "Raven"]

func _ready() -> void:
	GDSync.connect_gdsync_owner_changed(self, owner_changed)
	Events.player_bird_changed.connect(change_bird_type)
	Events.start_game.connect(start_game)
	Events.coin_collected.connect(coin_collected)

func owner_changed(owner_id: int):
	var is_owner: bool = GDSync.is_gdsync_owner(self)
	_camera.enabled = is_owner

func _process(_delta):
	_animated_sprite.play_synced(bird_type)

func _physics_process(delta: float) -> void:
	if !GDSync.is_gdsync_owner(self):
		return
	
	calculate_velocity()
	get_bird_direction()
	_animated_sprite.flip_h = bird_direction == 1
	_collision_shape.scale.x = bird_direction
	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)

func calculate_velocity() -> Vector2:
	var input_dir = Input.get_vector("Fly Left", "Fly Right", "Fly Up", "Fly Down")
	velocity = input_dir.normalized() * speed
	return velocity

# -1 for Left, 1 for Right
func get_bird_direction() -> int:
	if (velocity.x > 0):
		bird_direction = -1
	elif (velocity.x < 0):
		bird_direction = 1
	return bird_direction

func change_bird_type(bird_type_id: int) -> void:
	if GDSync.is_gdsync_owner(self):
		bird_type = bird_types[bird_type_id]

func start_game(_game_mode: Globals.GAME_MODES, _duration: float) -> void:
	GDSync.player_set_data("coins", 0)

func coin_collected(_coin: Node2D):
	# Will be different for crow...
	if GDSync.is_gdsync_owner(self):
		GDSync.player_set_data("coins", int(GDSync.player_get_data(GDSync.get_client_id(), "coins", 0)) + 1)
