
extends CharacterBody2D

@export var speed: float = 200.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sword_collision: CollisionShape2D = $SwordHitbox/CollisionShape2D
@onready var sword_hitbox: Area2D = $SwordHitbox

var facing_direction: String = "down"
var is_attacking: bool = false

# Tracks the hold-and-release thrust attack.
var thrust_hold_timer: float = 0.0
var thrust_hold_threshold: float = 0.20

# Precision thrust timing.
var precision_release_start: float = 0.80
var precision_release_end: float = 0.95

# Short forward burst for a successful precision release.
var precision_thrust_speed: float = 300.0
var precision_thrust_duration: float = 0.15
var precision_thrust_timer: float = 0.0
var is_precision_thrust: bool = false

var thrust_input_pending: bool = false
var is_thrust_preparing: bool = false
var is_thrust_releasing: bool = false
var thrust_direction: String = "right"

# Skewering and extraction states.
var is_skewering: bool = false
var is_extracting: bool = false
var skewered_enemy: Node2D = null

# Skewer damage and thrust tuning.

@export var skewer_initial_damage: int = 10
@export var skewer_tick_damage: int = 2
@export var skewer_tick_interval: float = 0.25
@export var thrust_block_stagger: float = 0.30
var skewer_tick_timer: float = 0.0
var thrust_stagger_timer: float = 0.0
var thrust_state_timer: float = 0.0
@export var thrust_hit_frame: int = 1
@export var thrust_reach: float = 50.0
@export var thrust_width: float = 10.0

# Controls the small push-and-pull movement while skewering.
var skewer_motion_time: float = 0.0
var skewer_motion_speed: float = 8.0
var skewer_motion_distance: float = 3.0
@export var skewer_contact_gap: float = 15.0


# Heavy stepping motion while preparing a thrust.
var thrust_step_time: float = 0.0
var thrust_step_speed: float = 4.5
var thrust_step_height: float = 3.0



# Combo tracking
var combo_step: int = 0
var completed_chains: int = 0
var combo_broken: bool = false
var successful_chain: bool = false
var combo_pressure_active: bool = false
var already_hit: bool = false

# Three complete chains give enemies a guard opportunity.
const MAX_PRESSURE_CHAINS: int = 3

var guard_triggered_this_reverse: bool = false

# Continuation window
var chain_grace_duration: float = 0.15
var chain_grace_timer: float = 0.0

# Recovery
var recovery_timer: float = 0.0
var recovery_duration: float = 0.0

# Hitstop
var hitstop_duration: float = 0.20
var hitstop_active: bool = false

# Block recoil
var block_recoil_velocity: Vector2 = Vector2.ZERO
var block_recoil_speed: float = 180.0
var block_recoil_friction: float = 800.0

@export var max_health: int = 100
var health: int = 100


# Initialises Romulus and calculates attack recovery.
func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)
	health = max_health

	var animation_name = "reverse_" + facing_direction
	var frame_count = sprite.sprite_frames.get_frame_count(animation_name)
	var animation_speed = sprite.sprite_frames.get_animation_speed(animation_name)

	recovery_duration = float(frame_count) / animation_speed


