
extends CharacterBody2D

@export var enemy_ai_enabled: bool = true

@onready var visual: Polygon2D = $Polygon2D
@onready var player: Node2D = get_parent().get_node_or_null("Player")

@export var max_health: int = 100
var health: int = 100

# Enemy-owned heavy slam reaction: direct knockdown, guard break or splash push.
# Pushback strength for surrounding enemies.
@export var jump_slam_aoe_push_speed: float = 180.0

# Stronger pushback for a direct heavy slam.
@export var jump_slam_direct_push_speed: float = 340.0
@export var jump_slam_guard_push_speed: float = 220.0
# Enemy cannot attack or guard during knockdown.
@export var jump_slam_knockdown_duration: float = 1.25

# Enemy remains vulnerable after its guard is broken.
@export var jump_slam_guard_stun_duration: float = 1.0
var is_jump_slam_reacting: bool = false
var is_jump_slam_knocked_down: bool = false
var jump_slam_recovery_timer: float = 0.0
var jump_slam_push_velocity: Vector2 = Vector2.ZERO
var jump_slam_original_scale: Vector2 = Vector2.ONE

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
# Blue counter testing mode.
var b_key_held: bool = false
var counter_test_mode: bool = false
@export var counter_test_windup: float = 0.50
@export var counter_test_cooldown: float = 1.0
@export var combo_windup: float = 0.80
@export var combo_interval: float = 0.80
@export var combo_cooldown: float = 1.50

# H toggles a dedicated unblockable heavy AoE for dive-roll i-frame practice.
var h_key_held: bool = false
var heavy_test_mode: bool = false
@export var heavy_attack_damage: int = 25
@export var heavy_attack_radius: float = 320.0
@export var heavy_green_windup: float = 0.60
@export var heavy_orange_warning: float = 0.20
@export var heavy_impact_display: float = 0.18
@export var heavy_attack_cooldown: float = 1.0

# Heavy phases are physics-driven so global counter hitstop freezes their timing.
enum HeavyPhase { IDLE, GREEN, WARNING, IMPACT }
var heavy_phase: HeavyPhase = HeavyPhase.IDLE
var heavy_phase_timer: float = 0.0
var heavy_attack_id: int = -1

var normal_color: Color = Color(0.55, 0.27, 0.07)
var hit_flash_id: int = 0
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

# Counter reservation prevents the target continuing its attack during the slide.
var is_counter_target: bool = false
@export var counter_knockback_speed: float = 300.0
# Normal counters briefly stun only the hit enemy; perfect counters stagger longer.
@export var normal_counter_stagger_duration: float = 0.15
@export var counter_stagger_duration: float = 0.60
# Perfect counter freezes gameplay while dealing its final damage in real time.
@export var counter_impact_hitstop: float = 1.0
@export var counter_impact_ticks: int = 4
@export var counter_impact_shake: float = 3.0
# Only the dummy that owns the global freeze may release it on scene exit.
var counter_hitstop_active: bool = false


# Initialises the training dummy.
func _ready() -> void:
	original_visual_position = visual.position
	add_to_group("guard_reactive")
	health = max_health


