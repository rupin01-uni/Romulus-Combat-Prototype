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

**UPLOAD HERE:** Open this README in edit mode, find each matching heading, drag the compressed MP4 immediately below its bold upload prompt, then commit changes. Replace the prompt with the generated GitHub attachment URL, leaving the filename and description in place. No recordings for this session are attached yet.

### Optimized quickstep input

Walk, tap Circle in each direction and show immediate movement lock, quickstep on release, then normal control after recovery.

Recording: `Romulus_Optimized_Quickstep_Input.mp4`.

**UPLOAD VIDEO HERE — Optimized quickstep input**

### Dodge preparation direction lock

Face right, hold Circle, aim down while stationary, then release. Show the right-facing ready pose remaining fixed until the downward dive. Repeat with another direction.

Recording: `Romulus_Dodge_Preparation_Direction_Lock.mp4`.

**UPLOAD VIDEO HERE — Dodge preparation direction lock**

### Refined dive roll — four directions

Hold and release Circle in all four directions. Show the lifted dive, grounded tumble, long travel and kneeling recovery.

Recording: `Romulus_Refined_Dive_Roll_Four_Directions.mp4`.

**UPLOAD VIDEO HERE — Refined dive roll — four directions**

### Dive roll impact shake

Show the side-facing dive in close view, emphasizing the brief ground-contact vibration and stable landing.

Recording: `Romulus_Dive_Roll_Impact_Shake.mp4`.

**UPLOAD VIDEO HERE — Dive roll impact shake**

### Refined dive roll i-frame test

Enable H heavy AoE test; release Circle just before impact while still inside the AoE. Contrast a successful initial i-frame avoidance with a mistimed vulnerable roll.

Recording: `Romulus_Refined_Dive_Roll_IFrame_Test.mp4`.

**UPLOAD VIDEO HERE — Refined dive roll i-frame test**

### Initial body roll animation (optional BEFORE)

Use original recorded early body-roll footage if available. Do not recreate it as historical footage.

Recording: `Romulus_Initial_Body_Roll_Animation.mp4`.

**UPLOAD VIDEO HERE — Initial body roll animation (optional BEFORE)**

### Refined body roll — four directions

Perform quickstep then body roll in each cardinal direction. Show alternating stomach/back poses, shrinking, darkening, two impact pulses, deceleration and seated recovery.

Recording: `Romulus_Refined_Body_Roll_Four_Directions.mp4`.

**UPLOAD VIDEO HERE — Refined body roll — four directions**

### Quickstep to body roll transition

Tap Circle, tap again during the quickstep, and show the body roll begins as soon as the second tap is confirmed. Also show the short post-quickstep continuation window.

Recording: `Romulus_Quickstep_To_Body_Roll_Transition.mp4`.

**UPLOAD VIDEO HERE — Quickstep to body roll transition**

### Multidirectional body roll transition

Quickstep left then body roll up; quickstep up then body roll right; quickstep down then body roll right. Show independent second direction.

Recording: `Romulus_Multidirectional_Body_Roll_Transition.mp4`.

**UPLOAD VIDEO HERE — Multidirectional body roll transition**

### Body roll vulnerability test

Use the H heavy AoE test to let the impact overlap an active body roll inside the radius; show damage, contrasting the dive's initial protection.

Recording: `Romulus_Body_Roll_Vulnerability_Test.mp4`.

**UPLOAD VIDEO HERE — Body roll vulnerability test**

### Third-deflection stagger body roll escape

Enable C three-hit test. Deflect three strikes, show disorientation, tap Circle with a direction, show a short initial stagger then direct body roll and seated recovery. Demonstrate the roll is vulnerable.

Recording: `Romulus_Third_Deflection_Stagger_Body_Roll_Escape.mp4`.

**UPLOAD VIDEO HERE — Third-deflection stagger body roll escape**

### Complete dodge system showcase

Demonstrate single-tap quickstep, double-tap body roll, hold/release dive roll and third-deflection escape in one continuous combat clip.

Recording: `Romulus_Complete_Dodge_System_Showcase.mp4`.

**UPLOAD VIDEO HERE — Complete dodge system showcase**

## Next session

Define normal-thrust and skewer transition rules before coding. Basic three-hit combo and combo priming come after free-form refinement.
