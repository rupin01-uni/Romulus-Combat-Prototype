# Romulus — Precision Counter and Dodge Implementation Plan

**Updated:** 24 December 2026 (Australia/Sydney)  
**Counter status:** Implemented and designer-accepted on 21 December; targeted simulator tests passed. Final developer-supplied scripts/scenes backed up unchanged; both demonstration links published in README.  
**Dodge/jump status:** Core neutral-only quickstep, stationary preparation, dive roll and initial i-frames implemented and creator-accepted on 24 December; jump and selective continuity/cancels remain planned. [Dodge technical milestone](DODGE_SYSTEM_MILESTONE.md).
**Source:** [24 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/4b212f870c4fd434bf06bad531d9b4dbb8648f06); all five actual uploaded files synchronized unchanged and four dodge demonstration links published in README.
**Authoritative counter reference:** [Normal & Precision Counter Milestone](COUNTER_SYSTEM_MILESTONE.md).

## 1. Counter design — current (supersedes 16 December plan)

- Hold Square to enter thrust preparation; a successful first/second incoming deflection arms a one-target follow-up opportunity. Release immediately (0.08 s) for perfect, later while the held deflection pose remains for normal. Moving after 0.10 s cancels the normal opportunity; visible pose lasts 0.30 s. No opportunity after Deflect 3/disorientation.
- One grounded 0.08 s directional slide through the attacker with existing two-frame thrust poses; 35 px exit gap; no teleport, overhead slash, secondary AoE or automatic kills.
- Normal: 10 centre-crossing damage + 20 ending damage; 0.15 s target stun, no pushback, no player invulnerability or global freeze.
- Perfect: 10 slide + 40 finishing damage (four ticks over one second), target vibration, enemy-owned world pause, 0.60 s heavy stagger after freeze, full counter i-frames, no displacement.
- Counter consumes Square release, resets deflection endurance and restores collisions. Outside the valid pose, do not accidentally trigger a thrust. Preserve ordinary stance/thrust/skewer rules.
- Reaction policy belongs to enemy; bosses/larger enemies need not freeze, shake or stagger identically. Multi-enemy/edge-case regression remains open.

## 2. Core dodge and spacing moves — implemented 24 December

| Move | Input / eligibility | Commitment and protection |
|---|---|---|
| Quickstep | Tap Circle from neutral, stick specifies travel; no input retreats | 55 px / 0.22 s, 4 px visual hop, 0.08 s recovery, opposite facing, no i-frames |
| Dodge preparation | Hold Circle past 0.20 s from neutral | Stationary, vulnerable, one brief shake, no attack/block/deflect; current facing selectable |
| Dive roll | Release Circle once prepared | 160 px / 0.24 s, only initial 0.10 s i-frames, 0.25 s vulnerable kneeling recovery |
| Jump / jump attack | X | Reserved; not implemented |

X-based quickstep and up-to-two backflips were earlier proposals, superseded by shared Circle neutral-only dodge. No further hold duration or release precision requirement once ready. Fixed prep facing with release-direction selection remains future. H heavy AoE test implemented and confirmed locally; 320 px radius, green .60 s, orange .20 s, instant 25 damage. See [milestone](DODGE_SYSTEM_MILESTONE.md) for values and evidence boundaries. 

### Defensive continuity — preserve the prior agreed rules

| Sequence | Intended next defensive reaction |
|---|---|
| Neutral → ordinary quickstep/roll → stance | Deflection 1 |
| Deflection 1 → timely direct re-entry | Deflection 2 |
| Deflection 1 → qualifying defensive cancel dodge → timely fresh stance | Deflection 2 |
| Deflection 2 → timely re-entry or qualifying defensive dodge cancel → stance | Third deflection/disorientation |
| No timely continuation | Next Deflection 1 |
| Disorientation → dedicated recovery dodge (after intended stun) | Neutral and endurance reset |
| Disorientation → positive incoming damage | Current damage-based recovery remains until explicitly changed |

A dodge preserves the sequence only when initiated as an eligible continuation/cancel of a real deflection; do not award a deflection for dodging. Counter success resets endurance. Preserve the existing 0.80 s release-based re-entry mechanic until cancellation is designed and tested. A dedicated disorientation recovery dodge is still needed; the 1.20 s timer alone does not unlock. Exact qualifying dodge eligibility, how the visual pose and movement cancel interact, and post-dodge re-entry timing remain open. Backward dodge cancel from blocked thrust and limited dodge-out of thrust preparation remain planned, not implemented.

## 3. Jump and final moveset polish

After the dodge subsystem, add a simple jump and heavy jump attack designed to break enemy guards. Decide input, arc, collision/hitbox, landing, damage, guard-break rules and interaction with airborne/grounded enemies during implementation. Do not mark them implemented early. Test slash → thrust/stance, skewer → reverse escape and later dodge, precision release → eligible dodge, counter → neutral follow-up. After jump and core combat polish, implement a basic three-hit string with independently useful attacks and a small prototype version of stance-based combo priming; full-game expanded priming remains separate. Add sound and impact VFX.

## 4. Mixed training AI and portfolio closeout

Keep F static/AI toggle, B/C diagnostic states and new H heavy AoE test. Add a distinct mixed mode that combines normal strikes, orange three-hit combos, blue-windup attacks, green-heavy AoE and reactive guarding; do not simply toggle conflicting booleans simultaneously. Decide selection logic, cooldowns, telegraphs, attacks/guard arbitration and no unfair attack through counter hitstop. Run full moveset regression, record the accepted complete moveset and encounter (dummy as first integrated combat opponent, not a finished Level 1 boss), preserve the originals, upload actual current scripts/scenes and clips to GitHub, and update the milestone/evidence indexes.

## 5. Acceptance checklist

- Normal and perfect counters remain distinct; early/late/re-entry/movement and zero HP regression; no accidental skewer/thrust release. Check all four directions, blocked destination, player damage during a normal counter, other enemies paused only for perfect, scene/target removal.
- Core quickstep no immunity; 55 px travel and brief recovery; ordinary dodge does not continue endurance. Chained backflips superseded, not implemented.
- Dive stance vulnerable and stationary; release commits, early i-frames only, kneeling recovery vulnerable then neutral. Creator accepted core and H test; full regression remains pending.
- Eligible dodge following Deflect 1/2 continues correct sequence; disorientation recovery dodge resets endurance; damaging recovery still works.
- Jump attack breaks guard as designed and preserves ordinary damage/guard rules.
- All slash, reverse, thrust, skewer, precision thrust, counters and contact reactions continue to work.
- Mixed training AI uses modes fairly without duplicate hits or stale attack timers.

Once the primary moveset and integrated encounter are accepted, start enemy archetypes and Level 1 environment/boss development. The full game is not complete; this is foundational combat work.

## Historical design archive — 16 December 2026 (superseded)

The original document below is retained for design history. Its flash-step/AoE counter and undecided dodge rules are superseded by the 21 December counter and 24 December dodge milestones. Do not implement rejected counter proposals.

### Original 16 December plan

**Design checkpoint:** 16 December 2026 (Sydney time)  
**Status:** Planned; neither precision counter nor dodge mechanics are implemented in the backed-up stance milestone.  
**Baseline:** [Stance Interaction & Defensive System Milestone](STANCE_INTERACTION_DEFENSIVE_SYSTEM_MILESTONE.md).

### 1. Precision counter — Flash Step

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

### 2. Dodge moveset — two distinct evasions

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

### 3. Regression and acceptance checklist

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