# Handles training mode, movement, combat and guard timers.
func _physics_process(delta: float) -> void:
	if is_counter_target:
		velocity = Vector2.ZERO
		return
		
	# Toggle blue counter testing mode with B.
	if Input.is_key_pressed(KEY_B):
		if not b_key_held:
			b_key_held = true
			counter_test_mode = not counter_test_mode
			combo_only_mode = false
			heavy_test_mode = false
			cancel_heavy_attack()

			is_attacking = false
			is_striking = false
			attack_id += 1
			attack_cooldown_timer = 0.0

			if counter_test_mode:
				enemy_ai_enabled = true
				set_guard(false)

			visual.color = normal_color

			print("Blue counter test mode: ", counter_test_mode)
	else:
		b_key_held = false
		
		# Toggle three-hit combo-only mode with C.
	if Input.is_key_pressed(KEY_C):
		if not c_key_held:
			c_key_held = true
			combo_only_mode = not combo_only_mode
			# Switching to C exits the blue and heavy testing modes.
			counter_test_mode = false
			heavy_test_mode = false
			cancel_heavy_attack()
			if not precision_impact_active and not precision_knockback_active:
				visual.color = normal_color

			is_attacking = false
			attack_id += 1
			attack_cooldown_timer = 0.0

			if combo_only_mode:
				set_guard(false)

			print("Combo-only mode: ", combo_only_mode)
	else:
		c_key_held = false
		
	# H activates a repeatable heavy-attack test; B/C remain separate modes.
	if Input.is_key_pressed(KEY_H):
		if not h_key_held:
			h_key_held = true
			toggle_heavy_test_mode()
	else:
		h_key_held = false

	# Toggle training mode with F.
	if Input.is_key_pressed(KEY_F):
		if not f_key_held:
			f_key_held = true
			enemy_ai_enabled = not enemy_ai_enabled

			if not enemy_ai_enabled:
				cancel_heavy_attack()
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

	# Slam reactions advance even with AI disabled in the training room.
	if is_jump_slam_reacting:
		update_jump_slam_reaction(delta)
		return

	# An active heavy phase is stationary and owns its attack timing.
	# Canceled/paused/disabled attacks cannot leave a stale orange circle.
	if heavy_phase != HeavyPhase.IDLE:
		if not heavy_attack_is_valid():
			cancel_heavy_attack()
		else:
			update_heavy_attack(delta)
			return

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

		if heavy_test_mode:
			start_heavy_attack()
		elif combo_only_mode:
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

	var blue_attack: bool = counter_test_mode
	var windup: float = attack_windup

	if blue_attack:
		visual.color = Color.DODGER_BLUE
		windup = counter_test_windup
		print("BLUE WINDUP!")
	else:
		print("Enemy begins attack!")

	# Freeze pending windups with the rest of the world during perfect hitstop.
	await get_tree().create_timer(windup, false).timeout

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
	if blue_attack:
		visual.color = normal_color
		print("BLUE STRIKE!")
		
	await execute_strike(current_attack_id)

	if attack_id != current_attack_id:
		return

	is_attacking = false

	if blue_attack:
		attack_cooldown_timer = counter_test_cooldown
	else:
		attack_cooldown_timer = attack_cooldown


# Reduces dummy health and cancels attacks when damaged.
func take_damage(amount: int) -> void:
	if is_guarding and enemy_ai_enabled:
		print("BLOCKED! Dummy health: ", health, " / ", max_health)
		return

	var actual_damage = min(amount, health)
	health = max(health - amount, 0)

	if actual_damage > 0:
		# Existing damage interruption also cancels the heavy telegraph.
		cancel_heavy_attack(false)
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
	hit_flash_id += 1
	var current_flash_id = hit_flash_id

	visual.color = Color.RED

	# Hit flash timers use gameplay time; the perfect hitstop owns its own colour.
	await get_tree().create_timer(0.08, false).timeout

	if current_flash_id != hit_flash_id:
		return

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
	# An existing guard can expire, but a stunned target cannot re-guard.
	if active and is_jump_slam_reacting:
		return
	if is_counter_target:
		return
	# Timers and detection signals cannot change guard during a precision reaction.
	if precision_impact_active or precision_knockback_active or precision_stagger_timer > 0.0:
		return
	if not enemy_ai_enabled:
		is_guarding = false
		visual.color = normal_color
		return

	if active and (is_attacking or is_skewered or is_stance_knockback or heavy_test_mode):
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
	if is_jump_slam_reacting:
		return
	if is_counter_target:
		return
	if combo_only_mode or counter_test_mode or heavy_test_mode:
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

	await get_tree().create_timer(guard_duration, false).timeout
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

	await get_tree().create_timer(guard_duration, false).timeout

	if is_guarding and combo_guard_hold_timer <= 0.0:
		set_guard(false)


# Restarts recovery after a successful hit.
func restart_recovery() -> void:
	recovery_timer = recovery_duration


