extends Node
class_name CombatLogic


# ============================================================
# FREE-FORM TRANSITIONS
# ============================================================
# One instance per combatant. No controller polling, player reference,
# enemy AI, animation playback or damage application belongs here.
# Players and AI supply action intent and the current attack's context.

enum Intent { NONE, ATTACK, DODGE }
enum Transition {
	NONE, WAIT, BREAK_CHAIN, THRUST_PREPARE,
	DIVE_ROLL, DODGE_PREPARE, QUICKSTEP, DODGE_PENDING
}

# Release tolerance for a buffered dive roll before the slash exits.
@export var buffered_roll_release_window: float = 0.10
# Prevent a buffered Square tap from triggering thrust preparation.
@export var buffered_thrust_hold_threshold: float = 0.20
# Generous precision window after a successful slash-to-thrust transition.
@export var slash_precision_release_start: float = 0.75
@export var slash_precision_release_end: float = 1.05

# Records whether the current thrust preparation came from a successful slash.
var thrust_prepared_from_slash: bool = false
var hit_confirmed: bool = false
var pending_intent: Intent = Intent.NONE
var hold_time: float = 0.0
var released: bool = false
var requires_roll: bool = false
var release_age: float = 0.0


# Each new attack (or completed attack) invalidates the previous opportunity.
func reset_attack() -> void:
	hit_confirmed = false
	clear_buffer()


# Call only after a successful unblocked hit.
func confirm_hit() -> void:
	hit_confirmed = true


# Erase all pending input, including release age.
func clear_buffer() -> void:
	pending_intent = Intent.NONE
	hold_time = 0.0
	released = false
	requires_roll = false
	release_age = 0.0


# An intent is abstract: the player supplies button states; AI can supply its
# own press/hold/release decisions. This never reads Godot's Input singleton.
func update_buffer(
	delta: float,
	eligible: bool,
	attack_pressed: bool,
	attack_held: bool,
	dodge_pressed: bool,
	dodge_held: bool,
	dodge_threshold: float
) -> void:
	if pending_intent == Intent.NONE:
		if attack_pressed:
			pending_intent = Intent.ATTACK
		elif dodge_pressed:
			pending_intent = Intent.DODGE
			requires_roll = not eligible

	if released:
		release_age += delta
		return

	match pending_intent:
		Intent.ATTACK:
			if attack_held:
				hold_time += delta
			else:
				released = true
		Intent.DODGE:
			if dodge_held:
				hold_time += delta
			else:
				# Early Circle taps must never become quicksteps.
				if requires_roll and hold_time < dodge_threshold:
					clear_buffer()
					return
				released = true
				release_age = 0.0


# Supported sources: standalone overhead and chained reverse slashes.
# The combatant supplies eligibility, attack context and frame information.
# A new press is required to buffer thrust; holding the chain-start press
# alone never creates a reverse-slash thrust intent.
# Evaluates free-form transitions for standalone and reverse slashes.
func evaluate_slash(
	delta: float,
	supported_slash: bool,
	frame: int,
	last_frame: int,
	combo_broken: bool,
	hitstop_active: bool,
	attack_pressed: bool,
	attack_held: bool,
	dodge_pressed: bool,
	dodge_held: bool,
	dodge_threshold: float,
	at_animation_end: bool = false,
	reverse_slash: bool = false
) -> Transition:
	if not supported_slash:
		return Transition.NONE

	var eligible: bool = hit_confirmed

	# Releasing the reverse slash's initiating tap must not break the chain.
	# A new press also ends the original hold intention.
	if reverse_slash and pending_intent == Intent.ATTACK:
		if not attack_held or attack_pressed:
			clear_buffer()

	# Preserve early dive-roll buffering.
	var early_dodge: bool = (
		frame >= 2
		and (
			pending_intent == Intent.DODGE
			or (
				pending_intent == Intent.NONE
				and dodge_pressed
				and not attack_pressed
			)
		)
	)

	# Resolve existing inputs when the animation finishes.
	if at_animation_end:
		if not eligible or pending_intent == Intent.NONE:
			return Transition.NONE

		update_buffer(0.0, eligible, false, attack_held, false, dodge_held, dodge_threshold)
		return resolve_buffer(frame == last_frame, hitstop_active, attack_held, dodge_threshold, true)

	# Reverse thrust preparation uses only the initiating Square hold.
	var early_thrust: bool = reverse_slash and pending_intent == Intent.ATTACK

	# Standalone slashes retain their existing halfway buffer window.
	if not reverse_slash:
		early_thrust = (
			frame >= ceili(float(last_frame) / 2.0)
			and (
				pending_intent == Intent.ATTACK
				or (
					pending_intent == Intent.NONE
					and attack_pressed
				)
			)
		)

	if not eligible and not early_dodge and not early_thrust:
		return Transition.NONE

	# Preserve precisely timed chain continuation.
	if (
		pending_intent == Intent.NONE
		and frame == last_frame
		and attack_pressed
		and not combo_broken
	):
		return Transition.NONE

	# Reverse slashes cannot capture a separate third-input thrust.
	update_buffer(
		delta,
		eligible,
		attack_pressed and not reverse_slash,
		attack_held,
		dodge_pressed,
		dodge_held,
		dodge_threshold
	)

	# Only an early standalone-slash tap breaks combo timing.
	if pending_intent == Intent.ATTACK and released:
		clear_buffer()

		if reverse_slash:
			return Transition.NONE

		return Transition.BREAK_CHAIN

	# Execute transitions only after a successful hit.
	if eligible:
		var result: Transition = resolve_buffer(
			frame == last_frame,
			hitstop_active,
			attack_held,
			dodge_threshold
		)

		if result != Transition.NONE:
			return result

		if pending_intent != Intent.NONE:
			return Transition.WAIT

	return Transition.NONE


