# Romulus Combat Prototype — Training Dummy Behaviour Milestone

**Project:** Romulus Combat Prototype (Godot 4)  
**Repository:** https://github.com/rupin01-uni/Romulus-Combat-Prototype  
**Development period represented:** November 23–December 7, 2026  
**Status:** Playtested and reported working by developer on December 7, 2026. This document reflects conversation history and supplied scripts, not an independent code execution or repository audit.

## 1. Executive summary

The training dummy has evolved into a simple combat opponent. It can detect and pursue Romulus, wind up attacks, take damage, guard, be knocked back, recover, and react differently to blocked and unblocked two-hit combinations. The player supports four-direction movement and a repeatable overhead → reverse sword sequence. The milestone was accepted by the developer after testing, including a recovery of a mistakenly overwritten player script.

Design goal: produce an understandable, reliable **combat prototype**, not a pixel-perfect sword simulator. The most important engineering conclusion was that two ordinary rectangle collision profiles were more effective than elaborate per-frame blade tracking.

## 2. Scene and script architecture

- `Player.tscn` → root `CharacterBody2D` and `player.gd`; children include `AnimatedSprite2D`, `SwordHitbox` (`Area2D`), and its `CollisionShape2D`.
- `Combat_room.tscn` → instantiated `Player` and `TrainingDummy`.
- `TrainingDummy` → root `CharacterBody2D` and `training_dummy.gd`; children include `Polygon2D`, `CollisionShape2D`, and guard proximity detection `Area2D`.
- The guard detection signal tracks whether the player is nearby. The dummy belongs to group `guard_reactive` and receives `reset_guard_opportunity()` calls from player code.
- A prior visual alignment issue required coordinating the dummy root's position and the Polygon2D's offset; avoid inferring hit direction from its visual offset instead of the root's `global_position`.

**Script assignment is critical:** the player node must run `player.gd`, and the dummy must run `training_dummy.gd`. The dummy script refers to `$Polygon2D`, which is not a child of the player.

## 3. Player controls and sword-combo behaviour

- Movement: four-direction top-down input, movement speed default `200`; axis-priority facing and walk/idle animations.
- Light attack: `attack_light`; normal/overhead animation uses `halfslash_<direction>`; reverse uses `reverse_<direction>`.
- A **complete chain** is **two individual attacks**: overhead then reverse. Three complete chains therefore comprise six individual attacks.
- Successful final-frame inputs permit chaining without an artificial three-chain input cap. A `0.15 s` grace window follows a complete overhead/reverse pair.
- After three complete chains, an enemy gets a guard opportunity; **Romulus must still be allowed to continue inputting further attacks**. Do not inadvertently cap `combo_step` or reset the player's attack chain when only enemy guard eligibility should reset.
- Standard overhead deals **10 damage**, applies normal dummy knockback; reverse deals **18 damage**, no normal knockback.
- Confirmed damage freezes the sword animation briefly (hitstop default **0.20 s**) and flashes the dummy red (~0.08 s).
- A blocked attack deals **0 damage**, does not receive normal damage hitstop, and pushes Romulus backwards using recoil velocity (`180`, decay `800` in the last supplied player script).
- The existing `already_hit` flag prevents repeated registered collisions in a single slash; this is currently a **swing-wide flag**, not independent per-enemy hit tracking. Consider revisiting if multi-target combat requires it.

## 4. Working collision solution

The **latest uploaded player script**, treated as more authoritative than intermediate chat instructions, uses:

| Facing | RectangleShape2D size | Area2D position | Collision shape rotation |
|---|---|---|---|
| Up | `Vector2(80, 45)` | `Vector2(0, -35)` | `0°` |
| Down | `Vector2(80, 45)` | `Vector2(0, 35)` | `0°` |
| Left | `Vector2(25, 100)` | `Vector2(-55, 0)` | `90°` |
| Right | `Vector2(25, 100)` | `Vector2(55, 0)` | `90°` |

**Impact timing:** `halfslash_*` activates only at animation frame **4**; `reverse_*` at frame **2**. Other frames have the sword collision disabled. The left/right profile rotates by 90°, so the rectangle's Y dimension becomes horizontal reach.

