# Romulus — Training Dummy AI and Behaviour

**Status:** Prototype AI, locally playtested. Updated 24 December 2026 (Sydney time).  
**Source basis:** Developer-supplied training_dummy.gd and player.gd, Training Dummy milestone, and subsequent locally confirmed normal-thrust changes. Latest local source synchronization completed on 24 December 2026 ([24 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/4b212f870c4fd434bf06bad531d9b4dbb8648f06)).

## H heavy AoE test — 24 December 2026

The creator confirmed this dedicated roll i-frame test in local playtesting. Actual H-key implementation is included in the verified 24 December backup; see [Dodge System Milestone](DODGE_SYSTEM_MILESTONE.md).

- H toggles exclusive heavy test mode, enables AI, exits B/C modes and suppresses ordinary guard. F can disable AI and cancel pending heavy phase. B/C switch out of H.
- Approach ordinary attack range (65 px), stand still, flash green for 0.60 s, show orange warning circle for 0.20 s; resolve one 25 HP impact inside a 320 px radius. Orange impact linger 0.18 s is visual only; cooldown 1 s. Same radius drives draw and range check at normal scene scale. The player can still escape the outer edge if already near it.
- `HeavyPhase` and `update_heavy_attack` keep telegraph, warning, impact and recovery discrete; `resolve_heavy_impact` calls `player.take_damage(damage, "heavy")` directly, never `handle_stance_deflection`. Ordinary melee-only precision-thrust immunity is bypassed; initial roll i-frames and existing perfect-counter protection still apply.
- Damage, attack invalidation, mode switch and reserved counter/skewer/precision states cancel pending heavy phase; no duplicate impact or persistent circle. Physics-time phases respect world pause.
- 11 targeted headless checks passed (separate from full scene). Current B, C, F tests retained; integrated AI selection among normal/blue/orange/green attacks remains next-stage work.

## Current counter training and enemy reactions — 21 December 2026

This update supersedes the historical AI decision-loop summary below where behaviour differs. See [Counter System Milestone](COUNTER_SYSTEM_MILESTONE.md).

- Existing F AI toggle and C orange three-hit combo test remain. B toggles predictable blue single strike, enables AI and disables combo mode; no guard acquisition while testing. Blue warning 0.50 s, strike begins immediately after colour returns to normal, cooldown 1.0 s. Switching testing modes invalidates pending attack IDs; C exits B. The blue warning is not active strike contact.
- `is_counter_target` reserves one enemy, cancels its ongoing attack and guard, returns before its movement/attack logic during the slide. Enemy receives initial 10 damage at centre crossing; finishing reaction chosen by player's counter grade. Dummy remains counterable at zero HP; actual death/despawn is separate.
- Normal finish: 20 damage, 0.15 s target-only stun, zero additional ordinary recovery/jail/cooldown, no knockback or world freeze; player receives other enemy damage normally.
- Perfect finish: 40 damage across four ticks during 1 s real-time world pause; target visual vibrates ±3 px; .60 s stagger after pause; no knockback. Enemy config controls hitstop/ticks/stagger; future large enemies may not freeze. Ordinary windup/guard/flash timers pause; active strike loop checks tree pause; hit flash generation invalidates stale colour changes. Freeze ownership cleanup on scene exit; multi-enemy and menu-pause regression needed.
- Prior precision thrust carry/deflection and stance interactions are implemented in the earlier milestones. Current scripted AI remains a controlled single-opponent harness. Mixed AI mode combining normal, combo, blue and responsive guard is planned for the next session, not already enabled by toggling two modes.
- Source verification: reconstructed 21 December player/dummy scripts passed targeted headless simulations; actual local scripts/scenes backed up unchanged and both actual scripts passed fresh Godot 4.8 syntax checks. Previous GitHub stance source is preserved in Git history.

## 1. Purpose

