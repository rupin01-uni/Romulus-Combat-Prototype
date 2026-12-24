# Romulus — Normal & Precision Counter Technical Milestone

**24 December follow-up:** Core neutral-only Circle quickstep and dive roll, including initial-only 0.10 s roll i-frames, are now implemented and creator-accepted; H heavy AoE test confirmed locally. Historical proposed X-tap/backflip and movement-enabled preparation rules below are superseded. Jump and qualifying dodge-to-deflection continuity/disorientation recovery remain future work. See [Dodge System Milestone](DODGE_SYSTEM_MILESTONE.md) and [updated plan](PRECISION_COUNTER_AND_DODGE_PLAN.md). This historical report retains its original source checkpoint.

**Session:** 21 December 2026 (Australia/Sydney)  
**Engine:** Godot 4 / GDScript  
**Status:** Designer accepted the implemented two-grade counter during iterative local playtesting; reconstructed replacement scripts passed Godot 4.8 parser checks and targeted headless simulations. Final local scripts and scenes are backed up on 21 December; both demonstration links are published in the README.  
**Scope:** Complete the current grounded sword attack/defensive retaliation repertoire; dodge, jumping, and final mixed AI remain planned, not implemented.

## 1. Design intent and evolution

The original 16 December flash-step plan (overhead slash, teleport-like reposition, lethal circular AoE, universal invulnerability) was rejected. The designer wanted a grounded, fast movement with a clear target-specific impact, not spectacle for its own sake. A successful deflection already exists; the counter is a deliberate timed **follow-up**, not a replacement for the deflection. The same Square input stays contextual:

- Hold Square to enter the existing thrust preparation stance; enemy contact during an active strike causes an ordinary deflection and exits thrust preparation.
- Release Square immediately after deflection initiation for a perfect counter (anticipation-based).
- Release later while the deflection pose is still visible for a normal counter (reaction-based). After the short movement lock, the player can instead move out of the pose and cancel the counter opportunity.
- Release before any eligible deflection: existing slash/thrust/skewer/precision thrust logic, not counter. Holding through the window or releasing after the pose ends does not create a counter or an accidental thrust.
- Only Deflect 1 or 2 arms a targeted counter; disorientation on Deflect 3 does not. Successful counter consumes the opportunity, ends the sequence, and resets defensive endurance.
- Attack one identified enemy; do not damage unrelated enemies, teleport, or implement automatic AoE kills.

The user chose two grades because normal counters should provide useful repositioning with risk, whereas perfect execution earns a dramatic finishing hit, protection and an offensive opening.

## 2. Final accepted rule matrix

| Parameter | Normal counter | Precision / perfect counter |
|---|---|---|
| Input | Hold Square, confirm deflection, release during visible pose after perfect window | Hold Square, release within first 0.08 s of successful deflection |
| Target | One deflected attacker | Same |
| Initial slide | 0.08 s; frame 0 held | Same |
| Slide damage | 10 HP once when crossing target centre | 10 HP once when crossing target centre |
| Ending pose / damage | Frame 1; 20 HP immediately | Frame 1; 40 HP across four 10-HP ticks in 1.00 s (0.25 s interval) |
| Total requested damage | 30 HP | 50 HP |
| Enemy displacement | None | None |
| Enemy reaction | 0.15 s brief stun; ordinary damage recovery/attack cooldown cleared | 1.00 s global hitstop with target vibration; then 0.60 s heavy stagger |
| Romulus i-frames | None; incoming damage is accepted without losing active target | All damage types ignored while counter state is active |
| Romulus ending-pose recovery | 0.05 s | 0.01 s after hitstop |
| Deflection endurance | Reset on successful counter | Reset on successful counter |

Values match the developer-supplied final scripts and supplied scenes; runtime Inspector overrides outside those scenes cannot be verified. Enemy HP is clamped at zero (actual damage may be less than requested). Test both outcomes with fresh health. A normal counter's target-specific lock applies during the slide; the other enemies are not frozen or blocked. Perfect global pause is controlled by the training dummy's reaction and can be disabled for larger enemies by using zero hitstop; future archetypes may choose different reactions.

## 3. Timing, visual recovery and input arbitration

