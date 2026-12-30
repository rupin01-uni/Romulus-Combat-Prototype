# Romulus Development Bible — Combat Prototype

**Latest gameplay milestone:** Session 2 — Defensive movement refinement and third-deflection body-roll escape (30 December 2026, creator accepted locally). [30 December Session 2 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/ce31b17ef9ebc6c7019b55fff081da53212e0c6c); both creator-exported files verified byte for byte, four video links published.
**Verified baseline:** Core Moveset V1.0 — Normal Jump & Heavy Jump Attack, 26–27 December 2026 (Sydney time); creator accepted the moveset. [27 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/caaa6b08bc160fc563bd18564eaa036c77df549b); all five actual local files synchronized and verified, four video links in README.
**Purpose:** Preserve working mechanical rules, effective implementation patterns, unsuccessful experiments, and invariants before expanding the full game.  
**Authority rule:** **Current running project source + Godot Inspector overrides > latest uploaded source > milestone notes > earlier chat suggestions.** Do not overwrite a verified working project based on older values in this document.

**Cumulative problem-solving reference:** [Problem Solving & Development Decisions](ROMULUS_PROBLEM_SOLVING_LOG.md). Append new documented problems and lessons at each milestone; preserve rejected experiments and evidence boundaries.

## Current development phase — Moveset Refinement & Free-Form Combat

