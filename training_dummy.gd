
extends CharacterBody2D

@export var enemy_ai_enabled: bool = true

@onready var visual: Polygon2D = $Polygon2D
@onready var player: Node2D = get_parent().get_node_or_null("Player")

@export var max_health: int = 100
var health: int = 100

# Enemy knockback
@export var knockback_speed: float = 100.0
@export var knockback_friction: float = 900.0
var knockback_velocity: Vector2 = Vector2.ZERO

# Tracks knockback caused by thrust preparation contact.
var is_stance_knockback: bool = false

# Enemy movement
@export var detection_range: float = 240.0
@export var movement_speed: float = 65.0
@export var stopping_distance: float = 55.0

# Enemy attack
@export var attack_range: float = 65.0
@export var attack_damage: int = 10
@export var attack_windup: float = 0.3
@export var attack_cooldown: float = 1.2

var is_attacking: bool = false
var is_striking: bool = false
@export var strike_duration: float = 0.12
var attack_cooldown_timer: float = 0.0
var attack_id: int = 0

# Recovery after taking damage
@export var recovery_duration: float = 0.150
var recovery_timer: float = 0.0

# Jailing after overhead knockback
@export var jail_duration: float = 0.35
var jail_timer: float = 0.0

# Enemy guarding
var is_guarding: bool = false
var can_guard_again: bool = true
var player_in_range: bool = false

@export var guard_duration: float = 0.65

# Guarded two-slash combination
@export var combo_guard_hold_duration: float = 0.85
@export var guard_knockback_speed: float = 220.0

var combo_guard_hold_timer: float = 0.0

# Experimental three-hit counter
var consecutive_hits: int = 0
var consecutive_hit_timer: float = 0.0
@export var consecutive_hit_window: float = 1.0

# Training mode
var f_key_held: bool = false

# Three-hit combo testing mode.
var c_key_held: bool = false
var combo_only_mode: bool = false
@export var combo_windup: float = 0.80
@export var combo_interval: float = 0.80
@export var combo_cooldown: float = 1.50

var normal_color: Color = Color(0.55, 0.27, 0.07)
var is_skewered: bool = false
var is_precision_carried: bool = false
# Locks the contact-time guard state for carry and deflection alike.
var precision_impact_active: bool = false
var precision_knockback_active: bool = false
@export var precision_knockback_speed: float = 350.0
@export var precision_stagger_duration: float = 0.40
var precision_stagger_timer: float = 0.0
var guard_generation: int = 0
var skewer_shake_distance: float = 2.0
var original_visual_position: Vector2


# Initialises the training dummy.
func _ready() -> void:
	original_visual_position = visual.position
	add_to_group("guard_reactive")
	health = max_health


