# Romulus — Problem Solving & Development Decisions

**Coverage:** 17 November–24 December 2026 (Sydney time)  
**Project:** Godot 4 / GDScript, 2D sword-combat prototype  
**Purpose:** A cumulative portfolio record of observed problems, design tensions, unsuccessful experiments, accepted solutions and transferable engineering lessons. This is a living log, not a replacement for the Development Bible or detailed milestone reports.

The project creator directs combat design, proposes mechanics, evaluates feel and performs local playtests; AI assistance supports implementation, debugging and documentation. Entries distinguish confirmed outcomes from historical experiments and deferred work. Exact dates are grouped by documented session where individual timestamps are unavailable. The log covers recoverable documented problems, not a guarantee that every transient editor error from every conversation was preserved.

## A. Movement, animation and first playable combat — 17–20 November

Source: original Combat Prototype Development Report v0.1 (17–20 November), retained in the project creator's records. Early settings below are historical; later entries supersede them.

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| A01 | Controller stick drift made Romulus face sideways during intended vertical movement. | Compared absolute X/Y strengths, used a minimum directional magnitude before facing changes and dominant-axis facing instead of reacting to every small horizontal value. | Creator confirmed keyboard/controller facing. Separate noisy input from intended direction. |
| A02 | Walking/idle updates immediately replaced the attack animation. | Added explicit `is_attacking`, an early return from movement and animation-finished handling. | Full attack plays; movement commitment is intentional. State priority matters more than repeatedly calling animations. |
| A03 | Slash looped indefinitely and felt sluggish. | Disabled looping and increased the six-frame slash from 8 to 16 FPS. | Single attacks end and feel faster. Art playback settings and gameplay state both matter. |
| A04 | LPC attack sheets showed an unequipped character, missing sword/clothing. | Selected equipped oversized slash and reverse-slash sheets and aligned six frames per direction. | Visible weapon and clothing retained; avoid assuming every sprite sheet has the same layers. |
| A05 | A 0.20 s post-animation combo window was too forgiving. | Replaced it with a final-frame continuation opportunity (nominal 62.5 ms at 16 FPS). | Creator accepted precise rhythm. Later a specific 0.15 s grace after a complete pair was introduced; do not confuse the historical change with the current rule. |
| A06 | Random early presses could still accidentally extend a chain. | Added `combo_broken`: early input invalidates continuation for that attack; a fresh sequence resets the flag. | Intentional timing rewarded rather than mashing. No automatic early input buffer. |
| A07 | Player appeared at the viewport corner. | Added Camera2D under Player. | Camera follows player; framing separated from world coordinates. |
| A08 | Brown dummy sprite extended beyond its physical boundary. | Enlarged the initial solid collision to 50 × 46 px. | Physical blocking worked in early tests. Later dummy geometry changed; inspect current scene rather than reuse historical size. |
| A09 | Vertical sword attacks detected the player itself. | Filtered `body == self` in the sword contact callback. | Removed self-hit output; filter targets before damage. |
| A10 | Sword area was active for an entire attack. | Initially restricted contact to frame indices 2–3; later refined to one impact frame per attack (see C01). | Reduced premature contacts; collision windows must match attack phase. |
| A11 | Visible sword reached farther than the sensor. | Early rectangle grew from 60 × 35 to 160 × 85 px. | Improved early reach but remained approximate; later oversized geometry was rejected (C02). |
| A12 | Repeated contact could apply damage more than once per swing. | Added `already_hit`, reset for fresh and chained attacks. | Intended hit count confirmed on one dummy. Per-enemy tracking for multi-target slashes remains deferred. |
| A13 | Independent and chained hits needed a measurable distinction. | Set overhead to 10 and reverse to 18 damage, clamped HP to zero and logged actual damage and remaining health. | A two-hit chain totals 28 versus 20 for two overheads. Console diagnostics provide evidence beyond animation. |

## B. Basic input recovery and impact feedback — 21–23 November

Sources: [Basic Attack Input v0.2](../Romulus_Basic_Attack_Input_Development_Report_v0.2.docx), [Hitstop & Impact Synchronisation](../Romulus_Hitstop_Impact_Synchronisation_Development_Report.docx).

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| B01 | Independent slashes could start almost as rapidly as accurate chains. | Introduced attack recovery derived from reverse animation duration; movement remains available once the slash ends. | Independent attacks carry an opportunity cost; successful chain inputs bypass that recovery. |
| B02 | Recovery restriction was applied to the wrong attack input branch, making chaining harder. | Tried 2× and 4× recovery multipliers without solving it. Inspected the two `attack_light` checks; moved the restriction from the active-chain branch to independent attack start. | Root cause was state routing, not the number. Preserve existing chain timing. |
| B03 | Ending a successful sequence could still impose the independent-slash penalty. | Added `successful_chain` tracking and distinct completion handling. | Creator confirmed delay on separate slashes, no unwanted chain delay, and available movement. Later chain-grace handling refined the exact end-of-pair behaviour. |
| B04 | Confirmed sword contact lacked impact weight and misses should not pause. | Apply red target flash and sprite-only hitstop on confirmed unblocked damage. Use `hitstop_active` to prevent overlapping freezes and restore previous sprite speed after timer. | Feedback is contingent on contact; do not freeze whole scene or ordinary misses. |
| B05 | 0.11 s hitstop became difficult to notice during guard testing. | Tested a deliberately obvious 0.40 s diagnostic freeze to confirm the mechanism fired, then chose 0.20 s. | Creator accepted the result; distinguish testing exaggeration from production tuning. |
| B06 | Block feedback must not look like successful damage. | Separate zero-damage guard branch from ordinary hitstop/red flash; apply attacker recoil instead. | Readable difference between a landed hit and a defended strike. |