# Controls movement, attacks, combos and recovery.
func _physics_process(delta: float) -> void:
	block_recoil_velocity = block_recoil_velocity.move_toward(
		Vector2.ZERO,
		block_recoil_friction * delta
	)

	if recovery_timer > 0.0:
		recovery_timer = max(recovery_timer - delta, 0.0)

	if chain_grace_timer > 0.0:
		chain_grace_timer = max(chain_grace_timer - delta, 0.0)

		if chain_grace_timer <= 0.0:
			end_chain_pressure()
			notify_enemies_guard()

	# Recover from a blocked thrust without ordinary hitstop.
	if thrust_stagger_timer > 0.0:
		thrust_stagger_timer = maxf(thrust_stagger_timer - delta, 0.0)
		velocity = block_recoil_velocity
		move_and_slide()
		return

	# Keep Romulus committed until the sword is fully extracted.
	if is_extracting:
		velocity = Vector2.ZERO
		move_and_slide()
		thrust_state_timer -= delta
		if thrust_state_timer <= 0.0:
			finish_extraction()
		return

	# Work the embedded sword until backward input or enemy death.
	if is_skewering:
		velocity = Vector2.ZERO
		move_and_slide()
		var escape_input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if not is_instance_valid(skewered_enemy) or escape_input.dot(get_thrust_direction_vector()) < -0.5:
			start_extraction()
			return
		skewer_tick_timer -= delta
		
		if skewer_tick_timer <= 0.0:
			skewered_enemy.take_damage(skewer_tick_damage)
			skewer_tick_timer += maxf(skewer_tick_interval, 0.01)
		if not is_instance_valid(skewered_enemy) or skewered_enemy.get("health") <= 0:
			start_extraction()
			return
		skewer_motion_time += delta * skewer_motion_speed
		sprite.position = get_thrust_direction_vector() * sin(skewer_motion_time) * skewer_motion_distance
		return

	# Attack currently in progress.
	if is_attacking:
		velocity = block_recoil_velocity
		move_and_slide()
		update_attack_window()

		var last_frame = sprite.sprite_frames.get_frame_count(
			sprite.animation
		) - 1

		if sprite.animation.begins_with("reverse_"):
			if completed_chains >= MAX_PRESSURE_CHAINS:
				if sprite.frame == last_frame:
					trigger_pressure_guard()

		if Input.is_action_just_pressed("attack_light"):
			if sprite.frame == last_frame and not combo_broken:
				combo_step += 1
				successful_chain = true
				combo_pressure_active = true
				already_hit = false

				update_sword_hitbox()

				if combo_step % 2 == 1:
					completed_chains += 1
					guard_triggered_this_reverse = false
					sprite.play("reverse_" + facing_direction)
				else:
					sprite.play("halfslash_" + facing_direction)
			else:
				combo_broken = true

		return
	
	
	# Let the thrust finish without interruption.
	
	# Move Romulus forward during a precision thrust.
	if is_thrust_releasing:
		velocity = Vector2.ZERO

		if is_precision_thrust and precision_thrust_timer > 0.0:
			velocity = get_thrust_direction_vector() * precision_thrust_speed
			precision_thrust_timer = max(
				precision_thrust_timer - delta,
				0.0
			)

		move_and_slide()
		# Precision thrust contact is reserved for the next milestone.
		if not is_precision_thrust:
			update_attack_window()
			if sprite.frame == thrust_hit_frame:
				for body in sword_hitbox.get_overlapping_bodies():
					_on_sword_hitbox_body_entered(body)
					if not is_thrust_releasing:
						return
		thrust_state_timer -= delta
		if thrust_state_timer <= 0.0:
			finish_thrust()
		return


	# Movement and attack start.
	var direction = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	
	
	# A press during the combo grace window continues the slash immediately.
	if Input.is_action_just_pressed("attack_light"):
		if chain_grace_timer > 0.0 and not combo_broken:
			start_normal_slash()
			return

		# Outside a chain, wait to determine tap or hold.
		if recovery_timer <= 0.0:
			thrust_input_pending = true
			thrust_hold_timer = 0.0

	# Measure how long Square is held.
	if thrust_input_pending and Input.is_action_pressed("attack_light"):
		thrust_hold_timer += delta
		
		
		if thrust_hold_timer >= thrust_hold_threshold and not is_thrust_preparing:
			start_thrust_prepare()



	# A short tap starts the normal slash.
	
	# Release Square to perform the thrust.
	if Input.is_action_just_released("attack_light"):
		
		if is_thrust_preparing:
			is_thrust_preparing = false
			is_thrust_releasing = true
			thrust_input_pending = false

			# Check whether Square was released at the right moment.
			is_precision_thrust = (
				thrust_hold_timer >= precision_release_start
				and thrust_hold_timer <= precision_release_end
			)

			if is_precision_thrust:
				precision_thrust_timer = precision_thrust_duration
				print("PRECISION THRUST!")
			else:
				precision_thrust_timer = 0.0
				print("Normal thrust.")

			thrust_hold_timer = 0.0
			already_hit = false
			sprite.position = Vector2.ZERO
			update_thrust_hitbox()
			var release_animation = "thrust_release_" + thrust_direction
			sprite.sprite_frames.set_animation_loop(release_animation, false)
			sprite.play(release_animation)
			thrust_state_timer = animation_timeout(release_animation)
			return


		if thrust_input_pending:
			thrust_input_pending = false
			if thrust_hold_timer < thrust_hold_threshold:
				thrust_hold_timer = 0.0
				start_normal_slash()
				return

			thrust_hold_timer = 0.0




	
	# Normal movement or heavy thrust-stance strafing.
	var movement_direction = direction
	var movement_speed = speed

	if is_thrust_preparing:
		movement_speed = 45.0

		# Only one movement axis at a time.
		if abs(direction.x) >= abs(direction.y):
			movement_direction = Vector2(direction.x, 0)
		else:
			movement_direction = Vector2(0, direction.y)

	velocity = movement_direction * movement_speed + block_recoil_velocity
	move_and_slide()
	
	
	# Give the thrust stance slow, heavy stepping motion.
	if is_thrust_preparing and movement_direction.length() > 0.1:
		thrust_step_time += delta * thrust_step_speed
		sprite.position.y = -abs(sin(thrust_step_time)) * thrust_step_height
	else:
		thrust_step_time = 0.0
		sprite.position.y = move_toward(
			sprite.position.y,
			0.0,
			20.0 * delta
		)



	if direction.length() > 0.2 and not is_thrust_preparing:
		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				facing_direction = "right"
			else:
				facing_direction = "left"
		else:
			if direction.y > 0:
				facing_direction = "down"
			else:
				facing_direction = "up"

	
	if is_thrust_preparing:
		sprite.play("thrust_prepare_" + thrust_direction)
	elif direction != Vector2.ZERO:
		sprite.play("walk_" + facing_direction)
	else:
		sprite.play("idle_" + facing_direction)



