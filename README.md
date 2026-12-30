
https://github.com/user-attachments/assets/ae6218c9-5750-470c-a108-3aca4e68ae7b

https://github.com/user-attachments/assets/940592b3-f356-4a42-82aa-f52998c1731e
# Romulus — 2D Sword Combat Prototype

**A timing-focused action combat system built with Godot 4 and GDScript.**

Romulus is an independent game-development portfolio project exploring deliberate swordplay, precise combo timing, meaningful blocking and responsive enemies. The prototype is not a finished game; this repository documents the playable combat systems and how they evolved through testing.

## Watch Romulus in action

**Watch the before-and-after comparisons first**, then explore short demonstrations of the completed enemy combat behaviours.

### 1. Sword collision — BEFORE → AFTER

**Before:** Slash visuals and hit detection did not consistently agree. 


https://github.com/user-attachments/assets/e14bc92a-6b2d-4508-9b58-dd737a5f0d6e


**After:** Two simple, direction-aware collision profiles, tested across facing directions, replaced overcomplicated per-frame collision experiments.


https://github.com/user-attachments/assets/bab932d2-7f1e-466f-bf4e-affc2eaa3478


### 2. Enemy guard rhythm — BEFORE → AFTER

**Before:** Guard opportunities and combo pressure required adjustment.  


https://github.com/user-attachments/assets/0c0ba796-670a-43ac-a578-9a87640f1ea9


**After:** Guarding responds to the two-strike chain system, with blocking, recovery, and recoil.


https://github.com/user-attachments/assets/ba69803d-4c4c-48d7-8881-7a21edd82a82


### 3. Combat demonstrations

Short, focused clips of the training dummy's finished combat behaviours.

#### Enemy pursuit & attack

The dummy detects Romulus, approaches him and starts a timed attack.

https://github.com/user-attachments/assets/a13cb308-b23e-4904-a9e1-55e6a3e235a6

#### Enemy guard behaviour

Guard opportunities, blocking and enemy reactions.


https://github.com/user-attachments/assets/4db11d49-5d14-4957-8da9-c03297381da9



#### Directional knockback

A successful overhead slash knocks the enemy away from Romulus.



https://github.com/user-attachments/assets/c9b56efa-c7f0-4abd-994f-d0eb13411983




#### Guard impact & recoil

A blocked sword combination produces defensive recoil and knockback.



https://github.com/user-attachments/assets/c9e16b05-c2a2-41ea-9fd4-c687e2817da8



#### Attack interruption & recovery

Damage interrupts an enemy attack; recovery prevents an immediate response.






https://github.com/user-attachments/assets/935e3329-177d-48e8-a4fd-2d5b266bb14a



For the complete development history, see the [milestone report](docs/TRAINING_DUMMY_MILESTONE.md). For recording filenames, see the [video index](docs/VIDEO_EVIDENCE_INDEX.md).

### 4. Final combat reactions

These two clips demonstrate the final training-dummy behaviour added after the earlier recovery and guard tests.

#### Jailing — movement and attack lock

After a successful overhead hit and knockback, the dummy is briefly unable to move or attack. Its legitimate guard opportunities are preserved.



https://github.com/user-attachments/assets/80499361-49bf-45a7-a267-31b3c5223271



#### Blocked chain — stronger defender knockback

When the dummy blocks the overhead, it holds guard through the reverse; the defended reverse does no damage but pushes the guarding enemy farther away, while Romulus recoils.



https://github.com/user-attachments/assets/8f7b1229-cd40-4cc2-a851-cd903a489225



### 5. Earlier combat development — input timing & hitstop

These recordings show the foundations developed **before** the completed training-dummy milestone.

#### Slash input timing — BEFORE → AFTER

The original input-delay problem and the subsequent timing improvements.

**Before:** [Watch the original slash input-delay recording](gameplay/basic_attack_input/Slash_inputdelaybefore.mp4)

**After:** [Watch the improved slash input-delay recording](gameplay/basic_attack_input/Slash_inputdelayafter.mp4)

#### Hitstop & impact synchronisation

A short demonstration of how impact timing and hitstop give successful strikes clearer feedback.

[Watch the hitstop and impact-sync recording](Romulus_Hitstop_ImpactSync_Final.mp4)

**Read more:** [Basic attack input development report](Romulus_Basic_Attack_Input_Development_Report_v0.2.docx) · [Hitstop implementation report](Romulus_Hitstop_Impact_Synchronisation_Development_Report.docx)

