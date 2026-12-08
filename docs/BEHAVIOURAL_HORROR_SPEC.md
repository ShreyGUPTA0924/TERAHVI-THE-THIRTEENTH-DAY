# BEHAVIOURAL_HORROR_SPEC.md — Deterministic Player-Habit Mirroring

## 1. Philosophy
Instead of relying on random scares, **TERAHVI** quietly tracks subtle, unscripted player behaviour inside the local save state and echoes those real habits back through **archival 1986/1993 recordings, environmental changes, and NPC remarks**.

## 2. Tracked Metrics (Local & Privacy-Respecting Only)

| Metric | How It Is Measured | Narrative / Horror Payoff |
| :--- | :--- | :--- |
| `mirror_stare_seconds` & `mirror_inspect_count` | Raycast/FOV cone onto covered mirror cloth while within 2.5m | Over successive visits (`>= 3`), the white cloth subtly creeps higher from the bottom edge (applied only off-camera between scenes). Day 9 Nagra tape may select Devendra's line: *"He stood near the mirror. He didn't move."* |
| `photo_1986_revisits` | Count of times player opens/zooms on 1986 family photo in Ledger | On revisit `>= 3`, the wooden toy car subtly shifts hands between the two boys in the photo texture swap. |
| `first_cupboard_opened` | Records `"left"` vs `"right"` when searching bedroom/study | Day 9 tape or Kamla comments naturally on *"always opening the left door first"*—accurate to the player's actual choice. |
| `hidden_door_hesitation_sec` | Time elapsed standing within 2m of unlocked hidden room before entering | If `>= 8.0s`, Day 9 archival playback selects Devendra observing: *"He stood outside the wooden panel and couldn't bring himself to turn the latch."* |
| `avg_walk_speed_ratio` | Moving average of walk vs sprint usage in corridors | In optional Day 6–10 corridor echoes, trailing footsteps match slow walking pace—and deliberately *refuse* to sprint if the player runs. |
| `tape_14_rewinds` | Number of rewinds on `14TH DAY` reel | At `>= 4` rewinds, subtle buried phrase emerges: *"Maine darwaza band kyun kiya?"* |

## 3. Hard Safety & Fairness Rules
1. **No Soft-Locks:** Essential clues (`CLUE_012`–`CLUE_022`) and endings never depend on obscure behavioural thresholds.
2. **Zero Telemetry:** All counters live solely inside `user://save_slot_X.json`; nothing is sent over network or read from outside Godot.
3. **Deterministic Selection:** When multiple behavioural variations exist, priority order (`hesitation` -> `mirror` -> `cupboard`) prevents erratic randomness across replays.
