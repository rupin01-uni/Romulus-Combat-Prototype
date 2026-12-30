extends CharacterBody2D

# Shared transition state belongs to one combat component per character.
# Created in _ready so no scene or project settings changes are needed.
const CombatRules = preload("res://Scripts/Combat/combat_logic.gd")
var combat_logic: CombatRules = CombatRules.new()

@export var speed: float = 200.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var sword_collision: CollisionShape2D = $SwordHitbox/CollisionShape2D
@onready var sword_hitbox: Area2D = $SwordHitbox

var facing_direction: String = "down"
var is_attacking: bool = false

# Normal jump: collision-aware ground travel and simulated vertical height.
@export var jump_distance: float = 85.0
@export var jump_height: float = 28.0
@export var jump_duration: float = 0.42
var is_jumping: bool = false
var jump_elapsed: float = 0.0
var current_height: float = 0.0
var jump_direction: Vector2 = Vector2.ZERO

# Heavy jump attack: fast ascent, anticipation, snap descent and commitment.
@export var jump_attack_rise_duration: float = 0.07
@export var jump_attack_anticipation_duration: float = 0.05
@export var jump_attack_slam_duration: float = 0.030
@export var jump_attack_landing_duration: float = 0.50
@export var jump_attack_shake_strength: float = 5.0
@export var jump_attack_shake_duration: float = 0.15
@export var jump_attack_shake_frequency: float = 14.0
enum JumpAttackPhase { RISE, ANTICIPATION, SLAM, LANDING }
var is_jump_attacking: bool = false
var jump_attack_phase: JumpAttackPhase = JumpAttackPhase.RISE
var jump_attack_elapsed: float = 0.0
var jump_attack_start_height: float = 0.0
# Tracks enemies struck during the downward sword animation.
# Prevents repeated damage and excludes them from the ground AoE.
var jump_attack_direct_targets: Array[Node2D] = []

# Forward impact: direct contact concentrates damage; otherwise splash damages.
@export var jump_attack_direct_damage: int = 35
@export var jump_attack_aoe_damage: int = 8
@export var jump_attack_impact_offset: float = 36.0
@export var jump_attack_direct_length: float = 38.0
@export var jump_attack_direct_width: float = 20.0
@export var jump_attack_aoe_radius: float = 48.0
@export var jump_attack_reduced_aoe_radius: float = 20.0


# Quickstep tuning. Movement and the visual hop share the same physics timer.
@export var quickstep_distance: float = 55.0
@export var quickstep_duration: float = 0.22
@export var quickstep_hop_height: float = 4.0
@export var quickstep_recovery_duration: float = 0.08
var quickstep_recovery_timer: float = 0.0
var quickstep_obstructed: bool = false
# Tap Circle for a quickstep; hold Circle for dodge preparation.
@export var dodge_hold_threshold: float = 0.25
var dodge_hold_timer: float = 0.0
var dodge_input_pending: bool = false
var dodge_requested_direction: Vector2 = Vector2.ZERO
# Remember facing from the initial Circle press, before movement changes it.
var dodge_press_facing: String = ""

# Committed stationary dodge preparation, with a brief visual readiness signal.
var is_dodge_preparing: bool = false
var dodge_prepare_direction: String = "down"
@export var dodge_prepare_shake_duration: float = 0.08
@export var dodge_prepare_shake_strength: float = 2.0
var dodge_prepare_shake_timer: float = 0.0

# Four-direction dive roll. Initial frames grant invulnerability only while travelling.
# Total distance covered during the dive roll.
@export var dodge_roll_distance: float = 450.0

# Percentage of total distance covered during the initial dive.
# The remaining distance is covered during the ground tumble.
@export_range(0.1, 0.9, 0.01) var dodge_roll_dive_distance_fraction: float = 0.2566667
@export var dodge_roll_duration: float = 0.45
@export var dodge_roll_iframe_duration: float = 0.10
@export var dodge_roll_hop_height: float = 14.0
@export var dodge_roll_landing_duration: float = 0.25
# Preserve the approved horizontal dive and grounded landing choreography.
@export_range(0.1, 0.8, 0.01) var dodge_roll_dive_fraction: float = 0.44444
@export var dodge_roll_tumble_sink: float = 18.0
@export var dodge_roll_landing_sink: float = 3.0
var is_dodge_rolling: bool = false
var dodge_roll_elapsed: float = 0.0
var dodge_roll_direction: Vector2 = Vector2.ZERO
# Local foot plane from the actual preparation sprite, unchanged by rotation.
var dodge_roll_floor_y: float = 0.0
# Cache opaque silhouette edge points once per sprite frame.
var dodge_roll_silhouettes: Dictionary = {}

# Quickstep state. The animation suffix describes travel, not facing.
var is_quickstepping: bool = false
var quickstep_timer: float = 0.0
var quickstep_direction: Vector2 = Vector2.ZERO
var quickstep_start_position: Vector2 = Vector2.ZERO
# ==================================================
# BODY ROLL — SECOND QUICKSTEP
# ==================================================

# Physical movement and grounded animation settings.
@export var body_roll_distance: float = 150.0
# Give the first rotation a controlled pace and the second a slower finish.
@export var body_roll_duration: float = 0.64
@export_range(0.1, 0.9, 0.01) var body_roll_first_time_fraction: float = 0.3375
@export_range(0.1, 0.9, 0.01) var body_roll_first_distance_fraction: float = 0.60
@export var body_roll_ground_sink: float = 12.0
@export var body_roll_recovery_duration: float = 0.30

# Visual depth and impact feedback during grounded rolling only.
@export_range(0.1, 1.0, 0.01) var body_roll_scale_factor: float = 0.92
@export_range(0.0, 1.0, 0.01) var body_roll_darkness: float = 0.82
@export var body_roll_shake_strength: float = 12.0
@export var body_roll_shake_duration: float = 0.12

# Keep the original sprite transform and tint for exact restoration.
var body_roll_original_scale: Vector2 = Vector2.ONE
var body_roll_original_tint: Color = Color.WHITE

# Tracks active body roll movement and recovery.
var is_body_rolling: bool = false
var body_roll_elapsed: float = 0.0
var body_roll_direction: Vector2 = Vector2.ZERO
var body_roll_floor_y: float = 0.0

# Buffers the second Circle tap during the initial quickstep.
var body_roll_input_pending: bool = false
var body_roll_input_buffered: bool = false
var body_roll_hold_timer: float = 0.0
var body_roll_requested_direction: Vector2 = Vector2.ZERO
# Allow a second Circle tap shortly after quickstep recovery.
@export var body_roll_chain_window: float = 0.30

# Remaining time to continue the quickstep sequence.
var body_roll_chain_timer: float = 0.0

# Remember whether a new Circle input belongs to the second dodge.
var body_roll_followup_pending: bool = false

# Tracks the hold-and-release thrust attack.
var thrust_hold_timer: float = 0.0
var thrust_hold_threshold: float = 0.20
# Thrust preparation contact settings.
@export var stance_contact_damage: int = 5
@export var stance_contact_knockback: float = 300.0
@export var stance_contact_delay: float = 0.50
var stance_contact_timers: Dictionary = {}

# Defensive stance endurance.
var stance_deflection_count: int = 0
const MAX_STANCE_DEFLECTIONS: int = 3
var is_disoriented: bool = false
# Total visible deflection pose. The player regains movement before it ends.
@export var stance_deflection_stagger: float = 0.30
# Short recoil/control lock at the beginning of the visual pose.
@export var deflection_control_lock: float = 0.10
var deflection_pose_timer: float = 0.0
# Defensive stance re-entry window.
@export var deflection_reentry_window: float = 0.80
var deflection_reentry_timer: float = 0.0
var deflection_square_released: bool = false
# Only the perfect counter uses a strict timer. Normal eligibility follows
# the visible deflection pose, and moving out of it cancels the opportunity.
@export var perfect_counter_window: float = 0.08
@export var counter_slide_duration: float = 0.08
@export var counter_slide_damage: int = 10
@export var counter_damage: int = 20
# Perfect counter finishing damage; the initial slide still deals 10.
@export var perfect_counter_damage: int = 40
# Normal holds the ending pose briefly; perfect already holds it during hitstop.
@export var counter_recovery_duration: float = 0.05
@export var perfect_counter_recovery_duration: float = 0.01

# Precision counter state.
var counter_window_timer: float = 0.0
var counter_target: CharacterBody2D = null
var is_countering: bool = false
# The release grade stays locked until this counter ends.
var is_perfect_counter: bool = false
var counter_slide_hit_done: bool = false
@export var counter_exit_gap: float =35.0
var counter_slide_timer: float = 0.0
var counter_recovery_timer: float = 0.0
var counter_start_position: Vector2 = Vector2.ZERO
var counter_end_position: Vector2 = Vector2.ZERO
var counter_travel_direction: Vector2 = Vector2.ZERO
var counter_collision_exception: bool = false

@export var disorientation_duration: float = 1.20
# Minimum committed stagger before a buffered body roll is allowed.
@export var disorientation_body_roll_lock: float = 0.12
var disorientation_timer: float = 0.0


# Precision thrust timing.
var precision_release_start: float = 0.80
var precision_release_end: float = 0.95

# Short forward burst for a successful precision release.
var precision_thrust_speed: float = 600.0
var precision_thrust_duration: float = 0.25
var precision_thrust_timer: float = 0.0
var is_precision_thrust: bool = false
var precision_contact_confirmed: bool = false
# Precision thrust has its own hitbox dimensions and centre-overlap threshold.
@export var precision_extra_reach: float = 25.0
@export var precision_hitbox_width: float = 20.0
@export var precision_center_overlap: float = 0.50
# One damage event per unblocked precision impact.
@export var precision_damage: int = 20
# Stores the best classification for each enemy during this lunge.
var precision_hits: Dictionary = {}
# Prevents repeated diagonal knockback during the same lunge.
var precision_deflected_enemies: Dictionary = {}
# Tracks the enemy currently carried by Romulus.
var precision_carried_enemy: CharacterBody2D = null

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
	combat_logic.name = "CombatLogic"
	add_child(combat_logic)
	sprite.animation_finished.connect(_on_animation_finished)
	health = max_health

	var animation_name = "reverse_" + facing_direction
	var frame_count = sprite.sprite_frames.get_frame_count(animation_name)
	var animation_speed = sprite.sprite_frames.get_animation_speed(animation_name)

	recovery_duration = float(frame_count) / animation_speed


