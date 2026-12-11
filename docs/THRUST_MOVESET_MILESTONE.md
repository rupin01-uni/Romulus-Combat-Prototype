# Romulus — Thrust Moveset Milestone

**Development date:** 11 December 2026  
**Engine:** Godot 4 · **Script:** `player.gd` · **Scene:** `Player.tscn` / `Combat_room.tscn`  
**Status:** Player-side thrust input, four-direction animations, locked-direction strafing, and precision lunge **tested and accepted in the local project**. Enemy interaction is **designed but not implemented**.  
**Video evidence:** Both demonstrations were supplied, reviewed, and published as playable GitHub README videos on 11 December 2026.

> **Portfolio navigation:** [Repository overview](../README.md) · [Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md) · [Video index](VIDEO_EVIDENCE_INDEX.md)

## 1. The design problem — why add a thrust?

The initial Romulus moveset already had a timing-sensitive two-strike chain: an overhead slash followed by a reverse slash. Those swings cover a broad area and are built around precisely timed follow-up inputs. A thrust should be a **different combat decision**, not just another slash animation or a simple damage upgrade.

The new move introduces **commitment, directional precision, and risk versus reward**:

- **Normal thrust:** A heavy, deliberate attack that will be strong on contact but leave Romulus vulnerable if the sword catches in the opponent.
- **Precision thrust:** A properly timed attack that converts preparation into forward momentum, eventually driving a contacted opponent backward and finishing with a knockback.
- **Common identity:** The same preparation and stabbing motion; the *timing of release* changes what the attack does.

The player's choice is therefore not merely *which button to press*, but **when to release a committed attack**. This creates a contrasting rhythm alongside the existing overhead/reverse chain.

## 2. Input decision — reuse Square, without sacrificing slash combos

We wanted one coherent attack button, rather than assigning thrust to an unrelated new button. Square already starts the normal sword attack, so the system distinguishes **tap** from **hold**.

| Player action | Result | Implementation status |
|---|---|---|
| Short Square tap (under `0.20 s`) | Start the normal overhead slash | **Tested** |
| Precisely timed Square press during an active chain | Continue overhead/reverse combo under existing rules | **Tested** |
| Hold Square for at least `0.20 s` outside a chain | Enter the thrust preparation pose | **Tested** |
| Move while holding | Strafe; keep the initially chosen sword direction | **Tested** |
| Release while preparing | Perform normal or precision thrust according to hold duration | **Tested** |

### Why the input needed careful implementation

The original code triggered an overhead slash immediately on Square's press. A hold-based thrust cannot be distinguished from a tap at that instant. To accommodate both, **a new, non-chain slash begins when a short tap is released**.

The established combo logic was deliberately protected:

- An input during an active slash is still handled by the existing attack-chain code.
- An input in the existing `0.15 s` chain continuation window prioritizes the slash chain.
- The new tap/hold detector is used for a fresh attack, not to insert a thrust into an active chain.
- The original slash-start logic was extracted into `start_normal_slash()` so changes to input handling would not require rewriting the working combo state.

**Reason for this architecture:** We could introduce a second use of Square without replacing the already-tested overhead/reverse damage, hit frames, guard-pressure rules, or combo timing. It also lets future moves share the input-selection layer more cleanly.

## 3. Preparation — a deliberately heavy attack

When Square has been held for `0.20 s`, Romulus draws into a held thrust stance. His **thrust direction is captured at the start**, not continuously updated from movement.

That allows the player to reposition while aiming the sword: for example, prepare facing left and move upward without turning the blade. For now, the character slides while strafing because the direction-locked *movement logic* works but dedicated strafing footwork animations do not yet exist.

- Animations: `thrust_prepare_up/down/left/right`
- Each preparation animation currently uses **one held sprite frame**; **5 FPS** is the asset setting, not the preparation duration.
- Looping is off.
- Facing is locked by `thrust_direction` until the attack releases.

**Design intent:** Preparation should communicate intention and weight. The player is visibly committing to an attack while retaining lateral repositioning.

## 4. Release timing — early, sweet spot, late

The first trial precision window (`0.35–0.50 s`) was judged too early for a heavy, deliberate thrust. We changed it so the player must **settle into the stance** before finding a brief, rewarding release opportunity.

