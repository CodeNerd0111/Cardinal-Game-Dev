class_name Player
extends CharacterBody2D

var _animated_sprite: SynchronizedAnimatedSprite2D
var _collision_shape: CollisionPolygon2D
var _camera: Camera2D

var base_speed: float = 600
var bird_direction: int = 1
var speed_multiplier: float = 1

func _ready() -> void:
	_animated_sprite = $AnimatedSprite2D
	_collision_shape = $CollisionShape2D
	_camera = $Camera2D
	
	GDSync.connect_gdsync_owner_changed(self, owner_changed)
	Events.coin_collected.connect(coin_collected)

func owner_changed(owner_id: int):
	var is_owner: bool = GDSync.is_gdsync_owner(self)
	_camera.enabled = is_owner
	GDSync.player_set_data("coins", 0)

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
	velocity = input_dir.normalized() * base_speed * speed_multiplier
	return velocity

# -1 for Left, 1 for Right
func get_bird_direction() -> int:
	if (velocity.x > 0):
		bird_direction = -1
	elif (velocity.x < 0):
		bird_direction = 1
	return bird_direction

func coin_collected(_coin: Node2D) -> void:
	if GDSync.is_gdsync_owner(self):
		GDSync.player_set_data("coins", int(GDSync.player_get_data(GDSync.get_client_id(), "coins", 0)) + get_coin_value(_coin))

func get_coin_value(_coin: Node2D) -> int:
	return 1