# Controls movement, attacks, combos and recovery.
func _physics_process(delta: float) -> void:
	# Gradually close the secondary dodge continuation window.
	body_roll_chain_timer = maxf(body_roll_chain_timer - delta, 0.0)

	# Body roll owns movement, animation and recovery until it finishes.
	# Without this branch the sprite stays horizontal while neutral movement runs.
	if is_body_rolling:
		update_body_roll(delta)
		return

	# Blocked-slash recovery permits only movement and authorised dodges.
	if combat_logic.blocked_slash_active:
		update_blocked_slash_recovery(delta)
		return
	# Jump and slam own animation and input until landing.
	if is_jump_attacking:
		update_jump_attack(delta)
		return

	if is_jumping:
		if Input.is_action_just_pressed("attack_light"):
			if start_jump_attack():
				return
		update_jump(delta)
		return

	# Counter owns this input before normal stance and thrust processing.
	if is_countering:
		clear_dodge_input()
		update_precision_counter(delta)
		return

	# Accept a second Circle tap throughout quickstep travel and recovery.
	if is_quickstepping:
		buffer_body_roll_input(delta)
		update_quickstep(delta)
		return

	# Committed roll/preparation states do not allow normal movement or attacks.
	if is_dodge_rolling:
		update_dodge_roll(delta)
		return

	if is_dodge_preparing:
		update_dodge_preparation(delta)
		return

	# Ordinary dodge input is neutral-only. CombatLogic owns attack buffering.
	if not can_start_quickstep():
		clear_dodge_input()

	# Advance the visual recovery independently of the short physical recoil.
	# Check the animation NAME, not is_playing(): a finished one-frame
	# AnimatedSprite2D animation still displays the deflection pose.
	if sprite.animation.begins_with("deflect_"):
		deflection_pose_timer = maxf(deflection_pose_timer - delta, 0.0)
		if deflection_pose_timer <= 0.0:
			close_deflection_pose()
	else:
		# Any other animation invalidates a stale counter opportunity.
		deflection_pose_timer = 0.0
		counter_window_timer = 0.0
		counter_target = null
		is_perfect_counter = false

	# Square release wins if move and release arrive on the same physics frame.
	# Once the player actually starts moving, the opportunity is consumed.
	if is_instance_valid(counter_target) and sprite.animation.begins_with("deflect_"):
		if not Input.is_action_pressed("attack_light"):
			# Only the initial anticipation window grants the perfect grade.
			is_perfect_counter = counter_window_timer > 0.0
			counter_window_timer = 0.0
			if start_precision_counter():
				return
			# Failed target/path validation consumes the release, not a thrust.
			counter_target = null
			is_perfect_counter = false
		else:
			# Expiry of the perfect timer does NOT close the normal counter.
			counter_window_timer = maxf(counter_window_timer - delta, 0.0)

	# After the initial recoil, movement takes priority over holding the pose.
	if sprite.animation.begins_with("deflect_") and thrust_stagger_timer <= 0.0:
		var cancel_move: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if cancel_move.length() > 0.2:
			close_deflection_pose()
			print("Deflection pose cancelled by movement.")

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

	# Third deflection permits only a direct, vulnerable body-roll escape.
	if is_disoriented:
		update_disorientation(delta)
		return

	# Defensive stance re-entry.
	if stance_deflection_count > 0 and not is_thrust_preparing:

		if not deflection_square_released:
			if not Input.is_action_pressed("attack_light"):
				deflection_square_released = true
				deflection_reentry_timer = deflection_reentry_window

		if deflection_square_released:
			if deflection_reentry_timer > 0.0:
				if Input.is_action_just_pressed("attack_light"):
					thrust_stagger_timer = 0.0
					deflection_reentry_timer = 0.0
					thrust_input_pending = true
					thrust_hold_timer = thrust_hold_threshold
					start_thrust_prepare()
					return

				deflection_reentry_timer = maxf(
					deflection_reentry_timer - delta, 0.0
				)

			if deflection_reentry_timer <= 0.0:
				stance_deflection_count = 0
				deflection_square_released = false

	# Physical recovery after deflection or blocked thrust.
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

		# Preserve the existing guard opportunity before any reverse-slash exit.
		if sprite.animation.begins_with("reverse_"):
			if completed_chains >= MAX_PRESSURE_CHAINS:
				if sprite.frame == last_frame:
					trigger_pressure_guard()

		# The shared component decides whether the attack can transition.
		if handle_slash_transition(delta):
			return

		if Input.is_action_just_pressed("attack_light"):
			if sprite.frame == last_frame and not combo_broken:
				combo_step += 1
				successful_chain = true
				combo_pressure_active = true
				already_hit = false
				combat_logic.reset_attack()

				update_sword_hitbox()

				if combo_step % 2 == 1:
					completed_chains += 1
					guard_triggered_this_reverse = false

					# Track the initiating Square hold during reverse slash.
					combat_logic.begin_reverse_hold()
					sprite.play("reverse_" + facing_direction)
			else:
				combo_broken = true

		return


	# Advance the lunge and sample the sword at its current physics position.
	if is_thrust_releasing:
		velocity = Vector2.ZERO

		if is_precision_thrust:
			if precision_thrust_timer > 0.0:
				check_precision_contacts()
				velocity = get_thrust_direction_vector() * precision_thrust_speed

				if is_instance_valid(precision_carried_enemy):
					precision_carried_enemy.move_and_collide(velocity * delta)

				move_and_slide()
				check_precision_contacts()
				precision_thrust_timer = maxf(precision_thrust_timer - delta, 0.0)
				if precision_thrust_timer <= 0.0:
					release_precision_enemies()
			else:
				move_and_slide()
		else:
			move_and_slide()
			update_attack_window()
			if sprite.frame == thrust_hit_frame:
				for body in sword_hitbox.get_overlapping_bodies():
					_on_sword_hitbox_body_entered(body)
					if not is_thrust_releasing:
						return

		update_attack_window()
		thrust_state_timer -= delta
		if thrust_state_timer <= 0.0 and precision_thrust_timer <= 0.0:
			finish_thrust()
		return


	# Movement and attack start.
	var direction = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	# Ignore weak stick drift while holding a released-control deflection pose.
	# Meaningful movement already canceled the pose above.
	if sprite.animation.begins_with("deflect_") and direction.length() <= 0.2:
		direction = Vector2.ZERO


	# X starts a normal jump from neutral only.
	if Input.is_action_just_pressed("jump"):
		if start_jump(direction):
			return

	# Circle selects either quickstep or dodge preparation from neutral.
	if process_dodge_input(delta, direction):
		if is_quickstepping:
			update_quickstep(delta)
		elif is_dodge_preparing:
			update_dodge_preparation(delta)
		return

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


	# Release Square to perform the thrust.
	if Input.is_action_just_released("attack_light"):

		if is_thrust_preparing:
			is_thrust_preparing = false
			is_thrust_releasing = true
			thrust_input_pending = false

			precision_contact_confirmed = false
			precision_hits.clear()
			precision_deflected_enemies.clear()
			# Use the precision timing window appropriate to the preparation source.
			is_precision_thrust = combat_logic.consume_precision_release(
				thrust_hold_timer,
				precision_release_start,
				precision_release_end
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
	if is_thrust_preparing:
		check_stance_contact(delta)
		if not is_thrust_preparing:
			return
	else:
		stance_contact_timers.clear()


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
	elif deflection_pose_timer > 0.0 and sprite.animation.begins_with("deflect_"):
		# Neutral controls are already available, but retain the visible
		# deflection pose until it expires or the player chooses an action.
		pass
	else:
		sprite.play("idle_" + facing_direction)


# Finishes an attack and manages combo continuation.
func _on_animation_finished() -> void:

	# Jump and dodge timing is mechanical, independent of the sprite's FPS.
	if is_jumping or is_jump_attacking:
		return
	if is_quickstepping or is_dodge_preparing or is_dodge_rolling or is_body_rolling:
		return

	if is_countering:
		return

	if is_extracting:
		finish_extraction()
		return
	if is_thrust_releasing:
		# The animation must not cut a precision lunge short.
		if not is_precision_thrust or precision_thrust_timer <= 0.0:
			finish_thrust()
		return

	if not is_attacking:
		return

	# Give a held dodge its final opportunity before ordinary slash recovery.
	if handle_slash_transition(0.0, true):
		return

	var finished_reverse = sprite.animation.begins_with("reverse_")

	combat_logic.reset_attack()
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
		# Precision uses a direct physics query, not the delayed area signal.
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
			# Only a blocked standalone slash triggers defensive recovery.
			if combo_step == 0 and not successful_chain and sprite.animation.begins_with("halfslash_"):
				start_blocked_slash_recovery(body.global_position)
				return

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
		# A blocked or missed slash cannot unlock a free-form follow-up.
		combat_logic.confirm_hit()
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


# Controls the active sword collision window.
func update_attack_window() -> void:
	if is_thrust_releasing:
		if is_precision_thrust:
			sword_collision.set_deferred("disabled", precision_thrust_timer <= 0.0)
		else:
			sword_collision.set_deferred("disabled", already_hit or sprite.frame != thrust_hit_frame)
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

	# Ordinary animation timers stop during a global perfect counter freeze.
	await get_tree().create_timer(hitstop_duration, false).timeout

	sprite.speed_scale = original_speed
	hitstop_active = false


# Pushes Romulus back after an enemy blocks.
func apply_block_recoil(enemy_position: Vector2) -> void:
	var push_direction = global_position - enemy_position

	if push_direction.length() > 0.0:
		block_recoil_velocity = (
			push_direction.normalized() * block_recoil_speed
		)


# Handles incoming damage and contact-based melee immunity.
func take_damage(amount: int, damage_type: String = "melee") -> void:
	# Dive rolls avoid damage only during the initial travel window.
	# Quicksteps, preparation and kneeling recovery remain vulnerable.
	if (
		is_dodge_rolling
		and dodge_roll_elapsed < maxf(dodge_roll_iframe_duration, 0.0)
		and dodge_roll_elapsed < maxf(dodge_roll_duration, 0.01)
	):
		print("Dive roll — damage avoided!")
		return

	# Only perfectly timed counters grant full invulnerability.
	if is_countering and is_perfect_counter:
		print("Perfect counter — damage avoided!")
		return
	# Normal counters can take damage without losing the reserved target or
	# its collision exception. An unused deflection opportunity is cancelled.
	if not is_countering:
		close_deflection_pose()
	if (
		is_thrust_releasing
		and is_precision_thrust
		and precision_contact_confirmed
		and precision_thrust_timer > 0.0
		and damage_type == "melee"
	):
		print("Precision thrust — melee damage avoided!")
		return
	if is_disoriented and amount > 0:
		# The existing damage recovery cancels any unspent escape input.
		reset_body_roll_buffer()
		clear_dodge_input()
		is_disoriented = false
		disorientation_timer = 0.0
		stance_deflection_count = 0
		thrust_stagger_timer = 0.0
		sprite.play("idle_" + facing_direction)
		print("Disorientation ended — defensive endurance restored!")
	health = max(health - amount, 0)
	flash_red()

	print("Romulus took ", amount, " damage!")
	print("Romulus HP: ", health, " / ", max_health)

# Flashes Romulus red briefly when hit.
func flash_red() -> void:
	sprite.modulate = Color.RED

	# The player's hit flash also follows gameplay time, not real-time hitstop.
	await get_tree().create_timer(0.12, false).timeout

	sprite.modulate = Color.WHITE


# Enters the thrust preparation stance in any direction.
func start_thrust_prepare(from_slash: bool = false) -> void:
	# Register whether preparation originated from a successful slash.
	combat_logic.thrust_prepared_from_slash = from_slash

	# Re-entering stance is a different action; never carry a stale counter.
	close_deflection_pose()
	stance_contact_timers.clear()
	is_thrust_preparing = true
	thrust_direction = facing_direction
	update_thrust_hitbox()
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
	combat_logic.reset_attack()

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
		# Track the initiating Square hold during reverse slash.
		combat_logic.begin_reverse_hold()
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

# Samples the expanded sword shape directly against enemy bodies.
# This avoids depending on the timing of Area2D overlap signals.
func check_precision_contacts() -> void:
	if sword_collision.shape == null:
		return

	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = sword_collision.shape
	query.transform = sword_collision.global_transform
	query.collision_mask = sword_hitbox.collision_mask
	query.exclude = [get_rid()]
	query.collide_with_bodies = true
	query.collide_with_areas = false

	for result in get_world_2d().direct_space_state.intersect_shape(query, 64):
		var body = result.get("collider") as Node2D
		if not is_instance_valid(body) or not body.has_method("take_damage"):
			continue

		precision_contact_confirmed = true
		var enemy_id = body.get_instance_id()
		# Each enemy receives exactly one reaction and one damage event.
		if precision_hits.has(enemy_id):
			continue

		var center_hit = is_precision_center_hit(body)
		if center_hit and not is_instance_valid(precision_carried_enemy):
			if body.has_method("begin_precision_carry") and body is CharacterBody2D:
				precision_carried_enemy = body
				precision_hits[enemy_id] = true
				body.begin_precision_carry(precision_damage)
		elif not center_hit and body.has_method("apply_precision_deflection"):
			precision_hits[enemy_id] = false
			precision_deflected_enemies[enemy_id] = body
			body.apply_precision_deflection(get_precision_deflection_direction(body), precision_damage)


# The centre square must overlap at least 50% of the sword's transverse width.
# Compare world-space rectangles; our four directions are axis-aligned.
func is_precision_center_hit(body: Node2D) -> bool:
	var center = body.get_node_or_null("PrecisionCenter/CollisionShape2D") as CollisionShape2D
	if center == null:
		return false

	var blade_shape = sword_collision.shape as RectangleShape2D
	var center_shape = center.shape as RectangleShape2D
	if blade_shape == null or center_shape == null:
		return false

	var sword_rect = sword_collision.global_transform * Rect2(-blade_shape.size * 0.5, blade_shape.size)
	var center_rect = center.global_transform * Rect2(-center_shape.size * 0.5, center_shape.size)
	var overlap = sword_rect.intersection(center_rect)
	if not overlap.has_area():
		return false

	var overlap_ratio: float
	if thrust_direction == "right" or thrust_direction == "left":
		overlap_ratio = overlap.size.y / maxf(sword_rect.size.y, 0.001)
	else:
		overlap_ratio = overlap.size.x / maxf(sword_rect.size.x, 0.001)

	return overlap_ratio >= precision_center_overlap


# Reports one final classification per enemy instead of printing every frame.
func report_precision_hits() -> void:
	for enemy_id in precision_hits:
		if precision_hits[enemy_id]:
			print("Precision thrust: CENTRAL HIT")
		else:
			print("Precision thrust: OFF-CENTRE HIT")
	precision_hits.clear()


# Normal thrust is narrow; precision thrust has extra reach and width.
func update_thrust_hitbox() -> void:
	var shape = sword_collision.shape as RectangleShape2D
	var reach = thrust_reach

	if thrust_direction == "up":
		reach = 30.0
	elif thrust_direction == "down":
		reach = 40.0

	var width = thrust_width
	if is_precision_thrust:
		reach += precision_extra_reach
		width = precision_hitbox_width

	if shape:
		shape.size = Vector2(reach, width)

	sword_collision.rotation_degrees = 90.0 if thrust_direction == "up" or thrust_direction == "down" else 0.0
	sword_hitbox.position = get_thrust_direction_vector() * (reach * 0.5 + 10.0)

	# Align horizontal thrust detection with the blade sprite.
	if thrust_direction == "right" or thrust_direction == "left":
		sword_hitbox.position.y += 10.0


# Calculates a fallback timeout in case an animation signal is missed.
func animation_timeout(animation_name: String) -> float:
	var duration = 0.0
	for i in range(sprite.sprite_frames.get_frame_count(animation_name)):
		duration += sprite.sprite_frames.get_frame_duration(animation_name, i)
	return duration / maxf(sprite.sprite_frames.get_animation_speed(animation_name) * absf(sprite.speed_scale), 0.01) + 0.10


# Release all affected enemies when the movement ends, not after recovery.
func release_precision_enemies() -> void:
	if is_instance_valid(precision_carried_enemy):
		precision_carried_enemy.end_precision_carry(get_thrust_direction_vector())
	precision_carried_enemy = null

	for enemy in precision_deflected_enemies.values():
		if is_instance_valid(enemy) and enemy.has_method("end_precision_deflection"):
			enemy.end_precision_deflection()
	precision_deflected_enemies.clear()


# Finishes the thrust, with a fallback release if interrupted.
func finish_thrust() -> void:
	release_precision_enemies()

	if is_precision_thrust:
		report_precision_hits()

	is_thrust_releasing = false
	is_precision_thrust = false
	precision_contact_confirmed = false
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

# Calculates a fixed 45-degree deflection away from the thrust path.
func get_precision_deflection_direction(body: Node2D) -> Vector2:
	var forward = get_thrust_direction_vector()
	var sideways = Vector2(-forward.y, forward.x)
	var enemy_offset = body.global_position - sword_hitbox.global_position

	if enemy_offset.dot(sideways) < 0.0:
		sideways = -sideways

	return (forward + sideways).normalized()

# Resolves sword contact during preparation without consuming the stance on a normal hit.
func check_stance_contact(delta: float) -> void:
	if not is_thrust_preparing or sword_collision.shape == null:
		return

	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = sword_collision.shape
	query.transform = sword_collision.global_transform
	query.collision_mask = sword_hitbox.collision_mask
	query.exclude = [get_rid()]
	query.collide_with_bodies = true
	query.collide_with_areas = false

	var current_contacts: Dictionary = {}
	for result in get_world_2d().direct_space_state.intersect_shape(query, 64):
		var body = result.get("collider") as Node2D
		if not is_instance_valid(body) or not body.has_method("apply_stance_contact"):
			continue
		var enemy_id = body.get_instance_id()
		if body.get("is_guarding") == true:
			stance_contact_timers.clear()
			deflect_stance_attack(body)
			return
		if body.get("is_attacking") == true:
			continue

		if body.get("is_stance_knockback") == true:
			continue

		var contact_time: float = stance_contact_timers.get(enemy_id, 0.0)
		contact_time += delta
		if contact_time >= stance_contact_delay:
			body.apply_stance_contact(get_thrust_direction_vector(), stance_contact_damage, stance_contact_knockback)
		else:
			current_contacts[enemy_id] = contact_time
	stance_contact_timers = current_contacts


# Reuses blocked-thrust recoil when the preparation sword meets a guard.
func deflect_stance_attack(attacker: Node2D) -> void:
	is_thrust_preparing = false
	thrust_input_pending = false
	thrust_hold_timer = 0.0
	thrust_step_time = 0.0
	facing_direction = thrust_direction
	sword_collision.set_deferred("disabled", true)

	apply_block_recoil(attacker.global_position)
	thrust_stagger_timer = thrust_block_stagger

	sprite.position = Vector2.ZERO
	sprite.play("thrust_recoil_" + thrust_direction)

	print("Thrust preparation BLOCKED — Romulus recoils!")


# Handles successive incoming attack deflections, separate from sword-on-guard recoil.
func handle_stance_deflection(attacker: Node2D) -> void:
	if is_countering:
		return
	# Every new deflection starts with a clean visual recovery and counter grade.
	deflection_pose_timer = 0.0
	counter_target = null
	counter_window_timer = 0.0
	is_perfect_counter = false
	stance_deflection_count += 1
	deflection_reentry_timer = 0.0
	deflection_square_released = false
	is_thrust_preparing = false
	thrust_input_pending = false
	thrust_hold_timer = 0.0
	thrust_step_time = 0.0
	stance_contact_timers.clear()
	facing_direction = thrust_direction
	sword_collision.set_deferred("disabled", true)
	sprite.position = Vector2.ZERO
	apply_block_recoil(attacker.global_position)
	block_recoil_velocity *= 0.5

	if stance_deflection_count >= MAX_STANCE_DEFLECTIONS:
		# Start a fresh escape window, never inherit a previous quickstep.
		reset_body_roll_buffer()
		clear_dodge_input()
		is_disoriented = true
		disorientation_timer = maxf(disorientation_duration, 0.0)
		sprite.play("disoriented_" + thrust_direction)
		print("Romulus is disoriented!")
	else:
		counter_target = attacker as CharacterBody2D
		# The long timer is visual only; the short timer releases movement.
		deflection_pose_timer = maxf(stance_deflection_stagger, 0.0)
		thrust_stagger_timer = clampf(deflection_control_lock, 0.0, deflection_pose_timer)
		sprite.play("deflect_" + str(stance_deflection_count) + "_" + thrust_direction)
		if is_instance_valid(counter_target) and Input.is_action_pressed("attack_light"):
			# The initial timing window only controls the perfect grade.
			counter_window_timer = clampf(perfect_counter_window, 0.0, deflection_pose_timer)
			print("COUNTER WINDOW OPEN!")
		else:
			counter_target = null
		print("Deflection: ", stance_deflection_count)

# Maintain committed third-deflection stagger and accept a single Circle tap.
func update_disorientation(delta: float) -> void:
	disorientation_timer = maxf(disorientation_timer - delta, 0.0)

	# Reuse body-roll tap/hold arbitration. Without stick input, retreat
	# directly away from the stance direction, not the last quickstep.
	buffer_body_roll_input(delta, -get_thrust_direction_vector())

	# The initial stagger always plays, even if the player taps immediately.
	var total: float = maxf(disorientation_duration, 0.0)
	var initial_lock: float = clampf(disorientation_body_roll_lock, 0.0, total)
	var elapsed: float = total - disorientation_timer
	if body_roll_input_buffered and elapsed + 0.00001 >= initial_lock:
		var direction: Vector2 = body_roll_requested_direction
		# Validate the existing five-frame body roll before clearing stagger.
		if start_body_roll(direction):
			is_disoriented = false
			disorientation_timer = 0.0
			stance_deflection_count = 0
			deflection_reentry_timer = 0.0
			deflection_square_released = false
			thrust_stagger_timer = 0.0
			block_recoil_velocity = Vector2.ZERO
			close_deflection_pose()
			print("Third deflection — escaped by body roll!")
			return

		# Failed animation validation leaves Romulus disoriented, able to retry.
		reset_body_roll_buffer()

	# Neither walking nor any other action may bypass the disorientation.
	velocity = block_recoil_velocity
	move_and_slide()


# End the visible recovery and its normal counter opportunity without
# resetting the deflection sequence or its separate stance re-entry window.
func close_deflection_pose() -> void:
	deflection_pose_timer = 0.0
	counter_window_timer = 0.0
	counter_target = null
	is_perfect_counter = false
	if sprite.animation.begins_with("deflect_"):
		sprite.play("idle_" + facing_direction)


# Precision counter: one release, one target, two damage events and one finishing grade.
func start_precision_counter() -> bool:
	if (
		is_disoriented or is_countering or is_thrust_preparing
		or is_thrust_releasing or is_skewering or is_extracting
		or is_attacking or not is_instance_valid(counter_target)
	):
		return false
	if not counter_target.has_method("begin_counter_target"):
		return false

	var difference: Vector2 = counter_target.global_position - global_position
	if difference.length_squared() < 0.01:
		return false
	counter_travel_direction = difference.normalized()
	var direction_name: String
	if absf(counter_travel_direction.x) > absf(counter_travel_direction.y):
		direction_name = "right" if counter_travel_direction.x > 0.0 else "left"
	else:
		direction_name = "down" if counter_travel_direction.y > 0.0 else "up"
	var animation_name: String = "precision_counter_" + direction_name
	if not sprite.sprite_frames.has_animation(animation_name):
		push_warning("Missing animation: " + animation_name)
		return false
	if sprite.sprite_frames.get_frame_count(animation_name) < 2:
		push_warning("Counter needs two frames: " + animation_name)
		return false

	counter_start_position = global_position
	counter_end_position = counter_target.global_position + counter_travel_direction * counter_exit_gap
	# Ignore only this target, not walls or other enemies.
	add_collision_exception_with(counter_target)
	counter_target.add_collision_exception_with(self)
	counter_collision_exception = true

	if test_move(global_transform, counter_end_position - global_position):
		restore_counter_collision()
		print("Counter path blocked.")
		return false

	if not counter_target.begin_counter_target():
		restore_counter_collision()
		return false

	is_countering = true
	# The counter owns the animation now; end the deflection visual timer
	# without discarding the reserved target or its locked counter grade.
	deflection_pose_timer = 0.0
	counter_slide_hit_done = false
	counter_slide_timer = maxf(counter_slide_duration, 0.01)
	counter_recovery_timer = 0.0
	counter_window_timer = 0.0
	thrust_stagger_timer = 0.0
	block_recoil_velocity = Vector2.ZERO
	velocity = Vector2.ZERO
	stance_deflection_count = 0
	deflection_reentry_timer = 0.0
	deflection_square_released = false
	thrust_input_pending = false
	thrust_hold_timer = 0.0
	chain_grace_timer = 0.0
	end_chain_pressure()
	sword_collision.set_deferred("disabled", true)
	facing_direction = direction_name
	thrust_direction = direction_name
	sprite.position = Vector2.ZERO
	sprite.play(animation_name)
	sprite.pause()
	sprite.set_frame_and_progress(0, 0.0)
	# Print the grade separately so controller timing can be tested in Output.
	if is_perfect_counter:
		print("PERFECT COUNTER!")
	else:
		print("NORMAL COUNTER!")
	return true


func update_precision_counter(delta: float) -> void:
	if counter_slide_timer > 0.0:
		if not is_instance_valid(counter_target):
			cancel_precision_counter()
			return
		var remaining: float = counter_slide_timer
		counter_slide_timer = maxf(remaining - delta, 0.0)
		var fraction: float = clampf(delta / remaining, 0.0, 1.0)
		var motion: Vector2 = (counter_end_position - global_position) * fraction
		if move_and_collide(motion):
			cancel_precision_counter()
			return
		# First hit occurs once when Romulus crosses the target's centre.
		var passed_enemy = (
			global_position - counter_target.global_position).dot(counter_travel_direction) >= 0.0

		if passed_enemy and not counter_slide_hit_done:
			counter_slide_hit_done = true

			if counter_target.has_method("apply_counter_slide_hit"):
				counter_target.apply_counter_slide_hit(counter_slide_damage)
		if counter_slide_timer <= 0.0:
			finish_counter_slide()
		return

	counter_recovery_timer = maxf(counter_recovery_timer - delta, 0.0)
	if counter_recovery_timer <= 0.0:
		# End i-frames and clear the grade when the ending pose recovers.
		is_countering = false
		is_perfect_counter = false
		sprite.play("idle_" + facing_direction)
		print("Counter recovery complete.")


func finish_counter_slide() -> void:
	restore_counter_collision()
	sprite.set_frame_and_progress(1, 0.0)
	# The perfect impact can freeze the world itself; avoid redundant recovery.
	var recovery: float = perfect_counter_recovery_duration if is_perfect_counter else counter_recovery_duration
	counter_recovery_timer = maxf(recovery, 0.01)
	if is_instance_valid(counter_target):
		# The player determines damage; the enemy determines the impact reaction.
		var finishing_damage: int = perfect_counter_damage if is_perfect_counter else counter_damage
		counter_target.finish_counter_target(
			-counter_travel_direction,
			finishing_damage,
			is_perfect_counter
		)
	counter_target = null
	print("Counter impact!")


func restore_counter_collision() -> void:
	if counter_collision_exception and is_instance_valid(counter_target):
		remove_collision_exception_with(counter_target)
		counter_target.remove_collision_exception_with(self)
	counter_collision_exception = false


func cancel_precision_counter() -> void:
	# A newly obstructed path must never leave Romulus inside the target.
	# Return to the known start of the failed slide before restoring collision.
	global_position = counter_start_position
	restore_counter_collision()
	if is_instance_valid(counter_target) and counter_target.has_method("cancel_counter_target"):
		counter_target.cancel_counter_target()
	counter_target = null
	counter_slide_timer = 0.0
	counter_recovery_timer = 0.0
	# Failed movement clears the locked grade and i-frames.
	is_countering = false
	is_perfect_counter = false
	sprite.play("idle_" + facing_direction)
	print("Counter cancelled: path or target unavailable.")

# Neutral-only dodge gate. No attack, recoil, guard, deflection or counter cancels.
func can_start_quickstep() -> bool:
	return (
		(sprite.animation.begins_with("idle_") or sprite.animation.begins_with("walk_"))
		and not is_countering
		and not is_quickstepping
		and not is_body_rolling
		and not is_jumping
		and not is_jump_attacking
		and not is_dodge_preparing
		and not is_dodge_rolling
		and not is_attacking
		and not is_thrust_preparing
		and not thrust_input_pending
		and not is_thrust_releasing
		and not is_skewering
		and not is_extracting
		and not is_disoriented
		and not hitstop_active
		and recovery_timer <= 0.0
		and chain_grace_timer <= 0.0
		and thrust_stagger_timer <= 0.0
		and deflection_pose_timer <= 0.0
		and block_recoil_velocity.length() <= 0.1
		and not Input.is_action_pressed("attack_light")
		and not Input.is_action_just_released("attack_light")
	)


# Clear dodge input and secondary dodge continuation states.
func clear_dodge_input() -> void:
	dodge_input_pending = false
	dodge_hold_timer = 0.0
	dodge_requested_direction = Vector2.ZERO
	dodge_press_facing = ""

	# Prevent stale secondary dodge inputs from carrying into other actions.
	body_roll_followup_pending = false
	body_roll_chain_timer = 0.0


# Distinguish quickstep, secondary body roll and dive roll inputs.
func process_dodge_input(delta: float, direction: Vector2) -> bool:
	if not can_start_quickstep():
		clear_dodge_input()
		return false

	if Input.is_action_just_pressed("dodge"):
		dodge_input_pending = true
		dodge_hold_timer = 0.0
		dodge_requested_direction = Vector2.ZERO

		# Preserve facing immediately when Circle is pressed.
		dodge_press_facing = facing_direction

		# NEW: Determine whether this is a secondary dodge input.
		body_roll_followup_pending = body_roll_chain_timer > 0.0

		# Default to the previous quickstep direction without analogue input.
		if body_roll_followup_pending:
			dodge_requested_direction = quickstep_direction

		# Consume the continuation window.
		body_roll_chain_timer = 0.0

	if not dodge_input_pending:
		return false

	# Independently select the requested dodge direction.
	if direction.length() > 0.2:
		dodge_requested_direction = direction

	if Input.is_action_pressed("dodge"):
		dodge_hold_timer += delta

		if dodge_hold_timer >= dodge_hold_threshold:
			var initial_facing: String = dodge_press_facing
			var requested_direction: Vector2 = dodge_requested_direction

			# A deliberate hold always selects regular dive roll preparation.
			clear_dodge_input()

			if initial_facing != "":
				facing_direction = initial_facing

			if not start_dodge_preparation():
				return false

			# Preserve independent directional selection during preparation.
			if requested_direction.length() > 0.2:
				if absf(requested_direction.x) > absf(requested_direction.y):
					dodge_prepare_direction = "right" if requested_direction.x > 0.0 else "left"
				else:
					dodge_prepare_direction = "down" if requested_direction.y > 0.0 else "up"

			return true

		# Preserve immediate movement lock during tap or hold detection.
		velocity = Vector2.ZERO
		sprite.play("idle_" + facing_direction)
		return true

	if Input.is_action_just_released("dodge"):
		# Store the intended action before clearing the input state.
		var requested_direction: Vector2 = dodge_requested_direction
		var execute_body_roll: bool = body_roll_followup_pending

		clear_dodge_input()

		# NEW: A second tap within the continuation window selects body roll.
		if execute_body_roll:
			if start_body_roll(requested_direction):
				return true

		# Otherwise perform the regular quickstep.
		return start_quickstep(requested_direction)

	return false


# Faces opposite to the requested direction of travel.
func start_quickstep(direction: Vector2, recovery_escape: bool = false) -> bool:
	# Allow a defensive escape when authorised by Combat Logic.
	if not recovery_escape and not can_start_quickstep():
		return false

	# A neutral Circle tap moves directly backwards relative to current facing.
	if direction.length() <= 0.2:
		match facing_direction:
			"up":
				direction = Vector2.DOWN
			"down":
				direction = Vector2.UP
			"left":
				direction = Vector2.RIGHT
			"right":
				direction = Vector2.LEFT
			_:
				direction = Vector2.UP

	var travel: Vector2
	var new_facing: String
	var animation_name: String

	# Four cardinal directions only; no diagonal sprite or movement.
	if absf(direction.x) > absf(direction.y):
		if direction.x > 0.0:
			travel = Vector2.RIGHT
			new_facing = "left"
			animation_name = "backstep_right"
		else:
			travel = Vector2.LEFT
			new_facing = "right"
			animation_name = "backstep_left"
	else:
		if direction.y > 0.0:
			travel = Vector2.DOWN
			new_facing = "up"
			animation_name = "backstep_down"
		else:
			travel = Vector2.UP
			new_facing = "down"
			animation_name = "backstep_up"

	# Warn about a missing sprite rather than silently entering a broken state.
	if not sprite.sprite_frames.has_animation(animation_name):
		push_warning("Missing quickstep animation: " + animation_name)
		return false

	if sprite.sprite_frames.get_frame_count(animation_name) <= 0:
		push_warning("Empty quickstep animation: " + animation_name)
		return false

	quickstep_direction = travel
	facing_direction = new_facing
	quickstep_start_position = global_position
	quickstep_timer = maxf(quickstep_duration, 0.01)
	quickstep_recovery_timer = 0.0
	quickstep_obstructed = false
	# Each new quickstep starts with a clean secondary dodge buffer.
	reset_body_roll_buffer()
	body_roll_chain_timer = 0.0
	body_roll_followup_pending = false
	is_quickstepping = true
	velocity = Vector2.ZERO
	sprite.position = Vector2.ZERO

	# The single selected running frame is held during the physical hop.
	sprite.play(animation_name)
	sprite.set_frame_and_progress(0, 0.0)
	sprite.pause()

	print("Quickstep started: ", quickstep_direction, " from ", quickstep_start_position)
	return true

# Clear the shared body-roll buffer without changing normal dodge input.
func reset_body_roll_buffer() -> void:
	body_roll_input_pending = false
	body_roll_input_buffered = false
	body_roll_hold_timer = 0.0
	body_roll_requested_direction = Vector2.ZERO


# Register a short Circle tap from a quickstep or a third-deflection stagger.
func buffer_body_roll_input(delta: float, fallback_direction: Vector2 = Vector2.ZERO) -> void:
	# Only one additional dodge or stagger escape may be buffered.
	if body_roll_input_buffered:
		return

	var direction: Vector2 = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	# Begin detecting the second Circle input.
	if Input.is_action_just_pressed("dodge"):
		body_roll_input_pending = true
		body_roll_hold_timer = 0.0

		# Quickstep defaults to its prior travel; stagger supplies a retreat.
		body_roll_requested_direction = fallback_direction if fallback_direction.length() > 0.2 else quickstep_direction

	if not body_roll_input_pending:
		return

	# Allow the second dodge to use an independent direction.
	if direction.length() > 0.2:
		body_roll_requested_direction = direction

	if Input.is_action_pressed("dodge"):
		body_roll_hold_timer += delta

	# Only a short tap authorises the secondary body roll.
	if Input.is_action_just_released("dodge"):
		body_roll_input_pending = false

		# Validate the requested direction before interrupting the first quickstep.
		var suffix: String = get_body_roll_direction_name(body_roll_requested_direction)
		if (
			body_roll_hold_timer < dodge_hold_threshold
			and suffix != ""
			and has_dodge_frames("body_roll_" + suffix, 5)
		):
			body_roll_input_buffered = true
			print("Body roll buffered!")

		body_roll_hold_timer = 0.0
		
# Advance the quickstep and allow an immediate secondary body roll.
func update_quickstep(delta: float) -> void:

	# A confirmed second Circle tap immediately begins the body roll.
	if body_roll_input_buffered:
		finish_quickstep(quickstep_obstructed)
		return

	# Handle quickstep landing recovery.
	if quickstep_timer <= 0.0:
		quickstep_recovery_timer -= delta

		if quickstep_recovery_timer <= 0.0:

			# Do not discard a second Circle input that is still
			# being classified as a tap or hold.
			if body_roll_input_pending:
				if body_roll_hold_timer < dodge_hold_threshold:
					return

			finish_quickstep(quickstep_obstructed)

		return

	# Preserve the existing quickstep movement.
	var duration: float = maxf(quickstep_duration, 0.01)
	var step_time: float = minf(delta, quickstep_timer)
	var step_speed: float = maxf(quickstep_distance, 0.0) / duration

	var collision = move_and_collide(
		quickstep_direction * step_speed * step_time
	)

	quickstep_timer = maxf(quickstep_timer - step_time, 0.0)

	# Preserve the original quickstep hop.
	var progress: float = clampf(
		1.0 - quickstep_timer / duration,
		0.0,
		1.0
	)

	sprite.position.y = -sin(progress * PI) * quickstep_hop_height

	# Finish physical movement when time expires or an obstacle is hit.
	if collision != null or quickstep_timer <= 0.00001:
		quickstep_timer = 0.0
		quickstep_recovery_timer = maxf(quickstep_recovery_duration, 0.0)
		quickstep_obstructed = collision != null
		velocity = Vector2.ZERO
		sprite.position = Vector2.ZERO


# Finish the initial quickstep and allow a secondary dodge.
func finish_quickstep(obstructed: bool) -> void:
	is_quickstepping = false
	quickstep_timer = 0.0
	velocity = Vector2.ZERO
	sprite.position = Vector2.ZERO
	sprite.play("idle_" + facing_direction)

	print("Quickstep distance: ", global_position.distance_to(quickstep_start_position))

	if obstructed:
		print("Quickstep obstructed!")

	# Preserve the second tap and its independently selected direction.
	var execute_body_roll: bool = body_roll_input_buffered
	var requested_direction: Vector2 = body_roll_requested_direction

	# Consume the buffered input.
	reset_body_roll_buffer()
	body_roll_chain_timer = 0.0

	# Immediately execute an already buffered body roll.
	if execute_body_roll:
		if start_body_roll(requested_direction):
			return

	# NEW: Allow a second tap even after returning to neutral.
	body_roll_chain_timer = body_roll_chain_window

# Convert the independently selected input to one of four cardinal directions.
func get_body_roll_direction_name(direction: Vector2) -> String:
	if direction.length() <= 0.2:
		return ""
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Start the secondary quickstep as a grounded body roll in all four directions.
func start_body_roll(direction: Vector2) -> bool:
	if is_body_rolling:
		return false
	var suffix: String = get_body_roll_direction_name(direction)
	if suffix == "":
		return false

	var animation_name: String = "body_roll_" + suffix

	# Ensure all four rolling frames and recovery frame exist.
	if not has_dodge_frames(animation_name, 5):
		return false

	# Store the original appearance before scaling or tinting the body roll.
	body_roll_original_scale = sprite.scale
	body_roll_original_tint = sprite.self_modulate

	# Store the original ground alignment before changing sprites.
	body_roll_floor_y = sprite.position.y + dodge_pose_bottom(
		str(sprite.animation), sprite.frame, 0.0
	)

	# Consume the chain or stagger escape before starting the body roll.
	clear_dodge_input()
	reset_body_roll_buffer()
	is_body_rolling = true
	body_roll_elapsed = 0.0
	velocity = Vector2.ZERO

	# Travel direction and mechanical facing are perpendicular.
	# The facing stays locked throughout both rotations and seated recovery.
	match suffix:
		"right":
			body_roll_direction = Vector2.RIGHT
			facing_direction = "down"
		"left":
			body_roll_direction = Vector2.LEFT
			facing_direction = "up"
		"up":
			body_roll_direction = Vector2.UP
			facing_direction = "right"
		"down":
			body_roll_direction = Vector2.DOWN
			facing_direction = "left"

	sprite.play(animation_name)
	sprite.pause()

	# Immediately assume the grounded horizontal pose.
	set_body_roll_pose(0)

	print("Body roll started: ", suffix, " | Facing: ", facing_direction)
	return true


# Control sprite orientation independently of physical movement.
func set_body_roll_pose(frame_index: int) -> void:
	sprite.set_frame_and_progress(frame_index, 0.0)

	if frame_index < 4:
		# Keep both alternating sprites in the same head orientation.
		# A 0-degree sprite points head-up; positive quarter-turn points right.
		if body_roll_direction == Vector2.RIGHT:
			sprite.rotation = PI
		elif body_roll_direction == Vector2.LEFT:
			sprite.rotation = 0.0
		elif body_roll_direction == Vector2.UP:
			sprite.rotation = PI * 0.5
		else:
			sprite.rotation = -PI * 0.5
		# A smaller, darker sprite suggests a body closer to the ground.
		sprite.scale = body_roll_original_scale * clampf(body_roll_scale_factor, 0.1, 1.0)
		var shade: float = clampf(body_roll_darkness, 0.0, 1.0)
		# Use self_modulate so the existing red damage flash remains independent.
		sprite.self_modulate = body_roll_original_tint * Color(shade, shade, shade, 1.0)
	else:
		# Restore the upright seated pose and appearance on frame 4.
		sprite.rotation = 0.0
		sprite.scale = body_roll_original_scale
		sprite.self_modulate = body_roll_original_tint

	# Align using the current scaled silhouette; never resize the collision body.
	var bottom: float = dodge_pose_bottom(
		str(sprite.animation),
		frame_index,
		sprite.rotation
	)

	sprite.position = Vector2(0.0, body_roll_floor_y - bottom)

	if frame_index < 4:
		# The entire rolling phase remains below the original foot plane.
		sprite.position.y += body_roll_ground_sink

		# Two contact pulses: one per rotation, not one per sprite frame.
		# Derive the pulse from elapsed time, so it never changes travel or recovery.
		var duration: float = maxf(body_roll_duration, 0.01)
		var first_duration: float = duration * clampf(body_roll_first_time_fraction, 0.1, 0.9)
		# Restart the contact pulse exactly at the beginning of each rotation.
		var contact_time: float = body_roll_elapsed
		var cycle_duration: float = first_duration
		if body_roll_elapsed >= first_duration:
			contact_time -= first_duration
			cycle_duration = duration - first_duration
		var shake_duration: float = minf(maxf(body_roll_shake_duration, 0.0), cycle_duration)
		if shake_duration > 0.0 and contact_time < shake_duration:
			var shake_progress: float = contact_time / shake_duration
			var shake: float = cos(shake_progress * TAU) * body_roll_shake_strength * (1.0 - shake_progress)
			sprite.position.y += shake


# Advance grounded movement and manually control animation frames.
func update_body_roll(delta: float) -> void:
	var duration: float = maxf(body_roll_duration, 0.01)

	# Frame 4: committed stationary recovery.
	if body_roll_elapsed >= duration:
		body_roll_elapsed += delta

		if body_roll_elapsed >= duration + body_roll_recovery_duration:
			finish_body_roll()

		return

	# First rotation carries more momentum, second rotation covers less
	# distance over a longer time. The two distances still sum to the total.
	var first_duration: float = duration * clampf(body_roll_first_time_fraction, 0.1, 0.9)
	var first_distance: float = maxf(body_roll_distance, 0.0) * clampf(body_roll_first_distance_fraction, 0.0, 1.0)
	var second_distance: float = maxf(body_roll_distance, 0.0) - first_distance
	var step_time: float = minf(delta, duration - body_roll_elapsed)

	# Integrate the exact distance on each side of the phase boundary.
	var first_time: float = clampf(first_duration - body_roll_elapsed, 0.0, step_time)
	var second_time: float = step_time - first_time
	var travel_distance: float = (
		first_distance / first_duration * first_time
		+ second_distance / (duration - first_duration) * second_time
	)
	var collision = move_and_collide(body_roll_direction * travel_distance)
	body_roll_elapsed += step_time

	var progress: float = clampf(body_roll_elapsed / duration, 0.0, 1.0)
	# Allocate two sprite frames to each rotation, using independent timings.
	var rolling_frame: int
	if body_roll_elapsed < first_duration:
		rolling_frame = mini(int(body_roll_elapsed / first_duration * 2.0), 1)
	else:
		var second_progress: float = (body_roll_elapsed - first_duration) / (duration - first_duration)
		rolling_frame = 2 + mini(int(second_progress * 2.0), 1)

	set_body_roll_pose(rolling_frame)

	# Finish travel when the duration ends or an obstacle is encountered.
	if progress >= 0.9999 or collision != null:
		body_roll_elapsed = duration
		velocity = Vector2.ZERO
		set_body_roll_pose(4)


# Restore neutral controls after the body roll recovery.
func finish_body_roll() -> void:
	is_body_rolling = false
	body_roll_elapsed = 0.0
	# No secondary dodge is carried across the committed recovery.
	clear_dodge_input()
	velocity = Vector2.ZERO

	# Restore the normal upright sprite even if recovery is ended early.
	sprite.rotation = 0.0
	sprite.position = Vector2.ZERO
	sprite.scale = body_roll_original_scale
	sprite.self_modulate = body_roll_original_tint

	# Maintain the perpendicular facing selected at the start of the body roll.
	sprite.play("idle_" + facing_direction)

	print("Body roll complete!")
	
# Start a stationary, vulnerable dodge preparation stance.
func start_dodge_preparation() -> bool:
	# Keep the default roll direction independent of the preparation art.
	dodge_prepare_direction = facing_direction

	# The existing preparation animations are named for the opposite
	# travel direction: dodge_prepare_left visually faces right.
	var pose_direction: String = facing_direction
	match facing_direction:
		"right":
			pose_direction = "left"
		"left":
			pose_direction = "right"
		"up":
			pose_direction = "down"
		"down":
			pose_direction = "up"

	var animation_name: String = "dodge_prepare_" + pose_direction
	if not has_dodge_frames(animation_name, 1):
		return false

	is_dodge_preparing = true
	dodge_prepare_shake_timer = maxf(dodge_prepare_shake_duration, 0.0)
	velocity = Vector2.ZERO
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.play(animation_name)
	sprite.set_frame_and_progress(0, 0.0)
	sprite.pause()

	print("Dodge ready!")
	return true


# Lock the preparation pose while independently selecting roll travel.
func update_dodge_preparation(delta: float) -> void:
	velocity = Vector2.ZERO
	var direction: Vector2 = Input.get_vector(
		"ui_left", "ui_right", "ui_up", "ui_down"
	)

	# Store the selected roll direction, but leave facing and the sprite
	# unchanged. A neutral stick retains the last valid choice.
	if direction.length() > 0.2:
		if absf(direction.x) > absf(direction.y):
			dodge_prepare_direction = "right" if direction.x > 0.0 else "left"
		else:
			dodge_prepare_direction = "down" if direction.y > 0.0 else "up"

	# The ready shake is visual only and triggers once per hold.
	if dodge_prepare_shake_timer > 0.0:
		dodge_prepare_shake_timer = maxf(dodge_prepare_shake_timer - delta, 0.0)
		sprite.position = Vector2(randf_range(-dodge_prepare_shake_strength, dodge_prepare_shake_strength), 0.0)
	else:
		sprite.position = Vector2.ZERO

	# Only the actual roll updates facing and selects its travel animation.
	if not Input.is_action_pressed("dodge"):
		if start_dodge_roll():
			return

		is_dodge_preparing = false
		dodge_prepare_shake_timer = 0.0
		sprite.position = Vector2.ZERO
		sprite.rotation = 0.0
		sprite.play("idle_" + facing_direction)


# Prevent a missing or incomplete animation from trapping the player in a state.
func has_dodge_frames(animation_name: String, count: int) -> bool:
	if not sprite.sprite_frames.has_animation(animation_name):
		push_warning("Missing dodge animation: " + animation_name)
		return false
	if sprite.sprite_frames.get_frame_count(animation_name) < count:
		push_warning("Incomplete dodge animation: " + animation_name)
		return false
	return true


# Use the real opaque pixels, not the transparent 64x64 frame border,
# to find the lowest visible point of a rotated pose.
func get_dodge_silhouette(animation_name: String, frame_index: int) -> PackedVector2Array:
	var key: String = animation_name + ":" + str(frame_index)
	if dodge_roll_silhouettes.has(key):
		return dodge_roll_silhouettes[key]

	var texture: Texture2D = sprite.sprite_frames.get_frame_texture(animation_name, frame_index)
	var points := PackedVector2Array()
	if texture == null:
		points.append(Vector2.ZERO)
		return points

	var image: Image = texture.get_image()
	var size: Vector2 = texture.get_size()
	var origin: Vector2 = -size * 0.5 if sprite.centered else Vector2.ZERO
	origin += sprite.offset

	# The left and right edges of each occupied row determine the exact
	# support height at every rotation. Cache them to avoid repeated image reads.
	if image != null and not image.is_empty():
		var bounds: Rect2i = image.get_used_rect()
		for y in range(bounds.position.y, bounds.end.y):
			var left: int = -1
			var right: int = -1
			for x in range(bounds.position.x, bounds.end.x):
				if image.get_pixel(x, y).a > 0.10:
					if left < 0:
						left = x
					right = x
			if left >= 0:
				points.append(origin + Vector2(left, y))
				points.append(origin + Vector2(left, y + 1))
				points.append(origin + Vector2(right + 1, y))
				points.append(origin + Vector2(right + 1, y + 1))

	# Fallback for unloaded/opaque placeholder textures.
	if points.is_empty():
		points.append(origin)
		points.append(origin + Vector2(size.x, 0.0))
		points.append(origin + Vector2(0.0, size.y))
		points.append(origin + size)

	dodge_roll_silhouettes[key] = points
	return points


# Lowest visible pixel edge in player-local Y after rotation and scale.
func dodge_pose_bottom(animation_name: String, frame_index: int, angle: float) -> float:
	var points: PackedVector2Array = get_dodge_silhouette(animation_name, frame_index)
	var lowest: float = -INF
	for point in points:
		var scaled_point: Vector2 = point * sprite.scale
		lowest = maxf(lowest, scaled_point.rotated(angle).y)

	return lowest if is_finite(lowest) else 0.0


# Set pose/frame and align the lowest pixel to the original foot plane.
# A positive lift is permitted in the first dive phase only.
func set_dodge_roll_pose(frame_index: int, angle: float, lift: float) -> void:
	sprite.set_frame_and_progress(frame_index, 0.0)
	sprite.rotation = angle
	var bottom: float = dodge_pose_bottom(str(sprite.animation), frame_index, angle)
	sprite.position = Vector2(0.0, dodge_roll_floor_y - bottom - maxf(lift, 0.0))


# Starting angle: horizontal for left/right; upright for the vertical dive.
func dodge_roll_initial_angle() -> float:
	if dodge_roll_direction == Vector2.RIGHT:
		return PI * 0.5
	if dodge_roll_direction == Vector2.LEFT:
		return -PI * 0.5
	return 0.0


# Begin a roll in the selected travel direction, independent of the ready pose.
func start_dodge_roll() -> bool:
	if not is_dodge_preparing:
		return false

	var travel: Vector2
	match dodge_prepare_direction:
		"up":
			travel = Vector2.UP
		"down":
			travel = Vector2.DOWN
		"left":
			travel = Vector2.LEFT
		"right":
			travel = Vector2.RIGHT
		_:
			return false

	var animation_name: String = "dodge_roll_" + dodge_prepare_direction
	if not has_dodge_frames(animation_name, 3):
		return false

	# Measure the preparation pose's original foot plane before it changes.
	dodge_roll_floor_y = sprite.position.y + dodge_pose_bottom(
		str(sprite.animation), sprite.frame, 0.0
	)

	# Cache all three silhouette outlines once before the roll.
	for frame_index in range(3):
		get_dodge_silhouette(animation_name, frame_index)

	is_dodge_preparing = false
	dodge_prepare_shake_timer = 0.0
	is_dodge_rolling = true
	dodge_roll_elapsed = 0.0
	dodge_roll_direction = travel
	facing_direction = dodge_prepare_direction
	velocity = Vector2.ZERO
	sprite.position = Vector2.ZERO
	sprite.play(animation_name)
	sprite.pause()

	# Frame 0 is already oriented for the initial dive on release.
	set_dodge_roll_pose(0, dodge_roll_initial_angle(), 0.0)
	print("Dive roll started: ", facing_direction)
	return true


# Three visual phases: dive, accelerated tumble and kneeling recovery.
func update_dodge_roll(delta: float) -> void:
	var duration: float = maxf(dodge_roll_duration, 0.01)

	# Frame 2: preserve stationary, vulnerable landing recovery.
	if dodge_roll_elapsed >= duration:
		dodge_roll_elapsed += delta
		if dodge_roll_elapsed >= duration + maxf(dodge_roll_landing_duration, 0.0):
			finish_dodge_roll()
		return

	# Preserve the existing animation timing.
	var dive_fraction: float = clampf(dodge_roll_dive_fraction, 0.1, 0.8)
	var dive_duration: float = duration * dive_fraction

	# NEW: Divide total travel distance between dive and tumble.
	var total_distance: float = maxf(dodge_roll_distance, 0.0)
	var dive_distance: float = total_distance * dodge_roll_dive_distance_fraction
	var tumble_distance: float = total_distance - dive_distance

	# NEW: Calculate independent movement speeds.
	var dive_speed: float = dive_distance / dive_duration
	var tumble_speed: float = tumble_distance / (duration - dive_duration)

	var step_time: float = minf(delta, duration - dodge_roll_elapsed)

	# NEW: Accurately split movement when crossing between both phases.
	var dive_time: float = clampf(
		dive_duration - dodge_roll_elapsed,
		0.0,
		step_time
	)
	var tumble_time: float = step_time - dive_time

	var travel_distance: float = (
		dive_speed * dive_time
		+ tumble_speed * tumble_time
	)

	# Maintain physical collisions throughout both movement phases.
	var collision = move_and_collide(
		dodge_roll_direction * travel_distance
	)

	dodge_roll_elapsed += step_time
	var progress: float = clampf(dodge_roll_elapsed / duration, 0.0, 1.0)

	if progress < dive_fraction:
		# Frame 0: preserve the existing horizontal dive and hop.
		var dive_progress: float = progress / dive_fraction
		var lift: float = sin(dive_progress * PI) * maxf(dodge_roll_hop_height, 0.0)

		set_dodge_roll_pose(0, dodge_roll_initial_angle(), lift)

	else:
		# Frame 1: preserve the original rotation and ground tumble.
		var tumble_progress: float = (
			(progress - dive_fraction) / (1.0 - dive_fraction)
		)

		var angle: float

		if dodge_roll_direction == Vector2.RIGHT:
			angle = lerpf(PI * 0.5, TAU, tumble_progress)

		elif dodge_roll_direction == Vector2.LEFT:
			angle = lerpf(-PI * 0.5, -TAU, tumble_progress)

		else:
			# Vertical rolls use the existing upside-down middle frame.
			angle = PI

		set_dodge_roll_pose(1, angle, 0.0)

		# Preserve the sprite's custom ground dip.
				# Preserve the existing grounded tumble depth.
		sprite.position.y += dodge_roll_tumble_sink

		# Brief vertical vibration when Romulus contacts the ground.
		var contact_time: float = maxf(dodge_roll_elapsed - dive_duration, 0.0)
		var contact_shake_duration: float = 0.20
		var contact_shake_strength: float = 18.0

		# Gradually remove the vibration without interrupting the roll.
		if contact_time < contact_shake_duration:
			var shake_progress: float = contact_time / contact_shake_duration
			sprite.position.y += cos(shake_progress * TAU) * contact_shake_strength * (1.0 - shake_progress)

	# Frame 2: finish movement and plant the kneeling pose.
	if progress >= 0.9999 or collision != null:
		dodge_roll_elapsed = duration
		velocity = Vector2.ZERO

		set_dodge_roll_pose(2, 0.0, 0.0)

		# Preserve the approved landing position.
		sprite.position.y += dodge_roll_landing_sink


# Restore neutral controls only after the landing recovery ends.
func finish_dodge_roll() -> void:
	is_dodge_rolling = false
	dodge_roll_elapsed = 0.0
	velocity = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.position = Vector2.ZERO
	sprite.play("idle_" + facing_direction)
	print("Dive roll complete!")


# Initiates a cardinal jump from neutral; no movement input means jump in place.
func start_jump(direction: Vector2) -> bool:
	if not can_start_quickstep():
		return false

	var travel: Vector2 = Vector2.ZERO
	var jump_facing: String = facing_direction
	if direction.length() > 0.2:
		if absf(direction.x) > absf(direction.y):
			travel = Vector2.RIGHT if direction.x > 0.0 else Vector2.LEFT
			jump_facing = "right" if direction.x > 0.0 else "left"
		else:
			travel = Vector2.DOWN if direction.y > 0.0 else Vector2.UP
			jump_facing = "down" if direction.y > 0.0 else "up"
	var animation_name: String = "jump_" + jump_facing
	if not has_dodge_frames(animation_name, 5):
		return false

	clear_dodge_input()
	# Ordinary jumping is not a defensive deflection continuation.
	stance_deflection_count = 0
	deflection_reentry_timer = 0.0
	deflection_square_released = false
	facing_direction = jump_facing
	jump_direction = travel
	is_jumping = true
	jump_elapsed = 0.0
	current_height = 0.0
	velocity = Vector2.ZERO
	sprite.position = Vector2.ZERO
	sprite.play(animation_name)
	sprite.set_frame_and_progress(0, 0.0)
	sprite.pause()
	print("Jump started!")
	return true


# The existing visual arc becomes a mechanical relative height. Ground collision
# stays active; height-aware level geometry and aerial hurtboxes are future work.
func update_jump(delta: float) -> void:
	var duration: float = maxf(jump_duration, 0.01)
	var step_time: float = minf(delta, duration - jump_elapsed)
	jump_elapsed += step_time
	var progress: float = clampf(jump_elapsed / duration, 0.0, 1.0)
	current_height = maxf(sin(progress * PI) * jump_height, 0.0)
	sprite.position.y = -current_height
	var collision = move_and_collide(
		jump_direction * (jump_distance / duration) * step_time
	)
	if collision != null:
		jump_direction = Vector2.ZERO
	sprite.set_frame_and_progress(mini(int(progress * 5.0), 4), 0.0)
	if progress >= 1.0:
		finish_jump()


# Grounded neutral controls return after the jump.
func finish_jump() -> void:
	is_jumping = false
	jump_elapsed = 0.0
	jump_direction = Vector2.ZERO
	current_height = 0.0
	velocity = Vector2.ZERO
	sprite.position = Vector2.ZERO
	sprite.play("idle_" + facing_direction)
	print("Jump complete!")


# Square at any point in the jump locks travel and commits to the attack.
func start_jump_attack() -> bool:
	if not is_jumping:
		return false
	var animation_name: String = "jump_attack_" + facing_direction
	if not has_dodge_frames(animation_name, 3):
		return false

	is_jumping = false
	is_jump_attacking = true

	# Clear previous sword contacts before starting a new jump attack.
	jump_attack_direct_targets.clear()
	jump_attack_start_height = current_height
	jump_attack_elapsed = 0.0
	jump_attack_phase = JumpAttackPhase.RISE
	jump_direction = Vector2.ZERO
	velocity = Vector2.ZERO
	print("Jump attack initiated!")
	return true


# Three poses, four mechanical phases. Impact is resolved exactly once.
func update_jump_attack(delta: float) -> void:
	velocity = Vector2.ZERO
	jump_attack_elapsed += delta
	match jump_attack_phase:
		JumpAttackPhase.RISE:
			var progress: float = clampf(
				jump_attack_elapsed / maxf(jump_attack_rise_duration, 0.01), 0.0, 1.0
			)
			current_height = lerpf(jump_attack_start_height, jump_height, progress)
			sprite.position.y = -current_height
			if progress >= 1.0:
				jump_attack_phase = JumpAttackPhase.ANTICIPATION
				jump_attack_elapsed = 0.0
				sprite.play("jump_attack_" + facing_direction)
				sprite.set_frame_and_progress(0, 0.0)
				sprite.pause()

		JumpAttackPhase.ANTICIPATION:
			# Frame 0: momentary suspended raised-sword pose.
			current_height = jump_height
			sprite.position.y = -current_height
			if jump_attack_elapsed >= jump_attack_anticipation_duration:
				jump_attack_phase = JumpAttackPhase.SLAM
				jump_attack_elapsed = 0.0
				sprite.set_frame_and_progress(1, 0.0)
				# Check sword contact immediately when the downward attack begins.
				resolve_jump_attack_sword_hit()

		JumpAttackPhase.SLAM:
			# Keep checking sword contact throughout the descending frame.
			# Previously struck enemies are excluded automatically.
			resolve_jump_attack_sword_hit()
			# Frame 1: accelerate rapidly down; physical ground position is locked.
			var progress: float = clampf(
				jump_attack_elapsed / maxf(jump_attack_slam_duration, 0.01), 0.0, 1.0
			)
			current_height = lerpf(jump_height, 0.0, progress * progress)
			sprite.position.y = -current_height
			if progress >= 1.0:
				# Frame 2: grounded impact; change phase BEFORE resolving damage.
				current_height = 0.0
				sprite.position = Vector2.ZERO
				sprite.set_frame_and_progress(2, 0.0)
				jump_attack_phase = JumpAttackPhase.LANDING
				jump_attack_elapsed = 0.0
				resolve_jump_attack_impact()
				print("HEAVY SLAM!")

		JumpAttackPhase.LANDING:
			# Visual-only vibration fades; the body remains grounded and vulnerable.
			current_height = 0.0
			var shake_progress: float = clampf(
				jump_attack_elapsed / maxf(jump_attack_shake_duration, 0.01), 0.0, 1.0
			)
			sprite.position.y = sin(
				jump_attack_elapsed * TAU * jump_attack_shake_frequency
			) * jump_attack_shake_strength * (1.0 - shake_progress)
			if jump_attack_elapsed >= jump_attack_landing_duration:
				finish_jump_attack()


# Reset the slam's lock and all jump visuals after the planted-sword recovery.
func finish_jump_attack() -> void:
	is_jump_attacking = false
	jump_attack_phase = JumpAttackPhase.RISE
	jump_attack_elapsed = 0.0
	current_height = 0.0
	finish_jump()
	print("Jump attack complete!")


# Forward impact direction (matches the directional jump attack sprite).
func get_jump_attack_direction() -> Vector2:
	match facing_direction:
		"up":
			return Vector2.UP
		"down":
			return Vector2.DOWN
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


# Instant body-only shape query. Exclude Romulus and deduplicate enemy bodies.
func query_jump_attack_targets(shape: Shape2D, impact_position: Vector2) -> Array[Node2D]:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, impact_position)
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var targets: Array[Node2D] = []
	var results = get_world_2d().direct_space_state.intersect_shape(query, 64)
	for result in results:
		var enemy = result["collider"] as Node2D
		if is_instance_valid(enemy) and enemy.has_method("receive_jump_slam"):
			if not targets.has(enemy):
				targets.append(enemy)
	return targets


