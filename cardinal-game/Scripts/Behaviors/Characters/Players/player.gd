class_name Player
extends CharacterBody2D

var animated_sprite: SynchronizedAnimatedSprite2D
var collision_shape: CollisionPolygon2D
var dive_collision_shape: Area2D
var camera: Camera2D
var coin_instantiator: NodeInstantiator
var animation_player: SynchronizedAnimationPlayer
var nametag: Label
var audio_listener: AudioListener2D

var sfx_bird_bash: SynchronizedAudioStreamPlayer2D
var sfx_coin_collect: AudioStreamPlayer
var sfx_dive_start: AudioStreamPlayer
var sfx_diving: AudioStreamPlayer

var bird_direction: int = 1
var sprite_rotation: float = 0
var bird_type: String

var default_camera_smoothing: float = 16
var camera_smoothing_while_respawning: float = 4

var flying_acceleration: Vector2 = Vector2(3000, 6000)
var flying_speed: Vector2 = Vector2(500, 600)
var flying_speed_multiplier: float = 1

var stunned_acceleration: Vector2 = Vector2(1500, 3000)
var stunned_speed: Vector2 = Vector2(250, 300)
var stunned_speed_multiplier: float = 1
var stunned_time_secs: float = 2
var stun_timer: Timer

var dive_acceleration: Vector2 = Vector2(1000, 3000)
var dive_speed: Vector2 = Vector2(200, 1200)
var dive_speed_multiplier: float = 1
var dive_rotation_speed = 400
var dive_rotation_acceleration = 600
var dive_animation_frame = 1
var dive_cooldown_secs = 0.5
var dive_stun_secs = 3
var dive_cooldown_timer: Timer

enum PLAYER_STATES {
	FLYING, DIVING_START, DIVING, DIVING_RELEASE, STUNNED, RESPAWNING
}
var player_state: PLAYER_STATES = PLAYER_STATES.FLYING

var bash_modifiers: Dictionary
var coin_drop_buffer_secs: float = 0.5
var dive_stun_coin_modifier = -2

var respawn_timer: Timer
var respawn_time_secs: int = 5
var init_spawn_time_secs: int = 2

func _ready() -> void:
	animated_sprite = $AnimatedSprite2D
	animation_player = $AnimationPlayer
	collision_shape = $CollisionShape2D
	dive_collision_shape = $DiveCollisionShape
	coin_instantiator = $CoinInstantiator
	nametag = $NameTag
	sfx_bird_bash = $SFX/BirdBashSound
	sfx_coin_collect = $SFX/CoinCollectSound
	sfx_dive_start = $SFX/DiveStartSound
	sfx_diving = $SFX/DivingSound
	
	camera = Camera2D.new()
	add_child(camera)
	camera.limit_bottom = Globals.AREA_HEIGHT
	camera.limit_right = Globals.AREA_WIDTH
	camera.limit_left = 0
	camera.limit_top = 0
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = default_camera_smoothing
	
	stun_timer = Timer.new()
	stun_timer.timeout.connect(stun_timer.stop)
	add_child(stun_timer)
	
	dive_cooldown_timer = Timer.new()
	dive_cooldown_timer.timeout.connect(dive_cooldown_timer.stop)
	add_child(dive_cooldown_timer)
	
	respawn_timer = Timer.new()
	respawn_timer.timeout.connect(respawn_timer.stop)
	respawn_timer.wait_time = respawn_time_secs
	add_child(respawn_timer)
	
	audio_listener = AudioListener2D.new()
	
	dive_collision_shape.body_entered.connect(hit_on_dive)
	
	GDSync.expose_var(self, "sprite_rotation")
	GDSync.expose_var(self, "bird_direction")
	GDSync.expose_var(self, "player_state")
	GDSync.expose_var(respawn_timer, "time_left")
	GDSync.connect_gdsync_owner_changed(self, owner_changed)
	GDSync.expose_signal(Events.bird_bashed)
	Events.coin_collected.connect(coin_collected)
	Events.bird_bashed.connect(bird_bashed)
	Events.begin_match.connect(begin_match)
	Events.end_match.connect(end_match)
	
	player_state = PLAYER_STATES.RESPAWNING
	respawn_timer.start(init_spawn_time_secs)
	respawn_timer.paused = true