The training dummy is not merely a stationary damage target. It is a prototype melee opponent designed to test whether Romulus's combat produces meaningful timing, commitment, defensive opportunities and readable reactions. It uses rule-based AI rather than machine learning, navigation meshes or a dedicated state-machine framework. Its behaviour is controlled by flags, timers, distance checks and event callbacks.

## 2. Decision loop

The dummy evaluates its behaviour during Godot's physics update. Earlier conditions take priority and return before later ones:

| Priority | Condition | Behaviour |
| --- | --- | --- |
| 1 | F key pressed | Toggle AI training mode once per key press |
| 2 | Sword embedded | Stop movement and attacks; shake visual only |
| 3 | AI disabled | Remain stationary for testing |
| 4 | Active timers | Update recovery, jail, guard hold, hit counter and attack cooldown |
| 5 | Guarding without knockback | Remain stationary |
| 6 | Knockback active | Move along knockback velocity and decelerate |
| 7 | Recovery or jail active | Suppress movement and attacks |
| 8 | Attack already underway | Remain stationary during windup |
| 9 | Valid player within attack range and cooldown ready | Start attack |
| 10 | Player within detection range but beyond stopping distance | Pursue player |
| 11 | Otherwise | Remain stationary |

These are overlapping conditions, not mutually exclusive enum states. Guard detection and asynchronous timers also influence behaviour outside the main physics loop.

```mermaid
flowchart TD
 A[Physics update] --> B[Process training toggle]
 B --> C{Skewered?}
 C -->|Yes| D[Lock body and shake visual]
 C -->|No| E{AI enabled?}
 E -->|No| F[Stationary training target]
 E -->|Yes| G[Update timers]
 G --> H{Guarding without knockback?}
 H -->|Yes| I[Hold guard]
 H -->|No| J{Knockback active?}
 J -->|Yes| K[Slide and decelerate]
 J -->|No| L{Recovery, jail or attack active?}
 L -->|Yes| M[Stay stationary]
 L -->|No| N{Player valid and attack ready in range?}
 N -->|Yes| O[Attack windup]
 N -->|No| P{Player valid and within pursuit band?}
 P -->|Yes| Q[Chase player]
 P -->|No| R[Idle]
```

## 3. Detection, pursuit and attack

The dummy measures the distance between its root position and Romulus's root position. It moves toward Romulus when within detection range and outside stopping distance. When sufficiently close and its cooldown is ready, it begins a stationary attack windup.

The attack is asynchronous: it waits for the windup timer, then checks whether the attack is still valid, whether guarding or recovery prevents it, and whether Romulus remains within range. Only then does it call the player's take_damage function.

An attack ID identifies each pending attack. Taking damage or becoming skewered increments the ID and clears the attacking flag, preventing an old windup from dealing damage after interruption.

## 4. Guarding and pressure

A separate guard-detection Area2D tracks whether Romulus enters or leaves defensive range. On entry, the dummy can briefly raise its guard if permitted. Leaving range restores the opportunity to guard again.

Romulus can also call reset_guard_opportunity through the guard_reactive group when combo pressure ends or three complete two-hit chains have been reached. Three chains grant an opportunity to defend, not a cap on player attacks. Guarding is rejected while attacking or skewered.

- Guarding blocks damage and normally prevents movement.
- A blocked overhead extends guard through the reverse slash.
- The blocked reverse applies stronger defender knockback while maintaining the zero-damage outcome.
- The newer blocked normal thrust applies a smaller defender pushback, without intentionally adding a stagger or recovery timer; Romulus alone receives the dedicated thrust stagger.
- The experimental forced guard after three individual hits remains unused.

Guard eligibility and guard duration are separate. The defender is not guaranteed to block at every opportunity.

## 5. Damage, interruption, recovery and jailing

An unblocked hit reduces health, cancels an active attack, starts recovery and attack cooldown, and flashes the dummy red. Overhead hits additionally apply directional knockback. Reverse hits restart recovery without ordinary overhead knockback.

