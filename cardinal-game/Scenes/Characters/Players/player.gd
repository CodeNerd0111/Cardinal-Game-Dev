extends CharacterBody2D

@onready var _animated_sprite = $AnimatedSprite2D
@onready var _collision_shape = $CollisionShape2D

@export var speed: float
var bird_direction: int = 1

func _process(_delta):
	_animated_sprite.play_synced("Cardinal")

func _physics_process(delta: float) -> void:
	calculate_velocity()
	get_bird_direction()
	_animated_sprite.flip_h = bird_direction == -1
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