Evidence: [before recovery](../gameplay/basic_attack_input/Slash_inputdelaybefore.mp4), [after recovery](../gameplay/basic_attack_input/Slash_inputdelayafter.mp4), [hitstop demo](../Romulus_Hitstop_ImpactSync_Final.mp4). Video shows pacing; rejected inputs were assessed through code and creator tests, not instrumented input traces.

## C. Directional collision, enemy pursuit, guarding and recovery — 23 November–7 December

Sources: [Training Dummy Milestone](TRAINING_DUMMY_MILESTONE.md), [Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md).

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| C01 | Sprite and impact timing disagreed, especially across directions. | Tried shifting down offsets, mapping up frames 3/4, activating extra frames, and checking overlap signals. Extra frames caused early damage. Returned to one active impact frame: overhead index 4, reverse index 2. | Timing follows impact, not windup; diagnose geometry and timing separately. |
| C02 | Blade missed visible contact on some sides; expanding it caused invisible far-away hits. | Tried long narrow moving strips, per-frame offsets, larger rectangles and all-frame collision. Inspected visible collision shapes and simplified to two direction-aware profiles: up/down 80 × 45, left/right 25 × 100 rotated 90°, appropriate offsets. | Creator accepted simpler solution. More detailed simulation was not inherently better. |
| C03 | Left/right reach tuning was misleading because the shape was rotated. | Accounted for the 90° rotation swapping the effective dimensions; checked world-space orientation. | Use actual geometry rather than interpreting unrotated width as forward reach. |
| C04 | Dummy knockback direction looked incorrect. | Coordinated root and Polygon2D offset; calculated direction from actual body global positions, not visual child position. | Directional knockback accepted. Separate presentation transform from physics transform. |
| C05 | Need a controllable opponent rather than a static target. | Added pursuit, stopping distance, windup/range/cooldown and F-key AI toggle while retaining damage diagnostics. | Reproducible static and live tests; harness is not final AI. |
| C06 | Enemy could attack too quickly after receiving a hit, disrupting reverse follow-through. | Cancel attacks on confirmed damage, invalidate pending async windup with `attack_id`, use recovery timer and tune Inspector override. | Creator accepted recovery behaviour. Delayed callbacks must check current state. |
| C07 | Extra hitstun (0.25 then 0.5 s) did not solve the relevant combo timing. | Removed trial and relied on existing recovery plus a distinct jail after overhead knockback. | Avoid duplicate states that solve the wrong problem. |
| C08 | Guard threshold counted three individual hits instead of three complete chains. | Disabled experimental forced-three-hit guard helper. Define one chain as overhead + reverse, three chains = six strikes. | Guard opportunity belongs to enemy pressure, not raw hit count. |
| C09 | Guard-pressure logic risked capping Romulus's combo after the third chain. | Reset enemy guard eligibility without limiting continued player attacks; retain specific 0.15 s completed-pair grace. | Player can continue accurate chains; enemy gets a legitimate defence opportunity. |
| C10 | Guard scheduling during active attack created state/timing complications. | Deferred queued guard experiment rather than forcing an unreliable patch into the dummy. | Open for future AI design; do not report as solved. |
| C11 | After normal knockback the enemy needed a brief vulnerability without suppressing legitimate guarding. | Implemented jailing after overhead displacement ends; movement and attacks locked, valid guarding still allowed. | Separates spatial displacement from recovery and guard eligibility. |
| C12 | Blocked overhead/reverse sequence needed coherent reactions. | Hold guard through the reverse after a blocked overhead; blocked reverse applies stronger defender displacement while zero damage and player recoil remain. | Distinct defended chain outcome; no ordinary hitstop. |
| C13 | Dummy script was accidentally pasted into player.gd; `$Polygon2D` was null and visual.color access failed. | Recovered known-good player code and verified correct scene/script assignments. | Creator confirmed recovery. Save both scripts/scenes and commit actual working code before major edits. |
| C14 | Script defaults did not always match observed gameplay. | Check scene Inspector overrides rather than assuming exported default values. Current backed-up Combat_room sets movement 110 and recovery 2.0 s versus defaults 65 and 0.150 s. | Running scene configuration is authoritative. |

