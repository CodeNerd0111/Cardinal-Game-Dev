class_name Player
extends CharacterBody2D

var animated_sprite: SynchronizedAnimatedSprite2D
var collision_shape: CollisionPolygon2D
var camera: Camera2D

var bird_direction: int = 1
var sprite_rotation: float = 0
var bird_type: String

var flying_acceleration: Vector2 = Vector2(3000, 6000)
var flying_speed: Vector2 = Vector2(500, 600)
var flying_speed_multiplier: float = 1

var stunned_speed_multiplier: float = 1
var stunned_time_secs: float = 2
var stun_timer: Timer

var dive_acceleration: Vector2 = Vector2(1000, 3000)
var dive_speed: Vector2 = Vector2(200, 1200)
var dive_speed_multiplier: float = 1
var dive_rotation_speed = 400
var dive_rotation_acceleration = 600
var dive_animation_frame = 1
var dive_cooldown_secs = 0.25
var dive_cooldown_timer: Timer

enum PLAYER_STATES {
	FLYING, DIVING_START, DIVING, DIVING_RELEASE, STUNNED
}
var player_state: PLAYER_STATES = PLAYER_STATES.FLYING

func _ready() -> void:
	animated_sprite = $AnimatedSprite2D
	collision_shape = $CollisionShape2D
	
	camera = Camera2D.new()
	add_child(camera)
	camera.limit_bottom = Globals.AREA_HEIGHT
	camera.limit_right = Globals.AREA_WIDTH
	camera.limit_left = 0
	camera.limit_top = 0
	
	stun_timer = Timer.new()
	stun_timer.timeout.connect(stun_timer.stop)
	add_child(stun_timer)
	
	dive_cooldown_timer = Timer.new()
	dive_cooldown_timer.timeout.connect(dive_cooldown_timer.stop)
	add_child(dive_cooldown_timer)
	
	GDSync.expose_var(self, "sprite_rotation")
	GDSync.expose_var(self, "bird_direction")
	GDSync.connect_gdsync_owner_changed(self, owner_changed)
	Events.coin_collected.connect(coin_collected)

func owner_changed(_owner_id: int) -> void:
	var is_owner: bool = GDSync.is_gdsync_owner(self)
	camera.enabled = is_owner
	GDSync.player_set_data("coins", 0)

func _process(_delta: float) -> void:
	if GDSync.is_gdsync_owner(self):
		GDSync.sync_var(self, "sprite_rotation")
		GDSync.sync_var(self, "bird_direction")
	if sprite_rotation > 0:
		animated_sprite.frame = dive_animation_frame
	else:
		animated_sprite.play_synced(bird_type)
	animated_sprite.flip_h = bird_direction == 1
	animated_sprite.rotation_degrees = sprite_rotation * bird_direction * -1
	collision_shape.scale.x = bird_direction
	collision_shape.rotation_degrees = sprite_rotation * bird_direction * -1

func _physics_process(delta: float) -> void:
	if !GDSync.is_gdsync_owner(self):
		return
	
	player_state = get_state()
	player_state_action(delta)
	get_bird_direction()
	
	velocity = calculate_velocity(delta)
	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)

func get_state() -> PLAYER_STATES:
	if Input.is_action_pressed("Dive") and player_state == PLAYER_STATES.FLYING and dive_cooldown_timer.is_stopped():
		return PLAYER_STATES.DIVING_START
	if not Input.is_action_pressed("Dive") and player_state == PLAYER_STATES.DIVING:
		return PLAYER_STATES.DIVING_RELEASE
	if not stun_timer.is_stopped():
		return PLAYER_STATES.STUNNED
	if stun_timer.is_stopped() and player_state == PLAYER_STATES.STUNNED:
		return PLAYER_STATES.FLYING
	else:
		return player_state

func player_state_action(delta: float) -> void:
	if player_state == PLAYER_STATES.DIVING_START:
		sprite_rotation = move_toward(sprite_rotation, 90, delta * (dive_rotation_speed + dive_rotation_acceleration * delta))
		if sprite_rotation == 90:
			player_state = PLAYER_STATES.DIVING
	if player_state == PLAYER_STATES.DIVING_RELEASE:
		sprite_rotation = move_toward(sprite_rotation, 0, delta * (dive_rotation_speed + dive_rotation_acceleration * delta))
		if sprite_rotation == 0:
			player_state = PLAYER_STATES.FLYING
			dive_cooldown_timer.start(dive_cooldown_secs)

func calculate_velocity(delta: float) -> Vector2:
	match player_state:
		PLAYER_STATES.FLYING:
			return calulate_velocity_flying(delta)
		PLAYER_STATES.DIVING:
			return calculate_velocity_diving(delta)
		PLAYER_STATES.DIVING_START:
			return calculate_velocity_diving(delta)
		_:
			return velocity

func calulate_velocity_flying(delta: float) -> Vector2:
	var input_dir = Input.get_vector("Fly Left", "Fly Right", "Fly Up", "Fly Down")
	var target_velocity: Vector2 = input_dir.normalized() * flying_speed * flying_speed_multiplier
	var new_velocity: Vector2 = Vector2(0, 0)
	new_velocity.x = move_toward(velocity.x, target_velocity.x, flying_acceleration.x * delta)
	new_velocity.y = move_toward(velocity.y, target_velocity.y, flying_acceleration.y * delta)
	return new_velocity

func calculate_velocity_diving(delta: float) -> Vector2:
	var input_dir = Input.get_vector("Fly Left", "Fly Right", "Fly Up", "Fly Down")
	var target_velocity: Vector2 = Vector2(
		input_dir.normalized().x * dive_speed.x * dive_speed_multiplier,
		Vector2.DOWN.y * dive_speed.y * dive_speed_multiplier
	)
	var new_velocity: Vector2 = Vector2(0, 0)
	new_velocity.x = move_toward(velocity.x, target_velocity.x, dive_acceleration.x * delta)
	new_velocity.y = move_toward(velocity.y, target_velocity.y, dive_acceleration.y * delta)
	return new_velocity

# -1 for Left, 1 for Right
func get_bird_direction() -> int:
	var input_dir = Input.get_vector("Fly Left", "Fly Right", "Fly Up", "Fly Down")
	if (input_dir.x > 0):
		bird_direction = -1
	elif (input_dir.x < 0):
		bird_direction = 1
	return bird_direction

func coin_collected(_coin: Node2D) -> void:
	if GDSync.is_gdsync_owner(self):
		GDSync.player_set_data("coins", int(GDSync.player_get_data(GDSync.get_client_id(), "coins", 0)) + get_coin_value(_coin))

func get_coin_value(_coin: Node2D) -> int:
	return 1