- Hold threshold for entering preparation remains 0.20 s. Precision thrust charge timing remains 0.80–0.95 s and is not the counter timer.
- First/second deflection creates a short 0.10 s physical/control lock and a separate 0.30 s visible deflection-pose timer. The current sheet deflect clips contain a single frame at 16 FPS; animation completion is not equivalent to the end of the held visual pose.
- Perfect counter timer 0.08 s starts at the successful deflection's onset, not the orange/blue warning or animation-finished signal. Nominally about five 60 Hz physics ticks; actual sampled boundaries may differ by a tick. The normal opportunity continues after the perfect timer expires, until the visible pose ends or an action cancels it.
- While stationary after control returns, hold the deflect pose instead of replacing it with idle. Meaningful movement (>0.2 directional magnitude) cancels the visual pose and opportunity; low analogue noise does not. Release and movement sampled together give the counter priority. The earlier 0.80 s defensive re-entry window after release is separate.
- Player-side `_physics_process()` gives the active counter and eligible release priority before stance/thrust/re-entry branches, consumes the counter target once, and clears any pending thrust charge. Failed path validation cannot trigger a second release mechanism.
- Third deflection remains disoriented and vulnerable; damage-based escape is unchanged pending the dedicated recovery dodge.

## 4. Animation and collision implementation

Create four non-looping SpriteFrames entries in `Player.tscn → AnimatedSprite2D`: `precision_counter_up`, `precision_counter_left`, `precision_counter_down`, `precision_counter_right`. Source artwork is the existing equipped `thrust_oversize.png` sheet, not newly drawn or copied external assets. Slice 8 columns × 4 rows, 192 × 192 px, zero separation/offset; rows up, left, down, right. The designer selected two poses per direction (frame 0 raised diagonal sword, frame 1 sword extended). Use manual frame assignment/pause, not FPS, to synchronize the slide and ending impact.

`start_precision_counter()` validates attacker, state, animation and frame count, captures a destination just beyond the attacker's centre (35 px gap, previously 42), derives travel direction and facing, temporarily adds collision exceptions only between player and target, checks path with `test_move`, then reserves the enemy. No wall or unrelated-enemy collision override. `update_precision_counter(delta)` moves in short physics increments using `move_and_collide`; the first hit is dispatched when the signed dot product confirms crossing the enemy centre. `counter_slide_hit_done` prevents repeated damage. At destination `finish_counter_slide()` restores pair collision, holds frame 1, selects normal or perfect finishing damage, and delegates the reaction to the target. On failed movement/invalid target, emergency rollback to the known start position then cleanup restores collisions, releases target and ends counter. This rollback is a failure-only fallback, not the successful movement effect. Wall safety and larger bodies still require real scene regression.

## 5. Enemy-specific reaction and real-time hitstop

The enemy implements `begin_counter_target()`, `apply_counter_slide_hit(damage)`, `finish_counter_target(direction, damage, perfect)` and `cancel_counter_target()`. Reservation cancels remaining attacks using attack IDs, clears guard and prevents independent movement during the slide. Zero HP is not a reason to reject a training dummy; true enemy death/removal will be local to each enemy, not a global player lock.

For a normal counter, the dummy applies finishing damage once, clears ordinary recovery/jail/cooldown, sets a short target-only stun (0.15 s), and does not move. Romulus may take damage from another enemy during the counter; his active target and collision state are preserved.

For a perfect counter, `play_counter_impact(damage)` pauses the SceneTree, holds the player's ending frame, continuously shakes the target's Polygon2D (3 px per axis), and calculates damage ticks using elapsed monotonic real time (`Time.get_ticks_usec()`, process-frame signal which continues while nodes are paused). The number of elapsed ticks is compared with already delivered ticks; cumulative rounding preserves the exact requested damage even if a render frame is slow. It pays any remainder if the pause ends early. No duplicate full finishing hit at activation. After the final tick it restores visual position/colour, clears ordinary damage recovery, resumes the world and retains the specified stagger. Hit-flash generation IDs avoid earlier asynchronous flash timers hiding newer hits. Ordinary combat timers are created with `process_always = false`; the active-strike coroutine checks tree pause before advancing. Only the freeze owner releases its pause if removed. Real menu/pause ownership and additional enemy types will require regression testing.

## 6. Testing harness — B, C, F

- **B:** toggles predictable blue single-strike counter training; enables AI, disables combo-only mode and guard acquisition, cancels previous attack generation. Blue windup 0.50 s; colour returns to normal and strike starts immediately, with no added delay. Single-strike cooldown 1.0 s.
- **C:** toggles orange three-hit combo training and exits blue mode. Previous combo values retained.
- **F:** toggles enemy AI for static tests. Ordinary, blue, and combo modes are not yet combined into intelligent mixed behaviour.
- Legacy shared active strike max 0.12 s, 65 px range, 10 player damage. Test blue and orange warning vs actual contact. Scene overrides remain authoritative.

## 7. Problems and solutions