# Locks the dummy and cancels any pending attack when a sword embeds.
func begin_skewer() -> bool:
	if is_skewered or is_guarding or health <= 0:
		return false
	# Hand visual/movement ownership to the new accepted combat reaction.
	if is_jump_slam_reacting:
		finish_jump_slam_reaction()
	cancel_heavy_attack(false)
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
	# Hand visual/movement ownership to the new accepted combat reaction.
	if is_jump_slam_reacting:
		finish_jump_slam_reaction()
	cancel_heavy_attack(false)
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

		await get_tree().create_timer(combo_windup, false).timeout

		if not is_attacking or attack_id != current_attack_id:
			return

		visual.color = normal_color

		await execute_strike(current_attack_id)

		if not is_attacking or attack_id != current_attack_id:
			return

		if hit < 3:
			await get_tree().create_timer(combo_interval, false).timeout

	is_attacking = false
	visual.color = normal_color
	attack_cooldown_timer = combo_cooldown
	
# Active attack contact window.
func execute_strike(current_attack_id: int) -> void:
	is_striking = true
	var remaining_time: float = strike_duration

	while remaining_time > 0.0:
		# Awaiting physics_frame can resume a coroutine even while its node is
		# paused. Do not advance the strike window or deal damage during hitstop.
		if get_tree().paused:
			await get_tree().physics_frame
			continue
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

# Lock this enemy only; cancel any remaining combo hits without dealing damage yet.
func begin_counter_target() -> bool:
	if is_counter_target or is_skewered or precision_impact_active:
		return false
	# Hand visual/movement ownership to the new accepted combat reaction.
	if is_jump_slam_reacting:
		finish_jump_slam_reaction()
	cancel_heavy_attack(false)
	is_counter_target = true
	is_attacking = false
	is_striking = false
	attack_id += 1
	guard_generation += 1
	is_guarding = false
	combo_guard_hold_timer = 0.0
	velocity = Vector2.ZERO
	knockback_velocity = Vector2.ZERO
	is_stance_knockback = false
	precision_knockback_active = false
	precision_stagger_timer = 0.0
	jail_timer = 0.0
	visual.color = normal_color
	return true
	
# The first hit is shared by both counter grades and keeps the target reserved.
func apply_counter_slide_hit(damage: int) -> void:
	if not is_counter_target:
		return

	var already_empty: bool = health <= 0
	take_damage(damage)
	# The training dummy remains usable at zero HP, including visual feedback.
	if already_empty:
		flash_red()
	print("Counter slide hit!")

# Resolve the second hit once; the enemy owns the impact reaction policy.
func finish_counter_target(_direction: Vector2, damage: int, perfect: bool = false) -> void:
	if not is_counter_target:
		return
	is_counter_target = false

	# Neither grade displaces the dummy.
	precision_knockback_active = false
	is_stance_knockback = false
	knockback_velocity = Vector2.ZERO
	velocity = Vector2.ZERO

	if perfect:
		# Perfect damage is delivered during the world freeze, not twice.
		precision_stagger_timer = counter_stagger_duration
		print("PERFECT COUNTER — heavy impact!")
		await play_counter_impact(damage)
		# Ordinary damage recovery must not stack with the intended stagger.
		recovery_timer = 0.0
		jail_timer = 0.0
		attack_cooldown_timer = attack_cooldown
	else:
		# Normal damage is immediate and grants only a short target-specific stun.
		var already_empty: bool = health <= 0
		take_damage(damage)
		if already_empty:
			flash_red()
		recovery_timer = 0.0
		jail_timer = 0.0
		precision_stagger_timer = maxf(normal_counter_stagger_duration, 0.0)
		attack_cooldown_timer = 0.0
		print("NORMAL COUNTER — brief enemy stun!")


func cancel_counter_target() -> void:
	if not is_counter_target:
		return
	is_counter_target = false
	attack_cooldown_timer = attack_cooldown

