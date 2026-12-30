# Romulus — Stance Interaction & Defensive System Milestone

**30 December follow-up:** Third deflection now permits a buffered single Circle tap into a vulnerable body roll after a 0.12 s initial stagger lock. It resets endurance only on a valid roll start; the historical damage exit remains. Deflect 1/2 and counter properties retained. See [Session 2 Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md#session-2--defensive-movement-refinement--stagger-escape-30-december-2026).

**24 December follow-up:** Core neutral-only Circle quickstep and dive roll, including initial-only 0.10 s roll i-frames, are now implemented and creator-accepted; H heavy AoE test confirmed locally. Historical proposed X-tap/backflip and movement-enabled preparation rules below are superseded. Jump and qualifying dodge-to-deflection continuity/disorientation recovery remain future work. See [Dodge System Milestone](DODGE_SYSTEM_MILESTONE.md) and [updated plan](PRECISION_COUNTER_AND_DODGE_PLAN.md). This historical report retains its original source checkpoint.

**Session:** 15–16 December 2026 (Sydney time)  
**Engine:** Godot 4 / GDScript  
**Status:** Developer playtested and recorded the four demonstrations; source snapshot backed up and verified against repository contents. Dodge and precision counter remained planned at this historical checkpoint. [21 December counter milestone](COUNTER_SYSTEM_MILESTONE.md) supersedes the counter plan and deflection recovery values.  
**Scope:** Extend thrust preparation into offensive spacing, immediate guard reactions and successive defensive deflections, without replacing the established thrust or slash moveset.

## 1. Design objective

Holding Square (the `attack_light` action) enters the existing direction-locked thrust stance after 0.20 s. Preparation movement remains cardinal-only at 45 px/s, with a locked sword direction and stepping bob. Instead of making this pose solely a windup, the designer wanted it to interact with the enemy according to the enemy's current behaviour. The same input therefore supports deliberate spacing, committed normal or precision thrust release, and defence. The player must make decisions rather than rely on an independent universal parry button.

## 2. Accepted interaction matrix

| Encounter | Trigger | Romulus | Enemy |
|---|---|---|---|
| Neutral enemy meets extended blade | 0.50 s continuous eligible sword contact | Remains in preparation | 5 damage, 300 px/s initial knockback, no prolonged additional stagger |
| Guarding enemy meets extended blade | Immediate contact | Exits preparation, 180 px/s initial recoil, 0.30 s recovery | Zero damage; no added knockback/stagger or forced guard reset |
| Active incoming strike reaches prepared Romulus | In-range strike resolution, no offensive contact delay | Deflects, exits preparation, 90 px/s initial recoil; advances endurance sequence | Ordinary attack proceeds through its own recovery; no damage or additional reaction |
| Third successive deflection | Same defensive trigger | Negates that strike, becomes disoriented | No additional reaction |
| Subsequent damaging hit during disorientation | Positive damage accepted | Takes damage; clears disorientation and endurance; returns to neutral | Ordinary attack result |

Normal stance contact is repeatable if eligible contact is re-established. It is not artificially limited to once per stance. The normal/precision thrust release remains independent of the contact timer. The successful skewer is an available follow-up, not a hardcoded combo.

## 3. Offensive stance contact implementation

`player.gd`: `start_thrust_prepare()` resets the contact dictionary and updates the thrust hitbox. After movement, `check_stance_contact(delta)` uses a direct physics shape query against the existing directional thrust collision shape (rather than relying on the player body or delayed Area2D signals). Guard is checked first. Attacking enemies and enemies already in stance knockback are skipped for ordinary offensive contact. Eligible targets are tracked individually by instance ID. Each physics tick builds a new dictionary from currently eligible overlaps; contact lost or interrupted does not retain its previous duration. On reaching the threshold, `apply_stance_contact()` is invoked.

`training_dummy.gd`: the stance-contact reaction applies damage and its own knockback state. The knockback branch moves the body and decays velocity; at completion it clears the stance knockback state, ordinary recovery/jail and attack cooldown, allowing the enemy to resume normal behaviour. This intentionally avoids a lengthy free attack opportunity. Guarded stance contact is resolved on the player through `deflect_stance_attack()`, not through the incoming strike deflection counter.

### Rejected timing approach

Initial contact reactions depended on how long Square had already been held. Hold-delay experiments (approximately 0.40 then 0.65 s in the session) produced an unintuitive interaction: the player had to anticipate when the hidden input timer had matured relative to the enemy's guard and contact. The designer proposed measuring visible continuous sword contact instead. A 0.25 s contact threshold reacted too quickly; 0.50 s was accepted. This was a gameplay refinement, not merely a collision bug fix. Guarded contact deliberately bypasses the timer because an established guard should repel the sword immediately. Earlier experiments accidentally allowed stance damage/animation overwrite against a guard; explicit guard-first branching and an early return after preparation ends resolved that behaviour.

## 4. Defensive state machine

Twelve directional single-pose animations were created in Player.tscn: `deflect_1_{direction}`, `deflect_2_{direction}`, and `disoriented_{direction}` for left/right/up/down. The first two poses use 16 FPS and disorientation 8 FPS; the recovery state, rather than animation length alone, controls availability of movement and inputs.

```mermaid
flowchart TD
  A[Thrust preparation] --> B[Active incoming strike]
  B --> C[Negate hit and consume preparation]
  C --> D{Deflection count}
  D -->|1 or 2| E[Directional pose and recoil]
  E --> F[Release Square: start re-entry timer]
  F -->|Re-press within window| A
  F -->|Window expires| G[Reset endurance to zero]
  G --> H[Normal preparation for next defence]
  D -->|3| I[Disoriented: vulnerable]
  I -->|First damaging hit| G
```

`handle_stance_deflection(attacker)` advances `stance_deflection_count`, resets re-entry state, clears pending thrust input/hold time/contact timers, locks the correct facing, disables sword collision, exits preparation and applies half-strength recoil. Counts 1 and 2 select the appropriate pose and set the defensive stagger; count 3 selects the disorientation pose and activates the disorientation lock. The early physics branch keeps that pose from being overwritten by movement. Each attack must encounter a fresh preparation; holding Square indefinitely is not an automatic three-hit defence.

The third deflection itself deals no damage to Romulus. The next accepted positive damage event clears the lock, timer and count in `take_damage()`. The 1.20 s disorientation timer counts down but does NOT automatically unlock the player; it is groundwork for later dodge recovery. For now, incoming damage is the only in-combat escape from disorientation.

## 5. Defensive continuity and input handling

Defensive endurance originally accumulated indefinitely. A simple reset immediately on neutral recovery was then too restrictive. The designer considered tying continuation to the enemy's combo state but rejected it: that would make defence depend on predefined enemy sequences rather than player intent and would not generalise well to independent attackers.

The current `_physics_process()` re-entry branch runs outside the physical stagger branch. When the player releases Square following a deflection, the 0.80 s re-entry timer starts. A new press within that window cancels remaining stagger, primes the existing thrust hold threshold and calls `start_thrust_prepare()` directly. A timely re-entry preserves the count while the stance is maintained. If the window expires without re-entry, the count resets. The visible pose can return to neutral at 0.40 s while this input opportunity continues. Ordinary fresh thrust preparation still requires the original hold threshold.

Earlier tests allowed re-entry only during stagger; a separate 0.30 s release timer was still capped by the same animation recovery. Simply increasing stagger to 0.60 s addressed the wrong problem. Separating the timers and widening the release-based window to 0.80 s addressed input feel without unnecessarily prolonging the pose. This is a prototype value, not a universal final-game timing.

## 6. Enemy test harness

The previous single-attack AI was insufficient for reliably reproducing successive defensive contacts. `training_dummy.gd` gained the C-key combo-only toggle, edge-detected using `c_key_held`. F remains the AI toggle. In combo-only mode, ordinary guarding is suppressed and the enemy follows Romulus during its attack sequence when outside stopping distance. Turning C off returns to ordinary AI. The current implementation does not randomly choose combos in normal mode.

`perform_enemy_combo()` runs three independent strikes, each preceded by an orange telegraph. It uses `attack_id` and `is_attacking` to invalidate interrupted sequences. `attack_player()` and the combo both call `execute_strike(current_attack_id)`. The latter sets `is_striking` and checks distance against attack range during a maximum 0.12 s active window. An in-range contact routes to deflection if preparation is active, otherwise to normal player damage, then breaks the loop. The active window can end earlier when contact resolves. Normal attacks keep their existing windup; the orange telegraph is specifically present in the combo test.

### Telegraph/impact debugging

The attack-wide `is_attacking` flag includes warning, active strike and inter-hit gaps. Treating it as a contact trigger made deflection happen early, risked duplicate resolution and confused the timing. Removing the normal stance contact timer globally also threatened an already accepted mechanic. Both approaches were rejected. The designer recognised that orange meant warning and the strike occurred after orange ended. The shared active-strike resolver makes that distinction explicit. No sword-on-enemy overlap is required for this incoming range-based prototype strike. A future precise enemy hitbox may replace the range test without changing the defensive rules.

Initial combo warning 0.40 s and interval 0.45 s were too fast for testing; both became 0.80 s. The dummy's movement during the combo prevents modest player recoil alone from making every later strike miss. This is a diagnostic test harness, not a final enemy combat design.

## 7. Parameter reference

| Parameter | Backed-up value |
|---|---:|
| Normal stance entry hold | 0.20 s |
| Offensive stance contact duration | 0.50 s |
| Contact damage / knockback speed | 5 HP / 300 px/s |
| Guard contact delay / player stagger | 0 s / 0.30 s |
| Base recoil speed / friction | 180 px/s / 800 px/s² |
| Defensive recoil multiplier | 0.5 |
| Deflection 1/2 physical stagger | 0.40 s |
| Release-based re-entry window | 0.80 s |
| Deflection endurance threshold | 3 |
| Disorientation countdown (no automatic exit) | 1.20 s |
| Combo warning / inter-hit interval | 0.80 s / 0.80 s |
| Maximum active strike window | 0.12 s |
| Combo cooldown | 1.50 s |
| Ordinary dummy windup / cooldown | 0.30 s / 1.20 s |
| Dummy attack range / damage | 65 px / 10 HP |
| Precision thrust charge release | 0.80–0.95 s (unchanged) |

Inspector overrides are authoritative where present. Combat_room.tscn sets dummy movement to 110 px/s and ordinary recovery to 2.0 s, overriding script defaults of 65 and 0.150 respectively.

## 8. Development lessons and verification boundaries

- Keep offensive sword overlap, contact with a guard and incoming strike resolution as three distinct interactions.
- Do not confuse animation readability with contact latency. Removing stagger made the deflection pose almost immediately disappear; 0.15 and 0.30 s were tested before 0.40 s was accepted.
- Reuse existing recoil, direction and input logic, but distinguish defensive continuity from blocked-offence recovery. The current shared stagger and re-entry branch warrant separation during future cancellation polish.
- Duplicate recovery code after a return caused an unreachable-code warning; a duplicated stance-knockback check was also removed. The verified backup retains harmless comment indentation irregularities.
- The prototype's current re-entry branch permits re-pressing after release even following visible neutral. Long held inputs, non-defensive state interruptions, simultaneous enemies, attack cancellation at every phase and frame-boundary presses need explicit regression tests. In particular, a counter request must not resolve twice or override unrelated committed states. These are review targets, not claims of observed failures.
- Precise sword geometry and enemy hurtboxes remain deferred: refine visible sword geometry first, then enemy-specific body, guard and centre regions. Current rectangular collision can feel inconsistent at edges; the cause has not been exhaustively isolated.

## 9. Gameplay evidence and source checkpoint

| Recording | Demonstrated result |
|---|---|
| [Normal stance contact & skewer timing](https://github.com/user-attachments/assets/6cb8525d-3083-4af6-bde4-32a93c9b27b0) | Contact-based damage/knockback, preparation maintained and natural skewer follow-up |
| [Blocked stance contact & recoil](https://github.com/user-attachments/assets/121c4592-5b15-492c-b633-17ff2801568b) | Immediate sword-on-guard reaction |
| [Deflection and neutral reset](https://github.com/user-attachments/assets/a9fa6989-c050-45a7-ae00-b6fcab1a4e16) | Expired re-entry window restores first deflection |
| [Three deflections & damage recovery](https://github.com/user-attachments/assets/d413d082-3f5d-4ba1-ac98-4a08f0d6bece) | Separate preparations, third disorientation, damage resets neutral |

The designer confirmed and recorded these outcomes in local playtesting. The assistant reviewed source and verified the repository backup; no independent Godot runtime or exhaustive regression suite was executed.

- [player.gd checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/blob/9076db4ad9f87bc3608d351db327becf13bb5039/player.gd)
- [training_dummy.gd checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/blob/b87d3e15445d59c42289a7e132c439802f9486b7/training_dummy.gd)
- [Player.tscn checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/blob/b023c76453c2072b62f887f8e30a3c5e6823661d/Player.tscn)
- Combat_room.tscn was checked and already identical to the backed-up scene.

## 10. Historical next phase (superseded 21 December)

The original proposal was a flash step with overhead slash and lethal AoE. It was superseded by the grounded normal/perfect counter documented in the [21 December milestone](COUNTER_SYSTEM_MILESTONE.md). Follow with the quickstep and longer roll/dive moveset, preserving defensive continuity only for dodges that cancel a deflection. A dedicated disorientation recovery dodge restores endurance. Exact timing, geometry and collision handling remain open. See the [future implementation plan](PRECISION_COUNTER_AND_DODGE_PLAN.md).

[README showcase](../README.md) · [Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md) · [Video evidence index](VIDEO_EVIDENCE_INDEX.md)