| Total Square hold | Result | Why |
|---|---|---|
| Under `0.20 s` | Standard overhead slash | This is a tap, not a thrust |
| `0.20 s` to under `0.80 s` | Normal thrust | Released too early for precision |
| **`0.80–0.95 s`, inclusive** | **Precision thrust** | Short `0.15 s` timing sweet spot |
| Over `0.95 s` | Normal thrust | Held past the precision moment |

The precision version is **not a faster animation**. Both thrusts use the same four-frame release animation at **8 FPS** (approximately **0.50 s** total). Their difference is in **movement now** and **enemy interaction later**.

### Feedback problem deliberately identified

A hidden `0.80–0.95 s` success window is difficult to learn intuitively. The design calls for **readable power accumulation**, a **subtle shine or glint on the weapon**, and/or an **audio cue** to signal the sweet spot. These are planned feedback features, **not implemented** in this milestone. The timing values are playtest baselines and may be tuned once feedback exists.

## 5. Two outcomes — normal vs precision thrust

### A. Normal thrust: heavy impact with a cost

**Player-side behaviour already implemented:**
- Holding Square beyond the tap threshold, then releasing **outside** the precision window, plays `thrust_release_<direction>`.
- Romulus remains in position during the release.
- The four-frame thrust animation plays once at **8 FPS**, then returns to idle.

**Enemy-facing behaviour designed for Enemy Behaviour Part 2 (not yet implemented):**
- Heavy damage on a confirmed hit.
- Brief enemy stagger.
- Sword becomes **briefly embedded/skewered in the enemy**, requiring Romulus to pull it free.
- That contact creates **additional recovery** for Romulus, making a normal thrust strong but punishable.

**Important condition:** The extra *sword-stuck* recovery should happen **only on confirmed enemy contact**, not on a miss. The enemy hitbox, contact confirmation, damage and sword-extraction state have not yet been built.

### B. Precision thrust: short forward-driving attack

**Player-side behaviour already implemented:**
- Releasing Square between **`0.80` and `0.95 s`** sets the precision state.
- The **same 8 FPS release animation** plays.
- Romulus performs a short forward lunge **along his locked thrust direction**.
- Prototype lunge values: **`300 px/s` for `0.15 s` = approximately `45 px`** in unobstructed movement.
- Movement uses `move_and_slide()`, so world collision still applies.
- Lunge is direction-aware for up, down, left and right.

**Enemy-facing behaviour designed for Enemy Behaviour Part 2 (not yet implemented):**
- When the blade connects, the enemy is **driven backward together with Romulus** during the lunge.
- At the end of the driving motion, the enemy is **knocked farther backward**.
- Damage and enemy reactions will be determined during contact-system implementation.
- Unlike normal thrust's sword-embedding punishment, a properly executed precision hit is intended to have a **shorter recovery**; exact recovery timing remains to be tuned.

**Design distinction:** Precision release is **not simply more damage**. It creates forward momentum and positional control.

## 6. Four-direction animation setup

All animations come from `thrust_oversize.png`, using an **8-column × 4-row sheet** with **192 × 192 px cells**. Rows are counted from the top; columns from the left.

| Facing | Sheet row | Prepare pose | Release frames | FPS (prepare/release) |
|---|---:|---|---|---|
| Up | 1 | Column 4 | Columns 5–8 | 5 / 8 |
| Left | 2 | Column 4 | Columns 5–8 | 5 / 8 |
| Down | 3 | Column 4 | Columns 5–8 | 5 / 8 |
| Right | 4 | Column 4 | Columns 5–8 | 5 / 8 |

All preparation and release animations have **Loop OFF**.

Animation naming follows `thrust_prepare_<direction>` and `thrust_release_<direction>`, so one set of code handles all four directions. This also avoids four separate hardcoded attack functions.

## 7. Implementation notes — how the prototype was built

The implementation was introduced in small, validated stages rather than replacing the combat controller wholesale:

1. **Extracted** existing new-slash logic into `start_normal_slash()`; verified original overhead and reverse slash still worked.
2. Added **tap/hold state** (`thrust_input_pending`, `thrust_hold_timer`, `thrust_hold_threshold`) without changing mid-combo input handling.
3. Added `start_thrust_prepare()` and the held preparation pose; preserved movement during the hold.
4. Connected **release Square → `thrust_release_<direction>`**; prevented walk/idle animations from interrupting the release.
5. Updated `_on_animation_finished()` to return from a thrust to idle.
6. Added the `0.80–0.95 s` **precision test** and **short lunge timer**.
7. Expanded the successful right-facing prototype to **left, up and down** using `thrust_direction` and `get_thrust_direction_vector()`.
8. Preserved the existing slash hitbox, damage, block, hitstop and combo-pressure code for a later dedicated enemy-interaction pass.

**Key state and parameters (local prototype):**

| Name | Purpose / tested setting |
|---|---|
| `thrust_hold_threshold` | `0.20 s` distinguishes a fresh attack hold from a quick tap |
| `thrust_hold_timer` | Measures total hold time until release |
| `thrust_input_pending` | Tracks a fresh press awaiting tap/hold resolution |
| `is_thrust_preparing` | Keeps preparation stance active during strafing |
| `is_thrust_releasing` | Allows release animation to finish without interruption |
| `thrust_direction` | Locked facing used for animation and movement |
| `precision_release_start/end` | `0.80 s` / `0.95 s` |
| `is_precision_thrust` | Whether release landed inside the timing window |
| `precision_thrust_speed` | `300 px/s` |
| `precision_thrust_duration` | `0.15 s` forward-drive period |
| `precision_thrust_timer` | Counts down active lunge movement |

> **Source caveat:** These details describe the locally tested project during this milestone. The repository's committed `player.gd` and scene files may be older. Do not replace the working local project with reconstructed code from this report.

## 8. Acceptance tests — reported by the developer

The following were **reported working during the local session** on 11 December 2026:

- Normal overhead and reverse slash chains continued to work after input refactoring.
- Hold-to-prepare and release-to-thrust worked for the initial right-facing version.
- Preparation allowed strafing, though character art currently slides without dedicated footstep animation.
- Precision timing successfully selected the forward lunge; normal thrust stayed stationary.
- All four directional animations and the corresponding thrust/lunge directions were incorporated and the **four-direction thrust system was accepted as mechanically sound**.

These are **developer playtest confirmations**, not claims of automated tests or verified repository builds.

## 9. Deferred work / next phase

**Moveset feedback and presentation**
- Dedicated **direction-locked strafe** animations.
- Visible **power accumulation** while holding Square.
- Sword **shine/glint** and/or **sound cue** for the precision timing window.
- Tune the release window and lunge distance from player feel.

**Enemy Behaviour Part 2**
- Create narrow forward-thrust contact profile; choose impact frame(s).
- Apply distinct normal/precision thrust damage on **confirmed** contact.
- Normal thrust: brief stagger, blade embedding/extraction and contact-dependent extra recovery.
- Precision thrust: enemy carried backward during Romulus's drive; final enemy knockback.
- Resolve guard/block interactions, missed attacks, wall contact and recovery balancing.

**Not included in this milestone:** thrust contact damage, thrust-specific hitbox, enemy displacement, final enemy knockback, sword-extraction animation/state, power shine or sound cue.

## 10. Video demonstrations — published and playable

Both recordings were provided on **11 December 2026** and inspected from the uploaded MP4 files. They show gameplay in a Godot debug window, without completed thrust-specific enemy damage or displacement.