# Finishes an attack and manages combo continuation.
func _on_animation_finished() -> void:
	
	if is_extracting:
		finish_extraction()
		return
	if is_thrust_releasing:
		finish_thrust()
		return

	if not is_attacking:
		return

	var finished_reverse = sprite.animation.begins_with("reverse_")

	is_attacking = false
	sword_collision.set_deferred("disabled", true)

	if finished_reverse and not combo_broken:
		if completed_chains >= MAX_PRESSURE_CHAINS:
			trigger_pressure_guard()

		chain_grace_timer = chain_grace_duration
		recovery_timer = 0.0
		combo_pressure_active = true
	else:
		chain_grace_timer = 0.0
		recovery_timer = recovery_duration
		end_chain_pressure()
		notify_enemies_guard()

	sprite.play("idle_" + facing_direction)


# Gives enemies a guard opportunity after three chains.
func trigger_pressure_guard() -> void:
	if guard_triggered_this_reverse:
		return

	guard_triggered_this_reverse = true
	notify_enemies_guard()
	completed_chains = 0

	print("Three chains completed! Enemy can guard.")


# Resets combo pressure without restricting future attacks.
func end_chain_pressure() -> void:
	combo_step = 0
	completed_chains = 0
	successful_chain = false
	combo_pressure_active = false
	guard_triggered_this_reverse = false


# Notifies nearby guard-reactive enemies.
func notify_enemies_guard() -> void:
	for enemy in get_tree().get_nodes_in_group("guard_reactive"):
		if enemy.has_method("reset_guard_opportunity"):
			enemy.reset_guard_opportunity()


# Handles sword damage and blocking reactions.
func _on_sword_hitbox_body_entered(body: Node2D) -> void:
	if body == self or not body.has_method("take_damage"):
		return
	if is_thrust_releasing:
		if not is_precision_thrust and not already_hit and sprite.frame == thrust_hit_frame:
			handle_normal_thrust_contact(body)
		return
	if not is_attacking:
		return

	if already_hit:
		return

	already_hit = true

	var damage = 10

	if combo_step % 2 == 1:
		damage = 18

	if body.has_method("take_damage"):

		if body.get("is_guarding") == true:
			print("Romulus's attack was BLOCKED!")

			# First blocked slash keeps the enemy guarding.
			if combo_step % 2 == 0:
				if body.has_method("hold_guard_for_reverse"):
					body.hold_guard_for_reverse()

			# Blocked reverse pushes the enemy farther away.
			else:
				if body.has_method("apply_guard_knockback"):
					var push_direction = (
						body.global_position - global_position
					)
					body.apply_guard_knockback(push_direction)

			apply_block_recoil(body.global_position)
			return

		body.take_damage(damage)
		apply_hitstop()

		if damage == 18 and body.has_method("restart_recovery"):
			body.restart_recovery()

		# Only normal attacks cause ordinary knockback.
		if damage == 10 and body.has_method("apply_knockback"):
			var push_direction = (
				body.global_position - global_position
			)
			body.apply_knockback(push_direction)