# Check direct sword contact first, then snapshot the appropriate impact area.
# No direct target receives additional splash damage or splash pushback.
# Resolves direct sword contact during frame 1.
func resolve_jump_attack_sword_hit() -> void:
	var direction: Vector2 = get_jump_attack_direction()
	var impact_position: Vector2 = global_position + direction * jump_attack_impact_offset

	var sword_shape := RectangleShape2D.new()

	if absf(direction.x) > 0.5:
		sword_shape.size = Vector2(jump_attack_direct_length, jump_attack_direct_width)
	else:
		sword_shape.size = Vector2(jump_attack_direct_width, jump_attack_direct_length)

	var targets: Array[Node2D] = query_jump_attack_targets(sword_shape, impact_position)

	for enemy in targets:
		# Prevent the same enemy from receiving repeated sword damage.
		if not is_instance_valid(enemy) or jump_attack_direct_targets.has(enemy):
			continue

		jump_attack_direct_targets.append(enemy)

		var push_direction: Vector2 = global_position.direction_to(enemy.global_position)

		if push_direction == Vector2.ZERO:
			push_direction = direction

		enemy.call("receive_jump_slam", true, jump_attack_direct_damage, push_direction)

		print("Heavy slam — direct sword hit!")


# Resolves ground impact only when frame 2 activates.
func resolve_jump_attack_impact() -> void:
	var direction: Vector2 = get_jump_attack_direction()
	var impact_position: Vector2 = global_position + direction * jump_attack_impact_offset

	# Successful sword contact reduces the AoE and removes splash damage.
	var has_direct_hit: bool = not jump_attack_direct_targets.is_empty()

	var aoe_shape := CircleShape2D.new()
	aoe_shape.radius = jump_attack_reduced_aoe_radius if has_direct_hit else jump_attack_aoe_radius

	var targets: Array[Node2D] = query_jump_attack_targets(aoe_shape, impact_position)

	for enemy in targets:
		# Direct sword targets must not receive another hit.
		if not is_instance_valid(enemy) or jump_attack_direct_targets.has(enemy):
			continue

		var push_direction: Vector2 = global_position.direction_to(enemy.global_position)

		if push_direction == Vector2.ZERO:
			push_direction = direction

		var splash_damage: int = 0 if has_direct_hit else jump_attack_aoe_damage

		enemy.call("receive_jump_slam", false, splash_damage, push_direction)

	print("Heavy slam — ground impact!")


