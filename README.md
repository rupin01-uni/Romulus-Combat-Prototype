
https://github.com/user-attachments/assets/ae6218c9-5750-470c-a108-3aca4e68ae7b

https://github.com/user-attachments/assets/940592b3-f356-4a42-82aa-f52998c1731e
# Romulus — 2D Sword Combat Prototype

**A timing-focused action combat system built with Godot 4 and GDScript.**

Romulus is an independent game-development portfolio project exploring deliberate swordplay, precise combo timing, meaningful blocking and responsive enemies. The prototype is not a finished game; this repository documents the playable combat systems and how they evolved through testing.

## Watch Romulus in action

**Watch two before-and-after comparisons below:** sword collision and enemy guard rhythm. Other combat demonstrations are being added as inline videos.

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


### 3. Other combat demonstrations

| Gameplay demonstration | What to look for |
|---|---|
| Enemy pursuit and attack | Detection, movement, attack windup |


https://github.com/user-attachments/assets/a13cb308-b23e-4904-a9e1-55e6a3e235a6


| Enemy guard behaviour | Guard opportunities and blocked strikes |
| Directional knockback | A successful overhead pushes the dummy away |
| Guard-impact knockback | Defended sword strikes cause distinct reactions |
| Attack interruption and recovery | Enemy attack cancellation and temporary movement/attack lock |

*Videos pending GitHub media attachment. See [recording inventory](docs/VIDEO_EVIDENCE_INDEX.md) for exact filenames.*

## What is implemented?

- **Four-direction movement and attack animations** with keyboard/controller input.
- **Two-hit sword chains:** overhead (10 damage) → reverse (18 damage). Correctly timed inputs allow continued chaining.
- **Attack timing:** normal damage on frame 4, reverse on frame 2; one hit per slash.
- **Hit feedback:** impact hitstop and red damage flash.
- **Enemy reactions:** normal knockback, attack interruption, recovery and jailing (temporary movement/attack lock).
- **Guarding:** blocked attacks deal no damage; Romulus recoils. A defended overhead can hold guard through the reverse; a blocked reverse produces stronger defender knockback.
- **Guard pressure:** enemy gains a guard opportunity after three *complete* two-hit chains; player inputs remain unrestricted.
- **Training controls:** toggle dummy AI using **F** for testing.

**Prototype collision profiles:** up/down 80 × 45, left/right 25 × 100 rotated 90°. These are the values in the most recently uploaded player code. Other tuning values may be overridden by the Godot Inspector.

## How it was built

This project records the *reasoning*, not just the result. A particularly useful lesson: visual hit detection was eventually fixed with **two appropriately sized rectangles** after several more complicated approaches failed.

For a technical review, start here:

- **[Training Dummy milestone — mechanics, problems and solutions](docs/TRAINING_DUMMY_MILESTONE.md)**
- **[Development Bible — tested decisions and rules to reuse](docs/ROMULUS_DEVELOPMENT_BIBLE.md)**
- **[Video evidence and recording list](docs/VIDEO_EVIDENCE_INDEX.md)**

The reports distinguish finished features, rejected experiments, and work deferred to later development.

## Next development phase

Romulus's expanded player moveset, beginning with a backward dodge and blocked-attack recoil cancellation. Later work includes secondary weapons, additional enemies, bosses and level design.

## Tech and credits

**Engine:** Godot 4 · **Language:** GDScript · **Approach:** iterative gameplay prototyping.

The combat rules, gameplay decisions and playtesting are directed by the project designer. AI assistance has been used for code implementation, debugging, technical explanation and documentation.

Character artwork is based on the Universal LPC sprite ecosystem. Artwork belongs to its contributors and is subject to third-party licences; see [art credits](ART_CREDITS.txt). Character assets are not included publicly pending attribution/licensing review.

**Status:** Training Dummy behaviour milestone accepted through local developer playtesting. Source files in this repository should not be assumed to match the latest local build until the verified scene and script snapshot is committed. This is a development portfolio, not yet a packaged playable release.
