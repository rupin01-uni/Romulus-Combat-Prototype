# Romulus — Precision Thrust Enemy Interaction Milestone

**Session:** 14–15 December 2026 (Sydney time)  
**Engine:** Godot 4 / GDScript  
**Status:** Developer playtested central carry, diagonal deflection and revised blocked reaction; collision forgiveness remains a tuning task.

## Objective
Extend the existing timed forward thrust into a positioning-dependent combat tool, without disrupting normal thrust/skewering or slash chains.

## The collision breakthrough
Initial distance-to-centre tests, directional offsets, width adjustments and repeated Area2D overlap checks gave inconsistent edge results. The designer proposed a separate 14 × 14 central square inside the training dummy, then a percentage-based overlap rule. Because the lunge rectangle is elongated, measuring its total area against a small square would misclassify central hits. The solution measures the transverse width overlap of the two world-space rectangles, perpendicular to the thrust direction. The first 30% threshold was too generous; 50% was accepted in local testing. A direct physics shape query samples the expanded hitbox before and after player movement. The result is recorded per enemy ID; a deflected enemy is not processed repeatedly.

**Design highlight:** The designer identified the geometric solution through iterative playtesting. The same hitbox can produce distinct positional reactions without separate player inputs.

## Implemented reactions
| Contact | Reaction |
|---|---|
| Central, unguarded | Interrupt attack if present; damage; carry with Romulus; release into forward knockback. |
| Off-centre, unguarded | Interrupt attack if present; damage; fixed 45-degree forward/outward deflection. |
| Central, guarding | Preserve guard during carry; no damage; release into neutral knockback/stagger. |
| Off-centre, guarding | Diagonal displacement without damage; guard preserved through lunge, then neutral recovery. |
| Miss | No enemy reaction or melee immunity. |

Romulus is vulnerable before confirmed contact. During the active lunge following contact, only melee damage is ignored; magic, heavy area attacks and other explicitly typed damage bypass this immunity. Blocked precision thrust does not cause player recoil. Enemy attack cancellation invalidates pending attack timers. Precision reactions can be tested with ordinary AI disabled.

## Current tuning
| Parameter | Value |
|---|---|
| Lunge speed | 600 px/s |
| Lunge duration | 0.25 s (nominal 150 px in unobstructed space) |
| Intended release window | 0.80–0.95 s |
| Temporary test release window | 0.30–2.00 s |
| Extra reach | 25 px |
| Precision hitbox width | 20 px |
| Centre square | 14 × 14 px |
| Minimum transverse overlap | 50% |
| Precision damage | 20 (provisional) |
| Knockback speed | 350 px/s |
| Neutral stagger | 0.40 s (increased from 0.15 s; shared by blocked and unblocked hits) |
| Training floor | 50 px grid, stationary world-space reference |

## Implementation and testing notes
- Single carried enemy is tracked separately from the per-enemy hit and deflection dictionaries. Carried enemy AI is suspended; move the enemy before the player to avoid ordinary body obstruction in open space.
- Use fixed forward plus perpendicular direction, normalized, for diagonal knockback in all four directions.
- The floor grid was added after movement was difficult to judge on a featureless background. It made carry visible and testable.
- Developer confirmed carry and diagonal movement worked, then accepted the increased stagger and overall result. Central versus off-centre classification still feels slightly unforgiving.
- No automated Godot execution or exhaustive four-direction regression testing was performed by the assistant. Final local source and scene files should be backed up separately; this report is not a source commit. No new video evidence was supplied for this session.

## Deferred work
Complete the primary moveset before multi-enemy carry/spacing, enemy-specific reactions, wall interactions and detailed collision tuning. Flame/impact presentation and release timing cues remain future polish. Restore intended precision timing after diagnostic tests. Freeform transitions and selected cancellation windows are a final prototype polish phase; stance-based combo priming is reserved for the full game.

[Repository overview](../README.md) · [Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md)