func begin_match() -> void:
	respawn_timer.paused = false

func end_match() -> void:
	if GDSync.is_gdsync_owner(self):
		GDSync.multiplayer_queue_free(self)

func owner_changed(owner_id: int) -> void:
	var is_owner: bool = GDSync.is_gdsync_owner(self)
	camera.enabled = is_owner
	nametag.visible = !is_owner
	if is_owner: audio_listener.make_current()
	else: audio_listener.clear_current()
	nametag.text = GDSync.player_get_username(owner_id)
	GDSync.player_set_data("coins", 0)
	GDSync.player_set_data("falls", 0)

func _process(_delta: float) -> void:
	if GDSync.is_gdsync_owner(self):
		GDSync.sync_var(self, "sprite_rotation")
		GDSync.sync_var(self, "bird_direction")
		GDSync.sync_var(self, "player_state")
		if sprite_rotation > 0:
			animated_sprite.set_frame_and_progress_synced(dive_animation_frame, 0)
		elif player_state == PLAYER_STATES.RESPAWNING:
			animated_sprite.play_synced("Egg")
			var timer_progress = 1 - respawn_timer.time_left / respawn_timer.wait_time
			animated_sprite.set_frame_and_progress_synced(int(timer_progress * 4), 0)
			bird_direction = 1
			sprite_rotation = 0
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
		var _collision = get_slide_collision(i)

func get_state() -> PLAYER_STATES:
	# Start diving when action pressed and requirements met.
	if Input.is_action_pressed("Dive") and player_state == PLAYER_STATES.FLYING and dive_cooldown_timer.is_stopped():
		return PLAYER_STATES.DIVING_START
	# Stop diving when action is not pressed and is currently diving.
	elif not Input.is_action_pressed("Dive") and player_state == PLAYER_STATES.DIVING:
		return PLAYER_STATES.DIVING_RELEASE
	# Set state to STUNNED if the stun timer is running
	elif not stun_timer.is_stopped():
		return PLAYER_STATES.STUNNED
	# Return to FLYING state after stun timer is stopped
	elif stun_timer.is_stopped() and player_state == PLAYER_STATES.STUNNED:
		return PLAYER_STATES.FLYING
	# Stunned if dive into the floor
	elif is_on_floor() and (player_state == PLAYER_STATES.DIVING or player_state == PLAYER_STATES.DIVING_RELEASE):
		return lose_coins_or_die(dive_stun_coin_modifier)
	elif player_state == PLAYER_STATES.RESPAWNING and respawn_timer.is_stopped():
		return PLAYER_STATES.FLYING
	else:
		return player_state

func player_state_action(delta: float) -> void:
	# Rotate the sprite to start diving. Once fully rotated, switch mode to DIVING
	if player_state == PLAYER_STATES.DIVING_START:
		sprite_rotation = move_toward(sprite_rotation, 90, delta * (dive_rotation_speed + dive_rotation_acceleration * delta))
		if sprite_rotation == 90:
			player_state = PLAYER_STATES.DIVING
			sfx_diving.play()
		if !sfx_dive_start.playing: sfx_dive_start.play()
	# Rotate the sprite back to stop diving. Once fully rotated, switch mode to FLYING and start the dive cooldown timer
	if player_state == PLAYER_STATES.DIVING_RELEASE:
		sfx_diving.stop()
		sprite_rotation = move_toward(sprite_rotation, 0, delta * (dive_rotation_speed + dive_rotation_acceleration * delta))
		if sprite_rotation == 0:
			player_state = PLAYER_STATES.FLYING
			dive_cooldown_timer.start(dive_cooldown_secs)
	# If stunned in interrupt, return rotation to normal.
	if player_state == PLAYER_STATES.STUNNED:
		animation_player.play_synced("Stunned")
		sfx_diving.stop()
		sprite_rotation = move_toward(sprite_rotation, 0, delta * (dive_rotation_speed + dive_rotation_acceleration * delta))
	if player_state != PLAYER_STATES.STUNNED and animation_player.is_playing() and animation_player.current_animation == "Stunned":
		animation_player.stop_synced()
	if player_state == PLAYER_STATES.RESPAWNING:
		sprite_rotation = 0
		bird_direction = 1
	else:
		camera.position_smoothing_speed = default_camera_smoothing
	# Activate collision shape while diving
	dive_collision_shape.monitoring = player_state == PLAYER_STATES.DIVING
	dive_collision_shape.monitorable = player_state == PLAYER_STATES.DIVING