Evidence: [collision before](https://github.com/user-attachments/assets/e14bc92a-6b2d-4508-9b58-dd737a5f0d6e), [after](https://github.com/user-attachments/assets/bab932d2-7f1e-466f-bf4e-affc2eaa3478), [guard before](https://github.com/user-attachments/assets/0c0ba796-670a-43ac-a578-9a87640f1ea9), [guard after](https://github.com/user-attachments/assets/ba69803d-4c4c-48d7-8881-7a21edd82a82), [jailing](https://github.com/user-attachments/assets/80499361-49bf-45a7-a267-31b3c5223271), [blocked chain](https://github.com/user-attachments/assets/8f7b1229-cd40-4cc2-a851-cd903a489225).

## D. Thrust input, commitment and strafing — 11 December

Source: [Thrust Moveset Milestone](THRUST_MOVESET_MILESTONE.md).

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| D01 | Adding hold-to-thrust conflicts with a slash that starts immediately on press. | Extracted `start_normal_slash()`; fresh taps resolve on release, holds enter preparation at 0.20 s. Existing active-chain and grace input branches retain priority. | Same button supports two distinct actions without discarding accepted chains. |
| D02 | Moving during preparation could change aim or walking could interrupt release. | Captured `thrust_direction` at entry, added dedicated preparing/releasing states, animation completion handling, direction vector helper. | Four-direction stance strafe and releases; protect committed states. |
| D03 | Initial precision window 0.35–0.50 s felt too early for a heavy attack. | Shifted to 0.80–0.95 s; normal and precision retain same release animation while precision adds forward movement. | Precision is deliberate timing and positioning, not a faster animation. |
| D04 | Hidden timing sweet spot is difficult to learn. | Identified power accumulation, glint and/or audio feedback as planned solutions. | Deferred; do not claim implemented cue. |
| D05 | Full-speed diagonal strafing in a static pose looked weightless. | Tuned 200 → 90 → 65 → 45 px/s, removed diagonal stance movement via dominant axis, preserved locked sword aim. | Accepted heavy directional movement; normal walking unchanged. |
| D06 | Static sliding still lacked footwork. | Tried cropped LegsSprite walk overlay; unwanted fist/sword pixels overlapped body, so removed it. Used sprite-only 3 px vertical bob, rhythm 7.0 tuned to 4.5. | Simple procedural presentation accepted; collision body unaffected. Dedicated art deferred. |

Evidence: [normal thrust](https://github.com/user-attachments/assets/82fc1d87-d0fc-45c8-91ec-24c7f986a171), [precision thrust](https://github.com/user-attachments/assets/fad68f8a-a9b5-4c0c-9b90-805c2e3451df), [strafing before](https://github.com/user-attachments/assets/7044bb93-d165-40eb-bbff-f861ad6e5a3f), [after](https://github.com/user-attachments/assets/bddbe4e7-873f-4c2c-96fa-39a28e86a2fd).

## E. Normal thrust and skewer — 13–14 December

Source: [Development Bible — historical normal thrust milestone](ROMULUS_DEVELOPMENT_BIBLE.md), current backed-up code.

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| E01 | Normal thrust needed its own impact consequences, not slash damage rules. | Narrow directional profile, contact on frame 1; direct thrust contact handler distinguishes guard and valid skewer. | Normal thrust has a distinct committed identity. |
| E02 | Embedding needed both bodies to remain engaged rather than separate freely. | Added explicit skewer/extraction states, cancelled enemy attack, collision-aware snap toward 15 px gap, player pause and enemy visual shake. | Creator accepted spacing and embedded state; real geometry can constrain snap. |
| E03 | A one-second automatic skewer timeout conflicted with deliberate commitment. | Removed finite timeout; 10 initial damage then 2 every 0.25 s, until opposite-direction extraction input or target death/removal. | Player chooses extraction; risky against other enemies. |
| E04 | Requiring dedicated art for lodged sword and extraction would add scope. | Reused paused impact frame with 3 px directional motion at rhythm 8, enemy sprite shake 2 px; extraction art where available or 0.25 s fallback. | Visual readability without moving collision bodies artificially. |
| E05 | Thrust release could leave player movement locked. | Added completion handling and animation-timeout fallback; restore idle, collision and state on finish. | Avoid reliance on one animation signal alone. |
| E06 | Guarded thrust must not embed or damage a defender. | Zero damage, no ordinary hitstop, player recoil pose and 0.30 s stagger; small defender push (80 initial speed) without forced guard reset. | Blocked release differs from blocked stance contact (later F/G entries). |

Evidence: [successful skewer](https://github.com/user-attachments/assets/3e95a91b-aae0-4edc-b49a-e2566996620f), [blocked thrust](https://github.com/user-attachments/assets/efa86b38-9286-48e1-96f2-77e114457a27).

## F. Precision thrust — 14–15 December

Source: [Precision Thrust Milestone](PRECISION_THRUST_MILESTONE.md), current source and Development Bible.

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| F01 | Centre versus edge impacts were inconsistent with fast elongated lunge geometry. | Tried distance tolerances, offsets, resizing and repeated overlap checks. Creator proposed dedicated 14 × 14 centre square and transverse width overlap instead of whole-area ratio. Trial 30% too generous; accepted 50%. | Geometry expresses gameplay consequences; distinguish contact from classification. |
| F02 | Fast motion and delayed overlap signals made contact sampling unreliable. | Direct shape queries before and after lunge movement; track enemy ID and process reactions once. | More reliable spatial sampling; edge forgiveness remains open. |
| F03 | Central target should travel with player without ordinary body obstruction. | Track one carried enemy independently, suspend its AI, move enemy before Romulus, release at end of active lunge into forward knockback. | Creator accepted carry; walls and multi-target spacing deferred. |
| F04 | Edge hits needed consistent direction rather than arbitrary lateral movement. | Fixed forward-plus-perpendicular vector, normalized to 45° according to enemy side. | Directional diagonal deflection accepted. |
| F05 | Guarded precision should displace without damaging or losing guard prematurely. | Preserve contact-time guard state during impact, cancel conflicting AI/guard timers, release to neutral stagger; no player block recoil. | Guarded and unguarded displacement use distinct damage rules. |
| F06 | Precision thrust should not grant blanket immunity on a miss. | Melee-only immunity begins after confirmed contact and lasts through active lunge; non-melee damage bypasses. | Risk before contact preserved; future counter immunity is a separate rule. |
| F07 | Carry was hard to judge on a featureless floor. | Added stationary 50 px grid as spatial reference. | Movement became easier to observe and record. |
| F08 | Contact reaction recovery needed tuning and charge testing needed easier access. | Shared precision stagger increased 0.15 → 0.40 s; diagnostic charge window 0.30–2.00 s later restored to 0.80–0.95 s. Lunge now 600 px/s × 0.25 s (nominal 150 px). | Restore intended settings after diagnostics; historical 45 px lunge no longer current. |

Evidence: [precision damage](https://github.com/user-attachments/assets/f42dff84-2908-4e43-b505-54b621a76515), [precision block](https://github.com/user-attachments/assets/7fd3868e-2a18-474f-9855-5ce3cfcf9d8b).

## G. Offensive stance contact — 15–16 December

Source: [Stance Interaction & Defensive System Milestone](STANCE_INTERACTION_DEFENSIVE_SYSTEM_MILESTONE.md).

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| G01 | Body-based contact required point-blank proximity despite extended sword. | Direct physics query with directional thrust shape, independent of player-body overlap. | Contact corresponds more closely to sword reach; detailed geometry deferred. |
| G02 | Input-hold delay made contact timing unintuitive. | Hold delay trials about 0.40 and 0.65 s; creator proposed timing actual continuous sword overlap. 0.25 s too fast; accepted 0.50 s per enemy, reset on loss of contact. | Observable spacing replaces invisible input timer. |
| G03 | Once-per-stance restriction or long enemy recovery would make pressure artificial. | Allow repeat contact after eligibility is restored; 5 damage and 300 px/s knockback, dedicated knockback state clears recovery/jail/cooldown when finished. | Enemy can return to threat naturally; no scripted follow-up. |
| G04 | Guarded contact could damage an enemy or have recoil animation overridden. | Check guard first, immediately exit preparation and return from movement handling, separate blocked contact function. | Guard now repels blade immediately, zero enemy damage/added displacement/stun. |
| G05 | Waiting 0.50 s against an established guard felt wrong. | Bypass normal contact delay only for guard, preserve ordinary offensive delay; 0.30 s player recoil recovery. | Different enemy states yield readable reactions. |

Evidence: [normal contact/skewer](https://github.com/user-attachments/assets/6cb8525d-3083-4af6-bde4-32a93c9b27b0), [blocked stance](https://github.com/user-attachments/assets/121c4592-5b15-492c-b633-17ff2801568b).

## H. Defensive stance, successive deflections and input timing — 15–16 December

Source: [Stance Interaction & Defensive System Milestone](STANCE_INTERACTION_DEFENSIVE_SYSTEM_MILESTONE.md).

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| H01 | Offensive contact, guard recoil and incoming defence compete within one stance. | Separate handlers; incoming active strike directly consumes preparation and negates damage. Keep offensive 0.50 s timer unchanged. | Defence is not a global contact-delay change. |
| H02 | Need readable first, second and third defensive reactions in four directions. | Created 12 directional poses; counter selects deflect_1, deflect_2 or disoriented; half-strength recoil (90), early disorientation lock. | Enemy unaffected except its ordinary attack recovery; player must prepare again. |
| H03 | Ordinary dummy attacks did not provide reproducible multi-strike timing. | C toggle for three-hit combo-only AI, F still toggles AI; orange before each strike, attack IDs cancel interrupted sequences. | Reliable test harness without forcing final AI design. |
| H04 | Recoil could move Romulus out of subsequent strike range; initial combo too quick. | Dummy follows during combo, increased warning 0.40 → 0.80 s and interval 0.45 → 0.80 s; 1.50 s combo cooldown. | Controlled timing and spacing for successive deflection tests. |
| H05 | Perceived delay led to attempts to remove all contact delay. | Recognised offensive timing was already correct; restored 0.50 s, separate incoming strike resolution. | Fix the relevant mechanism only; preserve accepted systems. |
| H06 | Checking `is_attacking` during sword contact triggered deflection early or during gaps. | Identified that orange is telegraph, not attack. Introduced `is_striking` and shared `execute_strike()` with maximum 0.12 s active range window, one resolution per strike. | Telegraph, strike and recovery are distinct; foundation for counter timing. |
| H07 | Deflection looked sped up because zero stagger let idle/walk overwrite pose. | Restored 0.15 s, tried 0.30 s, accepted 0.40 s for first two. | Animation recovery is not contact latency. |
| H08 | Third deflection permanently locked prototype before dodge existed. | 1.20 s disorientation countdown, no automatic exit; next positive accepted damage clears lock/count and restores neutral. | Vulnerability retained; temporary damage-based escape until recovery dodge. |
| H09 | Cumulative endurance made widely separated attacks progress to disorientation. | Rejected enemy-combo-dependent counting; tie continuation to player preparation. First trial reset on full recovery; too restrictive. | Player-driven, not enemy-script-driven defence. |
| H10 | Re-entry during stagger was too demanding. | Allow fresh Square press to cancel recovery directly into preparation, bypass ordinary 0.20 s hold threshold; require separate preparations for every deflection. | Holding indefinitely does not chain defence. |
| H11 | Increasing stagger to 0.60 s did not address time spent releasing Square. | Separate release-based 0.30 s timer from 0.40 s animation recovery. Initial timer still capped by recovery. | Distinguish input opportunity from physical lock. |
| H12 | Player needed a more generous opportunity even after visually returning to neutral. | Move re-entry branch outside stagger; 0.80 s window after release, preserve count on timely stance re-entry, reset on expiry. | Accepted neutral-reset and three-deflection demonstrations. |
| H13 | Iterative replacement left unreachable duplicate recovery code and redundant stance-knockback check. | Reviewed complete script, removed dead block and duplicated condition; backed up latest actual files. | Avoid accumulating stale logic; static verification is not runtime testing. |

Evidence: [neutral reset](https://github.com/user-attachments/assets/a9fa6989-c050-45a7-ae00-b6fcab1a4e16), [three deflections and damage recovery](https://github.com/user-attachments/assets/d413d082-3f5d-4ba1-ac98-4a08f0d6bece).

## L. Counter development — 21 December 2026

Source: 21 December designer-led session; [Normal & Precision Counter Technical Milestone](COUNTER_SYSTEM_MILESTONE.md). Entries identify reported bugs, design refinements and test-harness findings separately; final local source backup completed and both counter video links verified in the README.

| ID | Problem / observation | Investigation and solution | Result / lesson |
|---|---|---|---|
| L01 | Original flashy teleport/AoE/overhead counter did not suit grounded combat. | Rejected flashy proposal; chose continuous visible short slide, static sword pose, one targeted enemy and finite damage. | Accepted design; old AoE plan historical. |
| L02 | Timed button press would duplicate ordinary deflection; release could overlap skewer/precision thrust. | Use release of held Square only after eligible successful deflection; consume target/charge, prioritize counter in physics, disable ordinary sword collision. | Accepted; normal thrust timing remains independent. |
| L03 | Opening window after animation_finished delayed intended anticipation timing. | Moved arming to handle_stance_deflection immediately after sprite.play. The one-frame clip is not the gameplay recovery. | Rejected first trigger placement; corrected. |
| L04 | No dedicated slide animation; adding sprites risked modifying deflect_2. | Inspected scene, reused equipped thrust_oversize sheet (8×4; 192²); created four named non-loop two-frame animations, held frame 0 during movement and frame 1 at destination. | Accepted pose selection; actual uploaded Player.tscn confirms all four two-frame non-looping counter animations. |
| L05 | Counter movement could be mistaken for teleport or overlap enemy/walls. | Use target direction, pair-only collision exceptions, test_move path, physics motion, restore collision on success/cancel; rollback only on obstruction. | Headless position and restoration tested; actual walls/other bodies still need regression. |
| L06 | A counter opportunity or damage might repeat across physics/attack frames. | Consume window, reserve one target, cancel attack IDs, reset defensive endurance, clear state on completion. Two damage stages use one-shot marker. | Headless damage totals passed; no AoE. |
| L07 | Difficult to test precision against variable dummy behaviour. | B toggle: blue .50 s warning followed immediately by one strike, 1 s cooldown, guard suppressed; C orange combo and F AI retained. | Designer tested; mixed AI remains planned. |
| L08 | Counter initially stopped working once dummy HP reached 0. | Removed health gate in begin_counter_target; dummy is a reusable training target, keep feedback and clamp damage. | Zero-HP simulation passed; real enemy death remains per-entity future work. |
| L09 | First slide was too long/slow and defender got pushed away. | Duration .12→.08 s; exit gap 42→35 px; removed finishing pushback, retained target position. | Accepted local feel; large enemy exit clearance remains tuning. |
| L10 | One delayed damage event disconnected the sword movement from impact. | Split slide (10) on centre crossing using direction dot product and end pose (20 normal initially); Boolean prevents repeat. | Both stages tested; final perfect damage revised below. |
| L11 | Overlapping hit flash timers could erase second hit feedback. | Implement hit_flash_id generation check, invalidate previous flashes during perfect hitstop and restore visuals at end. | Preserved newer feedback. |
| L12 | Initial all-counter immunity was too generous for normal counter. | Only is_countering AND is_perfect_counter bypass incoming damage; normal hit processing does not clear in-flight target or collision exception. | Normal loses 7 HP, perfect ignores 7 in headless test. |
| L13 | Single fast ending lacked impact; holding sprite alone did not freeze scene. | Enemy-owned perfect hitstop freezes gameplay while target visual vibrates, ordinary timers pause; real-time frame loop resumes world and releases on exit. | Accepted visual feel; synthetic freeze/resume passed. |
| L14 | One timing grade did not distinguish anticipation from reaction. | Split into normal vs perfect; early experiments .15/.25, .10/.08, later visual-bound normal and strict perfect .08. | Design iterations, final values in milestone. |
| L15 | Normal counter window closed mechanically while deflection sprite still visible. | Separate strict perfect countdown from visible pose timer; normal opportunity stays until pose change, no counter_target clear on perfect expiry. | Designer reported fixed; late-release simulation passed. |
| L16 | Physical recovery blocked movement choice for full visual pose. | Split .10 s control lock from .30 s pose; stationary retains pose; meaningful movement cancels, stick drift ignored; release wins on same tick. | Movement cancel/normal-after-control simulations passed. |
| L17 | Normal and perfect had identical impact rewards. | Normal 30 total, short target-only .15 s stun, no knockback/global freeze/i-frames. Perfect 50 total, full i-frames, one-second freeze, .60 s stagger. | Final accepted balance, future tuning per enemy. |
| L18 | Perfect finishing hit was too fast and damage arrived all at once. | Split 40 finishing damage into four 10-HP ticks over 1 s; real-time cumulative rounding, catch-up and final remainder ensure exact total; keep player frame and dummy vibration until complete. | Headless HP 100→90→80→70→60→50, pause restored. |
| L19 | Global pause could let existing asynchronous attack timers advance or leave world stuck. | Normal combat timers process_always=false; strike loop checks paused; hitstop uses real clock and process_frame; owner exit cleanup releases pause. | Targeted pause/timer simulation passed; multi-enemy/pause menu regression pending. |
| L20 | Adding perfect damage produced undeclared identifier; normal damage had been overwritten to 40. | Screenshot confirmed counter_damage changed instead of new export. Restore normal 20, add perfect_counter_damage=40, pass selected value to target. | Fixed; syntax check passed. |
| L21 | Replacing hitstop signature yielded too few arguments for play_counter_impact(). | Pass finishing damage through finish_counter_target; remove duplicate immediate perfect damage and await tick routine. | Fixed; exact damage tests passed. |
| L22 | Player take_damage function was accidentally pasted into training_dummy.gd (15 undeclared-player-state errors). | Identified wrong script from editor screenshot, advised undo; rebuilt both complete commented scripts with correct owner-specific functions. | Reconstructed artifacts passed parser checks and targeted tests; local checkpoint pending. |
| L23 | Patch instructions caused indentation/search confusion and unnecessary manual rework. | Designer requested exact scene/tab, search unique identifier rather than new comment, indentation per line, explanatory comments; full function or full script only when explicitly requested. | Workflow decision; preserve learning-led incremental implementation. |
| L24 | First synthetic test harness failed because SwordHitbox/CollisionShape2D node name was missing; artificial input scheduling also leaked into normal input. | Corrected test fixture node names, isolated simulated input/frame scheduling and used held-release state for armed window; reran headless checks. | Harness issue not an observed local project bug; successful and late-release tests then passed. |
| L25 | Normal recovery and precise damage could unintentionally inherit ordinary dummy damage recovery (scene override 2 s). | Explicitly clear recovery/jail and cooldown on normal finish; set short stagger only; perfect clears ordinary recovery after ticks, retains separate .60 s stagger. | Headless reaction state checked; future enemy-specific durations deliberately configurable. |
| L26 | Potential multi-enemy target loss if normal counter is hit or if another enemy dies. | Preserve active counter target on normal damage; per-target reservation/exception instead of global mask; zero HP training correction separate from actual enemy death handling. | Synthetic incoming hit passed; multi-enemy/despawn stress tests still deferred. |

## M. Quickstep, dive roll and heavy i-frame test — 24 December 2026

The creator directed the animation feel and mechanics; targeted checks used the delivered standalone scripts and synthetic Godot fixtures. The successful local test is creator-reported. See [technical milestone](DODGE_SYSTEM_MILESTONE.md); the [24 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/4b212f870c4fd434bf06bad531d9b4dbb8648f06) and four README video links are now verified.

| ID | Problem / observation | Investigation and accepted solution | Result / lesson |
|---|---|---|---|
| M01 | X/Circle input conflict with future directional jump attacks. | Initially tried X tap for dodge and considered separate backflips. Reserved X for jump and assigned Circle to a shared dodge action; distinguish tap and hold with a 0.20 s discriminator. | Accepted; one action, two distinct commitments. Backflips not implemented. |
| M02 | Relative left/right weaving in a four-direction 2D sprite set did not map well to the available art. | Creator chose backsteps in the stick direction, with body facing opposite travel; tap without stick retreats relative to facing. Selected column 2 of running sheet, one frame each, 64 × 64 cells, 13 × 4 grid. | Accepted; name animations by travel not appearance. |
| M03 | Quickstep briefly snapped but did not travel. | Input acknowledgement alone was insufficient. Dedicated neutral-only state owns updates; hold frame; use collision-aware body displacement over remaining travel time, not a momentary animation or teleport. Apply visual rise/fall only to sprite. | Creator confirmed real distance and animation. Prevent ordinary movement from overwriting committed action. |
| M04 | Initial hop/travel too large; reducing too far made Romulus appear to check his backside. | Iterated duration, hop and distance; settled on reference 55 px / 0.22 s / 4 px, retain facing after travel. Added 0.08 s landing hold. | Creator called quickstep perfect. Preserve contrast with longer roll. |
| M05 | Hold dodge design originally allowed movement; risk of free stance cancels or permanent invulnerability. | Locked body during preparation, no attack/block/deflect; only release normally commits roll. One-shot 0.08 s readiness vibration from column 4 single pose, no continuous shake. I-frames start on actual release, not press/hold. | Creator confirmed prep worked. Current pose can change facing; independent selection on release is a future refinement. |
| M06 | Available sprites lacked a dedicated roll animation, especially up/down. | Reuse three existing poses and rotate manually rather than create new art. Refine right first, mirror left; for up/down swap middle frame with opposite-facing sprite and invert 180°. | Creator accepted four directions; use art economically without assuming sideways motion represents vertical tumbling. |
| M07 | First roll appeared sucked into a vacuum, floaty and slow like a somersault. | Tried ground dip, slower playback and longer recovery, then reduced arc. Creator clarified choreography: extended frame 0 dive with small lift, frame 1 immediate grounded tumble, frame 2 kneel. Separate travel from pose timing, keep initial rise small. | Earlier visual-only tweaks were insufficient; pose and motion need distinct phases. |
| M08 | Landing duration variable duplicated; screenshot showed 5.0 s declaration plus new 0.25 s declaration and parse error. | Keep one export for landing duration; specify exact addition/replacement location and indentation rather than adding duplicate declarations. | Creator corrected declaration. Use named search anchors and inspect existing variables before adding. |
| M09 | Large apparent leap despite small sprite offsets; square sprite cell was rotating around empty padding. | Creator identified the whole square versus silhouette issue. Calculate opaque-pixel bounds after scale and rotation; align to original foot plane; hold frame 0 longer, then lower frames 1 and 2 relative to original legs (6 px and 3 px sink). | Creator confirmed breakthrough and final grounded dive roll. Preserve initial footage for before/after evidence. |
| M10 | Recovery looked too abrupt or felt disconnected from animation. | Manual frame 2 kneel with 0.25 s vulnerable stationary recovery after 0.24 s travel; then reset offset/rotation and neutral. Keep i-frames independent of art duration. | Creator accepted ending pose. Recovery communicates commitment rather than extra immunity. |
| M11 | Unused local `collision` warning during roll implementation. | Final implementation actually branches on returned collision, terminates travel on obstruction, enters kneeling recovery, and restores control. | Avoid unused diagnostic variables and avoid forcing movement through walls. Full wall/multi-enemy regression remains open. |
| M12 | Testing dodges by outranging ordinary melee could not prove i-frames. | Add H-exclusive heavy radial attack: green 0.60 s then orange 0.20 s, instant 25 HP damage with 320 px radius; attack starts within 65 px, so one 160 px roll cannot simply escape. Same visual radius and range check; warning and linger do not damage. | Creator confirmed i-frames inside AoE work exactly as intended; targeted tests verified successful early and failed late rolls. |
| M13 | Ordinary deflection or melee-only immunity could mask dodge-test results; duplicate hits or canceled attack could leave circle. | Route heavy damage directly with type `"heavy"` instead of stance handler, use separate physics-driven heavy phases, one damage event, cleanup on mode switch/interruption. Preserve perfect-counter immunity and F/B/C. | Stance takes damage without deflection; one event; H toggle/damage interruption tested. Mixed-mode AI deferred. |

**Verification:** 11 heavy-test headless checks passed using the delivered player/dummy scripts; the quickstep/four-direction roll fixture also checked distances, pose progression and early/late protection. The actual full Combat Room was playtested by the creator, not independently re-run here. All four video links are published and the five actual files are synchronized at [24 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/4b212f870c4fd434bf06bad531d9b4dbb8648f06).

## I. Cross-cutting problem-solving principles

1. Start with a specific observed symptom and intended player experience. Separate mechanical bugs from changes to design.
2. Inspect state/branch ordering and actual collision geometry before tuning numbers. Diagnostic exaggeration can confirm a mechanism, but restore intended values.
3. Keep animation, hit detection, input windows, physical recovery and enemy state independent where their purposes differ.
4. Prefer the simplest implementation that meets the feel. Reject unnecessary sprite overlays, blade-tracing and duplicate stun states when simpler solutions work.
5. Use local test controls and visual references to isolate difficult interactions. Preserve original recordings and label before/after evidence honestly.
6. Protect accepted features by making targeted changes, reviewing full scripts when necessary and maintaining verified checkpoints.
7. Keep historical proposals distinct from current rules. Record unresolved issues instead of pretending they are solved.

## J. Open issues and next development

Not counted as completed fixes: detailed sword geometry and enemy-specific hurtboxes; per-target ordinary slash tracking; multi-enemy spacing and wall interactions; comprehensive attack cancellation and input-boundary regression tests; charge feedback; more robust enemy AI/guard scheduling; multi-enemy and frame-boundary counter regression; selective quickstep and roll/dive cancellation (neutral-only core dodges are accepted 24 December); disorientation recovery dodge; fixed preparation facing with separately selected release direction; jump/guard break; mixed AI. See [Precision Counter & Dodge Plan](PRECISION_COUNTER_AND_DODGE_PLAN.md).

## K. Maintenance template

For each new problem append: ID | date/session | observed symptom | intended behaviour | attempted hypotheses and rejected experiments | accepted change | validation/evidence | status (accepted, rejected, deferred, or unverified) | source checkpoint. Do not remove failed approaches solely because the final implementation works.

**Evidence boundary:** Findings reflect creator-led local testing, historical reports, static source review and targeted Godot 4.8 headless simulations of the reconstructed counter scripts (21 December). No external usability study, exhaustive regression suite or independent playable-build verification is claimed. Earliest report notes that original before/after recordings were not captured for initial iterations; do not retroactively label reconstructed footage as original. The [counter milestone](COUNTER_SYSTEM_MILESTONE.md) source checkpoint was synchronized 21 December; the latest verified actual source checkpoint is now 24 December. All five developer-uploaded files match the [24 December actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/4b212f870c4fd434bf06bad531d9b4dbb8648f06) byte for byte (`player.gd`, `training_dummy.gd`, `Player.tscn`, `Combat_room.tscn`, `project.godot`); the room was unchanged from the earlier checkpoint. Both actual scripts passed fresh Godot 4.8 headless syntax checks. The project maps dodge to joypad button 1 (Circle). In the saved player scene all four backsteps/preparations are single non-looping frames; right/up/down roll contain three frames, and left contains six with the intended first three left-facing frames used by code (extra three unused). All four counters retain two non-looping frames. No scene or code modifications were made to the uploaded versions. The scene retains dummy speed 110 px/s and recovery 2 s; no heavy overrides. Four video links are present in README; visual contents/durations not independently inspected. Original licensed sprite art remains excluded, so the complete actual Combat Room has not been independently executed. The earlier stance and counter checkpoints remain in Git history. Prior runtime simulation findings apply to reconstructed scripts; full-scene regression and independent video review remain outside this verification.

[Repository overview](../README.md) · [Development Bible](ROMULUS_DEVELOPMENT_BIBLE.md) · [Video evidence index](VIDEO_EVIDENCE_INDEX.md)