# ------------------------------------------------------------
# COMBAT COMPONENT INTERFACE (input and move execution only)
# ------------------------------------------------------------
# Translate controller input and animation state into combat intent.
# The timing, buffer and transition permissions belong to CombatLogic.
func handle_slash_transition(delta: float, animation_ended: bool = false) -> bool:
	var decision: CombatRules.Transition = combat_logic.evaluate_slash(
		delta,
		# Authorise standalone overhead slashes and chained reverse slashes.
		is_attacking and (
			(
				sprite.animation.begins_with("halfslash_")
				and combo_step == 0
				and not successful_chain
			)
			or (
				sprite.animation.begins_with("reverse_")
				and successful_chain
				and combo_step % 2 == 1
			)
		),
		sprite.frame,
		sprite.sprite_frames.get_frame_count(sprite.animation) - 1,
		combo_broken,
		hitstop_active,
		Input.is_action_just_pressed("attack_light"),
		Input.is_action_pressed("attack_light"),
		Input.is_action_just_pressed("dodge"),
		Input.is_action_pressed("dodge"),
		dodge_hold_threshold,
		animation_ended,
		# Reverse slashes have an earlier third-input thrust buffer.
		sprite.animation.begins_with("reverse_")
	)

	match decision:
		CombatRules.Transition.NONE:
			return false
		CombatRules.Transition.BREAK_CHAIN:
			combo_broken = true
			return false
		CombatRules.Transition.WAIT:
			return true

	# Consume a permitted transition once and close the previous hitbox.
	var held_time: float = combat_logic.hold_time
	combat_logic.reset_attack()
	is_attacking = false
	sword_collision.set_deferred("disabled", true)
	recovery_timer = 0.0
	chain_grace_timer = 0.0
	end_chain_pressure()
	notify_enemies_guard()
	velocity = Vector2.ZERO
	sprite.play("idle_" + facing_direction)

	if decision == CombatRules.Transition.THRUST_PREPARE:
		thrust_input_pending = true
		thrust_hold_timer = thrust_hold_threshold

		# Enable the wider precision window after a successful slash.
		start_thrust_prepare(true)

		print("Free-form transition: Slash to thrust preparation!")
		return true

	# All other authorised transitions reuse the existing dodge moveset.
	var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	clear_dodge_input()
	match decision:
		CombatRules.Transition.DIVE_ROLL:
			if start_direct_dive_roll(direction):
				print("Free-form transition: Direct dive roll!")
		CombatRules.Transition.DODGE_PREPARE:
			start_dodge_preparation()
		CombatRules.Transition.QUICKSTEP:
			start_quickstep(direction)
		CombatRules.Transition.DODGE_PENDING:
			dodge_input_pending = true
			dodge_hold_timer = held_time
			dodge_requested_direction = direction
	return true