# Handles training mode, movement, combat and guard timers.
func _physics_process(delta: float) -> void:
		# Toggle three-hit combo-only mode with C.
	if Input.is_key_pressed(KEY_C):
		if not c_key_held:
			c_key_held = true
			combo_only_mode = not combo_only_mode

			is_attacking = false
			attack_id += 1
			attack_cooldown_timer = 0.0

			if combo_only_mode:
				set_guard(false)

			print("Combo-only mode: ", combo_only_mode)
	else:
		c_key_held = false
		
	# Toggle training mode with F.
	if Input.is_key_pressed(KEY_F):
		if not f_key_held:
			f_key_held = true
			enemy_ai_enabled = not enemy_ai_enabled

			if not enemy_ai_enabled:
				is_attacking = false
				attack_id += 1

				if not precision_impact_active and not precision_knockback_active and not is_stance_knockback:
					is_guarding = false
					knockback_velocity = Vector2.ZERO
				velocity = Vector2.ZERO

				jail_timer = 0.0
				combo_guard_hold_timer = 0.0

				if not precision_impact_active:
					visual.color = normal_color

			else:
				can_guard_again = true

				if player_in_range:
					guard_briefly()
	else:
		f_key_held = false

	# A lodged sword prevents all movement and attacks, even in training mode.
	if is_skewered:
		velocity = Vector2.ZERO

		visual.position = original_visual_position + Vector2(
			randf_range(-skewer_shake_distance, skewer_shake_distance),
			randf_range(-skewer_shake_distance, skewer_shake_distance)
		)

		return

	# Prevents independent movement and attacks during precision carry.
	if is_precision_carried:
		velocity = Vector2.ZERO
		return
	# Precision knockback is physical movement, even with training AI off.
	# Unlike ordinary overhead knockback, it does not trigger the chain jail.
	if precision_knockback_active:
		velocity = knockback_velocity
		move_and_slide()
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, knockback_friction * delta)
		if knockback_velocity == Vector2.ZERO:
			precision_knockback_active = false
			velocity = Vector2.ZERO
		return

	# A deflected enemy remains in its impact state until the lunge ends.
	if precision_impact_active:
		velocity = Vector2.ZERO
		return

	# Brief neutral stagger after precision knockback.
	if precision_stagger_timer > 0.0:
		precision_stagger_timer = maxf(precision_stagger_timer - delta, 0.0)
		velocity = Vector2.ZERO
		return
	
	# Stance knockback without prolonged enemy stagger.
	if is_stance_knockback:
		velocity = knockback_velocity
		move_and_slide()
		knockback_velocity = knockback_velocity.move_toward(
			Vector2.ZERO, knockback_friction * delta
		)

		if knockback_velocity == Vector2.ZERO:
			is_stance_knockback = false
			velocity = Vector2.ZERO
			recovery_timer = 0.0
			jail_timer = 0.0
			attack_cooldown_timer = 0.0

		return
		
	# Training mode disables enemy AI.
	if not enemy_ai_enabled:
		velocity = Vector2.ZERO
		return

	# Count down damage recovery.
	if recovery_timer > 0.0:
		recovery_timer = max(recovery_timer - delta, 0.0)

	# Count down jailing.
	if jail_timer > 0.0:
		jail_timer = max(jail_timer - delta, 0.0)

	# Keep guard raised during the blocked combo.
	if combo_guard_hold_timer > 0.0:
		combo_guard_hold_timer = max(
			combo_guard_hold_timer - delta,
			0.0
		)

		if combo_guard_hold_timer <= 0.0 and is_guarding:
			set_guard(false)

	# Reset the experimental consecutive-hit counter.
	if consecutive_hit_timer > 0.0:
		consecutive_hit_timer = max(
			consecutive_hit_timer - delta,
			0.0
		)

		if consecutive_hit_timer <= 0.0:
			consecutive_hits = 0

	# Count down attack cooldown.
	if attack_cooldown_timer > 0.0:
		attack_cooldown_timer = max(
			attack_cooldown_timer - delta,
			0.0
		)

	# Guarding prevents actions unless knockback is active.
	if is_guarding and knockback_velocity.length() <= 0.0:
		velocity = Vector2.ZERO
		return

	# Process normal or guarded knockback.
	if knockback_velocity.length() > 0.0:
		velocity = knockback_velocity
		move_and_slide()

		knockback_velocity = knockback_velocity.move_toward(
			Vector2.ZERO,
			knockback_friction * delta
		)

		# Jail after an unblocked overhead knockback.
		if knockback_velocity == Vector2.ZERO and not is_guarding:
			jail_timer = jail_duration

		return

	# Recovery and jailing prevent movement and attacks.
	if recovery_timer > 0.0 or jail_timer > 0.0:
		velocity = Vector2.ZERO
		return

		# Close the distance during a three-hit combo.
	if is_attacking:
		velocity = Vector2.ZERO

		if combo_only_mode and is_instance_valid(player):
			var distance_to_player = global_position.distance_to(player.global_position)

			if distance_to_player > stopping_distance:
				velocity = global_position.direction_to(player.global_position) * movement_speed
				move_and_slide()

		return

	if not is_instance_valid(player):
		velocity = Vector2.ZERO
		return

	var distance = global_position.distance_to(
		player.global_position
	)

	# Attack Romulus when close enough.
	if distance <= attack_range and attack_cooldown_timer <= 0.0:
		velocity = Vector2.ZERO

		if combo_only_mode:
			perform_enemy_combo()
		else:
			attack_player()

		return

	# Chase Romulus within detection range.
	if distance <= detection_range and distance > stopping_distance:
		var direction = (
			player.global_position - global_position
		).normalized()

		velocity = direction * movement_speed
		move_and_slide()
	else:
		velocity = Vector2.ZERO


# Attacks Romulus after a short windup.
func attack_player() -> void:
	if (
		not enemy_ai_enabled
		or is_attacking
		or is_guarding
		or jail_timer > 0.0
		or recovery_timer > 0.0
	):
		return

	is_attacking = true
	velocity = Vector2.ZERO

	attack_id += 1
	var current_attack_id = attack_id

	print("Enemy begins attack!")

	await get_tree().create_timer(attack_windup).timeout

	# Cancel attacks interrupted by damage or stun.
	if (
		not enemy_ai_enabled
		or current_attack_id != attack_id
		or not is_attacking
		or is_guarding
		or jail_timer > 0.0
		or recovery_timer > 0.0
	):
		return

	await execute_strike(current_attack_id)

	if attack_id != current_attack_id:
		return

	is_attacking = false
	attack_cooldown_timer = attack_cooldown


