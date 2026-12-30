# Free Form Combat

## Session 1 — Single slash and chain reverse (27 December 2026)

Creator accepted the first chaining sequence in local Godot playtesting. Existing core moveset remains the baseline; this session adds intentional transitions without universal cancels.

**Source backup:** [27 December free-form Session 1 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/d0db3e273675c8105790f224b218d2ca6a2ab6e3) — exact scripts and player scene verified; seven gameplay attachment URLs published.

- [Free Form Logic — design, input rules and data cleaning](Free%20Form%20Logic.md)
- [Combat logic source](Code/combat_logic.gd) · [Source checkpoint](Free%20Form%20Logic.md#source-checkpoint)
- [Development Bible](../../../docs/ROMULUS_DEVELOPMENT_BIBLE.md)
- [Problem-solving log](../../../docs/ROMULUS_PROBLEM_SOLVING_LOG.md)
- [Video evidence index](../../../docs/VIDEO_EVIDENCE_INDEX.md)

## Gameplay videos — Session 1

All seven gameplay video attachment URLs are present under their corresponding headings in the Free Form Combat README. Link placement verified; video playback and contents were not independently reviewed. Keep original files separately.

### Single slash → thrust preparation & skewer

Land a single slash, hold Square during the eligible window, then release outside precision timing to demonstrate normal thrust and skewer.

Recording reference: `Romulus_FreeForm_SingleSlash_Thrust_Skewer.mp4`.



https://github.com/user-attachments/assets/68a19e89-1578-4ea1-8a42-e106cb45adf4



### Single slash → precision release

Land a single slash, hold Square to prepare, then release in the contextual precision window; show the lunge.

Recording reference: `Romulus_FreeForm_SingleSlash_Precision_Release.mp4`.



https://github.com/user-attachments/assets/98a89a3a-3a94-42a4-930b-1adaebb8a15a




### Single slash → quickstep & dive roll

Show a late Circle tap for quickstep and a buffered hold/release for dive roll, including bypass of the ready pose when correctly timed.

Recording reference: `Romulus_FreeForm_SingleSlash_Dodge_Transitions.mp4`.



https://github.com/user-attachments/assets/5b97d89f-7357-41de-b7c2-a69dc4a0c269




### Reverse slash → thrust preparation & skewer

Tap Square, then hold the second Square input to branch from the reverse into thrust preparation and a normal skewer. Contrast with two taps preserving the chain loop.

Recording reference: `Romulus_FreeForm_ReverseSlash_Thrust_Skewer.mp4`.



https://github.com/user-attachments/assets/99de1d2b-2f7d-42cb-9263-84bf735d0977



### Reverse slash → precision release

Tap then hold Square to branch from the confirmed reverse hit; release in the contextual precision window.

Recording reference: `Romulus_FreeForm_ReverseSlash_Precision_Release.mp4`.



https://github.com/user-attachments/assets/286c3ad1-e081-4c36-8c4a-a54768599b56




### Reverse slash → quickstep & dive roll

Show late quickstep and earlier dive-roll buffering after a confirmed reverse hit.

Recording reference: `Romulus_FreeForm_ReverseSlash_Dodge_Transitions.mp4`.



https://github.com/user-attachments/assets/0f5657b5-bb37-46e1-9040-bedb2a762353




### Blocked single slash → defensive dodge

Strike a guarding dummy, show recoil and the locked recovery pose, buffer Circle during stagger, and demonstrate the dodge only after recovery. Show that buffered Square and movement do not cancel it.

Recording reference: `Romulus_FreeForm_BlockedSlash_Dodge_Recovery.mp4`.



https://github.com/user-attachments/assets/f5395f1a-ed07-4567-8fb1-d69bdc31f6d9



## Session 2 — Dodge refinement and defensive chaining (30 December 2026)

- Circle press immediately locks movement and records facing; directional input specifies eventual travel without changing the ready pose.
- Longer three-pose dive roll with independently tuned dive/tumble, silhouette alignment and contact shake; initial-only 0.10 s i-frames retained.
- New vulnerable double body roll from a second Circle tap, including change of direction, fading momentum, depth/tint/shake and seated recovery.
- Third deflection → brief disorientation → buffered body roll; no extra immunity or universal cancel.

[Session 2 technical rules](Free%20Form%20Logic.md#session-2--defensive-movement-refinement--stagger-escape-30-december-2026) · [Generated player reference](Code/player_2026-12-30.gd) · [Complete mechanics list](../../../docs/ROMULUS_MECHANICS_LIST.md)

## Gameplay videos — Session 2

Four representative recordings selected by the creator; overlapping demonstrations are consolidated. Full mechanics and technical explanations are retained below and in [Free Form Logic](Free%20Form%20Logic.md). Publication is pending until the four GitHub attachment URLs are inserted.

### Optimized quickstep input

Immediate movement lock on Circle press; a short tap performs a responsive quickstep on release, followed by the existing recovery.

Recording: `Romulus_Optimized_Quickstep_Input.mp4`.



https://github.com/user-attachments/assets/cac249de-cdb6-4f56-b272-dc9af6d2f48f



### Dodge preparation direction lock

Romulus retains his initial ready pose while the analogue stick independently selects the direction of the eventual dive. The roll retains its existing initial-only i-frames.

Recording: `Romulus_Dodge_Preparation_Direction_Lock.mp4`.



https://github.com/user-attachments/assets/b682c2d0-0c11-4913-92fa-3a0cd2a2b21c



https://github.com/user-attachments/assets/be9357de-fde3-4069-bae4-fc589300c56e



https://github.com/user-attachments/assets/1d1b78e4-1a0f-4e8d-b5c6-92fceccb5769



https://github.com/user-attachments/assets/ad98aee3-7e37-4d6c-9e1a-69e647bf2812



https://github.com/user-attachments/assets/7eb7e017-ef66-4ad0-9c17-dff5b5dd00f4



https://github.com/user-attachments/assets/bfc35b51-e6ca-4f17-a4cc-0f20ceb38187



https://github.com/user-attachments/assets/cc973148-3dba-489d-9b44-1a738b1c12a6



### Quickstep to body roll transition

A second Circle tap during quickstep or its short continuation window starts the grounded double body roll. The second direction can be selected independently. The roll has no i-frames and ends with a seated recovery.

Recording: `Romulus_Quickstep_To_Body_Roll_Transition.mp4`.



https://github.com/user-attachments/assets/60479bc9-645b-48c0-88a2-0405c46bfa3d



### Third-deflection stagger body roll escape

After the third successive deflection, a single buffered Circle tap initiates the body roll after the initial stagger lock. The escape is vulnerable and consumes the accumulated defensive endurance.

Recording: `Romulus_Third_Deflection_Stagger_Body_Roll_Escape.mp4`.



https://github.com/user-attachments/assets/c02f9f34-a343-4220-9a9a-a5f0c3efb9a4



## Additional refinements documented in Session 2

- **Refined four-direction dive roll:** Lifted horizontal dive, independently tuned travel and grounded tumble, longer total displacement and vulnerable kneeling recovery.
- **Ground-contact impact:** Silhouette-based grounding and a damped vertical shake emphasize the moment of impact without shifting the collider.
- **Dive roll i-frames:** Only the initial 0.10 s of travel grants invulnerability; preparation, later tumble and recovery remain vulnerable. The earlier H-key heavy AoE demonstration remains historical evidence.
- **Body roll development:** Early animation iterations were replaced by the accepted five-frame sequence. Alternating stomach/back sprites, perpendicular head orientation, reduced scale and brightness, ground dip and two synchronized impact pulses sell the roll. The first rotation covers more distance and the second slows before seated recovery.
- **Multidirectional body roll:** The second tap's direction is independent of the first quickstep; a direct stagger escape can also travel in any cardinal direction.
- **Body roll vulnerability:** Neither quickstep nor body roll grants i-frames. The dive roll alone retains its initial invulnerability among these three evasive moves.
- **Combined defensive system:** Tap Circle for quickstep, tap again for body roll, or hold and release for dive roll. The separate third-deflection transition provides a direct body roll after a committed initial stagger. No universal cancel.

## Next session

Define normal-thrust and skewer transition rules before coding. Basic three-hit combo and combo priming come after free-form refinement.