See the cumulative [Problem Solving & Development Decisions](ROMULUS_PROBLEM_SOLVING_LOG.md#l-counter-development--21-december-2026) for individually numbered entries. Key changes: abandoned anime-style flash step/AoE, moved trigger from after-animation completion to deflection initiation, removed ordinary release conflicts, separated visual pose from control lock, separated perfect timer from normal opportunity, reduced slide length and duration, removed enemy pushback, staged damage at centre crossing and end, split counter grades, added enemy-owned hitstop and ticking damage, restricted immunity to perfect counters, restored damaged scripts after player code was accidentally pasted into the dummy.

## 8. Test and evidence record

| Verification | Outcome / boundary |
|---|---|
| Godot 4.8 parser (`--headless --script ... --check-only`) | Both reconstructed scripts and the actual final uploaded scripts independently passed syntax checks; local project editor was Godot 4.7.2 based on screenshot. |
| Short synthetic Godot scene, successful perfect | 10 + 4 × 10; observed HP 100→90→80→70→60→50, player incoming 7 damage ignored, freeze then resume, position and pair collision restored. |
| Synthetic normal | 10 + 20; HP 100→90→70; incoming 7 player damage accepted (100→93), target preserved, short stun and no global pause. |
| Late release, movement cancel, zero-HP dummy | Each passed targeted simulations; no accidental thrust on late/movement cancellation, no health underflow. |
| Developer local testing | Designer reported counter working, approved refined high-impact feel, and said full attack moveset achieved after the patched files. They tested timing and reported zero-HP and visual/mechanical mismatch. This is not a claim of exhaustive runtime testing of final local project. |
| Pending | Final controller timing in all directions, wall/other-enemy obstruction, simultaneous enemy attacks, third-deflection and stance re-entry regression; independent review of final published video contents. |

**Actual source checkpoint — 21 December 2026:** The developer supplied `player.gd`, `training_dummy.gd`, `Player.tscn` and `Combat_room.tscn`. All four are backed up unchanged under their original repository filenames. Both actual scripts passed fresh Godot 4.8 `--check-only` checks; static scene inspection confirmed four two-frame non-looping counter animations, and the supplied combat scene retains its dummy Inspector overrides. The previous stance checkpoint remains in Git history. `project.godot` was not supplied and is unchanged. The public repository does not include character artwork due to the existing licensing policy, so the full original scene was not run independently. Prior runtime simulations apply to the reconstructed scripts, not an exhaustive regression of the actual uploaded project.

**Video publication:** [Normal counter](https://github.com/user-attachments/assets/9e4c043f-48dd-4940-aa5c-799381dcf0a6) and [precision counter](https://github.com/user-attachments/assets/c109f605-2247-41b1-bfcf-bb8510c27fc7) links verified in README source. Designer confirmed upload; video playback/content and durations have not been independently reviewed.

## 9. Recording prompts (short, portfolio-ready)

**Normal counter:** Hold Square to deflect the blue attack; wait until Romulus visibly holds his deflection pose, then release Square. Show the quick slide through the attacker, two damage events, brief stun and immediate repositioning. No global hitstop or i-frames.

**Precision (perfect) counter:** Hold Square and release precisely at deflection onset. Show the rapid slide, frozen finishing pose, vibrating enemy and four damage ticks, followed by recovery and heavy stagger. The reward is 50 total requested damage and protected execution.

**Miss/cancel:** Hold Square beyond the visual recovery or move away during it; show no counter or accidental thrust. Use fresh health for damage comparisons. See the [video evidence index](VIDEO_EVIDENCE_INDEX.md) for filenames and publication status.

## 10. Next development: 22 December (planned)

The grounded core attack repertoire is now established (slash, reverse, normal thrust, skewer, precision thrust, stance interactions, both counters). Still to implement: X-tap short backward step without i-frames; Circle-tap follow-up backflips (up to two); hold Circle to prepare a vulnerable movement-enabled dive stance; release to dive roll with only initial-frame i-frames and immediate neutral; dodge continuity/disorientation recovery; simple jump and heavy guard-breaking jump attack; polish/cancellation and mixed AI training mode. Then record complete moveset and encounter, backup verified actual scripts/scenes, publish evidence, and begin enemy archetypes, levels, and Level 1 boss. Exact input precedence/dodge timing and jump values remain open.

[Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md) · [Counter and Dodge Plan](PRECISION_COUNTER_AND_DODGE_PLAN.md) · [Problem Solving Log](ROMULUS_PROBLEM_SOLVING_LOG.md) · [Video Evidence Index](VIDEO_EVIDENCE_INDEX.md)