# Perfect-only hitstop. Apply the finishing damage in real-time ticks while
# the rest of gameplay is paused and the enemy's visual shakes continuously.
func play_counter_impact(damage: int) -> void:
	var tree: SceneTree = get_tree()
	# Enemies without a freeze still receive the full finishing damage.
	# Never take ownership of a pre-existing pause.
	if counter_impact_hitstop <= 0.0 or tree.paused:
		var already_empty: bool = health <= 0
		take_damage(damage)
		if already_empty:
			flash_red()
		return

	counter_hitstop_active = true
	hit_flash_id += 1
	visual.color = Color.RED

	# Real time continues while normal gameplay nodes and timers are frozen.
	var start_time: int = Time.get_ticks_usec()
	var tick_count: int = maxi(counter_impact_ticks, 1)
	var completed_ticks: int = 0
	var delivered_damage: int = 0
	tree.paused = true

	while tree.paused:
		var elapsed: float = float(Time.get_ticks_usec() - start_time) / 1000000.0
		var progress: float = clampf(elapsed / counter_impact_hitstop, 0.0, 1.0)
		var expected_ticks: int = floori(progress * tick_count)

		# Catch up on any ticks missed by a slow render frame.
		while completed_ticks < expected_ticks:
			completed_ticks += 1
			# Cumulative rounding guarantees the total equals the requested damage.
			var expected_damage: int = roundi(float(damage) * completed_ticks / tick_count)
			var tick_damage: int = expected_damage - delivered_damage
			if tick_damage > 0:
				take_damage(tick_damage)
			delivered_damage = expected_damage

		# Keep the impact visible, even when the training dummy has no HP left.
		visual.color = Color.RED
		visual.position = original_visual_position + Vector2(
			randf_range(-counter_impact_shake, counter_impact_shake),
			randf_range(-counter_impact_shake, counter_impact_shake)
		)
		if progress >= 1.0:
			break
		await tree.process_frame

	# If an outside system ended the pause early, do not lose unpaid damage.
	if delivered_damage < damage:
		take_damage(damage - delivered_damage)

	# Invalidate pending red-flash timers before restoring the normal appearance.
	hit_flash_id += 1
	visual.position = original_visual_position
	visual.color = normal_color
	recovery_timer = 0.0
	jail_timer = 0.0
	counter_hitstop_active = false
	tree.paused = false


# If this dummy is removed during its own hitstop, release the pause safely.
func _exit_tree() -> void:
	if counter_hitstop_active:
		var tree: SceneTree = get_tree()
		if is_instance_valid(tree):
			tree.paused = false
		counter_hitstop_active = false

# H test mode is exclusive: one heavy attack pattern, no ordinary guard/combos.
func toggle_heavy_test_mode() -> void:
	cancel_heavy_attack()
	heavy_test_mode = not heavy_test_mode
	combo_only_mode = false
	counter_test_mode = false

	# Invalidate any pending ordinary strike or guard coroutine.
	attack_id += 1
	guard_generation += 1
	is_attacking = false
	is_striking = false
	attack_cooldown_timer = 0.0
	if heavy_test_mode:
		enemy_ai_enabled = true
		if not precision_impact_active and not precision_knockback_active:
			is_guarding = false
			combo_guard_hold_timer = 0.0
			visual.color = normal_color
	print("Heavy AoE i-frame test mode (H): ", heavy_test_mode)


# Begin the green telegraph once Romulus is within ordinary melee range.
# The AoE is intentionally much larger than one 160 px roll from that range.
func start_heavy_attack() -> void:
	if (
		not heavy_test_mode
		or not enemy_ai_enabled
		or is_attacking
		or is_guarding
		or is_skewered
		or is_counter_target
		or is_precision_carried
		or precision_impact_active
		or precision_knockback_active
		or is_stance_knockback
		or precision_stagger_timer > 0.0
		or jail_timer > 0.0
		or recovery_timer > 0.0
		or not is_instance_valid(player)
	):
		return

	is_attacking = true
	is_striking = false
	velocity = Vector2.ZERO
	attack_id += 1
	heavy_attack_id = attack_id
	# An old damage flash must not overwrite this telegraph.
	hit_flash_id += 1
	heavy_phase = HeavyPhase.GREEN
	heavy_phase_timer = maxf(heavy_green_windup, 0.01)
	visual.color = Color.LIME_GREEN
	queue_redraw()
	print("HEAVY WINDUP — GREEN!")