**Proven design principle:** wide and shallow for up/down; narrow and forward-reaching for left/right. Avoid extending the rectangular hitbox far ahead of Romulus, which caused hits before the visible sword connected. The above values were seen in the latest uploaded `player.gd`, even though earlier verbal notes cited a different 90 × 45 / 18 × 100 version. **If importing more recent project files, compare their actual values and preserve the latest working state.**

## 5. Dummy AI, reactions and guarding

The supplied `training_dummy.gd` supports:

- `enemy_ai_enabled` (toggled using the **F** key) to freeze AI while preserving the ability to test hits. When toggled off, current attack, guard, motion and knockback are cancelled; when reenabled, guarding eligibility resumes.
- Pursuit when inside `detection_range` (script default 240); configurable movement speed (script default 65, previously changed to ~110 using Inspector override), stopping distance 55.
- Windup attacks inside `attack_range` 65; default windup `0.3 s`, cooldown `1.2 s`, attack damage 10. Attack cancellation uses `attack_id` to invalidate in-flight windup timers after a hit or state change.
- Unblocked damage cancels current enemy attacks and starts `recovery_timer` (script default `0.150 s`; a longer value, **2.0 s**, had previously been used through Inspector). Recovery stops movement and attacks but permits guards to activate when legitimately eligible.
- Normal knockback (script defaults speed `100`, friction `900`) applied only after the unblocked overhead.
- Guard proximity and limited guard eligibility; guarding stops locomotion and attacks, and shows a yellow visual.
- A prototype **jailing** mechanic: after an overhead's knockback finishes, the dummy is briefly motion/attack locked (`jail_duration` proposed `0.35 s`); legitimate guarding remains allowed. This was included in the later full dummy script and the developer reported the final behaviour working.
- Guarded combo: blocked overhead holds guard briefly into the reverse (proposed `combo_guard_hold_duration = 0.85 s`); blocked reverse has **0 damage** and a stronger guard knockback (proposed speed `220`) while Romulus experiences block recoil.

**Verification nuance:** The developer stated everything worked at milestone completion. Exact Inspector overrides and whether a given guard-knockback response fired in every edge case have not been independently tested from the project scene files. Treat the current project state as the source of truth when revisiting.

## 6. Development history — failed experiments and fixes

### A. Hit detection and collision geometry

**Problem:** Sword sprites appeared to contact the target but rectangles missed on one side; expanding collision caused far-away, invisible hits.

Experiments included shifting offsets rightward for `halfslash_down`, mapping sprite frames 3 and 4 for `halfslash_up`, enabling collision on extra frames, long narrow moving strips, increasing hitbox reach, and checking `get_overlapping_bodies()` to explore `body_entered` signal limitations. The extra-frame experiment generated hits too early. Large rectangles that were active for the full animation also registered damage before the swing. Guessing further offsets was unproductive.

**Resolution:** Inspect collision shapes in Godot; return collision activation to a single impact frame; choose two simple, direction-dependent rectangle profiles. This was accepted by the developer and recorded as `Romulus_SwordCollision_After.mp4`.

### B. Knockback direction

**Problem:** Dummy position/visual offset caused misleading directional displacement.  
**Resolution:** Align root/visual coordinates and calculate `body.global_position - player.global_position`, not a visual child's offset.

### C. Counteracting AI during combos

**Problem:** Enemy attacking too quickly after a hit made reverse follow-through difficult.  
**Resolution:** Cancel an attack on confirmed damage, invalidate its windup via incremented `attack_id`, and rely on the configurable recovery window. A longer Inspector recovery value was successfully used during tuning.

### D. Overcomplicated hitstun and forced guard

A separate hitstun trial (`0.25 s`, later `0.5 s`) did not solve the relevant timing problem and was removed. An experimental *three consecutive individual hits* forced-guard counter conflicted with the defined **three complete chains** rule. Its call was disabled. An unused `force_guard_after_three_hits()` helper may remain in dummy code for historical reasons; **do not reactivate it without an explicit design change**.

### E. Guard race/timing experiments

A trial to queue guard while the dummy was already in an attack state was postponed. Real enemy AI may later handle opportunity timing with a more considered state model; do not force a quick patch into the finished training dummy.