> These three recordings are already committed as MP4 files in the repository. The links open their GitHub file pages; playback depends on GitHub's file preview. The eleven newer training-dummy recordings above are embedded directly on this page.

## Normal Thrust — Skewering and Blocking

### Successful Skewer

Romulus snaps into range, embeds his sword and repeatedly damages the immobilised enemy until extraction.

 

https://github.com/user-attachments/assets/3e95a91b-aae0-4edc-b49a-e2566996620f



### Blocked Thrust

Romulus recoils when the enemy blocks his thrust. The enemy slides backward slightly without taking damage or receiving additional stagger.




Uploading Romulus_Normal_Thrust_Skewer.mp4…



https://github.com/user-attachments/assets/efa86b38-9286-48e1-96f2-77e114457a27


## Development Highlight — Precision Thrust Impact Classification (14 December 2026)

**Problem:** A fast, expanded lunge hitbox produced inconsistent central and edge impact classification. Centre-distance tolerances, directional offsets, hitbox resizing and repeated overlap checks did not provide a sufficiently reliable distinction.

**Breakthrough:** The project designer proposed a dedicated 14 × 14 pixel central collision square inside the enemy, followed by a percentage-based overlap calculation. Instead of comparing the entire elongated hitbox area, the system measures overlap across the width perpendicular to the thrust direction. After testing an initial 30% threshold, the designer refined it to a majority-overlap rule:

- At least 50% of the transverse hitbox width overlaps the central square: central impact, intended to carry the enemy.
- Less than 50% overlaps, but the enemy body is contacted: off-centre impact, intended to cause diagonal deflection.
- No enemy contact: miss.

Direct physics shape queries detect contact; a dictionary keyed by enemy instance ID records each enemy's classification independently, allowing shallow contact to become central as the lunge advances. The designer confirmed the revised threshold worked in playtesting.

**Design insight:** Collision geometry can determine meaningful combat reactions rather than simply whether an attack deals damage. The developer subsequently confirmed central carry and fixed 45-degree diagonal knockback, including guarded reactions. Collision forgiveness and multi-enemy spacing remain future tuning.

**[Read the completed Precision Thrust Enemy Interaction milestone](docs/PRECISION_THRUST_MILESTONE.md)**

## Precision Thrust — Enemy Interaction Demonstrations

### 1. Precision Thrust — Damage

A central impact carries the enemy along with Romulus before releasing them into forward knockback. An off-centre impact deflects the enemy diagonally at 45 degrees. Unguarded enemies take damage, and ongoing enemy attacks are interrupted.



https://github.com/user-attachments/assets/f42dff84-2908-4e43-b505-54b621a76515




### 2. Precision Thrust — On Block

A guarding enemy takes no damage and retains its guard during the lunge. The impact still displaces the enemy, who returns to neutral and briefly staggers. Romulus does not suffer block recoil.



https://github.com/user-attachments/assets/7fd3868e-2a18-474f-9855-5ce3cfcf9d8b



See the [full technical milestone report](docs/PRECISION_THRUST_MILESTONE.md).

## Thrust Moveset

**[Read the complete Thrust Moveset Milestone — design, input, precision timing, four-direction implementation and testing](docs/THRUST_MOVESET_MILESTONE.md)**

Romulus now has a tested four-direction **hold-Square → prepare → release** thrust, with direction-locked strafing. Releasing between **0.80 and 0.95 seconds** produces a short precision lunge (approximately **45 px**); other held releases perform a stationary thrust. Existing overhead/reverse chains remain working. The **Normal Thrust (9.37 s)** and **Precision Thrust (18.20 s)** recordings are **embedded and playable directly below**. Their mechanics and design history are recorded in the [thrust milestone report](docs/THRUST_MOVESET_MILESTONE.md).


### Thrust Attack — Gameplay Demonstrations

The following recordings demonstrate Romulus's four-direction
hold-and-release thrust system, developed in Godot 4.

#### 1. Normal Thrust — Preparation and Heavy Release

Holding Square places Romulus in a committed thrust stance.
He can strafe while maintaining his original sword direction.



https://github.com/user-attachments/assets/82fc1d87-d0fc-45c8-91ec-24c7f986a171



Releasing outside the precision window performs a stationary,
heavy thrust. 


#### 2. Precision Thrust — Timed Release and Forward Lunge

Releasing Square during the 0.80–0.95-second precision
window triggers a short forward-driving thrust.



https://github.com/user-attachments/assets/fad68f8a-a9b5-4c0c-9b90-805c2e3451df



