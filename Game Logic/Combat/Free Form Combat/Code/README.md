# Code — Free Form Combat

**Creator-tested source backed up and verified.** [27 December free-form Session 1 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/d0db3e273675c8105790f224b218d2ca6a2ab6e3).

- [combat_logic.gd](combat_logic.gd) — exact 371-line shared rule component, reference copy. The adjacent `.gdignore` prevents Godot from importing this second copy of the globally named CombatLogic class.
- [Canonical runtime component](../../../../Scripts/Combat/combat_logic.gd) — use this version at `res://Scripts/Combat/combat_logic.gd`.
- [player.gd](../../../../player.gd) — 2,348 lines; adapter and character action execution.
- [Player.tscn](../../../../Player.tscn) — includes four blocked-slash poses.

[27 December free-form Session 1 actual-source checkpoint](https://github.com/rupin01-uni/Romulus-Combat-Prototype/commit/d0db3e273675c8105790f224b218d2ca6a2ab6e3). All three newly uploaded files match their committed Git blob hashes; existing project settings and training-dummy source also match the previously supplied files. Godot 4.8 headless syntax checks passed for the player, combat component and dummy; 33/33 targeted component checks passed for confirmed-hit transitions, reverse initiating hold and tap, chain preservation, precision timing and context consumption, separate instances, and blocked-slash dodge buffering. The four new blocked-slash animation poses are single-frame, non-looping at 5 FPS. The creator tested the actual game locally; the licensed sprite art and full playable scene were not independently run. Videos remain pending.

Data-cleaning measurement: the initial player script contained 2,404 lines; the current player has 2,348, plus 371 lines in the new component. This is a redistribution of responsibilities alongside new functionality, not a reduction in the combined number of lines. The source is preserved byte for byte. A few historical comments still mention third-input buffering or movement during recovery; these comments are outdated, not the executed rules. Correct them in a future deliberate cleanup; do not change the accepted source silently.

[Free Form Logic](../Free%20Form%20Logic.md) records current rules and validation.
