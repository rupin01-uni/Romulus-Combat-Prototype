# Romulus — Precision Counter and Dodge Implementation Plan

**Design checkpoint:** 16 December 2026 (Sydney time)  
**Status:** Planned; neither precision counter nor dodge mechanics are implemented in the backed-up stance milestone.  
**Baseline:** [Stance Interaction & Defensive System Milestone](STANCE_INTERACTION_DEFENSIVE_SYSTEM_MILESTONE.md).

## 1. Precision counter — Flash Step

### Agreed behaviour

- Begin from the existing thrust preparation stance (hold Square).
- Release Square precisely during incoming enemy attack contact. Counter timing is relative to the enemy's strike, independent of the ordinary 0.80–0.95 s precision-thrust charge window.
- A valid precision counter takes precedence over ordinary defensive deflection and normal/precision thrust release.
- Romulus performs a rapid flash step through the attacker, repositions behind the attacker, and uses the overhead slash animation.
- A small circular area around the counter impact instantly kills affected nearby enemies, including guarding enemies.
- Romulus is invulnerable from counter initiation until the counter completes and neutral control is restored.
- Do not impose a lethal-incoming-attack-only condition: that was an earlier proposal, not the latest accepted rule.

### Proposed implementation sequence

1. Preserve the current verified source snapshot. Add a dedicated counter state and a single-consumption incoming strike identifier (enemy identity, attack sequence and strike index), separate from ordinary thrust and deflection states.
2. Implement a bounded release-timing arbitration. The existing enemy resolver can resolve its in-range contact immediately, while player input is sampled in physics processing. A counter implementation must explicitly handle input/strike ordering, rather than simply checking `is_striking` on a later frame. Test a small release timestamp/buffer against a pending strike or a coordinated resolver; exact tolerance and whether early/late releases qualify remain open.
3. On acceptance, atomically consume the incoming strike and pending thrust release, prevent duplicate damage or deflection, exit preparation, disable ordinary sword damage and establish counter invulnerability.
4. Resolve a collision-aware destination behind the attacker, based on relative position. Define safe fallback placement if the destination is obstructed by a wall, another enemy or invalid geometry; do not assume ordinary body collision can be ignored outside this move.
5. Perform the rapid crossing movement and directional overhead visual. Prototype with existing art before adding dedicated presentation.
6. At the chosen impact phase, query a circular area and deduplicate targets. Implement a clearly defined lethal counter reaction that bypasses ordinary guard, rather than sending an arbitrary large number through a guard-aware damage function. Cancel affected attack sequences and avoid stale references to dead/removed targets. Boss-specific exceptions are not decided.
7. End counter exactly once, restore collisions, animation, input and movement, and remove invulnerability only when neutral control is restored. Ensure interruption/scene cleanup cannot strand the player in the special state.
8. Record a successful counter, an ordinary deflection, early/late release outcomes and a guarded secondary target. Document the final accepted implementation only after testing.

### Open tuning

Exact release tolerance, strike arbitration, flash-step speed/duration, destination offset, AoE centre/radius, attack animation timing, wall fallback, death/cleanup path and boss applicability. Whether the counter clears or retains existing defensive endurance is undecided. Do not silently invent permanent values. Ordinary missed counter releases should follow the established thrust rules unless a different outcome is accepted in playtesting.

## 2. Dodge moveset — two distinct evasions

**Quickstep:** short, rapid repositioning with minimal recovery.  
**Roll or dive:** longer-distance evasion with greater commitment.

Inputs, directional rules, displacement, duration, collision behaviour, invulnerability (if any), stamina/cost and exact animation recovery are undecided. Do not add universal dodge immunity or stamina merely by convention.

### Defensive continuity — accepted design rules

| Sequence | Intended next defensive reaction |
|---|---|
| Neutral → ordinary quickstep/roll → stance | Deflection 1 |
| Deflection 1 → timely direct re-entry | Deflection 2 |
| Deflection 1 → qualifying quickstep/roll cancel → timely stance | Deflection 2 |
| Deflection 2 → timely direct re-entry or qualifying dodge cancel → stance | Third deflection, disorientation |
| Deflection → no continuation; endurance window expires | Deflection 1 |
| Disorientation → dedicated recovery dodge | Endurance reset; fresh Deflection 1 immediately available |
| Disorientation → damaging incoming attack | Current damage-based recovery; preserve unless explicitly revised |

Only a dodge initiated as a continuation/cancel of defensive deflection preserves the existing defensive sequence. A normal dodge is not a way to acquire or carry defensive exhaustion. A qualifying dodge should not force another deflection by itself: Romulus must still prepare a fresh stance and encounter an incoming strike. Exact eligibility and post-dodge re-entry windows, including how the current 0.80 s release timer interacts with longer evasions, remain open.

Disorientation starts a currently implemented 1.20 s countdown but remains locked until damage. The planned recovery dodge should become available after the intended stun period and restore control and endurance. Test and tune the precise eligibility time. Do not make the timer alone automatically restore neutral.

### Other future cancellation rules

- Blocked normal thrust or blocked sword contact should permit an appropriate backward evasive cancel when the dodge subsystem is ready, without confusing that recoil with successful defensive deflection.
- A limited dodge-out from thrust preparation is planned; no free universal stance cancellation.
- Selective freeform transitions and more detailed cancellation tuning belong to final primary moveset polish.
- Full-game stance combo priming is a separate design, not part of this prototype milestone.

## 3. Regression and acceptance checklist

| Test | Required result |
|---|---|
| Hold Square through incoming strike | Ordinary deflection, not precision counter |
| Fresh timed release against eligible strike | Exactly one counter; no simultaneous damage/deflection/thrust |
| Ordinary release outside counter conditions | Existing normal or precision thrust behaviour |
| Multiple attackers during counter | No player damage until control returns; deduplicated lethal effect in intended radius |
| Counter near wall | Safe placement and no permanent lock |
| Counter against guarding nearby enemy | Guard does not defeat the planned lethal counter |
| First/second deflection with timely re-entry | Progression preserved |
| Endurance timer expires | Next deflection is the first |
| Deflection-cancel dodge versus ordinary dodge | Only former preserves progression |
| Third consecutive deflection | Vulnerable disorientation |
| Recovery dodge after intended stun | Neutral immediately available; endurance reset |
| Damage during disorientation | Damage applied and reset as in current prototype |
| Existing slash, guard, skewer and precision thrust | No regression |

Implement precision counter first, then dodges one at a time. Use the C-key three-hit dummy mode for controlled timing tests and F for static diagnostics. Record only accepted final gameplay, document failed approaches with rationale, and back up actual playtested files before further changes.

[Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md) · [README](../README.md)
