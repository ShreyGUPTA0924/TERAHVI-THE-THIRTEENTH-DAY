# DEHLEEZ_SYSTEM_SPEC.md — The Midnight Threshold Mechanic

## 1. Narrative & Gameplay Purpose
The **Dehleez** (main carved timber threshold of Rawat Kothi) enforces the family's fictional private rule: after midnight (`23:59`–`04:30`), no resident crosses without speaking their name aloud. It turns ordinary nighttime movement into a recurring psychological choice.

## 2. Trigger Conditions
- **Active Window:** `time_block == "NIGHT"` from Day 2 through Day 12.
- **Physical Collider:** An `Area3D` trigger spanning the main courtyard doorway (`dehleez_trigger`) paired with a subtle look-down/threshold prompt when approaching from either side.

## 3. Player Choices & Unlock Rules
1. **`ANNOUNCE "AARAV"`** *(Available Day 2+)*
   - Plays Dev's calm spoken line (`"Aarav."`).
   - Increments `house_aarav_familiarity` counter.
   - **Day 10 Scripted Override:** When the player clicks `Announce "Aarav"` on Day 10, the house audio bus plays Dev's exact voice speaking `"Aarav"` from *beyond the door* **0.5 seconds before** the player's vocal clip fires.
2. **`REMAIN SILENT`** *(Available Day 2+)*
   - Player slips across without voice prompt.
   - Triggers subtle social coldness next morning (`morning_formality_level += 1`): Dadi addresses player briefly as `"Mehmaan"` / `"Guest"` before correcting herself; Kaka avoids eye contact.
   - On Day 2 Night, triggers the first silent *House Ledger* auto-entry (`"I entered the courtyard after midnight."`).
3. **`ANNOUNCE "DEV"`** *(Locked Days 2–10; unlocks late Day 10 after Kaka's hint & Day 11 Panditji/Kamla revelations)*
   - On Day 12 Night, speaking `"Dev"` at the threshold triggers a dry mechanical wooden latch sound (`latch_drop.wav`) on the deep basement passage door (`locked_12_days -> unlocked`).
   - Required flag (`announced_dev_once`) for **Ending 3 (`TERAHVI`)**.

## 4. Godot Signal Interface (`systems/dehleez/dehleez_controller.gd`)
- `signal threshold_crossed(day: int, choice: String)`
- `signal preemptive_voice_triggered(day: int)`
- `signal sealed_latch_released(door_id: String)`
