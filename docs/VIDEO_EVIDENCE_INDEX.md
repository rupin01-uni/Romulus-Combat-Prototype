# Romulus Combat Prototype — Video Evidence Index

**Milestones:** Training Dummy Behaviour (7 December 2026) and player-side Thrust Moveset (11 December 2026).  
**Evidence status:** The [README](../README.md) embeds eleven training-dummy clips, two thrust clips, and links three earlier development recordings. The two thrust clips were published on 11 December 2026.

## Thrust moveset demonstrations — received 11 December 2026

[Read the Thrust Moveset design and implementation report](THRUST_MOVESET_MILESTONE.md).

| Recording | Duration | Size (MiB) | Purpose | Publication status |
|---|---:|---:|---|---|
| [Normal Thrust.mp4](https://github.com/user-attachments/assets/82fc1d87-d0fc-45c8-91ec-24c7f986a171) | **9.37 s** | **3.77** | Show stationary thrust preparation/release gameplay | **Embedded in README** |
| [Precision Thrust.mp4](https://github.com/user-attachments/assets/fad68f8a-a9b5-4c0c-9b90-805c2e3451df) | **18.20 s** | **7.78** | Show timed-release lunge and directional movement | **Embedded in README** |

**Both videos are embedded and playable in the [Thrust Attack — Gameplay Demonstrations section of the README](../README.md).** These clips are not evidence of enemy damage, stagger, sword embedding, synchronized enemy push or final knockback (Enemy Behaviour Part 2).

## Thrust-stance strafing — BEFORE / AFTER (11 December 2026)

[Development decisions and tuned movement settings](THRUST_MOVESET_MILESTONE.md#11-thrust-stance-strafing-polish--11-december-2026).

| Recording | Duration | Difference shown | Publication status |
|---|---:|---|---|
| [Romulus_ThrustStrafing_BEFORE.mp4](https://github.com/user-attachments/assets/7044bb93-d165-40eb-bbff-f861ad6e5a3f) | **14.3 s** | Initial sliding with faster movement and diagonals | **Embedded in README** |
| [Romulus_ThrustStrafing_AFTER (compressed).mp4](https://github.com/user-attachments/assets/bddbe4e7-873f-4c2c-96fa-39a28e86a2fd) | **30.1 s** | Heavy 45 px/s, no diagonals, slow 3-px bob at 4.5 rhythm | **Embedded in README** |

Both clips are [embedded and playable in the README](../README.md). The AFTER recording was compressed for the GitHub attachment; the original is preserved separately. An experimental cropped-leg overlay was discarded due to fist/sword overlap.

## Received training-dummy recordings

| Recording | Duration | Size (MiB) | What it is intended to show |
|---|---:|---:|---|
| [Romulus_GuardRhythm_Before.mp4](https://github.com/user-attachments/assets/0c0ba796-670a-43ac-a578-9a87640f1ea9) | 14.7 s | 6.1 | BEFORE: guard rhythm and pressure |
| [Romulus_EnemyGuard_After.mp4](https://github.com/user-attachments/assets/ba69803d-4c4c-48d7-8881-7a21edd82a82) | 15.4 s | 6.5 | AFTER: guarding adjustment |
| [Romulus_SwordCollision_Before.mp4](https://github.com/user-attachments/assets/e14bc92a-6b2d-4508-9b58-dd737a5f0d6e) | 18.0 s | 7.7 | BEFORE: hitbox detection issues |
| [Romulus_SwordCollision_After.mp4](https://github.com/user-attachments/assets/bab932d2-7f1e-466f-bf4e-affc2eaa3478) | 16.0 s | 6.7 | AFTER: simplified collision profiles |
| [Romulus_Knockback_Directional_Fixed.mp4](https://github.com/user-attachments/assets/c9b56efa-c7f0-4abd-994f-d0eb13411983) | 25.6 s | 11.0 | Directional enemy knockback |
| [Enemyguardknockback.mp4](https://github.com/user-attachments/assets/c9e16b05-c2a2-41ea-9fd4-c687e2817da8) | 11.2 s | 4.6 | Guard-impact knockback/recoil |
| [Romulus_Attack_Interruption_Recovery.mp4](https://github.com/user-attachments/assets/935e3329-177d-48e8-a4fd-2d5b266bb14a) | 20.0 s | 8.6 | Attack interruption and recovery |
| [Romulus_Enemy_Pursuit_Attack.mp4](https://github.com/user-attachments/assets/a13cb308-b23e-4904-a9e1-55e6a3e235a6) | 14.8 s | 6.2 | Enemy pursuit and attack |
| [Romulus_Enemy_Guard_Behaviour.mp4](https://github.com/user-attachments/assets/4db11d49-5d14-4957-8da9-c03297381da9) | 29.4 s | 12.8 | Enemy guarding behaviour |

**Total evidence for this milestone:** 9 clips (about 2 min 45 sec). All are embedded in the README using GitHub attachment URLs; these are not separate version-controlled repository files.

## Final combat reaction recordings (new)

Two short recordings were received and embedded directly in the GitHub README.

| Recording | Duration | File size | Purpose | GitHub status |
|---|---:|---:|---|---|
| [Romulus_Jailing_Final.mp4](https://github.com/user-attachments/assets/80499361-49bf-45a7-a267-31b3c5223271) | 11.57 s | 4.8 MiB | Jailing, temporary movement/attack lock after knockback | Embedded |
| [Romulus_BlockedChain_Knockback_Final.mp4](https://github.com/user-attachments/assets/8f7b1229-cd40-4cc2-a851-cd903a489225) | 6.70 s | 2.6 MiB | Guard held through overhead/reverse, stronger defender knockback | Embedded |

Both files are embedded below the matching **Final combat reactions** headings in the README.

## Earlier combat-development footage

The following three additional recordings were available separately in conversation context but are outside the nine-file training-dummy batch:

- `Slash_inputdelaybefore.mp4` — BEFORE slash input-delay (17.0 s; 7.2 MiB)
- `Slash_inputdelayafter.mp4` — AFTER slash input-delay (13.1 s; 5.5 MiB)
- `Romulus_Hitstop_ImpactSync_Final.mp4` — final hitstop/impact sync (17.7 s; 7.5 MiB)

## Recommended repository media paths

The nine clips are embedded as GitHub user-attachment URLs in the [README](../README.md). Two larger recordings were compressed before attachment. GitHub attachments are not version-controlled source media; retain originals locally.

## Mechanics covered in the milestone

- Normal overhead: 10 damage with knockback
- Reverse: 18 damage, without normal knockback
- Guard: prevents damage, Romulus recoils
- Blocked overhead can hold guard through reverse; blocked reverse pushes the defender farther away
- Damage interrupts dummy attacks; recovery and jailing stop movement/attacks
- Guard opportunity after three complete overhead/reverse chains, without capping player input
- Simplified directional sword collision; collision active at overhead frame 4 and reverse frame 2
- Dummy detection/pursuit/attack, F-key training-mode toggle

**Do not infer that a particular mechanic has been visually verified solely from a filename.** Review the clip before making portfolio claims.

## Related documents

- [Training Dummy Milestone Report](TRAINING_DUMMY_MILESTONE.md)
- [Romulus Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md)

## Remaining portfolio maintenance

1. Preserve original high-quality MP4 files locally; GitHub attachments are publication copies, not a versioned backup.
2. Commit a verified snapshot of the working Godot scenes and scripts. Do not substitute scripts reconstructed from chat for the locally tested project.
3. Optionally add a 30–60 second highlights reel in a future milestone.

