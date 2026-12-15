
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



## What is implemented?

- **Four-direction movement and attack animations** with keyboard/controller input.
- **Two-hit sword chains:** overhead (10 damage) → reverse (18 damage). Correctly timed inputs allow continued chaining.
- **Attack timing:** normal damage on frame 4, reverse on frame 2; one hit per slash.
- **Hit feedback:** impact hitstop and red damage flash.
- **Enemy reactions:** normal knockback, attack interruption, recovery and jailing (temporary movement/attack lock).
- **Guarding:** blocked attacks deal no damage; Romulus recoils. A defended overhead can hold guard through the reverse; a blocked reverse produces stronger defender knockback.
- **Guard pressure:** enemy gains a guard opportunity after three *complete* two-hit chains; player inputs remain unrestricted.
- **Training controls:** toggle dummy AI using **F** for testing.

**Prototype collision profiles:** up/down 80 × 45, left/right 25 × 100 rotated 90°. 

## How it was built

This project records the *reasoning*, not just the result. A particularly useful lesson: visual hit detection was eventually fixed with **two appropriately sized rectangles** after several more complicated approaches failed.

For a technical review, start here:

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