# Sets sword collision profiles for each facing direction.
func update_sword_hitbox() -> void:
	var blade_shape = sword_collision.shape as RectangleShape2D

	if blade_shape:
		if facing_direction == "up" or facing_direction == "down":
			blade_shape.size = Vector2(80, 45)
		else:
			blade_shape.size = Vector2(25, 100)

	match facing_direction:
		"up":
			sword_hitbox.position = Vector2(0, -35)
			sword_collision.rotation_degrees = 0

		"down":
			sword_hitbox.position = Vector2(0, 35)
			sword_collision.rotation_degrees = 0

		"left":
			sword_hitbox.position = Vector2(-55, 0)
			sword_collision.rotation_degrees = 90

		"right":
			sword_hitbox.position = Vector2(55, 0)
			sword_collision.rotation_degrees = 90


# Enables the hitbox only during the sword's impact frame.
func update_attack_window() -> void:
	if is_thrust_releasing:
		sword_collision.set_deferred("disabled", is_precision_thrust or already_hit or sprite.frame != thrust_hit_frame)
		return
	if not is_attacking:
		sword_collision.set_deferred("disabled", true)
		return

	var active_hit = false

	if sprite.animation.begins_with("halfslash_"):
		active_hit = sprite.frame == 4
	elif sprite.animation.begins_with("reverse_"):
		active_hit = sprite.frame == 2

	sword_collision.set_deferred("disabled", not active_hit)


# Freezes the sword animation briefly on successful damage.
func apply_hitstop() -> void:
	if hitstop_active:
		return

	hitstop_active = true

	var original_speed = sprite.speed_scale
	sprite.speed_scale = 0.0

	await get_tree().create_timer(hitstop_duration).timeout

	sprite.speed_scale = original_speed
	hitstop_active = false


# Pushes Romulus back after an enemy blocks.
func apply_block_recoil(enemy_position: Vector2) -> void:
	var push_direction = global_position - enemy_position

	if push_direction.length() > 0.0:
		block_recoil_velocity = (
			push_direction.normalized() * block_recoil_speed
		)


# Reduces Romulus's health when struck.
func take_damage(amount: int) -> void:
	health = max(health - amount, 0)
	flash_red()

	print("Romulus took ", amount, " damage!")
	print("Romulus HP: ", health, " / ", max_health)


# Flashes Romulus red briefly when hit.
func flash_red() -> void:
	sprite.modulate = Color.RED

	await get_tree().create_timer(0.12).timeout

	sprite.modulate = Color.WHITE
	

# Enters the right-facing thrust preparation stance.

# Enters the thrust preparation stance in any direction.
func start_thrust_prepare() -> void:
	is_thrust_preparing = true
	thrust_direction = facing_direction
	sprite.play("thrust_prepare_" + thrust_direction)

	

# Starts a normal slash or continues an existing chain.
func start_normal_slash() -> void:
	var continuing_chain = (
		chain_grace_timer > 0.0 and not combo_broken
	)

	is_attacking = true
	chain_grace_timer = 0.0
	already_hit = false
	combo_broken = false

	if continuing_chain:
		combo_step += 1
		successful_chain = true
		combo_pressure_active = true
	else:
		combo_step = 0
		completed_chains = 0
		successful_chain = false
		combo_pressure_active = false
		guard_triggered_this_reverse = false

	update_sword_hitbox()

	if combo_step % 2 == 1:
		sprite.play("reverse_" + facing_direction)
	else:
		sprite.play("halfslash_" + facing_direction)

	update_attack_window()

