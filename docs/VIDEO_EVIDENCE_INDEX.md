# Romulus Combat Prototype — Video Evidence Index

**Milestone:** Training Dummy Behaviour, accepted December 7, 2026.  
**Evidence status:** Nine milestone videos received and verified as readable MP4 files in the ChatGPT conversation. **The MP4 bytes are not yet present in GitHub.** No video link is claimed until GitHub confirms it.

## Received training-dummy recordings

| Recording | Duration | Size (MiB) | What it is intended to show |
|---|---:|---:|---|
| `Romulus_GuardRhythm_Before.mp4` | 14.7 s | 6.1 | BEFORE: guard rhythm and pressure |
| `Romulus_EnemyGuard_After.mp4` | 15.4 s | 6.5 | AFTER: guarding adjustment |
| `Romulus_SwordCollision_Before.mp4` | 18.0 s | 7.7 | BEFORE: hitbox detection issues |
| `Romulus_SwordCollision_After.mp4` | 16.0 s | 6.7 | AFTER: simplified collision profiles |
| `Romulus_Knockback_Directional_Fixed.mp4` | 25.6 s | 11.0 | Directional enemy knockback |
| `Enemyguardknockback.mp4` | 11.2 s | 4.6 | Guard-impact knockback/recoil |
| `Romulus_Attack_Interruption_Recovery.mp4` | 20.0 s | 8.6 | Attack interruption and recovery |
| `Romulus_Enemy_Pursuit_Attack.mp4` | 14.8 s | 6.2 | Enemy pursuit and attack |
| `Romulus_Enemy_Guard_Behaviour.mp4` | 29.4 s | 12.8 | Enemy guarding behaviour |

**Total received for this milestone:** 9 clips, approximately 89 seconds? No — the combined duration is **165.1 seconds** (about 2 min 45 sec) and approximately 70 MiB. These are uploaded conversation attachments, **not committed repository assets**.

## Earlier combat-development footage

The following three additional recordings were available separately in conversation context but are outside the nine-file training-dummy batch:

- `Slash_inputdelaybefore.mp4` — BEFORE slash input-delay (17.0 s; 7.2 MiB)
- `Slash_inputdelayafter.mp4` — AFTER slash input-delay (13.1 s; 5.5 MiB)
- `Romulus_Hitstop_ImpactSync_Final.mp4` — final hitstop/impact sync (17.7 s; 7.5 MiB)

## Recommended repository media paths

Upload verified clips as `media/training-dummy/<original-filename>.mp4`. Preserve filenames to match this index and BEFORE/AFTER comparisons. GitHub web uploads can accept individual files of this size; GitHub Desktop or Git CLI is also suitable. Do **not** add links until upload completes.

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

## Pending publishing actions

1. Upload actual MP4 files to the repo (or use approved video hosting) and verify file URLs.
2. Update this index with clickable links and optionally embed selected highlights into the README.
3. Commit the exact local Godot scenes and scripts separately: chat-reconstructed scripts are **not** a verified archive of the running local build.