# Enter the existing physical dive roll without displaying preparation.
# The component has already authorised this move; no timing checks here.
func start_direct_dive_roll(direction: Vector2) -> bool:
	if direction.length() > 0.2:
		if absf(direction.x) > absf(direction.y):
			facing_direction = "right" if direction.x > 0.0 else "left"
		else:
			facing_direction = "down" if direction.y > 0.0 else "up"

	if not start_dodge_preparation():
		return false
	if start_dodge_roll():
		return true

	# Missing animations must never trap the character in preparation.
	is_dodge_preparing = false
	dodge_prepare_shake_timer = 0.0
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	sprite.play("idle_" + facing_direction)
	return false


# Performs the physical reaction to a blocked standalone slash.
func start_blocked_slash_recovery(enemy_position: Vector2) -> void:
	# Terminate the blocked attack and disable its hitbox.
	is_attacking = false
	combo_broken = true
	sword_collision.set_deferred("disabled", true)

	# Clear offensive inputs and existing combo continuation.
	thrust_input_pending = false
	thrust_hold_timer = 0.0
	chain_grace_timer = 0.0
	recovery_timer = 0.0
	end_chain_pressure()
	clear_dodge_input()

	# Let Combat Logic control the defensive recovery windows.
	combat_logic.begin_blocked_slash()

	# Reuse the existing physical pushback.
	apply_block_recoil(enemy_position)

	# Hold the blocked-slash pose until the complete recovery expires.
	sprite.play("slash_blocked_" + facing_direction)
	sprite.set_frame_and_progress(0, 0.0)
	sprite.pause()