# Check the same interruption rules as ordinary attacks.
func heavy_attack_is_valid() -> bool:
	return (
		heavy_test_mode
		and enemy_ai_enabled
		and is_attacking
		and heavy_attack_id == attack_id
		and not is_guarding
		and not is_skewered
		and not is_counter_target
		and not is_precision_carried
		and not precision_impact_active
		and not precision_knockback_active
		and not is_stance_knockback
		and recovery_timer <= 0.0
		and jail_timer <= 0.0
		and precision_stagger_timer <= 0.0
	)


# Telegraph, orange warning ring, one impact, then a non-damaging visual linger.
func update_heavy_attack(delta: float) -> void:
	if not heavy_attack_is_valid():
		cancel_heavy_attack()
		return

	velocity = Vector2.ZERO
	heavy_phase_timer -= delta

	if heavy_phase_timer > 0.0:
		return

	match heavy_phase:
		HeavyPhase.GREEN:
			# Green ends and the orange warning ring marks the exact hit radius.
			visual.color = normal_color
			heavy_phase = HeavyPhase.WARNING
			heavy_phase_timer = maxf(heavy_orange_warning, 0.01)
			queue_redraw()
			print("HEAVY AOE — ORANGE WARNING!")
		HeavyPhase.WARNING:
			# Resolve exactly ONCE at this instant, not continuously in the circle.
			heavy_phase = HeavyPhase.IMPACT
			heavy_phase_timer = maxf(heavy_impact_display, 0.01)
			is_striking = true
			queue_redraw()
			resolve_heavy_impact()
		HeavyPhase.IMPACT:
			# The lingering visual is not an additional damage window.
			cancel_heavy_attack()
			attack_cooldown_timer = maxf(heavy_attack_cooldown, 0.0)


# The heavy strike cannot call handle_stance_deflection().
# "heavy" is also distinct from ordinary melee for precision-thrust immunity.
# Romulus's existing initial roll i-frames still work through take_damage().
func resolve_heavy_impact() -> void:
	print("HEAVY IMPACT!")
	if is_instance_valid(player) and player.has_method("take_damage"):
		if global_position.distance_to(player.global_position) <= maxf(heavy_attack_radius, 0.0):
			player.take_damage(heavy_attack_damage, "heavy")
		else:
			print("Outside heavy AoE!")
	is_striking = false


# Clear a canceled attack's visuals and flags immediately.
# False preserves an incoming red damage flash or another combat reaction.
func cancel_heavy_attack(restore_color: bool = true) -> void:
	if heavy_phase == HeavyPhase.IDLE:
		return

	heavy_phase = HeavyPhase.IDLE
	heavy_phase_timer = 0.0
	heavy_attack_id = -1
	is_attacking = false
	is_striking = false
	if restore_color and is_instance_valid(visual):
		visual.color = normal_color
	queue_redraw()


# Draw the actual radial attack footprint, with a brighter one-hit impact flash.
# Shape is illustrative only; resolution uses the same radius in world space.
func _draw() -> void:
	if heavy_phase != HeavyPhase.WARNING and heavy_phase != HeavyPhase.IMPACT:
		return

	var radius: float = maxf(heavy_attack_radius, 0.0)
	var impact: bool = heavy_phase == HeavyPhase.IMPACT
	var fill: Color = Color(1.0, 0.43, 0.03, 0.24 if impact else 0.09)
	var outline: Color = Color(1.0, 0.57, 0.08, 1.0 if impact else 0.80)
	draw_circle(Vector2.ZERO, radius, fill, true, -1.0, true)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, outline, 4.0 if impact else 2.0, true)

 