func calculate_velocity(delta: float) -> Vector2:
	match player_state:
		PLAYER_STATES.FLYING:
			return calulate_velocity_flying(delta)
		PLAYER_STATES.DIVING:
			return calculate_velocity_diving(delta)
		PLAYER_STATES.DIVING_START:
			return calculate_velocity_diving(delta)
		PLAYER_STATES.STUNNED:
			return calculate_velocity_stunned(delta)
		PLAYER_STATES.RESPAWNING:
			return Vector2(0, 0)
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

func calculate_velocity_stunned(delta: float) -> Vector2:
	var input_dir = Input.get_vector("Fly Left", "Fly Right", "Fly Up", "Fly Down")
	var target_velocity: Vector2 = input_dir.normalized() * stunned_speed * stunned_speed_multiplier
	var new_velocity: Vector2 = Vector2(0, 0)
	new_velocity.x = move_toward(velocity.x, target_velocity.x, stunned_acceleration.x * delta)
	new_velocity.y = move_toward(velocity.y, target_velocity.y, stunned_acceleration.y * delta)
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
		sfx_coin_collect.play()
		GDSync.player_set_data("coins", int(GDSync.player_get_data(GDSync.get_client_id(), "coins", 0)) + get_coin_value(_coin))

func get_coin_value(_coin: Node2D) -> int:
	# TODO override in children if coin has more value due to ability tree benefits
	return 1

func hit_on_dive(body: Node2D) -> void:
	if body is Player and body.player_state == PLAYER_STATES.STUNNED or body.player_state == PLAYER_STATES.RESPAWNING:
		return
	if body != self and GDSync.is_gdsync_owner(self):
		player_state = PLAYER_STATES.DIVING_RELEASE
		velocity = body.global_position - global_position
		GDSync.emit_signal_remote_all(Events.bird_bashed, GDSync.get_client_id(), GDSync.get_gdsync_owner(body), bash_modifiers)

func bird_bashed(_basher_id: int, bashee_id: int, modifiers: Dictionary):
	if GDSync.get_client_id() == bashee_id and GDSync.is_gdsync_owner(self):
		player_state = lose_coins_or_die(modifiers.values().size())

func lose_coins_or_die(modifier: int) -> PLAYER_STATES:
	sfx_bird_bash.play_synced()
	sfx_diving.stop()
	sfx_dive_start.stop()
	var coins_to_drop = calculate_coin_drop_count(modifier)
	if coins_to_drop > 0:
		drop_coins(coins_to_drop)
		GDSync.player_set_data("coins", int(GDSync.player_get_data(GDSync.get_client_id(), "coins", 0)) - coins_to_drop)
		stun_timer.start(stunned_time_secs)
		return PLAYER_STATES.STUNNED
	else:
		position = Vector2(randi_range(100, Globals.AREA_WIDTH - 100), Globals.AREA_HEIGHT - 100)
		camera.position_smoothing_speed = camera_smoothing_while_respawning
		GDSync.player_set_data("falls", int(GDSync.player_get_data(GDSync.get_client_id(), "falls", 0)) + 1)
		respawn_timer.start(respawn_time_secs)
		return PLAYER_STATES.RESPAWNING

func calculate_coin_drop_count(modifier: int) -> int:
	var current_coins = int(GDSync.player_get_data(GDSync.get_client_id(), "coins", 0))
	return min(current_coins, ceilf(current_coins / ((log(current_coins) / log(4)) - modifier)))

func drop_coins(n: int):
	for i in range(n):
		var coin: RigidBody2D = coin_instantiator.instantiate_node()
		coin.wait_before_collectable(coin_drop_buffer_secs)
		GDSync.set_gdsync_owner(coin, GDSync.get_client_id())
		coin.global_position = global_position
		coin.freeze = false
		coin.apply_central_impulse(Vector2(randi_range(10000, 20000) * (-1 if (randf() < 0.5) else 1), -10000))
