# Romulus — Quickstep & Dive Roll Technical Milestone

**30 December follow-up:** This report preserves the original 24 December tuning and scope. The [Session 2 Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md#session-2--defensive-movement-refinement--stagger-escape-30-december-2026) supersedes the old prep-facing, threshold, travel and neutral-only dodge rules: immediate Circle movement lock, locked preparation facing, 450 px dive and initial-only i-frames, new vulnerable body roll and third-deflection body-roll escape. [Session 2 recording prompts](../Game%20Logic/Combat/Free%20Form%20Combat/README.md#gameplay-videos--session-2).

**Date:** 24 December 2026 (Australia/Sydney)  
**Status:** Core four-direction quickstep, stationary dodge preparation, dive roll and initial-only invulnerability accepted by the creator in local gameplay. H-key heavy attack test confirmed by the creator.  
**Scope:** 2D Godot 4 / GDScript prototype; not a completed game.

## 1. Design goal

Build two evasive actions with different purposes, rather than an invulnerable universal dodge. Quickstep creates space; dive roll commits to a longer escape and rewards precisely timing its initial invulnerability. Both start from neutral only. Circle is the shared dodge action and X is reserved for the next jump/jump-attack milestone. Earlier X-tap and chained backflip proposals are design history, not implemented mechanics.

## 2. Accepted controls and behaviour

| Action | Input | Result |
|---|---|---|
| Quickstep | Tap Circle, optionally hold a cardinal direction | Move in selected direction while facing opposite travel; no stick input means backward relative to facing. No i-frames. Hold the landing pose briefly before neutral. |
| Dodge preparation | Hold Circle past the tap/hold discriminator | Stationary, vulnerable ready pose; one brief visual vibration. No walking, attacks, block or deflect during preparation. Current implementation can change the selected facing without moving. |
| Dive roll | Release Circle once prepared | Travel in the selected cardinal direction; first 0.10 s only grants i-frames; grounded tumble and kneeling recovery; neutral after recovery. No extra charge or precision-release threshold. |
| Jump / jump attack | X | Reserved, not implemented. |

No dodge-based attack cancels or deflection continuity are included in this milestone. Preserve the accepted previous stance, thrust and counter interactions. The future refinement is to allow selecting the roll direction without visually changing the locked preparation facing; do not describe that as implemented. 

## 3. Quickstep implementation

- SpriteFrames: one frame from column 2 of the directional running sheet per travel direction; 13 columns × 4 rows, 64 × 64 px cells, zero separation/offset. Backstep animation names describe **travel**, not facing: `backstep_up` uses down-facing art, `backstep_down` up, `backstep_left` right, `backstep_right` left.
- `process_dodge_input` distinguishes tap/hold and retains a requested direction; `can_start_quickstep` permits neutral idle/walk only, rejects attack/recovery/counter/stance transitions.
- `start_quickstep` manually holds frame 0, sets state and direction. `update_quickstep` advances the body using collision-aware `move_and_collide` with remaining-time clamping, while sprite Y alone follows a small sinusoidal rise/fall. No transform-based teleport. `finish_quickstep` returns control, preserves opposite-facing orientation until new movement, and restores the sprite offset.
- No i-frames; neither normal attack nor heavy impact is blocked by the quickstep.

## 4. Dive roll implementation

Preparation uses column 4 of a 13 × 4, 64 × 64 sheet for each direction, a held single pose, and a one-shot visual-only readiness shake. `start_dodge_preparation`, `update_dodge_preparation`, `start_dodge_roll`, `update_dodge_roll`, `finish_dodge_roll` manage state. Release commits to the roll; missing sprite frames are diagnosed rather than trapping the player.

The roll art uses existing three poses per direction, not a newly drawn sprite sheet. Selected from the three occupied columns of a 13 × 4 sheet (the remaining cells are blank). The designer first refined the rightward roll, then extended to left, up and down.

| Frame (zero-based) | Choreography |
|---|---|
| 0 – launch | Extended horizontal dive for sides (±90°), little rise and fall. Vertical directions use upright facing pose. First half of travel. |
| 1 – tumble | Side rolls mirror direction and rotate from launch toward one full turn; up/down use the opposite-facing sprite upside down (180°). Lower the visible silhouette into the ground plane by 6 px to suggest contact. |
| 2 – landing | Upright kneeling pose, sunk 3 px relative to original foot plane. Stop moving, hold for 0.25 s, then restore neutral and visual transforms. |

**Key breakthrough:** Transparent padding in the 64 × 64 atlas cell means rotation around the texture centre does not rotate around Romulus's visible body. Naive sprite Y offsets and long arcs looked like floating somersaults or slow-motion suction. The designer recognised this mismatch. The final helper caches opaque-pixel row edges (`get_dodge_silhouette`), calculates the lowest rotated/scaled silhouette point (`dodge_pose_bottom`), and aligns each pose to the original preparation foot plane (`set_dodge_roll_pose`). The desired dip is applied after alignment; do not move the collision body vertically to fake visual height.

## 5. Reference tuning (delivered scripts; Inspector may override)

| Parameter | Value |
|---|---:|
| Tap/hold threshold | 0.20 s |
| Quickstep travel | 55 px |
| Quickstep travel time | 0.22 s |
| Quickstep hop | 4 px |
| Quickstep recovery | 0.08 s |
| Preparation shake | 0.08 s, ±2 px |
| Roll travel | 160 px |
| Roll travel time | 0.24 s |
| Initial roll i-frames | 0.10 s |
| Dive / launch fraction | 50% of travel |
| Dive lift | 4 px |
| Tumble sink / landing sink | 6 / 3 px |
| Kneeling recovery | 0.25 s |
| Heavy AoE radius | 320 px |
| Heavy damage | 25 HP |
| Green windup / orange warning | 0.60 / 0.20 s |
| Orange impact display / cooldown | 0.18 / 1.00 s |

Distances are unobstructed targets. Both use physical collisions; wall/enemy obstruction can shorten travel. I-frames are checked in `player.take_damage` only while roll elapsed is strictly below 0.10 s and before travel ends. No invulnerability during preparation, quickstep, later movement or landing. Protected perfect counter remains a separate existing rule; heavy damage also bypasses ordinary stance deflection and the melee-only precision-thrust immunity.

## 6. Heavy attack test (H)

H toggles an exclusive repeating test, starts at normal melee range, pauses movement for a green telegraph, displays a translucent orange circle, then resolves exactly one radial damage event; the brighter orange linger is visual only. The same radius is used for visual and distance check at normal node scale. Direct `player.take_damage(damage, "heavy")` means ordinary deflection never intercepts this attack. The 320 px radius exceeds the distance obtainable by a single ordinary 160 px roll starting within 65 px; this tests timing rather than simply outranging the area. Leaving the actual circle remains a valid general escape.

B blue counter test, C orange combo and F AI controls remain available. Switching test modes or interrupting the heavy attack clears its pending phases; the heavy test does not continuously damage during the warning. Attack phases use physics time, respecting the existing global pause. Combined AI remains future work.

## 7. Validation and evidence

- Creator expressly accepted quickstep feel, final roll animation and all directions, then confirmed that the initial-only i-frame test worked exactly as intended.
- Godot 4.8 targeted synthetic fixture checks on the delivered player script covered quickstep 55 px and vulnerability, four roll directions, preparation and late-roll vulnerability, early immunity, inversion/rotation, 160 px travel, kneeling/ground alignment and recovery. Synthetic fixtures are not the original art or Combat Room.
- Heavy-test headless harness: 11/11 checks passed — exclusive test mode; green phase; warning no damage; stance receives damage without deflection; one hit; circle phase clears; early i-frames avoid impact within radius; late roll takes damage; outside radius safe; H cancel and damage-interruption checks. Creator then tested the actual project.
- **Source checkpoint verified:** All five developer-uploaded files match the [24 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/4b212f870c4fd434bf06bad531d9b4dbb8648f06) byte for byte (`player.gd`, `training_dummy.gd`, `Player.tscn`, `Combat_room.tscn`, `project.godot`); the room was unchanged from the earlier checkpoint. Both actual scripts passed fresh Godot 4.8 headless syntax checks. The project maps dodge to joypad button 1 (Circle). In the saved player scene all four backsteps/preparations are single non-looping frames; right/up/down roll contain three frames, and left contains six with the intended first three left-facing frames used by code (extra three unused). All four counters retain two non-looping frames. No scene or code modifications were made to the uploaded versions. The scene retains dummy speed 110 px/s and recovery 2 s; no heavy overrides. Four video links are present in README; visual contents/durations not independently inspected. Original licensed sprite art remains excluded, so the complete actual Combat Room has not been independently executed.

## 8. Recording prompts and publication

- **Quickstep — Four-direction positioning — `Romulus_Quickstep_Four_Directions.mp4`**: Tap Circle with the stick in each cardinal direction, then without input. Show the short backward-facing hop, landing pose and return to movement. Quickstep does not grant invulnerability.
- **Dive Roll — Initial Animation (BEFORE) — `Romulus_Dive_Roll_Initial_Animation.mp4`**: Original early recording: show the floating/somersault-like roll before sprite silhouette alignment, longer dive and grounded tumble were refined. Historical comparison, not the final mechanic.
- **Dive Roll — Final Four-direction Movement (AFTER) — `Romulus_Dive_Roll_Four_Directions.mp4`**: Hold Circle until the readiness shake, remain stationary, then release in each direction. Show the horizontal dive, grounded tumble, kneeling recovery and neutral return. Up/down use the opposite-facing inverted middle pose.
- **Dive Roll — I-frame Timing vs Heavy AoE — `Romulus_Dive_Roll_IFrame_Heavy_AOE.mp4`**: Press H to activate the heavy test. Show the green telegraph and orange impact radius; time Circle release so Romulus remains inside the circle but avoids damage. Contrast with early/late release or preparation taking damage. Include HP/output if possible.
 
See [README video demonstrations](../README.md#dodge-system--quickstep-and-dive-roll-24-december-2026) and [video index](VIDEO_EVIDENCE_INDEX.md). Preserve the before clip separately: do not replace it with a recreation labelled original.

## 9. Next development

1. Implement simple jump and heavy guard-breaking jump attack on X.
2. Polish transitions: defensive dodge continuity (special next deflect animation), disorientation recovery and selective dodge-out/blocked recoil cancels; keep neutral-only rule until scoped changes have regression tests. Separate prep facing from roll-direction selection.
3. Implement a basic three-hit string and stance-based combo priming (prototype version); add sound/impact VFX.
4. Build mixed dummy AI, including normal, blue, orange and green/heavy behaviours; record integrated fight, back up the next local source/scenes, then begin enemy and level design.

[Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md) · [Problem Solving Log](ROMULUS_PROBLEM_SOLVING_LOG.md) · [Video Evidence Index](VIDEO_EVIDENCE_INDEX.md) · [Updated counter/dodge plan](PRECISION_COUNTER_AND_DODGE_PLAN.md)
