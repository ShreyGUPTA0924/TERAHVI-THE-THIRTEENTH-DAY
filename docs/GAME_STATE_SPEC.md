# GAME_STATE_SPEC.md — Central Narrative, Day Loop & Save State Architecture

## 1. Overview
`GameState` (Godot Autoload singleton in `systems/state/game_state.gd`) owns all deterministic progression flags, day/time phase, discovered clues, *Dehleez* history, *House Ledger* revisions, behavioural counters, and ending eligibility.

## 2. Core State Schema (JSON-Serializable Save Format)

```json
{
  "schema_version": 1,
  "current_day": 1,
  "time_block": "EVENING",
  "location_id": "rawat_study",
  "discovered_clues": ["CLUE_001", "CLUE_003"],
  "story_flags": {
    "aipan_extra_line_drawn": true,
    "corridor_vent_sealed": false,
    "wall_breached": false,
    "second_register_read": false,
    "archive_burned": false
  },
  "dehleez": {
    "nightly_choices": { "2": "SILENT" },
    "dev_unlocked": false,
    "announced_dev_once": false
  },
  "house_ledger": {
    "unlocked_entries": [],
    "applied_rewrites": [],
    "map_bedroom_label": "MY BEDROOM"
  },
  "behaviour": {
    "mirror_stare_seconds": 0.0,
    "mirror_inspect_count": 0,
    "photo_1986_revisits": 0,
    "first_cupboard_opened": "",
    "hidden_door_hesitation_sec": 0.0,
    "avg_walk_speed_ratio": 0.0,
    "tape_14_rewinds": 0
  },
  "ending_requirements": {
    "landslide_names_found": 0,
    "full_1986_interview_unlocked": false,
    "both_birth_records_found": false,
    "nagra_4stem_completed": false
  }
}
```

## 3. Time-of-Day State Machine
Each playable day (`1` through `13`) advances strictly through narrative beats—never an arbitrary real-time stress clock:
- `MORNING` (pale winter sun, household routine, bazaar/village trips)
- `AFTERNOON` (errands, temple/school visits, dialogue investigations)
- `EVENING` (dusk mist, lamp lighting, family dinner, Kamla sunset rules)
- `NIGHT` (after 11:30 PM, *Dehleez* threshold check active, Nagra study forensics, quiet anomalies)

## 4. House Ledger Silent Mutation Rules
1. Never mutate clues required to finish the game (`CLUE_012`–`CLUE_022` stay readable once collected).
2. Rewrites only alter **subjective diary phrasing** and **room map labels** when a defined `story_flag` triggers (e.g., `dehleez_silent_n2` -> inserts midnight entry; `day_12_start` -> relabels `MY BEDROOM` -> `GUEST ROOM` -> `DEV'S ROOM` on successive map opens).
3. Zero glitch particles, sound stingers, or toast notifications during a rewrite—silence creates true unease.

## 5. Ending Evaluation Logic (Day 13)

| Ending ID | Title | Unlock & Selection Rule |
| :--- | :--- | :--- |
| `ENDING_TRUTH` | **The Name Returned** | Player rejects archive destruction, retains records (`CLUE_014`, `CLUE_015`, `CLUE_020`, `CLUE_021`), chooses **Report to Highway Outpost** with Meera, and accepts `DEV` at the final dialogue. |
| `ENDING_DENIAL` | **The Last Rawat** | Player chooses **Burn the Archive** in the study/courtyard on Day 13 and tells Dadi `"Main Aarav hi rahunga."` |
| `ENDING_COMPLETE` | **Terahvi** *(Hidden Complete)* | Requires: `landslide_names_found == 13`, `full_1986_interview_unlocked == true`, `both_birth_records_found == true`, `nagra_4stem_completed == true`, `dehleez.announced_dev_once == true`. Player speaks `Dev` at the ceremony, refuses to sit in the 13th chair, and places the warm 1986 sweater upon it. |