# All transition timing/permission rules live here. A committed result is
# consumed by the combatant, which resets this component before its next move.
func resolve_buffer(
	exit_frame: bool,
	hitstop_active: bool,
	attack_held: bool,
	dodge_threshold: float,
	at_animation_end: bool = false
) -> Transition:
	if not hit_confirmed or not exit_frame or hitstop_active:
		return Transition.NONE

	match pending_intent:
		Intent.ATTACK:
			# Require a deliberate hold before entering thrust preparation.
			if not released and attack_held:
				if hold_time >= buffered_thrust_hold_threshold:
					return Transition.THRUST_PREPARE

				# Keep measuring the hold until the slash finishes.
				return Transition.NONE

			# A released tap cannot trigger thrust preparation.
			clear_buffer()

		Intent.DODGE:
			if attack_held:
				return Transition.NONE

			if requires_roll and hold_time < dodge_threshold:
				return Transition.NONE

			if hold_time >= dodge_threshold:
				if released:
					if release_age > buffered_roll_release_window:
						clear_buffer()
						return Transition.NONE
					return Transition.DIVE_ROLL
				if at_animation_end:
					return Transition.DODGE_PREPARE
				return Transition.NONE

			if released:
				return Transition.QUICKSTEP
			return Transition.DODGE_PENDING

	return Transition.NONE


# Determines precision release timing based on how thrust preparation began.
func consume_precision_release(
	held_time: float,
	normal_start: float,
	normal_end: float
) -> bool:
	var window_start: float = normal_start
	var window_end: float = normal_end

	# Reward successful slash-to-thrust transitions.
	if thrust_prepared_from_slash:
		window_start = slash_precision_release_start
		window_end = slash_precision_release_end

	# Consume the benefit so it cannot affect subsequent thrusts.
	thrust_prepared_from_slash = false

	return held_time >= window_start and held_time <= window_end


# ------------------------------------------------------------
# BLOCKED SLASH — DEFENSIVE RECOVERY
# ------------------------------------------------------------

# Total committed recovery; neither movement nor attacks may execute.
@export var blocked_slash_recovery_duration: float = 0.45
# Generous direct dive-roll release window after a blocked slash.
@export var blocked_roll_release_window: float = 0.45
# Shorter hold requirement specifically during blocked-slash recovery.
@export var blocked_roll_hold_threshold: float = 0.15

# Tracks the restricted recovery state.
var blocked_slash_active: bool = false
var blocked_slash_timer: float = 0.0


# Begins restricted recovery after a blocked standalone slash.
func begin_blocked_slash() -> void:
	# Discard any offensive inputs buffered during the original slash.
	reset_attack()
	blocked_slash_active = true
	blocked_slash_timer = blocked_slash_recovery_duration


# Ends the restricted recovery and clears unused dodge inputs.
func finish_blocked_slash() -> void:
	blocked_slash_active = false
	blocked_slash_timer = 0.0
	clear_buffer()


# Buffers defensive actions throughout blocked-slash recovery.
func update_blocked_slash(
	delta: float,
	dodge_pressed: bool,
	dodge_held: bool,
	dodge_threshold: float
) -> Transition:
	# Make dive-roll buffering more responsive during stagger.
	dodge_threshold = minf(dodge_threshold, blocked_roll_hold_threshold)
	# Advance the recovery animation's mechanical duration.
	blocked_slash_timer = maxf(blocked_slash_timer - delta, 0.0)

	# Both quicksteps and dive rolls can now be buffered at any time.
	# Square inputs remain completely disabled.
	update_buffer(
		delta,
		true,
		false,
		false,
		dodge_pressed,
		dodge_held,
		dodge_threshold
	)

	# Never execute a dodge before recovery completes.
	if blocked_slash_timer > 0.0:
		return Transition.WAIT

	if pending_intent != Intent.DODGE:
		return Transition.NONE

	# A deliberate hold selects the dive roll.
	if hold_time >= dodge_threshold:
		if released:
			# A release near recovery completion skips preparation.
			if release_age <= blocked_roll_release_window:
				return Transition.DIVE_ROLL

			# An outdated release cannot grant a delayed roll.
			return Transition.NONE

		# Enter normal preparation if Circle remains held.
		return Transition.DODGE_PREPARE

	# A completed short tap queues a quickstep.
	if released:
		return Transition.QUICKSTEP

	# Transfer unfinished holds to the existing neutral dodge input.
	return Transition.DODGE_PENDING
	
	

# Register the Square press that initiated the reverse slash.
func begin_reverse_hold() -> void:
	# Start measuring the existing button hold instead of requiring another press.
	clear_buffer()
	pending_intent = Intent.ATTACK