# Resolve direct damage, guard break, or surrounding ground impact.
func receive_jump_slam(direct_hit: bool, damage: int, direction: Vector2) -> void:
	# Do not steal enemies reserved by a skewer, counter or precision carry.
	if is_skewered or is_counter_target or precision_impact_active or is_precision_carried:
		return

	if not is_jump_slam_reacting:
		jump_slam_original_scale = visual.scale
	visual.scale = jump_slam_original_scale
	var was_guarding: bool = is_guarding

	# Cancel ordinary/blue/orange/green strikes and clear stale telegraphs.
	cancel_heavy_attack()
	attack_id += 1
	hit_flash_id += 1
	is_attacking = false
	is_striking = false
	is_stance_knockback = false
	precision_knockback_active = false
	precision_stagger_timer = 0.0
	velocity = Vector2.ZERO
	knockback_velocity = Vector2.ZERO
	recovery_timer = 0.0
	jail_timer = 0.0

	is_jump_slam_reacting = true
	is_jump_slam_knocked_down = false
	jump_slam_recovery_timer = 0.0
	jump_slam_push_velocity = Vector2.ZERO
	visual.color = Color.YELLOW if was_guarding else normal_color

	if direct_hit:
		# A direct strike breaks guard or knocks down an unguarded target.
		guard_generation += 1
		is_guarding = false
		combo_guard_hold_timer = 0.0
		visual.color = normal_color
		if was_guarding:
			# Provisional rule: direct guard break does not deal HP damage.
			jump_slam_push_velocity = direction.normalized() * jump_slam_guard_push_speed
			jump_slam_recovery_timer = jump_slam_guard_stun_duration
			print("HEAVY SLAM — GUARD BROKEN!")
		else:
			var already_empty: bool = health <= 0
			take_damage(damage)
			if already_empty and enemy_ai_enabled:
				flash_red()
			# Unguarded enemies are knocked back while falling down.
			# Use the same pushback strength as a direct guard break.
			jump_slam_push_velocity = direction.normalized() * jump_slam_guard_push_speed
			is_jump_slam_knocked_down = true
			jump_slam_recovery_timer = jump_slam_knockdown_duration
			# Placeholder rectangle squash represents knockdown, not changed collision.
			visual.scale = jump_slam_original_scale * Vector2(1.20, 0.45)
			print("HEAVY SLAM — KNOCKDOWN!")
	else:
		# Splash pushes in both modes, but only bare ground impact deals damage.
		# Existing guards block splash damage without being broken by splash.
				# Guarding enemies resist ground-impact knockback without losing guard.
		var push_speed: float = 90.0 if was_guarding else jump_slam_aoe_push_speed
		jump_slam_push_velocity = direction.normalized() * push_speed
		if not was_guarding and damage > 0:
			var already_empty: bool = health <= 0
			take_damage(damage)
			if already_empty and enemy_ai_enabled:
				flash_red()
		print("HEAVY SLAM — AOE PUSHBACK!")

	# Do not stack the dummy's ordinary Inspector damage recovery onto the slam.
	recovery_timer = 0.0
	jail_timer = 0.0
	attack_cooldown_timer = 0.0


# Separate reaction timer and collision-aware displacement, even in static mode.
func update_jump_slam_reaction(delta: float) -> void:
	jump_slam_recovery_timer = maxf(jump_slam_recovery_timer - delta, 0.0)
	velocity = jump_slam_push_velocity
	if velocity.length() > 0.0:
		var collision = move_and_collide(velocity * delta)
		jump_slam_push_velocity = jump_slam_push_velocity.move_toward(
			Vector2.ZERO, knockback_friction * delta
		)
		if collision != null:
			jump_slam_push_velocity = Vector2.ZERO
	if jump_slam_recovery_timer <= 0.0 and jump_slam_push_velocity.length() <= 0.0:
		finish_jump_slam_reaction()


# Restore the original dummy presentation and control ownership.
func finish_jump_slam_reaction() -> void:
	is_jump_slam_reacting = false
	is_jump_slam_knocked_down = false
	jump_slam_recovery_timer = 0.0
	jump_slam_push_velocity = Vector2.ZERO
	velocity = Vector2.ZERO
	visual.scale = jump_slam_original_scale
	print("Enemy recovered from heavy slam.")