Romulus lunges approximately 45 pixels in his locked sword
direction. Future enemy interactions will allow him to drive
an opponent backward before delivering a final knockback.


### Thrust-Strafing Polish — BEFORE / AFTER

The first direction-locked thrust stance allowed Romulus to slide diagonally at his normal walking speed. After playtesting, we limited preparation movement to **45 px/s**, allowed **only four cardinal movement directions**, and added a subtle **3-pixel vertical stepping bob at a 4.5 rhythm**. His sword stays locked in its original aim direction. Normal walking and the thrust releases remain unchanged.


**Before**

https://github.com/user-attachments/assets/7044bb93-d165-40eb-bbff-f861ad6e5a3f

**After**


https://github.com/user-attachments/assets/bddbe4e7-873f-4c2c-96fa-39a28e86a2fd







See the [full tuning history and rejected overlay experiment](docs/THRUST_MOVESET_MILESTONE.md#11-thrust-stance-strafing-polish--11-december-2026). 

## Thrust Preparation — Stance Interactions (16 December 2026)

**[Technical milestone — Stance Interaction & Defensive System](docs/STANCE_INTERACTION_DEFENSIVE_SYSTEM_MILESTONE.md)** · [Next-phase precision counter and dodge plan](docs/PRECISION_COUNTER_AND_DODGE_PLAN.md)

### 1. Offensive Stance Contact — Normal Hit

Holding Square prepares the thrust and allows Romulus to strafe with his sword extended. Sustained sword contact with a neutral enemy for **0.50 seconds** deals **5 damage** and pushes the enemy away (knockback speed: 300 px/s). Breaking contact resets the timer.

Romulus remains in the preparation stance after contact, allowing a natural follow-up into a normal or precision thrust. The follow-up is not a scripted combo.

**Problem — input-based timing:** The initial implementation tied the stance-contact damage and knockback delay to how long Square had been held. This made the interaction difficult to read: the player had to manage an input timer rather than judge the visible contact between the sword and enemy. Adjusting the hold delay did not resolve that disconnect.

**Solution — contact-based timing:** The designer proposed measuring the duration of continuous sword-to-enemy contact instead. After testing a 0.25-second threshold, which triggered too quickly, the threshold was increased to 0.50 seconds. Each enemy has its own contact timer, which resets when contact is broken. This makes the reaction easier to anticipate through visible sword contact rather than hidden input timing.

**Design insight:** Offensive stance contact should reward spacing and sustained pressure, while the hold-and-release timing for normal and precision thrusts remains a separate mechanic. This is a gameplay refinement, not a collision bug fix. Guarded contact and incoming attack deflections are also separate mechanics.

#### Gameplay Demonstration — Normal Stance Contact & Skewer Timing

This recording showcases both the final contact-based offensive stance interaction and the timing of the follow-up skewer. Sustained sword contact produces damage and knockback without ending preparation; the player can then time the thrust release to initiate a normal skewer when in range. The contact timer and the hold-and-release thrust input are independent, allowing the player to judge spacing and choose the follow-up naturally.



https://github.com/user-attachments/assets/6cb8525d-3083-4af6-bde4-32a93c9b27b0



### 2. Offensive Stance Contact — Enemy Block

When Romulus's extended sword contacts a guarding enemy during thrust preparation, the guard immediately repels the sword. Romulus exits the preparation stance, recoils backward and enters a brief **0.30-second recovery**. The defender takes no damage, receives no additional knockback or stagger, and retains its existing guard behaviour.

**Design refinement — immediate guard reaction:** Unlike normal offensive stance contact, which requires 0.50 seconds of continuous contact, guarded contact bypasses the contact timer entirely. Waiting before reacting to a raised guard would make the collision feel unresponsive and allow the player to press the sword against an established defence without an immediate consequence.

The distinction gives the stance two readable outcomes: sustained pressure against a neutral enemy, and immediate recoil against a guarding enemy. The normal contact delay remains unchanged.

#### Gameplay Demonstration — Blocked Stance Contact & Recoil



https://github.com/user-attachments/assets/121c4592-5b15-492c-b633-17ff2801568b



### 3. Defensive Stance — Successive Deflections and Disorientation

Thrust preparation functions as both an offensive spacing tool and a defensive stance. When an active enemy strike reaches Romulus while he is preparing a thrust, he immediately deflects it without taking damage. Unlike offensive stance contact, defensive deflection has no 0.50-second contact delay.

Each deflection consumes the current preparation stance. Romulus recoils slightly and the player must release Square and prepare another stance for each subsequent deflection. Simply holding Square does not defend against an entire enemy combination.

| Defensive reaction | Behaviour |
| --- | --- |
| First deflection | Directional defensive pose, small recoil, brief recovery |
| Second consecutive deflection | Alternate directional defensive pose, small recoil, brief recovery |
| Third consecutive deflection | Directional disorientation pose; movement and attacks are locked |
| First damaging hit during disorientation | Damage is applied, defensive endurance resets and Romulus returns to neutral |

The enemy receives no damage, additional stun or knockback from a defensive deflection. The first two deflections use a 0.40-second recovery and half-strength block recoil (90 px/s). The third starts a 1.20-second disorientation timer intended to support future dodge recovery; the current prototype remains disoriented until an incoming damaging hit restores neutral.

#### Development History — Problems, Experiments and Solutions

**1. Separating offensive contact, guarding and defence.** The existing thrust stance had three potentially competing interactions: sustained contact damage against a neutral enemy, immediate recoil against a guarding enemy and defence against an incoming attack. We kept these as distinct rules rather than making all contacts use one timer. Incoming attacks route to the defensive deflection handler; the ordinary contact timer remains unchanged.

**2. Building the reaction states and directional art.** Twelve directional poses were created for the first deflection, second deflection and disorientation. A defensive endurance counter tracks the sequence. The shared recoil implementation was reused at half strength, while an early physics-state lock prevents normal walking and idle logic from overwriting the disorientation pose. Defensive deflection is separate from the existing sword-on-guard recoil.

**3. Creating a reproducible enemy combo test.** Ordinary dummy behaviour did not provide consistent successive strikes for evaluating the defensive sequence. We introduced a C-key toggle for a dedicated three-hit combo mode. The dummy suppresses ordinary guard behaviour in this test mode, flashes orange before each attack, and follows Romulus to close the gap created by defensive recoil. F remains the existing AI toggle. The initial 0.40-second warning and 0.45-second interval were increased to 0.80 seconds each to make testing easier; the combo has a 1.50-second cooldown. C restores ordinary AI when toggled off. Attack IDs are used to cancel interrupted attack sequences.

**4. Distinguishing a warning from an actual strike.** We initially investigated an apparent contact delay. Removing the global offensive contact delay would have broken an already accepted mechanic. Treating the entire enemy attacking state as a defensive contact trigger was also incorrect: this state includes the windup and gaps between combo hits, so it could cause a premature or repeated deflection. The designer recognised that orange was the warning, not the attack itself. We restored the original offensive contact rules and introduced a separate active strike state and shared strike function for ordinary attacks and combo hits. Its 0.12-second contact window checks range and resolves at most one hit or deflection per strike. This preserves the distinction between telegraph, impact and recovery, and provides a foundation for future precision counters.

**5. Balancing animation readability and responsiveness.** Eliminating the defensive stagger made the deflection pose appear too fast because normal movement and animation logic could overwrite it immediately. We tested 0.15 and 0.30 seconds before settling on 0.40 seconds for the first two reactions. Defensive impact remains immediate; the recovery duration controls the aftermath, not when the deflection happens. Increasing animation duration alone was not a satisfactory solution to input timing.

**6. Resolving disorientation without a completed dodge system.** The third deflection originally left Romulus in a locked test state that required restarting the scene. We retained the vulnerable disorientation state but implemented a temporary damage-based escape: the next damaging attack clears disorientation and defensive endurance, allowing normal control again. A dedicated recovery dodge is deferred until the dodge moveset is implemented.

**7. Deciding what counts as consecutive defence.** A cumulative counter meant that widely separated attacks could eventually disorient Romulus even after a long period of normal movement. The designer rejected tying endurance to the enemy's combo state, which would make defensive outcomes depend on predefined enemy sequences rather than player behaviour. An immediate neutral reset was also too restrictive: it made chained defence depend entirely on interrupting the recovery animation. The resulting design follows the player's successive stance inputs, independent of the enemy's combo identity.

**8. Separating recovery from the re-entry window.** The first implementation allowed the player to press Square again during the defensive stagger to bypass the ordinary thrust hold threshold and immediately prepare another stance. However, timing the next press from the moment of deflection reduced the usable window while the player was still holding Square. We introduced a separate release-based timer. The first version was capped by the animation recovery, which still felt restrictive. The revised design gives the player a provisional 0.80-second re-entry window after releasing Square, even if Romulus has already visually returned to neutral. A timely re-press preserves the defensive sequence; expiration resets it to the first deflection. Increasing the input window does not require extending the animation lock.

**9. Cleaning up the iterative implementation.** Replacing the recovery logic left an unreachable duplicate recovery block and a duplicate stance-knockback condition. These were identified during script review and removed. This illustrates the importance of keeping experimental state logic clean while rapidly iterating on gameplay.

**Design outcome:** Defence is an extension of the thrust moveset, not a standalone parry button. The player chooses whether to maintain defensive continuity or allow endurance to recover. Repeated stance preparation preserves the sequence only through the intended re-entry rules. Future quicksteps and rolls that cancel a deflection are planned to preserve defensive continuity; ordinary dodges will not. Dodge recovery and the precision counter were not implemented in this historical 15–16 December milestone. See the 21 December counter update below.

#### Gameplay Demonstration — Deflection and Neutral Reset

This recording demonstrates that defensive endurance is not permanently accumulated. After a deflection, allowing the re-entry window to expire restores the first-deflection state. Preparing the stance again against a later attack produces Deflection 1 rather than automatically advancing the sequence.



https://github.com/user-attachments/assets/a9fa6989-c050-45a7-ae00-b6fcab1a4e16



#### Gameplay Demonstration — Three Consecutive Deflections & Disorientation Recovery

This recording demonstrates three successive deflections, each requiring its own thrust preparation. The first and second attacks are deflected with recoil; the third causes disorientation. Romulus remains vulnerable and cannot independently return to neutral in the current implementation. The first damaging incoming attack ends disorientation and restores defensive endurance. A recovery dodge is planned for a later milestone.



https://github.com/user-attachments/assets/d413d082-3f5d-4ba1-ac98-4a08f0d6bece



## Normal and Precision Counter — 21 December 2026

Romulus's grounded counter follows a successful deflection. Hold Square, then release during the visible deflection pose. A normal counter gives fast repositioning, two damage events (30 total) and brief enemy stun; an early perfect release (0.08 s) gives 50 total damage, a one-second finishing freeze with four damage ticks and target vibration, heavy stagger and protected execution. The normal counter gives no i-frames. Movement cancels the opportunity once movement control returns. Both use two existing directional sword poses and a short collision-aware slide; no teleport or lethal AoE.

#### Gameplay Demonstration — Normal Counter

Romulus deflects an incoming attack and releases Square during the visible deflection pose. He rapidly slides through the enemy, deals two-stage damage and briefly stuns the target. The normal counter does not grant i-frames or global hitstop.



https://github.com/user-attachments/assets/9e4c043f-48dd-4940-aa5c-799381dcf0a6




#### Gameplay Demonstration — Precision Counter

Romulus releases Square precisely at the onset of a successful deflection. He slides through the enemy and holds his finishing pose while the enemy vibrates and takes successive damage ticks, followed by a heavy stagger. Precision timing grants invulnerability during the counter.



https://github.com/user-attachments/assets/c109f605-2247-41b1-bfcf-bb8510c27fc7




**Source checkpoint:** The four developer-supplied Godot files are synchronized as provided. Both scripts passed a fresh Godot 4.8 headless syntax check; the scene's four non-looping counter animations each contain two frames. Artwork remains excluded under the existing licensing policy. The full original project was not independently run from this public repository.

[Technical milestone and test results](docs/COUNTER_SYSTEM_MILESTONE.md) · [Updated counter/dodge plan](docs/PRECISION_COUNTER_AND_DODGE_PLAN.md) · [Video evidence index](docs/VIDEO_EVIDENCE_INDEX.md).

The 24 December session completed quickstep, committed dive-roll preparation, and initial-only roll i-frames. See the next milestone below.

## Dodge System — Quickstep and Dive Roll (24 December 2026)

**[Technical milestone — Quickstep & Dive Roll](docs/DODGE_SYSTEM_MILESTONE.md)** · [Problem solving](docs/ROMULUS_PROBLEM_SOLVING_LOG.md) · [Video evidence index](docs/VIDEO_EVIDENCE_INDEX.md)

Romulus now has two four-direction evasions on Circle: tapping creates short-distance space without i-frames; holding enters a stationary vulnerable ready pose, and release commits to a longer roll with initial-only invulnerability. The roll uses existing sprite poses, a silhouette-aware grounded tumble and kneeling recovery. Both start from neutral. X is reserved for jump and heavy jump attack.

### Quickstep — Four-direction positioning

Tap Circle with the stick in each cardinal direction, then without input. Show the short backward-facing hop, landing pose and return to movement. Quickstep does not grant invulnerability.



https://github.com/user-attachments/assets/5fd0800e-8bc3-4f44-bdf3-7d2f99ce54aa



### Dive Roll — Initial Animation (BEFORE)

Original early recording: show the floating/somersault-like roll before sprite silhouette alignment, longer dive and grounded tumble were refined. Historical comparison, not the final mechanic.



https://github.com/user-attachments/assets/b42d67c8-e060-42f2-8958-924802afd3aa



### Dive Roll — Final Four-direction Movement (AFTER)

Hold Circle until the readiness shake, remain stationary, then release in each direction. Show the horizontal dive, grounded tumble, kneeling recovery and neutral return. Up/down use the opposite-facing inverted middle pose.



https://github.com/user-attachments/assets/ae5f5843-55c0-449c-953b-37f9f9926e37



### Dive Roll — I-frame Timing vs Heavy AoE

**Heavy attack (H):** A dedicated repeating training-dummy attack, not an ordinary deflectable strike. Green windup (0.60 s) → orange 320 px AoE warning (0.20 s) → single 25 HP impact. Holding sword stance cannot deflect it; the first 0.10 s of a dive roll avoids damage even within the circle. Preparation, quickstep and late roll/landing remain vulnerable. 

Press H to activate the heavy test. Show the green telegraph and orange impact radius; time Circle release so Romulus remains inside the circle but avoids damage. Contrast with early/late release or preparation taking damage. Include HP/output if possible.



https://github.com/user-attachments/assets/e78270ef-7055-4af9-b31a-f9415482bc71




**Evidence and source checkpoint:** The creator accepted the dodge mechanics and heavy attack i-frame test locally. All four new demonstration links are embedded above. All five actual project files are synchronized unchanged at the [24 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/4b212f870c4fd434bf06bad531d9b4dbb8648f06); both uploaded scripts passed fresh Godot 4.8 syntax checks, and Circle input plus directional animation frames were verified in the saved configuration. Full-scene independent testing and independent video playback review were not performed; licensed art remains excluded.

## Normal Jump — 26–27 December 2026

Press X from neutral to jump in one of four cardinal directions or in place. Five directional frames and a relative-height arc separate the visual rise and fall from collision-aware ground travel. Landing restores neutral; no jump invulnerability. Future platform-height and chasm traversal are not yet implemented.

### Four-direction jump

Demonstrate upward, downward, leftward and rightward jumps without initiating an attack.



https://github.com/user-attachments/assets/4f0542eb-49e7-4f59-880c-aa3a2a68c295



## Jump Attack — Heavy Sword Slam (26–27 December 2026)

Press Square during any normal jump to reach maximum height, stop briefly with sword raised, slam down rapidly and hold the planted-sword pose with a short vertical landing vibration. Direct sword contact occurs on the descending frame; ground AoE activates only on landing. The recovery is deliberately vulnerable.

### Ground impact — guarded and unguarded enemies

Miss the sword contact but land the forward ground AoE near an enemy. Unguarded enemies take minor damage and pushback. Guarding enemies take no damage and receive only a small push; their guard is not broken by ground impact.



https://github.com/user-attachments/assets/189aede0-6519-407c-b81e-2c0a59dda0a6



### Direct sword hit — guarded and unguarded enemies

Connect with the sword as it descends. Both direct reactions leave an opening for follow-up damage. The landing AoE is smaller and pushes nearby enemies without damage or a second hit on the direct target.

#### Direct hit — Unguarded enemy (knockdown)

Heavy damage, knockback and simultaneous knockdown leave the enemy vulnerable to follow-up attacks.



https://github.com/user-attachments/assets/b4d05338-9275-4aad-8bbf-3d11b334257a



#### Direct hit — Guarding enemy (guard break)

The sword breaks the guard, pushes the enemy back and briefly stuns it without initial HP damage.



https://github.com/user-attachments/assets/c84c1cfd-11a7-4d91-bb3d-dda1bca37156



**Development status:** Creator accepted the core Romulus moveset V1.0. All four compressed recordings are embedded above; the five actual creator-tested project files are synchronized unchanged and verified at the [Core Moveset V1.0 checkpoint — 27 December](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/caaa6b08bc160fc563bd18564eaa036c77df549b). Both actual scripts passed syntax and targeted fixture checks; actual artwork/full-scene regression and video playback have not been independently tested. Next milestone combines moveset refinement and free-form combat transitions, followed by a basic three-hit string and stance combo priming.

[Development Bible](docs/ROMULUS_DEVELOPMENT_BIBLE.md) · [Problem-solving log](docs/ROMULUS_PROBLEM_SOLVING_LOG.md) · [Video evidence index](docs/VIDEO_EVIDENCE_INDEX.md)

## Moveset Refinement & Free-Form Combat

**In development — follows the verified [Core Moveset V1.0 checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/caaa6b08bc160fc563bd18564eaa036c77df549b).**

Refinement and free-form transitions are one milestone. The goal is to connect the existing moves without making attack commitment, defensive endurance or enemy punish windows meaningless. Each session will be recorded below with its implemented changes, accepted transition/reset rules, local test results and gameplay demonstration links. Failed experiments and fixes will also be recorded in the [cumulative problem-solving log](docs/ROMULUS_PROBLEM_SOLVING_LOG.md); approved rules go into the [Development Bible](docs/ROMULUS_DEVELOPMENT_BIBLE.md), and published footage into the [video evidence index](docs/VIDEO_EVIDENCE_INDEX.md).

- Determine which moves may chain, when transitions open, and which state consequences must persist rather than reset.
- Refine animation, recovery, input handling and hit timing together as needed.
- Preserve the accepted core moveset unless a deliberate, tested refinement supersedes it.
- After free-form integration, implement the basic three-hit string and combo priming as the next milestone.

**Session 1 — 27 December 2026: first chaining sequence complete (creator-accepted locally).**

- Confirmed standalone slash and chained reverse can branch to thrust preparation, normal skewer, precision release, quickstep or dive roll. Hold the reverse slash's initiating Square input to branch; regular taps preserve the original chain loop.
- Both slash transitions use a contextual precision release window of **0.75–1.05 seconds**; the neutral window remains **0.80–0.95 seconds**.
- A blocked standalone slash commits Romulus to recoil and a locked reaction, but Circle can be buffered throughout it. No movement or attack cancels the pose; the dodge begins when recovery finishes.
- Modular refactor: reusable combat rule component, character-specific execution retained in player script. Future enemies can provide their own intents; they are not connected yet.

**[Free Form Combat — session videos](Game%20Logic/Combat/Free%20Form%20Combat/README.md#gameplay-videos--session-1)** · [Free Form Logic and data cleaning](Game%20Logic/Combat/Free%20Form%20Combat/Free%20Form%20Logic.md) · [Combat logic source checkpoint](Game%20Logic/Combat/Free%20Form%20Combat/Free%20Form%20Logic.md#source-checkpoint)

[27 December free-form Session 1 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/d0db3e273675c8105790f224b218d2ca6a2ab6e3). All three newly uploaded files match their committed Git blob hashes; existing project settings and training-dummy source also match the previously supplied files. Godot 4.8 headless syntax checks passed for the player, combat component and dummy; 33/33 targeted component checks passed for confirmed-hit transitions, reverse initiating hold and tap, chain preservation, precision timing and context consumption, separate instances, and blocked-slash dodge buffering. The four new blocked-slash animation poses are single-frame, non-looping at 5 FPS. The creator tested the actual game locally; the licensed sprite art and full playable scene were not independently run. All seven gameplay video attachment URLs are present under their corresponding headings in the Free Form Combat README. Link placement verified; video playback and contents were not independently reviewed. Next: design normal thrust/skewer transitions.

### Session 2 — Defensive movement refinement (30 December 2026)

**Creator-accepted:** faster-feeling Circle arbitration with immediate movement lock, fixed preparation facing, independently selected dive direction, improved long-distance dive and impact shake, vulnerable four-direction double body roll with deceleration/seated recovery, and direct body-roll escape from third-deflection disorientation.

**[WATCH — Session 2 gameplay recordings](Game%20Logic/Combat/Free%20Form%20Combat/README.md#gameplay-videos--session-2)**

[Technical rules](Game%20Logic/Combat/Free%20Form%20Combat/Free%20Form%20Logic.md#session-2--defensive-movement-refinement--stagger-escape-30-december-2026) · [Complete mechanics list (names only)](docs/ROMULUS_MECHANICS_LIST.md) · [Generated player code reference](Game%20Logic/Combat/Free%20Form%20Combat/Code/player_2026-12-30.gd)

[30 December Session 2 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/ce31b17ef9ebc6c7019b55fff081da53212e0c6c): both creator-exported files synchronized unchanged and Git blob hashes verified. All four new directional body-roll animations have five frames; script syntax checks passed. Four creator-selected videos are published in the session showcase. Full-scene execution and video playback not independently verified; licensed sprite art remains excluded.

## What is implemented?

**[Complete mechanics list](docs/ROMULUS_MECHANICS_LIST.md)**

- **Defensive refinements (30 December):** immediate Circle input lock, four-direction prep-facing lock and independently aimed dive, stronger ground-impact animation, second-tap body roll, and body-roll escape after third deflection. No new i-frames on quickstep or body roll. Creator-accepted; source checkpoint verified.

- **Four-direction movement and attack animations** with keyboard/controller input.
- **Two-hit sword chains:** overhead (10 damage) → reverse (18 damage). Correctly timed inputs allow continued chaining.
- **Attack timing:** normal damage on frame 4, reverse on frame 2; one hit per slash.
- **Hit feedback:** impact hitstop and red damage flash.
- **Enemy reactions:** normal knockback, attack interruption, recovery and jailing (temporary movement/attack lock).
- **Guarding:** blocked attacks deal no damage; Romulus recoils. A defended overhead can hold guard through the reverse; a blocked reverse produces stronger defender knockback.
- **Guard pressure:** enemy gains a guard opportunity after three *complete* two-hit chains; player inputs remain unrestricted.
- **Training controls:** F toggles dummy AI; C toggles orange three-hit tests; B toggles blue single-strike counter tests; H toggles the green heavy AoE test: 0.60 s green telegraph, 0.20 s orange warning, 320 px radius and a single 25 HP unblockable impact; initial dive-roll i-frames protect against it.
- **Normal and precision counters:** one-target slide, two-stage damage, normal brief stun; perfect extra damage, target vibration, hitstop and stagger. Designer-approved session implementation; actual local player/dummy scripts and both scenes backed up on 21 December 2026. Both final demonstrations are embedded above.

- **Quickstep and dive roll (24 December milestone):** neutral-only four-direction movement, vulnerable tap quickstep and hold preparation, release roll with 0.10 s initial i-frames, vulnerable kneeling recovery. Heavy AoE test confirmed locally.

- **Normal jump and heavy jump attack (26–27 December):** four-direction relative-height jump; airborne Square initiates a committed downward slam; distinct sword and ground-impact hitboxes, guard break, knockdown, reduced splash on direct hit and vulnerable landing recovery. Creator-accepted locally; actual source checkpoint verified and four attachment URLs published.

**Prototype collision profiles:** up/down 80 × 45, left/right 25 × 100 rotated 90°. 

## How it was built

This project records the *reasoning*, not just the result. A particularly useful lesson: visual hit detection was eventually fixed with **two appropriately sized rectangles** after several more complicated approaches failed.

For a technical review, start here:

- **[Quickstep & Dive Roll milestone — 24 December](docs/DODGE_SYSTEM_MILESTONE.md)**
- **[Normal & Precision Counter milestone — 21 December](docs/COUNTER_SYSTEM_MILESTONE.md)**
- **[Precision Counter & Dodge Plan — updated roadmap](docs/PRECISION_COUNTER_AND_DODGE_PLAN.md)**
- **[Problem Solving & Development Decisions — cumulative engineering and design log](docs/ROMULUS_PROBLEM_SOLVING_LOG.md)**

- **[Thrust Moveset milestone — design, control decisions, tested moveset and planned enemy interactions](docs/THRUST_MOVESET_MILESTONE.md)**
- **[Training Dummy milestone — mechanics, problems and solutions](docs/TRAINING_DUMMY_MILESTONE.md)**
- **[Training Dummy AI f— decision flow, combat behaviour and technical architecture](docs/TRAINING_DUMMY_AI.md)**
- **[Development Bible — tested decisions and rules to reuse](docs/ROMULUS_DEVELOPMENT_BIBLE.md)**
- **[Video evidence and recording list](docs/VIDEO_EVIDENCE_INDEX.md)**

The reports distinguish finished features, rejected experiments, and work deferred to later development.

## Tech and credits

**Engine:** Godot 4 · **Language:** GDScript · **Approach:** iterative gameplay prototyping.

The combat rules, gameplay decisions and playtesting are directed by the project designer. AI assistance has been used for code implementation, debugging, technical explanation and documentation.

Character artwork is based on the Universal LPC sprite ecosystem. Artwork belongs to its contributors and is subject to third-party licences; see [art credits](ART_CREDITS.txt). Character assets are not included publicly pending attribution/licensing review.