# Reduces dummy health and cancels attacks when damaged.
func take_damage(amount: int) -> void:
	if is_guarding and enemy_ai_enabled:
		print("BLOCKED! Dummy health: ", health, " / ", max_health)
		return

	var actual_damage = min(amount, health)
	health = max(health - amount, 0)

	if actual_damage > 0:
		is_attacking = false
		attack_id += 1
		attack_cooldown_timer = attack_cooldown

		recovery_timer = recovery_duration

		consecutive_hits += 1
		consecutive_hit_timer = consecutive_hit_window

		print("Consecutive hits: ", consecutive_hits)

		flash_red()

	# Keep hit feedback in inactive training mode.
	if not enemy_ai_enabled and actual_damage == 0:
		flash_red()

	print("Damage dealt: ", actual_damage)
	print("Dummy health: ", health, " / ", max_health)
	print("----------------")


# Briefly flashes the dummy red after a hit.
func flash_red() -> void:
	visual.color = Color.RED

	await get_tree().create_timer(0.08).timeout

	if is_guarding and (enemy_ai_enabled or precision_impact_active):
		visual.color = Color.YELLOW
	else:
		visual.color = normal_color


# Pushes the dummy after an unblocked overhead slash.
func apply_knockback(direction: Vector2) -> void:
	if not enemy_ai_enabled or is_guarding:
		return

	if direction.length() > 0.0:
		knockback_velocity = (
			direction.normalized() * knockback_speed
		)


# Changes the dummy's guarding state.
func set_guard(active: bool) -> void:
	# Timers and detection signals cannot change guard during a precision reaction.
	if precision_impact_active or precision_knockback_active or precision_stagger_timer > 0.0:
		return
	if not enemy_ai_enabled:
		is_guarding = false
		visual.color = normal_color
		return

	if active and (is_attacking or is_skewered or is_stance_knockback):
		return

	is_guarding = active

	if is_guarding:
		velocity = Vector2.ZERO
		knockback_velocity = Vector2.ZERO
		visual.color = Color.YELLOW
	else:
		combo_guard_hold_timer = 0.0
		visual.color = normal_color


# Raises the dummy's guard temporarily.
func guard_briefly() -> void:
	if combo_only_mode:
		return
	if (
		not enemy_ai_enabled
		or is_guarding
		or is_attacking
		or not can_guard_again
		or is_skewered
		or is_stance_knockback
		or precision_impact_active
		or precision_knockback_active
		or precision_stagger_timer > 0.0
	):
		return

	can_guard_again = false
	set_guard(true)
	guard_generation += 1
	var current_guard_generation = guard_generation

	await get_tree().create_timer(guard_duration).timeout
	if current_guard_generation != guard_generation:
		return

	# A blocked combo can extend the normal guard window.
	if is_guarding and combo_guard_hold_timer <= 0.0:
		set_guard(false)


# Maintains guard after blocking the overhead slash.
func hold_guard_for_reverse() -> void:
	if not enemy_ai_enabled or not is_guarding:
		return

	combo_guard_hold_timer = combo_guard_hold_duration

	print("Enemy holds guard for reverse slash!")


# Pushes a guarding dummy after the blocked reverse slash.
func apply_guard_knockback(direction: Vector2) -> void:
	if not enemy_ai_enabled or not is_guarding:
		return

	# Only use stronger knockback during a guarded combo.
	if combo_guard_hold_timer <= 0.0:
		return

	if direction.length() > 0.0:
		knockback_velocity = (
			direction.normalized() * guard_knockback_speed
		)

		print("Blocked reverse! Strong guard knockback!")


# Gives the dummy another guarding opportunity.
func reset_guard_opportunity() -> void:
	if not enemy_ai_enabled:
		return

	can_guard_again = true

	if player_in_range and not is_guarding and not is_attacking:
		guard_briefly()


# Detects Romulus entering guarding range.
func _on_guard_detection_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		player_in_range = true

		if enemy_ai_enabled:
			guard_briefly()


# Detects Romulus leaving guarding range.
func _on_guard_detection_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		player_in_range = false
		can_guard_again = true


# Reserved forced guard experiment; deliberately unused.
func force_guard_after_three_hits() -> void:
	if not enemy_ai_enabled:
		return

	consecutive_hits = 0
	consecutive_hit_timer = 0.0

	is_attacking = false
	attack_id += 1
	attack_cooldown_timer = attack_cooldown

	velocity = Vector2.ZERO
	knockback_velocity = Vector2.ZERO

	can_guard_again = false
	set_guard(true)

	print("Three consecutive hits! Forced guard activated!")

	await get_tree().create_timer(guard_duration).timeout

	if is_guarding and combo_guard_hold_timer <= 0.0:
		set_guard(false)