### F. Accidental overwrite of the player's script

During the final guarded-combo integration, the dummy script was pasted/assigned into `player.gd`. Godot then raised a null access against `visual.color` because `$Polygon2D` did not exist under the player. The previously uploaded player code and full reconstructed script from chat were used to recover `player.gd`; the user confirmed everything working again.

**Process fix:** Back up or commit both scripts and scenes before editing. Check the scene/node and file name before replacing complete code. Preserve a known-good milestone Git commit.

## 7. Developer playtests / acceptance

| Scenario | Observed or confirmed outcome |
|---|---|
| Four-direction sword hitboxes | Developer confirmed final collision layout worked; AFTER footage captured |
| Unblocked overhead | Dummy took 10 damage and knocked back |
| Unblocked reverse | Dummy took 18 damage with no extra normal knockback |
| Blocked attacks | Romulus recoils and dummy guards |
| Recovery and jailing | Implemented; final dummy behaviour reported working |
| Held guard during blocked overhead → reverse | Implemented in full script; overall final behaviour reported working |
| Strong knockback on blocked reverse | Implemented in full script; overall final behaviour reported working |
| Guard opportunity after three *complete* chains | Previously tested and maintained, no player-input cap |
| F training-mode toggle | Previously tested and functioning |
| Recovery of `player.gd` after overwrite | Developer explicitly confirmed all working again |

## 8. Evidence and media manifest

These paths are **planned/local recording names** referenced in development conversations, not files embedded in this report. Verify names and existence locally before committing videos:

- `Combat_Recordings/hitdetect_enemyreact/Romulus_SwordCollision_After.mp4` — recorded and confirmed by developer.
- `Romulus_EnemyGuard_After.mp4` — guard behaviour evidence.
- `Romulus_GuardRhythm_Before.mp4` — guard-pressure baseline.
- `Romulus_Knockback_Directional_Fixed.mp4` — corrected directional knockback.
- `Romulus_BlockedAttack_Recoil.mp4` (possibly saved as `Enemyguardknockback.mp4`) — blocked attack recoil.
- `Romulus_Enemy_Pursuit_Attack.mp4` — pursuit and attack behaviour.
- `Romulus_Enemy_Guard_Behaviour.mp4` — guard timing.
- `Romulus_SwordCollision_Before.mp4` — proposed comparison footage; verify if recorded.
- `Romulus_TrainingDummy_Complete.mp4` — recommended final montage; recording not yet confirmed.

Add screenshots/video links when uploading curated evidence to GitHub. Avoid committing large raw recordings if Git hosting limits would be exceeded; use a video host or Git LFS if needed.

## 9. Deferred / known limitations

- Frame-accurate blade-trail collision deliberately deferred unless required by a mechanically directional weapon.
- Per-enemy hit tracking for multi-target slashes not implemented.
- Guard detection circle can be bypassed at certain attack distances; actual enemy AI will need more robust perception/guard timing.
- Full enemy combat state machine, complex weapon patterns, multi-enemy fights and advanced jailing interactions deferred.
- Hitbox dimensions and timing intentionally serve *feel* rather than pixel-perfect sword geometry.
- Player HP prints exist; a player health UI and death behaviour are not yet part of this documented milestone.
- Inspector overrides may supersede GDScript exported defaults; inspect scene files for effective values before relying on numbers.

## 10. Next phase

**Romulus Moveset:** implement dodge and backward-dodge cancel out of blocked-attack recoil; preserve frame disadvantage and guard timing. Afterwards: secondary weapons, three enemy types, bosses, and representative levels. Use a fresh branch/commit before proceeding.

## 11. Lessons learned

1. **Use the simplest implementation that achieves the intended gameplay.**
2. **Inspect actual collision outlines before tuning numbers.**
3. **Do not confuse a sprite's visual trail with a physics collider.**
4. **Frame timing is as important as collider size:** avoid damage during windup.
5. **Do not change validated combo guard rules while addressing an unrelated bug.**
6. **Test the real effective Inspector values, not only script defaults.**
7. **Keep player and enemy code in their correct files; commit known-good checkpoints.**
8. **Document discarded experiments**, not just the final code, so the full-game implementation does not repeat them.