# Converts the locked thrust direction into movement.
func get_thrust_direction_vector() -> Vector2:
	match thrust_direction:
		"up":
			return Vector2.UP
		"down":
			return Vector2.DOWN
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT

	return Vector2.ZERO


# Sets a narrow, forward-only collision profile for normal thrusts.
# Sets the collision profile for each thrust direction.
func update_thrust_hitbox() -> void:
	var shape = sword_collision.shape as RectangleShape2D
	var reach = thrust_reach

	if thrust_direction == "up":
		reach = 30.0
	elif thrust_direction == "down":
		reach = 40.0

	if shape:
		shape.size = Vector2(reach, thrust_width)

	sword_collision.rotation_degrees = 90.0 if thrust_direction == "up" or thrust_direction == "down" else 0.0
	sword_hitbox.position = get_thrust_direction_vector() * (reach * 0.5 + 10.0)


# Calculates a fallback timeout in case an animation signal is missed.
func animation_timeout(animation_name: String) -> float:
	var duration = 0.0
	for i in range(sprite.sprite_frames.get_frame_count(animation_name)):
		duration += sprite.sprite_frames.get_frame_duration(animation_name, i)
	return duration / maxf(sprite.sprite_frames.get_animation_speed(animation_name) * absf(sprite.speed_scale), 0.01) + 0.10


# Restores control after a missed thrust or a completed precision lunge.
func finish_thrust() -> void:
	is_thrust_releasing = false
	is_precision_thrust = false
	precision_thrust_timer = 0.0
	velocity = Vector2.ZERO
	sword_collision.set_deferred("disabled", true)
	sprite.position = Vector2.ZERO
	sprite.play("idle_" + thrust_direction)


# Resolves a normal thrust against an enemy without using slash damage rules.
func handle_normal_thrust_contact(body: Node2D) -> void:
	if not body.has_method("begin_skewer") or not body.has_method("end_skewer"):
		return
	already_hit = true
	sword_collision.set_deferred("disabled", true)
	if body.get("is_guarding") == true:
		finish_thrust()
		apply_block_recoil(body.global_position)

		if body.has_method("apply_thrust_guard_pushback"):
			var push_direction = body.global_position - global_position
			body.apply_thrust_guard_pushback(push_direction)

		thrust_stagger_timer = thrust_block_stagger
		sprite.play("thrust_recoil_" + thrust_direction)
		print("Normal thrust blocked!")
		return


	if not body.begin_skewer():
		return
	snap_to_skewered_enemy(body)
	is_thrust_releasing = false
	is_precision_thrust = false
	precision_thrust_timer = 0.0
	is_skewering = true
	skewered_enemy = body

	skewer_tick_timer = maxf(skewer_tick_interval, 0.01)
	skewer_motion_time = 0.0
	velocity = Vector2.ZERO
	sprite.pause()
	sprite.position = Vector2.ZERO
	body.take_damage(skewer_initial_damage)
	print("Enemy skewered!")


# Dislodges the blade while keeping both bodies locked during extraction.
func start_extraction() -> void:
	is_skewering = false
	is_extracting = true
	sprite.position = Vector2.ZERO
	var extraction_animation = "thrust_extract_" + thrust_direction
	if not sprite.sprite_frames.has_animation(extraction_animation):
		# Other directions may not have dedicated extraction art yet.
		thrust_state_timer = 0.25
		return
	sprite.sprite_frames.set_animation_loop(extraction_animation, false)
	sprite.play(extraction_animation)
	thrust_state_timer = animation_timeout(extraction_animation)


# Unlocks both bodies and restores the idle animation.
func finish_extraction() -> void:
	if is_instance_valid(skewered_enemy):
		skewered_enemy.end_skewer()
	skewered_enemy = null
	is_extracting = false
	is_skewering = false
	finish_thrust()
	
# Maintains a consistent gap between Romulus and the skewered enemy.
func snap_to_skewered_enemy(enemy: Node2D) -> void:
	var direction = get_thrust_direction_vector()
	var distance = global_position.distance_to(enemy.global_position)

	var collision = move_and_collide(direction * distance, true)

	if collision and collision.get_collider() == enemy:
		var travel_distance = collision.get_travel().dot(direction)
		var snap_distance = travel_distance - skewer_contact_gap

		move_and_collide(direction * snap_distance)