# Updates blocked-slash recovery without allowing normal movement.
func update_blocked_slash_recovery(delta: float) -> void:
	# Only defensive button inputs are processed during stagger.
	var decision: CombatRules.Transition = combat_logic.update_blocked_slash(
		delta,
		Input.is_action_just_pressed("dodge"),
		Input.is_action_pressed("dodge"),
		dodge_hold_threshold
	)

	# Apply only the physical pushback caused by the enemy's block.
	block_recoil_velocity = block_recoil_velocity.move_toward(
		Vector2.ZERO,
		block_recoil_friction * delta
	)

	velocity = block_recoil_velocity
	move_and_slide()

	# No movement, direction changes or offensive actions during stagger.
	if decision == CombatRules.Transition.WAIT:
		return

	# Read direction only AFTER the recovery animation finishes.
	var direction: Vector2 = Input.get_vector(
		"ui_left", "ui_right", "ui_up", "ui_down"
	)

	var held_time: float = combat_logic.hold_time

	# Restore neutral and remove remaining recoil.
	combat_logic.finish_blocked_slash()
	clear_dodge_input()
	block_recoil_velocity = Vector2.ZERO
	velocity = Vector2.ZERO
	sprite.play("idle_" + facing_direction)
	notify_enemies_guard()

	# Execute the authorised defensive action.
	match decision:
		CombatRules.Transition.QUICKSTEP:
			start_quickstep(direction, true)

		CombatRules.Transition.DODGE_PREPARE:
			start_dodge_preparation()

		CombatRules.Transition.DIVE_ROLL:
			start_direct_dive_roll(direction)

		CombatRules.Transition.DODGE_PENDING:
			dodge_input_pending = true
			dodge_hold_timer = held_time
			dodge_requested_direction = direction
