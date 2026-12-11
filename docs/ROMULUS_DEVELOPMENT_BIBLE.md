# Romulus Development Bible — Combat Prototype

**Latest milestone:** Four-direction Thrust Moveset (player-side), accepted by developer December 11, 2026. Earlier: Training Dummy Behaviour, accepted December 7, 2026.  
**Purpose:** Preserve working mechanical rules, effective implementation patterns, unsuccessful experiments, and invariants before expanding the full game.  
**Authority rule:** **Current running project source + Godot Inspector overrides > latest uploaded source > milestone notes > earlier chat suggestions.** Do not overwrite a verified working project based on older values in this document.

## New milestone: Thrust Moveset (11 December 2026)

**[Full mechanics and design report — Thrust Moveset](THRUST_MOVESET_MILESTONE.md)**. Player-side hold/release input, all four directional animations, strafing with locked aim, and normal-versus-precision release were locally tested and accepted. **0.20 s** hold to enter preparation; **0.80–0.95 s** precision release window; **8 FPS** four-frame release; precision lunge defaults **300 px/s for 0.15 s** (~45 px). Normal thrust is stationary. Enemy damage/stagger, sword embedding, enemy drive/knockback, audiovisual timing cues and dedicated strafe animations are **deferred**. Two playable demonstrations are published in the [README](../README.md): **[Normal Thrust](https://github.com/user-attachments/assets/82fc1d87-d0fc-45c8-91ec-24c7f986a171)** (9.37 s) and **[Precision Thrust](https://github.com/user-attachments/assets/fad68f8a-a9b5-4c0c-9b90-805c2e3451df)** (18.20 s). These demonstrate player-side mechanics only; enemy interactions remain deferred.

## Thrust-stance strafing polish (11 December 2026)

See the [Thrust Moveset milestone — Section 11](THRUST_MOVESET_MILESTONE.md) for the full before-and-after rationale, tuning history, and rejected leg-overlay experiment.

**Accepted settings:** thrust preparation strafing **45 px/s** versus normal **200 px/s**; dominant-axis movement only (no diagonals); locked sword direction; **3 px** sprite-only vertical bob at **4.5** rhythm. Prototype-tested tuning progression: 90 → 65 → 45 px/s; 7.0 → 4.5 bob rhythm. Preserve the known-working thrust and slash inputs; future dedicated leg animation is **deferred**, as cropped walk-frame overlays introduced unwanted fist/sword overlap. BEFORE and AFTER recordings **published as playable README videos**: [BEFORE](https://github.com/user-attachments/assets/7044bb93-d165-40eb-bbff-f861ad6e5a3f) (14.3 s) and [AFTER](https://github.com/user-attachments/assets/bddbe4e7-873f-4c2c-96fa-39a28e86a2fd) (30.1 s, compressed copy). The updated local `player.gd` was committed on 11 December 2026.

## Combat invariants — do not casually change

1. One complete **chain slash** = **overhead + reverse**, **two distinct hits**.
2. Three completed chains = six individual slashes. This threshold gives the **enemy a guard opportunity**, NOT a cap on Romulus's ability to continue attacking.
3. Once an overhead is chained correctly, the reverse follows; there is a **0.15-second** continuation window after a completed pair.
4. Overhead damage = **10**, unblocked normal knockback. Reverse damage = **18**, no normal knockback.
5. Blocked attacks = **0 damage**, **no ordinary damage hitstop**, Romulus recoils backward; backward-dodge cancel is a **future moveset feature**.
6. Normal damage hits briefly freeze the player's animation (prototype default **0.20 s**), with red dummy flash (~**0.08 s**).
7. Hit detection only on `halfslash_*` **frame 4**, `reverse_*` **frame 2**. Do not enable on all attack frames; that caused windup hits.
8. Guarding is permitted at legitimate windows and should not be overridden merely to improve attack hit rate. The dormant three-individual-hit forced guard test must stay disabled.
9. After overhead knockback ends, jailing briefly locks dummy movement and attacks; guards can still work. Blocked overhead should carry guard through reverse; blocked reverse is stronger knockback while still dealing no damage.
10. Keep the existing simple collision approach until a specific weapon's design truly calls for directional blade tracing.

## Working sword collision profiles (latest uploaded `player.gd`)

| Facing | Rectangle size | Offset | Rotation |
|---|---|---|---|
| Up | `80 × 45` | `(0, -35)` | `0°` |
| Down | `80 × 45` | `(0, 35)` | `0°` |
| Left | `25 × 100` | `(-55, 0)` | `90°` |
| Right | `25 × 100` | `(55, 0)` | `90°` |

For up/down: wide across swing and shallow forward. For left/right: rotate a narrow, long rectangle so the long dimension projects horizontally. **Earlier verbal checkpoint values of 90 × 45 and 18 × 100 differ from latest uploaded working code; always verify the live project.**

## Key scripts and signals

- `Player.tscn` / `player.gd`: movement, facing, `combo_step`, `completed_chains`, `already_hit`, sword collision activation, recoil, hitstop, player health.
- `Combat_room.tscn` / `TrainingDummy` / `training_dummy.gd`: pursuit, guard, damage recovery, knockback, jailing, attack windup/cancellation, guard hold and guard knockback.
- `SwordHitbox` `Area2D` and `CollisionShape2D`; `body_entered` connected to player script's `_on_sword_hitbox_body_entered`.
- `guard_reactive` enemy group; enemy `reset_guard_opportunity()` called from player code.
- Training toggle: **F** enables/disables dummy AI while allowing collision/damage diagnostics.

## Important prototype parameters

| Parameter | Value / note |
|---|---|
| Romulus speed | `200` (script default) |
| Overhead damage | `10` |
| Reverse damage | `18` |
| Chain grace | `0.15 s` |
| Guard opportunity | After three *complete* chains |
| Hitstop | `0.20 s` on confirmed damage |
| Block recoil | `180` velocity, `800` friction defaults |
| Dummy detection | `240` script default |
| Dummy movement | `65` script default; formerly Inspector ~`110` |
| Dummy stopping distance | `55` |
| Dummy attack | `65` range; `0.3 s` windup; `1.2 s` cooldown; `10` damage |
| Dummy normal knockback | `100` speed; `900` friction |
| Dummy recovery | `0.150 s` script default; Inspector may be **2.0 s** |
| Dummy normal guard | `0.65 s` |
| Jailing | Proposed `0.35 s` after knockback, separate from recovery |
| Hold guard after blocked overhead | Proposed `0.85 s` |
| Blocked reverse push | Proposed `220` speed |

**Exported variables may be overridden in the Inspector.** These tables record historical values, not guaranteed effective running-state values.

## Failures we must not repeat

| Experiment / error | Why it failed | Durable lesson |
|---|---|---|
| Giant rectangle in front of sword | Hit enemies far beyond visible sword | Separate width and forward reach |
| Collider active on all attack frames | Damage before animation swing | Only enable on impact frames |
| Frame-by-frame blade offset tuning for ordinary sword | Overengineering, numerous side-specific misses | Two simple rectangle profiles are sufficient |
| Guessing rectangle dimensions without visible colliders | Fixed one angle, broke another | Godot Debug → Visible Collision Shapes before changes |
| Forgetting 90° rotation swaps effective reach | Left/right attacks appeared short | Check world-space dimensions after rotation |
| Extra hitstun trials (0.25/0.5 s) | Added complexity, did not solve desired combo feel | Use existing recovery and validated jailing |
| Forced guard after three individual hits | Violated three **complete** chains guard rule | Keep forced-three-hit call disabled |
| Limiting Romulus's combo on third chain | Confused pressure threshold with input cap | Enemy opportunity only; infinite player chaining |
| Accidentally pasting dummy script into `player.gd` | `$Polygon2D` was null on Player; `visual.color` failed | Verify scene/node/script; back up and Git commit |
| Moving visuals without considering enemy root | Knockback direction seemed wrong | Use CharacterBody2D root/global coordinates |

## Change discipline

1. Start each instruction with **current scene/tab**.
2. Explain what changes in plain English and *why*, before giving code.
3. For small targeted changes, show exact function / indentation; when requested, supply a **complete script**.
4. Add one short, descriptive comment above each new function.
5. Preserve known-good systems; change only the relevant subsystem.
6. Use video comparisons for meaningful milestones; record reproducible observed results.
7. Before major edits, commit the working `player.gd`, `training_dummy.gd` and `.tscn` files. Prefer a branch for riskier experiments.
8. Do not claim a mechanic is tested unless the developer has confirmed it or it has actually been run.
9. Keep final documentation in **GitHub-readable `.md`**, not DOCX-only or ZIP-only.

## Portfolio media checklist

Confirmed recorded: `Romulus_SwordCollision_After.mp4`; other locally reported recordings include guard, pursuit and directional knockback demonstrations. Verify filenames and curate links before publication. `Romulus_TrainingDummy_Complete.mp4` was suggested but **not yet confirmed recorded**.

## Next development phase

**Current next phase:** Enemy Behaviour Part 2 for thrust contact, stagger, sword embedding/extraction and precision enemy displacement/knockback; power accumulation/glint/sound and strafing animations remain deferred moveset polish. Following phases include backward dodge and cancel from blocked recoil. Keep the established guard-pressure and collision invariants. The larger project roadmap includes three secondary weapons, three enemy archetypes, three bosses and three prototype levels.

For detailed design history and acceptance context, read `TRAINING_DUMMY_MILESTONE.md` alongside this Bible.