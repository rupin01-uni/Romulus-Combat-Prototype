# Free Form Logic — Session 1

**Date:** 27 December 2026 (Sydney time)  
**Status:** Creator accepted in local playtesting; final actual source synchronized; seven gameplay attachment URLs published.  
**Baseline:** [Core Moveset V1.0](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/caaa6b08bc160fc563bd18564eaa036c77df549b).

## Design goals

Connect the existing moveset rather than add a new attack. Reward intentional decisions and readable hit-confirmed branches while retaining the original chain rhythm and vulnerability on blocked strikes. A buffer records intent; it does not automatically cancel recovery or grant invulnerability.

## Accepted transitions

| Source | Input / condition | Outcome |
|---|---|---|
| Standalone single overhead slash, confirmed hit | New Square hold; buffer can begin around halfway; deliberate hold of at least 0.20 s; eligible exit near the end of the animation | Thrust preparation; normal release can skewer a valid enemy; precision release can lunge |
| Standalone single slash | Precisely timed Square tap at the original continuation window | Original chain continuation, not another standalone slash |
| Confirmed chained reverse slash | Hold the Square press that initiated the reverse (second input); deliberate hold confirmed near slash exit | Thrust preparation, then normal or precision release |
| Chained reverse slash | Tap and release the initiating Square; timed later taps | Preserve original chain loop; a third-input hold is not the reverse-to-thrust shortcut |
| Confirmed eligible slash (overhead or reverse) | Circle tap at the late/eligible window | Quickstep, no i-frames |
| Eligible slash | Earlier Circle hold, from frame 2 in the reviewed implementation; correctly timed release near exit | Dive roll, skipping preparation when permitted; otherwise enter existing ready/hold flow |
| Blocked standalone slash | Circle tap or hold buffered at any point of blocked reaction | Execute eligible quickstep or dive roll only when recovery ends |
| Blocked standalone slash | Square, normal movement or jump during recovery | No action cancel; only existing physical recoil moves the body during the locked pose |
| Blocked or missed slash | Attempt offensive hit-confirmed branch | No successful-hit thrust transition |

Do not treat the blocked standalone slash rule as a universal stagger rule or extend it to blocked reverse attacks without a design decision. Original guarded-chain behaviours and enemy guard opportunities remain intact. Roll immunity belongs to the existing initial roll frames only; preparation and quickstep remain vulnerable.

## Precision release tuning

| Entry to thrust preparation | Start | End | Width |
|---|---:|---:|---:|
| Neutral (unchanged) | 0.80 s | 0.95 s | 0.15 s |
| Both accepted slash transitions (final tuning) | 0.75 s | 1.05 s | 0.30 s |
| Earlier slash experiment (superseded) | 0.55 s | 1.20 s | 0.65 s |

The contextual charge window applies once, only to preparation reached from a successful slash. The context is consumed when evaluating release so a later neutral thrust cannot inherit the wider timing. These settings were verified in the latest uploaded scripts; the component is instantiated in code.

## Architecture and data cleaning

The original player script had reached 2,404 lines. Extracting shared input buffering and transition decisions reduces duplication and separates combat rules from the character's physical implementation.

- Runtime component: `res://Scripts/Combat/combat_logic.gd`, class `CombatLogic`. A distinct instance per combatant; no global mutable combat state.
- Shared rule layer: abstract attack/dodge intent, timestamps/hold duration, release tracking, confirmed-hit state, eligibility and transition decision, blocked-slash recovery, contextual precision timing. Group under **FREE-FORM TRANSITIONS** and a subordinate blocked-slash recovery section.
- Player adapter: controller polling, sprite frames/direction, actual movement, hitbox/damage callbacks, animation changes, execution of returned decisions, and existing attacks/dodges. Minimal connections remain in the player; moving every action into combat logic would couple it to Romulus.
- Future enemy AI supplies its own attack/dodge intent and combat context; it does not read the player's controller. Enemies are not yet wired to this component.
- Consolidated the scattered experimental buffer state and stale recovery restrictions; removed obsolete recoil-lock/buffer-fraction/quickstep-window declarations in an intermediate reviewed refactor. Keep existing core recovery and original chain timing, rather than deleting intentional commitment.
- Corrected reverse context propagation to the slash evaluator rather than passing it to the unrelated buffer resolver. Preserved existing guard-pressure priority before free-form dispatch.
- Use dedicated `slash_blocked_up/down/left/right` poses (single frames) rather than reusing `deflect_*` animation names: stance deflections and blocked attacks are different states.
- Blocked recovery reviewed settings: 0.45 s total, 0.45 s buffered roll-release tolerance and 0.15 s hold threshold. The ordinary buffered roll has its own release tolerance (0.10 s in the reviewed component). Final uploaded source/Inspector remains authoritative.

## Validation and scope

- Creator confirmed regular chain loop, first slash transitions, blocked-slash defensive buffer, reverse hold transition and tightened precision timing during local iterative testing.
- Intermediate component/script versions were checked with Godot 4.8 synthetic fixtures; these tests do not validate the final manually edited scripts, real sprite assets or every in-game interaction.
- [27 December free-form Session 1 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/d0db3e273675c8105790f224b218d2ca6a2ab6e3). All three newly uploaded files match their committed Git blob hashes; existing project settings and training-dummy source also match the previously supplied files. Godot 4.8 headless syntax checks passed for the player, combat component and dummy; 33/33 targeted component checks passed for confirmed-hit transitions, reverse initiating hold and tap, chain preservation, precision timing and context consumption, separate instances, and blocked-slash dodge buffering. The four new blocked-slash animation poses are single-frame, non-looping at 5 FPS. The creator tested the actual game locally; the licensed sprite art and full playable scene were not independently run. All seven gameplay video attachment URLs are present under their corresponding headings in the Free Form Combat README. Link placement verified; video playback and contents were not independently reviewed.
- Prior third-input version is superseded. The actual current player contains 2,348 lines and the component contains 371 (combined 2,719); compared with the initial 2,404-line player, responsibilities are redistributed, not an aggregate reduction. Historical comments about third-input buffering and movement during recovery remain in the exact backup; the actual control flow follows the current rules.
- [Video evidence](README.md#gameplay-videos--session-1). Seven matching attachment URLs verified in the README.

## Source checkpoint

The Game Logic / Combat hierarchy organizes technical rules and gameplay evidence; each subsystem has one showcase README. The actual running Godot source remains authoritative.

- [combat_logic.gd](Code/combat_logic.gd) — exact 371-line shared component, reference copy. Its adjacent `.gdignore` prevents the engine from importing a second globally named CombatLogic class.
- [Canonical runtime component](../../../Scripts/Combat/combat_logic.gd) — use `res://Scripts/Combat/combat_logic.gd`.
- [player.gd](../../../player.gd) — 2,348 lines; player adapter and character action execution.
- [Player.tscn](../../../Player.tscn) — four blocked-slash poses.
- [27 December creator-tested source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/d0db3e273675c8105790f224b218d2ca6a2ab6e3) — exact source preserved byte for byte.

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


[Generated player reference](Code/player_2026-12-30.gd) (2,847 lines; documentation-only; folder already contains `.gdignore`). The canonical runtime player and scene now match the creator-exported files at the [30 December Session 2 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/ce31b17ef9ebc6c7019b55fff081da53212e0c6c). The shared combat component and dummy remain unchanged.

## Next scope

Design normal thrust and skewer transitions individually, decide what can chain and which states must persist. Do not implement universal resets or combo priming before the basic three-hit combo milestone.