# Restarts recovery after a successful hit.
func restart_recovery() -> void:
	recovery_timer = recovery_duration


# Locks the dummy and cancels any pending attack when a sword embeds.
func begin_skewer() -> bool:
	if is_skewered or is_guarding or health <= 0:
		return false
	is_skewered = true
	is_stance_knockback = false
	is_attacking = false
	attack_id += 1
	velocity = Vector2.ZERO
	knockback_velocity = Vector2.ZERO
	return true


# Restores enemy behaviour after the blade has been extracted.
# Restores enemy behaviour after the blade is extracted.
func end_skewer() -> void:
	is_skewered = false
	visual.position = original_visual_position
	recovery_timer = recovery_duration
	attack_cooldown_timer = attack_cooldown

# Pushes the guarding enemy back after blocking a thrust.
func apply_thrust_guard_pushback(direction: Vector2) -> void:
	if not enemy_ai_enabled or not is_guarding:
		return

	knockback_velocity = direction.normalized() * 80.0
# Snapshot the guard state, cancel attacks and resolve damage exactly once.
func begin_precision_impact(damage: int) -> void:
	is_stance_knockback = false
	var blocked = is_guarding
	precision_impact_active = true
	precision_knockback_active = false
	precision_stagger_timer = 0.0
	guard_generation += 1
	is_attacking = false
	attack_id += 1
	velocity = Vector2.ZERO
	knockback_velocity = Vector2.ZERO
	jail_timer = 0.0
	recovery_timer = 0.0

	if blocked:
		visual.color = Color.YELLOW
		print("Precision thrust BLOCKED — no damage.")
	else:
		take_damage(damage)


# Central contact: Romulus controls the enemy's movement.
func begin_precision_carry(damage: int) -> void:
	begin_precision_impact(damage)
	is_precision_carried = true


# Off-centre contact: start the existing fixed-angle knockback immediately.
func apply_precision_deflection(direction: Vector2, damage: int) -> void:
	begin_precision_impact(damage)
	precision_knockback_active = true
	knockback_velocity = direction.normalized() * precision_knockback_speed


# End the guard lock and enter neutral stagger, without ordinary combo jailing.
func finish_precision_impact() -> void:
	precision_impact_active = false
	is_precision_carried = false
	is_guarding = false
	combo_guard_hold_timer = 0.0
	visual.color = normal_color
	is_attacking = false
	recovery_timer = 0.0
	jail_timer = 0.0
	precision_stagger_timer = precision_stagger_duration


# Central enemies launch forward as soon as the lunge ends.
func end_precision_carry(direction: Vector2) -> void:
	finish_precision_impact()
	precision_knockback_active = true
	knockback_velocity = direction.normalized() * precision_knockback_speed


# Deflected enemies keep their existing movement; do not launch them twice.
func end_precision_deflection() -> void:
	finish_precision_impact()
	
# Applies damage and knockback from unguarded thrust preparation contact.
func apply_stance_contact(direction: Vector2, damage: int, force: float) -> void:
	if is_guarding or is_attacking or is_stance_knockback or is_skewered:
		return
	if precision_impact_active or precision_knockback_active or precision_stagger_timer > 0.0:
		return

	take_damage(damage)
	is_stance_knockback = true
	knockback_velocity = direction.normalized() * force
	
	# Performs three consecutive attacks with orange warning flashes.
func perform_enemy_combo() -> void:
	if is_attacking or not enemy_ai_enabled:
		return

	is_attacking = true
	attack_id += 1
	var current_attack_id = attack_id

	for hit in range(1, 4):
		if not is_attacking or attack_id != current_attack_id:
			return

		velocity = Vector2.ZERO
		visual.color = Color.ORANGE
		print("Combo attack: ", hit)

		await get_tree().create_timer(combo_windup).timeout

		if not is_attacking or attack_id != current_attack_id:
			return

		visual.color = normal_color

		await execute_strike(current_attack_id)

		if not is_attacking or attack_id != current_attack_id:
			return

		if hit < 3:
			await get_tree().create_timer(combo_interval).timeout

	is_attacking = false
	visual.color = normal_color
	attack_cooldown_timer = combo_cooldown
	
# Active attack contact window.
func execute_strike(current_attack_id: int) -> void:
	is_striking = true
	var remaining_time: float = strike_duration

	while remaining_time > 0.0:
		if not is_attacking or attack_id != current_attack_id:
			break

		if is_instance_valid(player):
			var distance = global_position.distance_to(player.global_position)

			if distance <= attack_range:
				if player.get("is_thrust_preparing") == true:
					player.handle_stance_deflection(self)
				else:
					player.take_damage(attack_damage)

				break

		await get_tree().physics_frame
		remaining_time -= get_physics_process_delta_time()

	is_striking = false
