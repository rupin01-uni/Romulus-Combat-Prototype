# Romulus Combat Prototype — Video Evidence Index

**Milestone:** Training Dummy Behaviour (accepted by developer, 7 December 2026)  
**Status:** Documentation published; media links pending file upload.

This index separates **recordings confirmed present in the current conversation files** from **recordings reported as saved on the developer's computer**. A filename here does not mean a video has been pushed to the repository.

## Recordings available in the current conversation

| File | Purpose | GitHub status |
|---|---|---|
| `Slash_inputdelaybefore.mp4` | Before: early slash input-delay behaviour | Not uploaded to GitHub |
| `Slash_inputdelayafter.mp4` | After: slash input-delay refinement | Not uploaded to GitHub |
| `Romulus_Hitstop_ImpactSync_Final.mp4` | Final hitstop and impact-sync demonstration | Not uploaded to GitHub |

These are earlier combat-prototype recordings, **not verified substitutes for the final training-dummy milestone**.

## Developer's locally reported training-dummy recordings

| Expected filename | Demonstrates | Verification status |
|---|---|---|
| `Romulus_GuardRhythm_Before.mp4` | Guard pressure before adjustments | Name mentioned in development; file not provided here |
| `Romulus_EnemyGuard_After.mp4` | Guard reaction after adjustment | Name mentioned; file not provided here |
| `Romulus_Knockback_Directional_Fixed.mp4` | Correct directional knockback | Name mentioned; file not provided here |
| `Romulus_BlockedAttack_Recoil.mp4` or `Enemyguardknockback.mp4` | Blocked sword recoil | Exact local filename needs confirmation |
| `Romulus_Enemy_Pursuit_Attack.mp4` | Detection, chase and windup attack | Name mentioned; file not provided here |
| `Romulus_Enemy_Guard_Behaviour.mp4` | Guard eligibility and reactions | Name mentioned; file not provided here |
| `Romulus_SwordCollision_Before.mp4` | Collision before simplification | Recording not confirmed |
| `Romulus_SwordCollision_After.mp4` | Simplified two-profile hitbox, accepted | Recording confirmed by developer; file not provided here |
| `Romulus_TrainingDummy_Complete.mp4` | Final dummy showcase | Suggested; recording not confirmed |

## What the final showcase should demonstrate

1. Four-direction normal/reverse sword contact, with impact frames and appropriately sized collision profiles.
2. Unblocked overhead (10 damage, knockback) and reverse (18 damage, no further normal knockback).
3. Jailing/recovery: dummy cannot move or attack during the lock.
4. Blocked overhead → guarded reverse, no damage, stronger guarded-reverse knockback and Romulus block recoil.
5. Guard opportunity after three **complete** (two-swing) chains; Romulus can continue inputs.
6. Pursuit, windup attacks, training-mode AI toggle (F).

## Publishing media

- Review footage first to avoid exposing personal information, desktop notifications or unrelated windows.
- Place curated clips in `media/` if they fit GitHub's size constraints; otherwise use Git LFS or external video hosting.
- Add actual links **only after verifying that each video exists at the destination**.
- The authoritative working Godot project/scripts and scene settings should be committed separately from this documentation. Do not treat a reconstructed chat script as a verified snapshot of the local working build.

See [Training Dummy Milestone Report](TRAINING_DUMMY_MILESTONE.md) and [Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md).