Refinement and free-form integration are a single milestone. [Refinement section in README](../README.md#moveset-refinement--free-form-combat) is the chronological session showcase for implemented changes, tested transition rules and video evidence. At the end of each development session, update that section, this Bible, the cumulative problem-solving log and video index; record the actual tested source checkpoint when files are supplied.

Decide each transition before implementation: eligible source/destination, activation timing, input, recovery/commitment, preserved state, and reset conditions. Do not introduce universal cancels or automatically refresh invulnerability, damage windows, defensive endurance or other consequences. These are design principles; individual transition rules are defined and tested incrementally. Core Moveset V1.0 remains the verified baseline. The basic three-hit string and combo priming follow this milestone.

### Session 1 — accepted slash chaining (27 December 2026)

[Free Form Logic — detailed transition matrix, timing and data cleaning](../Game%20Logic/Combat/Free%20Form%20Combat/Free%20Form%20Logic.md) · [Session videos](../Game%20Logic/Combat/Free%20Form%20Combat/README.md) · [Code checkpoint](../Game%20Logic/Combat/Free%20Form%20Combat/Free%20Form%20Logic.md#source-checkpoint).

- Standalone slash: confirmed hit, intentional new Square hold (buffer around halfway, hold threshold 0.20 s) enables a transition into thrust preparation near final frame; normal release may skewer, precision release may lunge. Preserve the precise chain tap and prevent repeat-single-slash resets.
- Chained reverse: the initiating Square press (second input) is held to branch to thrust preparation. A tap release does not break the original chain, and a third-input hold is not the thrust shortcut. Confirmed hit required for the offensive branch.
- Both eligible slashes permit late quickstep or earlier held Circle buffering for roll; correctly timed hold/release can bypass the preparation animation, never adding new i-frames. Preserve existing dodge action properties.
- Standalone slash on block: use dedicated directional `slash_blocked_*` poses, physical recoil and committed restricted recovery. No normal movement, jump or Square during the lock. Circle buffering is accepted throughout stagger; execution waits until recovery ends. Reviewed timing: 0.45 s recovery and release tolerance, 0.15 s contextual hold. Blocked reverse and other stagger sources are not included in this new rule.
- Slash-origin precision release final window **0.75–1.05 s** (previously 0.55–1.20 s); ordinary neutral release remains **0.80–0.95 s**. Consume the origin flag on release so subsequent thrusts do not inherit it.
- Per-combatant shared `CombatLogic` node at `res://Scripts/Combat/combat_logic.gd` stores intent, hold/release, hit confirmation and decisions. Player retains physical actions, input polling and animations. Enemy AI integration is future work. Original guard pressure and core move properties remain authoritative.
- Data cleaning: move reusable buffer and timing rules out of the 2,404-line player script, remove obsolete experimental locks/windows in the intermediate refactor, retain only necessary adapters and existing attack rules. Don't delete useful mandatory recovery simply to make chaining easier.

[27 December free-form Session 1 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/d0db3e273675c8105790f224b218d2ca6a2ab6e3). All three newly uploaded files match their committed Git blob hashes; existing project settings and training-dummy source also match the previously supplied files. Godot 4.8 headless syntax checks passed for the player, combat component and dummy; 33/33 targeted component checks passed for confirmed-hit transitions, reverse initiating hold and tap, chain preservation, precision timing and context consumption, separate instances, and blocked-slash dodge buffering. The four new blocked-slash animation poses are single-frame, non-looping at 5 FPS. The creator tested the actual game locally; the licensed sprite art and full playable scene were not independently run. All seven gameplay video attachment URLs are present under their corresponding headings in the Free Form Combat README. Link placement verified; video playback and contents were not independently reviewed. Player 2,348 lines plus component 371; modularization, not aggregate line reduction. Historical core moveset checkpoint remains preserved. Next: decide normal thrust/skewer transitions.

### Session 2 — Defensive movement refinement & stagger escape (30 December 2026)

**Status:** Creator accepted the refined quickstep/dive roll, four-direction body roll and third-deflection escape in local gameplay. Both creator-exported files (`player.gd` and `Player.tscn`) synchronized byte for byte at the [30 December Session 2 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/ce31b17ef9ebc6c7019b55fff081da53212e0c6c). The player script is identical to the tested generated reference. Numbers below are saved script defaults; no new body-roll/dodge overrides are saved in Player.tscn.

- **Circle input arbitration:** On the first press from an eligible state, freeze normal movement and snapshot current facing; independently sample the latest stick direction. Short release (< 0.25 s) quicksteps; holding past 0.25 s enters stationary vulnerable preparation. The original ready pose remains locked; the selected travel direction may change until release. Existing `dodge_prepare_*` art is named for the opposite direction (e.g. `dodge_prepare_left` visually faces right), so map pose names separately from movement. One readiness shake (0.08 s, 2 px). No new input action.
- **Quickstep:** 55 px / 0.22 s, 4 px visual hop, 0.08 s recovery; no i-frames. Facing opposite travel; no-stick ordinary tap retreats. The threshold discriminates tap vs hold, not movement speed.
- **Dive roll:** 450 px total unobstructed displacement / 0.45 s; initial dive uses 0.44444 of travel time (~0.20 s) and 0.2566667 of distance (~115.5 px), tumble takes ~0.25 s and ~334.5 px. Integrate the two velocities separately when a physics tick crosses the boundary. Three poses: raised horizontal dive (14 px visual lift), grounded rotation (18 px dip), kneel (3 px sink, 0.25 s committed recovery). Ground contact shake: 18 px peak, 0.20 s damped vertical pulse. These are the final saved defaults, superseding earlier trial values; actual distance depends on collisions. I-frames remain only the initial 0.10 s of travel; no immunity during preparation, late tumble or landing.
- **Body roll (second quickstep):** Second short Circle tap can be buffered during first quickstep travel/recovery, then transition immediately after release; first quickstep may end early. Alternatively tap within 0.30 s of first quickstep completion. Choose a new cardinal direction independently; absent stick input use prior quickstep direction. A hold is not a body-roll tap; after normal eligibility, holding Circle retains ordinary dive preparation. No third chained roll and no normal movement/action cancel during the body roll or its seated recovery. No i-frames.
- **Body roll choreography:** Five-frame non-looping `body_roll_right/left/up/down` animations expected (frames 0–3 alternating stomach/back, 4 seated recovery). Travel right → face/head down; left → up; up → right; down → left. Apply the same orientation to all four alternating roll frames, rather than flipping one frame independently. Use collision-aware planar movement, opaque-silhouette alignment and 12 px grounding sink; visual scale 0.92, self-modulate brightness 0.82; two 12 px damped impact pulses of 0.12 s. Physical collider remains unchanged. Unobstructed distance 150 px across 0.64 s; first rotation 90 px / 0.216 s; second 60 px / 0.424 s. Restore upright orientation, original scale and tint on frame 4; hold seated for 0.30 s before neutral.
- **Deflect 3 → body roll:** Preserve first and second deflections; the third still negates its strike and causes vulnerable disorientation. A single Circle tap buffered from stagger onset can escape after a mandatory 0.12 s initial lock. Any direction; no stick retreats from the stance direction. Hold is rejected as an escape (no dive). Validate the body-roll animation before clearing stagger, recoil and endurance counter; consume the buffer and reset deflection count only on successful escape. Damage still clears the original disorientation state and stale pending escape. Timer expiration alone does not grant free movement. No additional i-frames or counter opportunity. This is a specific exception, not a universal stagger cancel.
- **Architecture:** Keep per-character input and movement/animation state in player; reuse the body-roll buffer, validation, movement and cleanup functions for both origins. Shared `CombatLogic` slash rules unchanged. No new enemy AI or combo priming implemented.

**Validation:** Prior generated-script Godot 4.8 synthetic tests reported 58/58 checks for the final stagger escape, including its initial lock, all four directions, damage vulnerability, long-hold rejection, default retreat, buffer reset and existing quickstep/dive behaviour. Earlier four-direction synthetic body-roll checks reported 184/184. The uploaded player is byte-identical to the generated reference; fresh Godot 4.8 headless syntax checks passed for player, combat component and training dummy. Scene inspection confirms 73 animations (previously 69), including all four five-frame non-looping body rolls at 5 FPS (actual timing controlled by script); each uses four watering-sheet poses and one seated pose. No collider change. `watering.png` is a new local art dependency, not supplied/published; full scene/art and video playback not independently run. Four creator-uploaded GitHub video URLs verified in corresponding README sections.


[30 December generated player reference](../Game%20Logic/Combat/Free%20Form%20Combat/Code/player_2026-12-30.gd) · [Session 2 gameplay videos](../Game%20Logic/Combat/Free%20Form%20Combat/README.md#gameplay-videos--session-2) · [Complete mechanics list](ROMULUS_MECHANICS_LIST.md)

## Normal Jump — 26–27 December 2026 (Sydney time)

**Status:** Creator accepted the four-direction normal jump and the completed core moveset locally. X (Cross) is the jump action; Circle remains the quickstep / dive-roll action.

- From neutral, X starts a jump in the selected cardinal stick direction (or in place with no directional input). Use four separate non-looping five-frame animations: `jump_up`, `jump_down`, `jump_left`, `jump_right`; retain the directional facing on landing.
- Normal jumping does not perform a sword attack. The player may press Square at any airborne point to commit to the heavy jump attack; no separate jump timing grade is required.
- Track a mechanical relative height (`current_height`) independently of planar body position and sprite offset. The delivered baseline uses a sinusoidal height arc (28 px maximum), 85 px horizontal travel over 0.42 s, and collision-aware planar displacement. Restore ground height, visual offset and neutral on landing; no jump i-frames or blanket collision disabling.
- **Traversal boundary:** Relative height is a foundation for future height-aware level geometry. Higher platforms, chasm crossing/falling and height-aware hurtboxes are not implemented or verified. Ordinary physical collisions remain active; do not represent this as full platforming physics.

## Jump Attack — Heavy sword slam — 26–27 December 2026

**Status:** Designer accepted the core move after local iteration; final scripts/scenes/config synchronized and verified. Timings below are the saved script defaults (not measured in the full actual scene).

### Input, animation and commitment

- Press Square while jumping; stop horizontal travel, reach maximum jump height, hold raised sword briefly, then accelerate downward in a fast but readable slam. No teleport or added immunity.
- Reuse the existing full-thrust sword poses in four non-looping, three-frame animations (`jump_attack_up/down/left/right`): frame 0 raised sword, frame 1 descending sword, frame 2 planted sword. The delivered defaults ramp to apex over 0.07 s, anticipate for 0.05 s and slam over 0.030 s, subject to creator tuning.
- Frame 1: direct sword contact query starts immediately and continues through the descending pose. Track direct targets per attack, not per frame. Frame 2: land and resolve ground impact exactly once, then lock movement/attacks while holding the planted-sword pose. A brief vertical sprite-only damped shake sells the impact.
- Reference landing recovery 0.50 s; baseline shake strength 5 px, duration 0.15 s, frequency 14 Hz. Recovery is vulnerable; do not let idle animation or normal movement overwrite it early. Restore neutral when recovery ends.

### Hitboxes and enemy outcomes

Impact is always **ahead of Romulus**, centered 36 px forward in the delivered baseline. Direct rectangle 38 × 20 px (swap axes for up/down); full ground disk radius 48 px (increased from 32); reduced disk radius 20 px after any direct contact. These are verified saved, tunable defaults. Evaluate direct sword contacts first; if any connect, disable splash damage and exclude all already-hit targets from the frame-2 query.

| Situation | Damage (reference HP) | Displacement and enemy state |
|---|---:|---|
| Frame 1 sword hits unguarded enemy | 35 | Knockback and knockdown together; enemy cannot attack or guard but can receive further damage during 1.25 s recovery. Placeholder visual squashes rectangle, not collision shape. |
| Frame 1 sword hits guarding enemy | 0 | Break guard, knock back with same 220 px/s initial push speed as unguarded direct hit, stun for 1.0 s; enemy cannot attack/re-guard, can receive follow-up damage. |
| Frame 2 ground impact; no sword hit; unguarded enemy inside full disk | 8 | Push away (180 px/s initial reference); no direct-hit knockdown or guard-break stun. |
| Frame 2 ground impact; no sword hit; guarding enemy inside full disk | 0 | Light push (90 px/s), keep guard; ordinary guard timer may expire naturally. |
| Frame 2 reduced disk after sword contact; other nearby enemies | 0 | Push only (180 px/s unguarded, 90 px/s guarded), preserve any existing guard; no duplicate damage to direct targets. |
| Miss / outside active shape | 0 | No forced reaction. |

- The direct reaction interrupts pending enemy attacks and blocks AI attack/guard decisions until its dedicated recovery completes; damage reception remains available. Unguarded knockdown and guarded stun share displacement, not damage or visual reaction. With 0.50 s landing recovery, intended follow-up windows are approximately 0.75 s and 0.50 s respectively, before accounting for distance/animation. Saved timer defaults verified; comprehensive attack-boundary behaviour remains a future regression task.
- Avoid global damage/stun or granting splash targets the direct-hit recovery. Keep frame-1 contact and frame-2 impact independent. The dummy rectangle is temporary visual feedback; future enemies can own distinct reactions and stagger resistance.

**Core moveset V1.0 accepted:** slashes, normal/precision thrust, skewer, stance/deflect, normal/perfect counter, quickstep, dive roll, normal jump and heavy jump attack. Next, **moveset refinement and free-form combat transitions are a single milestone**: selective transitions and meaningful recovery/commitment; no universal cancel or unintended i-frames. Then basic three-hit string (individually useful moves), stance-based combo priming, sound/impact VFX, mixed dummy AI, enemies and levels. [Problem-solving log](ROMULUS_PROBLEM_SOLVING_LOG.md) · [Video evidence](VIDEO_EVIDENCE_INDEX.md).

**Verified source checkpoint:** [Core Moveset V1.0 — 27 December 2026](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/caaa6b08bc160fc563bd18564eaa036c77df549b). All five creator-uploaded Godot files match the committed repository byte for byte; four changed, and the combat room was unchanged. Both actual scripts passed Godot 4.8 syntax checks. A synthetic fixture using the actual scripts confirmed 85 px jump travel/relative height, frame-1 sword damage before frame-2 splash, one hit per direct target, landing lock, full and reduced AoE, equal 220 px/s direct push, guard break and follow-up damage during the reaction. Scene inspection confirmed four five-frame non-looping normal jumps (12 FPS) and four three-frame non-looping jump attacks (5 FPS; actual phase timing is script-driven), X joypad button 0 and Circle button 1. No jump-related Inspector overrides are saved; existing room movement speed 110 and recovery 2.0 remain. The unused exported `jump_slam_direct_push_speed = 340` is retained as supplied; both direct reactions actually use `jump_slam_guard_push_speed = 220`. Full scene/art, exhaustive regression and video playback were not independently tested. Four README attachment URLs verified present.

## Historical dodge milestone — 24 December 2026

**Superseded where conflicting by Session 2 above.**

[Technical milestone](DODGE_SYSTEM_MILESTONE.md) · [Problem log](ROMULUS_PROBLEM_SOLVING_LOG.md) · [Video evidence](VIDEO_EVIDENCE_INDEX.md)

- Circle tap from neutral: four-cardinal quickstep, 55 px/0.22 s, 4 px visual hop, 0.08 s recovery. Face opposite travel (no stick means backward relative to facing); do not grant i-frames or allow combat-state cancels.
- Circle hold after 0.20 s: stationary and vulnerable readiness stance; 0.08 s ±2 px shake once; current facing may change with stick, but body stays still. Release commits to roll; no precision-release threshold. Fixed preparation facing with direction selected only on release is deferred.
- Roll: 160 px/0.24 s in selected cardinal direction, only first 0.10 s protected, 0.25 s vulnerable kneeling recovery. Frame 0 longer dive (50% travel, 4 px lift); frame 1 tumble with opaque silhouette alignment and 6 px sink (mirrored side rotation, upside-down opposite-facing middle pose vertically); frame 2 upright kneel with 3 px sink. Restore sprite transforms and neutral after recovery. Keep physical movement and visual offsets separate.
- Shared state gate: no attack, thrust, recoil, disorientation or counter cancels. Missing/incomplete art must not trap the player. No unconditional invulnerability during hold, quickstep, late roll or landing.
- H heavy test: exclusive mode, green .60 s, orange warning .20 s, instant 25 HP damage in 320 px radius, .18 s visual linger, 1 s cooldown. Heavy damage bypasses stance deflect/precision thrust melee protection but respects initial roll and existing perfect-counter invulnerability. B/C/F preserved.
- Local outcomes accepted by creator; all five actual files synchronized unchanged, both scripts pass Godot 4.8 syntax checks, four dodge video links verified in README. See the [dodge milestone](DODGE_SYSTEM_MILESTONE.md) for exact scene details and evidence boundaries.
- Future: preserve the earlier defensive continuity rules for qualifying cancels only; no ordinary dodge advances endurance. Specialized next deflection animation and disorientation-recovery dodge remain refinement. X jump and heavy guard breaker accepted 26–27 December; combined moveset refinement/free-form transitions next, then basic three-hit + stance combo priming, sound/VFX, mixed AI, enemy/levels.

## Current authoritative counter milestone — 21 December 2026

See [Normal & Precision Counter Technical Milestone](COUNTER_SYSTEM_MILESTONE.md), [updated Counter and Dodge Plan](PRECISION_COUNTER_AND_DODGE_PLAN.md), [Problem Solving Log](ROMULUS_PROBLEM_SOLVING_LOG.md) and [Video Evidence Index](VIDEO_EVIDENCE_INDEX.md). This section supersedes the earlier proposed teleport-like flash step / overhead slash / lethal AoE and the previous 0.40 s physical deflection lock.

- Counter is a one-target follow-up to successful Deflect 1/2; release held Square after deflection onset. No counter on mere warning, off-stance contact or Deflect 3. Release prior to valid deflection remains ordinary attack/thrust logic.
- Separate 0.10 s movement lock, 0.30 s visible held deflection pose, and 0.08 s perfect timer. Normal counter eligible after perfect time expires while pose visible; movement after lock cancels it. No new movement lock for whole pose; stick drift ignored. Release overrides movement on same physics tick. Other defensive re-entry/third-deflection rules remain separate.
- Shared grounded slide: 0.08 s, exit gap 35 px, two manually controlled directional thrust poses, one 10-damage centre-crossing hit, collision exceptions only with target, safe path check/restoration. Reset endurance on successful counter.
- Normal: 20 finishing damage (30 total), 0.15 s target stun, no i-frames/freeze/pushback, 0.05 s ending recovery. Player hit does not discard active target/exception.
- Perfect: 40 finishing damage in four ticks over 1 s (50 total), enemy-owned global freeze and 3 px vibration; 0.60 s post-freeze stagger, full incoming damage immunity until neutral, ending recovery 0.01 s, no pushback. Enemy-specific reaction policy; larger enemies can opt out of freeze.
- Training: B toggles .50 s blue single-strike warning immediately followed by strike, 1 s cooldown, guard suppressed; C orange combo and F AI toggle preserved. Mixed mode still planned. Dummy continues counter testing at 0 HP.
- Testing: latest reconstructed scripts passed Godot 4.8 syntax and targeted headless tests for both grades, exact staged damage, incoming damage vs immunity, hitstop/resumption, move cancellation, late release, zero HP. Designer accepted local mechanic and reported full attack moveset; the four actual source/scene files have now been synchronized unchanged and both actual scripts passed fresh Godot 4.8 syntax checks. Both video links are present in README; independent video review and full-project regression remain outstanding. Prior stance checkpoint remains in Git history.
- Next (planned 22 December): X tap backstep → up to two Circle-tap backflips without i-frames; hold Circle dodge stance, movement permitted but vulnerable with attacks/defence disabled, only exit via release into dive roll with initial i-frames and immediate neutral at end. Resolve tap/hold precedence and defensive continuity; jump and guard-break jump attack; polish and mixed training dummy; record, actual source backup, then enemy/level design.

## Historical authoritative stance milestone — 15–16 December 2026

Read the [technical milestone](STANCE_INTERACTION_DEFENSIVE_SYSTEM_MILESTONE.md), [video evidence index](VIDEO_EVIDENCE_INDEX.md) and [precision counter and dodge plan](PRECISION_COUNTER_AND_DODGE_PLAN.md). These rules describe the accepted 15–16 December checkpoint; the 21 December counter changes above supersede the conflicting timings and counter proposals.

- Normal stance contact: direct sword shape query, continuous eligible contact per enemy ID for 0.50 s, 5 damage and 300 px/s enemy knockback; preparation retained. Losing contact resets its timer. Skip attacking enemies and those already in stance knockback. No permanent once-per-stance contact limit.
- Guarding enemy: immediate sword-on-guard recoil, no contact delay, no enemy damage/displacement/additional stagger; Romulus exits stance, 0.30 s recovery. Separate from incoming deflection and from blocked normal thrust release.
- Incoming active strike: deflect immediately if preparation is active; consume stance and negate the strike, recoil at half base speed (90 px/s). Enemy does not receive added stun or knockback. No defensive trigger during mere telegraph or inter-hit gap.
- First/second deflections: four directional poses each, 0.40 s physical recovery. Release Square and re-press within 0.80 s of release to enter fresh preparation immediately and preserve endurance. Visual neutral alone does not reset the count; expiration without re-entry does. Ordinary stance hold threshold is 0.20 s.
- Third successive deflection: negate that strike and enter directional disorientation, vulnerable to subsequent attacks, no normal movement/attack. The 1.20 s timer does not unlock control on expiration. First positive accepted damage clears the lock and resets endurance. Dedicated recovery dodge was subsequently implemented on 30 December; see Session 2.
- Dummy C toggle: combo-only testing versus ordinary AI; F still toggles AI. Three orange warning/strike pairs, 0.80 s warning, 0.80 s inter-hit interval, 1.50 s cooldown; follows player to maintain range. Ordinary and combo attacks share a 0.12 s maximum active-strike window, one resolution per strike. Orange is the warning, not the hit.
- Keep offensive contact timing, incoming strike timing, animation recovery and defensive re-entry separate. Do not return to input-hold-based offensive contact or an indefinite cumulative endurance counter. Do not key defensive progression to enemy combo identity.
- Current source checkpoint: player.gd commit 9076db4ad9f87bc3608d351db327becf13bb5039; training_dummy.gd b87d3e15445d59c42289a7e132c439802f9486b7; Player.tscn b023c76453c2072b62f887f8e30a3c5e6823661d; Combat_room.tscn verified unchanged. Inspector overrides dummy movement 110 px/s and ordinary recovery 2.0 s. Local playtesting accepted; no independent runtime regression run.

### Historical next design phase — superseded counter proposal; dodge not implemented

Precision counter first: release Square during incoming strike contact, independently of ordinary precision thrust charge timing; valid counter takes priority over deflection and thrust. Rapid flash step behind attacker, overhead slash, small circular lethal effect including guarding enemies, invulnerability from initiation through return to control. No lethal-only incoming attack requirement. Exact timing/arbitration, collision-safe placement, radius, animation and boss rules remain open.

Dodge later: short quickstep and longer roll/dive. Only a qualifying dodge cancel following a defensive deflection preserves its sequence, so fresh preparation after Deflect 1 leads to Deflect 2 and after Deflect 2 leads to disorientation. Ordinary dodges from neutral do not advance endurance. A dedicated recovery dodge after the intended disorientation stun restores neutral and full defensive endurance. Keep existing damage-based escape unless revised. Inputs, cancellation eligibility, timing and other dodge properties require testing. See the linked plan for full requirements and test cases.

## Historical milestone: Normal Thrust — Skewering (13–14 December 2026, Sydney time)

Developer reports the normal-thrust skewer and block reactions working in local playtesting. Current local scripts take precedence over repository source until synced.

- Normal thrust contact on frame 1; latest tuned reach: up 30 px, down 40 px, left/right 50 px; width 10 px. Inspector overrides may apply.
- Unblocked contact locks both bodies and cancels the dummy's pending attack. Initial damage 10 HP, then 2 HP every 0.25 s. The previous one-second timeout was deliberately removed: embedding lasts until opposite-direction input or target death/removal.
- Romulus pauses the existing thrust impact frame and uses procedural directional movement (3 px, rhythm 8); the dummy visually shakes by up to 2 px per axis without moving its collision body. No dedicated skewer animation required.
- Extraction uses directional art where available, otherwise a 0.25 s fallback. Both bodies unlock after extraction.
- Blocked normal thrust deals zero damage and no damage hitstop. Romulus recoils with a directional single-frame walk-column-six pose and 0.30 s stagger. Defender receives a small push (initial speed 80), without intentional additional stagger or guard reset.
- Contact magnetism uses collision-aware movement forward or backward to target a 15 px collider gap, subject to obstruction and collision geometry. Developer accepted the resulting skewer feel.
- Fixed thrust-release movement lock via completion handling and timeout fallback.
- Historical pending tasks were subsequently completed: normal thrust/skewer videos are published in the README, precision enemy interactions and stance deflection were implemented, and the latest scripts/scenes were backed up. See the current milestone above.

## New milestone: Thrust Moveset (11 December 2026)

**[Full mechanics and design report — Thrust Moveset](THRUST_MOVESET_MILESTONE.md)**. Player-side hold/release input, all four directional animations, strafing with locked aim, and normal-versus-precision release were locally tested and accepted. **0.20 s** hold to enter preparation; **0.80–0.95 s** precision release window; **8 FPS** four-frame release; precision lunge defaults **300 px/s for 0.15 s** (~45 px). Normal thrust is stationary. At this historical milestone, enemy damage/stagger, sword embedding, enemy drive/knockback, audiovisual timing cues and dedicated strafe animations were deferred; see the latest milestone above for subsequent progress. Two playable demonstrations are published in the [README](../README.md): **[Normal Thrust](https://github.com/user-attachments/assets/82fc1d87-d0fc-45c8-91ec-24c7f986a171)** (9.37 s) and **[Precision Thrust](https://github.com/user-attachments/assets/fad68f8a-a9b5-4c0c-9b90-805c2e3451df)** (18.20 s). These demonstrate player-side mechanics only; enemy interactions remain deferred.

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

24 December: all four dodge demonstration links are published in README; see [Video Evidence Index](VIDEO_EVIDENCE_INDEX.md). Actual video contents and durations remain unreviewed.

Confirmed recorded: `Romulus_SwordCollision_After.mp4`; other locally reported recordings include guard, pursuit and directional knockback demonstrations. Verify filenames and curate links before publication. `Romulus_TrainingDummy_Complete.mp4` was suggested but **not yet confirmed recorded**.

## Next development phase

**Current next phase:** Combined moveset refinement and selective free-form combat transitions (including dodge continuity), then a basic three-hit string with independently useful moves, stance-based combo priming, sound/impact VFX, and mixed dummy AI. Record the integrated encounter and back up actual project files before expanding enemy archetypes and levels. Core moveset including normal jump and heavy jump attack is locally accepted; chained backflips are not.

For detailed design history and acceptance context, read `TRAINING_DUMMY_MILESTONE.md` alongside this Bible.

## Next-session combat design — Enemy Behaviour Part 2 (planned 11 December 2026)

**Historical design checkpoint:** Normal thrust was subsequently implemented and the finite duration decision superseded by unlimited embedding until extraction or enemy death. Precision and stance interactions were subsequently implemented; see the current milestone. Agreed after completing and recording the player-side thrust moveset and heavy strafing. Preserve existing slash, thrust release, combo, guard, and movement behaviour during development. Implement and test one behaviour at a time.

### 1. Normal thrust — skewer and manual dislodging

- A successful normal thrust against an **unblocked target** **skewers** the struck enemy. Romulus's sword becomes lodged, and **both Romulus and the enemy are briefly stuck** (initial target: approximately one second). This is a slow, committed attack intended to be **risky and generally not recommended against multiple enemies**.
- While the blade remains lodged, the enemy **continues losing health**. The skewer must also have a **finite duration**, not an unlimited damage/immobilisation loop; precise duration and timeout outcome will be tuned.
- Add a **small repeated animation of Romulus moving the sword back and forth** while skewering.
- **Press/move in the opposite direction to the sword's thrust** to dislodge and recover the blade. The exact recovery and damage ticks remain to be tuned.
- The skewering state happens **on valid enemy contact**, not on an ordinary missed normal thrust. **If the enemy blocks the normal thrust, the skewer fails and Romulus is staggered instead.**

### 2. Precision thrust — carry, knockback and line penetration

- On contact, the struck enemy **travels backward together with Romulus's forward precision lunge**.
- At the **end of the lunge animation**, the enemy receives **a small further knockback and additional damage**.
- **No skewer** and no lodged-blade recovery for precision thrust.
- Precision thrust is a **straight attack with a slightly wider contact corridor** than a narrowly pinpointed stab. It can **hit multiple enemies lined up along that forward corridor**; prevent accidental repeated hits on the same enemy in a single thrust. Width and target handling are for testing.

### 3. Thrust preparation stance — parry and counter-contact

- The **thrust preparation stance is also a defensive parry stance**.
- If an **enemy attacks Romulus while he is preparing**, the stance acts as a parry: **Romulus takes no damage**, is **pushed backward**, and **exits the stance**. This is an exit, not a maintained defensive hold.
- A **precision-timed contact against an enemy's lethal attack** triggers a special counter: **Romulus appears behind the enemy** and the enemy/mobs suffer **significant damage**. Timing, lethality condition, positioning safety, and affected targets require careful playtesting; do not treat this as implemented.
- If Romulus **touches an enemy that is not attacking during the preparation stance**, **both are pushed apart**, the enemy takes **some damage**, and **Romulus retains the stance**. **This is a commitment, not a free reset**: the player remains in the potentially dangerous stance and ultimately must choose a committed thrust (which risks a skewer and prolonged exposure) or, once implemented, a **limited dodge-cancel**.
- **Future feature only:** stance may be cancelled into a dodge **with limits**. Do **not** implement stance-cancel dodge in this milestone.

### Suggested implementation order and test cases

1. Implement normal-thrust contact and a single explicit **time-limited** skewer state; confirm both bodies lock, continuous/tick damage occurs only while lodged, opposite-direction input releases cleanly, multiple enemies remain a threat, and an enemy **block staggers Romulus instead of skewering**.
2. Implement precision carry → end-of-lunge knockback/damage; then expand to multiple enemies within a **slightly wide, straight forward hit corridor** without double-hitting a target.
3. Implement stance contact cases separately: enemy attacking → blocked damage, pushback and stance exit; idle enemy contact → mutual pushback, chip damage and stance maintained; special lethal precision-contact counter → behind-target reposition and substantial damage.
4. Regression-test original overhead/reverse chains, guard timing, normal and precision thrust release windows, sword-direction lock, and 45 px/s cardinal-only preparation movement.

**Open tuning questions:** How much skewer damage per second, **maximum skewer duration and what happens on timeout**, when the initial approximately one-second immobilization begins/ends, exact manual release rules, blocked-thrust stagger duration, precision-thrust width and additional damage, multiple-enemy hit limits, contact detection windows, precise parry/stance-exit recovery, exact lethal-counter timing and its validity conditions. Decide via prototype tests rather than silently inventing values.


## Precision thrust enemy interaction — 14–15 December 2026

See [Precision Thrust Milestone](PRECISION_THRUST_MILESTONE.md) for the accepted collision solution and tuning. Use 14 × 14 central square and 50% transverse overlap; central carry, fixed 45° diagonal deflection, preserve guard at contact, cancel attacking enemies, neutral stagger after knockback. Contact-triggered melee-only immunity; no immunity before contact. Current lunge 600 px/s × 0.25 s; temporary diagnostic release 0.30–2.00 s was superseded by the restored 0.80–0.95 s release window in the backed-up source. Current shared precision stagger 0.40 s. Multi-enemy spacing and collision forgiveness deferred. Prototype free-form transitions come after primary moveset completion; the 24–27 December roadmap includes a basic prototype stance combo priming implementation after refinement and the three-hit string.


## Documentation boundary — agreed 15 December 2026

Keep the README as the player moveset showcase through completion of Romulus's moveset. After that milestone, document enemy design and level design in separate dedicated Markdown reports, with separate technical mechanics implementation reports for each. Record design intent, implementation, rejected approaches, testing and video evidence in the relevant module. The README should link to these modules rather than absorb their full development logs. Preserve existing reports and video links; the Development Bible remains the cross-module reference. Boss documentation may form its own module when that phase begins. Do not create empty reports or restructure existing files before the moveset is complete.


## Next session — Thrust preparation defensive mechanics (agreed 15 December 2026)

Historical design checkpoint, now superseded by the 15–16 December authoritative stance milestone above. The enemy-pushback deflection proposal below was rejected: the accepted implementation recoils Romulus, not the enemy. Preserve this section only as design history.

1. **Defensive deflection:** If an enemy attack connects while Romulus is in thrust preparation, deflect the attack, negate its damage, push the enemy backward and exit preparation. Earlier proposals for player pushback are not part of the newly confirmed requirement; decide separately if needed.
2. **Normal contact:** Contact with a non-attacking enemy pushes that enemy backward and deals damage while Romulus retains preparation. The player remains committed to thrust release (with possible normal-thrust skewer) or a future dodge-out cancellation. Do not introduce free stance cancellation. Dodge implementation is a later task.
3. **Precision counter:** Release Square during the enemy's attack counter window to counter and reposition behind that enemy. This is based on enemy attack timing, not solely the ordinary 0.80–0.95 s charge window. Counter should take precedence over ordinary stance deflection when its conditions are met. The latest design does not specify a lethal-only restriction; do not impose one without designer confirmation.

Suggested order: defensive deflection, normal contact, precision counter. Open tuning: counter window, damage, pushback, contact cooldown/repeated contacts, safe behind-target placement and exact counter animation/recovery. Preserve accepted thrust, skewer, slash and precision reactions. Final local scripts and scenes were backed up and verified after the precision milestone; release timing restored to 0.80–0.95 s and stagger set to 0.40 s. No new stance mechanics were implemented at that historical checkpoint; the following 15–16 December session implemented them.