| Video | Duration | File size | Visible content | GitHub video link |
|---|---:|---:|---|---|
| [Normal Thrust.mp4](https://github.com/user-attachments/assets/82fc1d87-d0fc-45c8-91ec-24c7f986a171) | **9.37 s** | **3.77 MiB** | Romulus executing the thrust moveset in the prototype combat room; player positioning and direction changes are visible. | **Published** |
| [Precision Thrust.mp4](https://github.com/user-attachments/assets/fad68f8a-a9b5-4c0c-9b90-805c2e3451df) | **18.20 s** | **7.78 MiB** | Romulus demonstrating the precision-thrust prototype with direction changes and forward movement. | **Published** |

**Evidence limits:** These gameplay recordings support the presence of the player-side animations and movement behaviour. The exact **0.80–0.95 s** input window is recorded as a code/design parameter, not something directly proven by frames of gameplay alone. Neither clip is evidence of future enemy stagger, sword embedding, synchronized enemy drive or final knockback.

**Playback:** Both clips are embedded under their proper headings in the [README's Thrust Attack demonstration section](../README.md). The URLs above open the original GitHub-hosted video assets. See the [Video Evidence Index](VIDEO_EVIDENCE_INDEX.md) for the complete milestone recordings.

---

**Milestone outcome:** Romulus now has a distinct, timing-driven thrust moveset layered on top of his previously working two-strike slash chain. The **player-side mechanic is complete for this stage**; enemy consequences and feedback polish are the next development work.

## 11. Thrust-stance strafing polish — 11 December 2026

### Why we changed it

The first hold-to-prepare implementation allowed unrestricted movement while the sword direction remained locked. Mechanically, it worked, but the character **slid** in a static pose, making a committed heavy-sword stance look too light and unnatural. The goal was to communicate deliberate footwork **without investing in a new sprite animation sheet** or changing the working thrust and overhead/reverse input systems.

### Implemented and accepted movement rules

| Parameter | Before | Accepted AFTER |
|---|---|---|
| Movement during preparation | Normal movement speed (200 px/s) | **45 px/s** |
| Diagonal movement | Allowed | **Disabled**: use the dominant X or Y input axis |
| Sword facing | Locked to initial thrust direction | **Unchanged; still locked** |
| Visual movement | Static sprite sliding | **Vertical stepping bob**, `3 px` amplitude and `4.5` step rhythm |
| Normal movement | 200 px/s | **Unchanged** |
| Thrust release | Regular / precision based on hold timing | **Unchanged** |

**Mechanism:** While `is_thrust_preparing`, select only the strongest directional input component, limit movement to `45 px/s`, and gently offset the AnimatedSprite2D vertically using `-abs(sin(thrust_step_time)) * thrust_step_height`. The movement is on the actual character body via `move_and_slide()`; the bob affects **only the sprite**, not collision. The sprite eases back toward its normal Y position when not actively stepping.

### Tuning and rejected alternative

We tried 90 px/s, then 65 px/s, then accepted **45 px/s**. The stepping rate was adjusted from **7.0** to **4.5** to make the motion more deliberate. The bob remained **3 px**. These values were chosen through live developer playtesting rather than formula-only tuning.

We also experimented with a child `LegsSprite` AnimatedSprite2D, using cropped strips from `walk.png` over the existing thrust pose. The strips included unwanted fist/sword pixels and overlapped the existing sprite. **The overlay experiment was rejected and the node removed**, preserving the accepted simple bob implementation. Dedicated legs/upper-body art is deferred polish, not required for the current moveset milestone.

### Before-and-after evidence

| Recording | Duration | Purpose | GitHub media status |
|---|---:|---|---|
| [Romulus_ThrustStrafing_BEFORE.mp4](https://github.com/user-attachments/assets/7044bb93-d165-40eb-bbff-f861ad6e5a3f) | **14.3 s** | Original faster, diagonal-capable sliding in thrust stance | **Published in README** |
| [Romulus_ThrustStrafing_AFTER (compressed).mp4](https://github.com/user-attachments/assets/bddbe4e7-873f-4c2c-96fa-39a28e86a2fd) | **30.1 s** | Accepted constrained heavy strafing and stepping bob | **Published in README** |

Both videos are **embedded and playable in the [README's Thrust-Strafing BEFORE / AFTER section](../README.md)**. The AFTER clip was compressed for GitHub publication; the originally supplied higher-bitrate footage remains the development source. Their asset URLs are listed above and in the [Video Evidence Index](VIDEO_EVIDENCE_INDEX.md).

**Code status:** The user-supplied final `player.gd` with these settings was committed to the repository on 11 December 2026. The extra experimental `LegsSprite` is not part of the accepted setup. For a full playable project snapshot, verify and commit current `Player.tscn`, `Combat_room.tscn` and licensed game assets separately.