Knockback uses a velocity vector that decays toward zero with friction. Once ordinary unguarded knockback finishes, the dummy enters a short jail period: it cannot move or attack, but legitimate guard opportunities remain available. This creates a controlled follow-up window without removing all defensive agency.

Guard knockback is permitted while guarding. The current shared knockback branch can enter jail if guard expires before knockback ends; the blocked-thrust design intends no extra stagger, so this edge case should be checked in regression testing rather than claimed impossible.

## 6. Normal thrust — skewer state

On valid, unblocked normal-thrust contact, Romulus calls begin_skewer. The dummy rejects the request if it is already skewered, guarding or has zero health. On acceptance it:

1. Sets its skewered flag.
2. Cancels the pending attack by clearing the attacking flag and incrementing attack ID.
3. Clears ordinary and knockback velocity.
4. Suppresses movement and attacks while the sword remains embedded.
5. Vibrates its Polygon2D visual around the original local position (up to 2 pixels per axis), leaving the physical collider stationary.

The player owns the embedding duration, damage ticks and extraction input. Current tuning is 10 initial damage, then 2 damage every 0.25 seconds. Embedding has no fixed timeout: it ends on opposite-direction input or target death/removal. Collision-aware player magnetism targets a 15-pixel collider gap, subject to obstruction.

During extraction, the dummy remains locked until the player calls end_skewer. That restores the visual position, clears the skewered flag and starts ordinary recovery and attack cooldown. Dedicated enemy struggle sprite animations are not required.

A blocked thrust never starts this state. The enemy takes no damage and receives only the small defensive pushback described above.

## 7. Parameters

These are script defaults or latest reported prototype tuning, not guaranteed Inspector-effective values.

| Parameter | Value |
| --- | --- |
| Maximum health | 100 |
| Detection range | 240 px |
| Movement speed | 65 px/s |
| Stopping distance | 55 px |
| Attack range | 65 px |
| Attack damage | 10 HP |
| Attack windup | 0.30 s |
| Attack cooldown | 1.20 s |
| Normal knockback speed | 100 px/s |
| Knockback friction | 900 px/s² |
| Recovery | 0.150 s (Inspector may override) |
| Jail | 0.35 s |
| Guard duration | 0.65 s |
| Blocked combo guard hold | 0.85 s |
| Blocked reverse pushback speed | 220 px/s |
| Blocked thrust pushback initial tuning | 80 px/s |
| Skewer visual shake | 2 px per axis |
| Damage flash | 0.08 s |

## 8. Scene and integration

- Combat_room.tscn contains TrainingDummy, a CharacterBody2D with a Polygon2D visual, main physical CollisionShape2D and a guard detection Area2D.
- training_dummy.gd owns enemy movement, guarding, attack cancellation and reactions.
- player.gd owns sword hit detection, combo pressure, thrust embedding damage and extraction.
- Important interfaces: take_damage, apply_knockback, restart_recovery, reset_guard_opportunity, hold_guard_for_reverse, apply_guard_knockback, apply_thrust_guard_pushback, begin_skewer and end_skewer.
- F toggles AI for isolated collision and damage tests.

## 9. Scope and limitations

This is a single-opponent prototype, not a finished general-purpose enemy framework. There is no documented pathfinding, group tactics, enemy archetype selection or explicit death/despawn system in the inspected dummy script. Health reaching zero ends player-side skewering but does not by itself prove the enemy is removed or permanently disabled. At the earlier checkpoint these interactions were future work; see the subsequent precision thrust, stance and 21 December counter milestones for the implemented behaviour.

Regression tests should cover pursuit, range checks, interrupted windups, guard opportunities after three complete chains, blocked combo reactions, skewer cancellation, extraction in four directions, blocked thrust without extra defender stagger, and unchanged overhead/reverse attacks.

## Related documentation

- [Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md)
- [Training Dummy Milestone](TRAINING_DUMMY_MILESTONE.md)
- [Thrust Moveset Milestone](THRUST_MOVESET_MILESTONE.md)
- [Project README](../README.md)
