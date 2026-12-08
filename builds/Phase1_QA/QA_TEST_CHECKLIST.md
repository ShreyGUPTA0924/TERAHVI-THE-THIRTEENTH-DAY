# TERAHVI — Phase 1 Manual QA Acceptance Checklist

> **Tester Instructions:** Launch `TERAHVI_Phase1_QA.exe`, follow the guided route in `QA_README.md`, and mark each box after personal observation.

---

## A. Launch, Menus & Persistence
- [ ] `TERAHVI_Phase1_QA.exe` launches cleanly without requiring the Godot editor.
- [ ] Main Menu loads with Rawat Kothi backdrop (`Continue`, `New Game`, `Load Game`, `Settings`, `Credits`, `Exit`).
- [ ] Starting **New Game** loads directly into `Rawat Kothi` in first-person view.
- [ ] Pause Menu (`Esc`) opens/closes cleanly and releases/recaptures the mouse cursor.
- [ ] Saving to `slot_1`, exiting to Main Menu or restarting `.exe`, and clicking **Continue / Load Game** restores exact player position, orientation, open doors, inventory, clues, and Dehleez choices.

## B. First-Person Bodycam & Movement
- [ ] Zero third-person cameras or external cutscenes appear anywhere.
- [ ] Mouse look is smooth without jitter or inverted-axis bugs.
- [ ] Walking (`WASD`), Sprinting (`Shift`), and Crouching (`Ctrl`/`C`) feel grounded and human-paced.
- [ ] Staircase climbs smoothly without snagging or clipping through railings/floors.
- [ ] Looking straight down shows full body: torso sweater, arms, hands, legs, and boots.
- [ ] Mirror reflection in Zone 6 shows synchronized full-body movement, crouching, and arm pose.
- [ ] Door interactions (`[E]`) swing cleanly with sound and solid collision when closed.
- [ ] Study desk drawer (`[E]`) slides open/closed smoothly with latch click.
- [ ] Object inspection (`[E]` on newspaper, 1986 portrait, `14TH DAY` box) brings item smoothly to view and restores it on `[E]` / `Esc`.
- [ ] Picking up the **Old Brass Key** in the Kitchen removes it from the shelf and adds it to Inventory (`Tab`).

## C. Equipment & Subtle Clue Interaction Style
- [ ] Kerosene Lantern (`F` / Wheel) visibly lights nearby surfaces cleanly.
- [ ] MiniDV Camcorder (`V`) raises viewfinder HUD (`REC`, `2003-11-16`, `BATT 88%`) without replacing first-person control.
- [ ] Night Vision (`N` while camcorder is up) switches to green-grey IR mode with IR light.
- [ ] Portable Field Recorder (`Mouse Wheel`) equips in hand cleanly.
- [ ] Default reticle is a tiny `2 px` low-opacity dot (`4 px` on hover).
- [ ] Hovering within `2.2 m` shows only minimal `[E]` prompt and very subtle surface sheen—**no** bright outlines, **no** glowing markers, **no** floating icons.
- [ ] Prompts disappear when looking away, stepping back, or blocked by a closed wall/door.

## D. Guided 10-Zone Visual Quality Inspection
For each zone, verify textures load cleanly (no gray/checkerboard placeholders), no severe stretching, no Z-fighting flicker, no floating props, and plausible Kumaoni domestic scale:
- [ ] **1. Entrance & Dehleez:** Stone steps, wooden threshold, *Aipan* mat, shoes, front door.
- [ ] **2. Aangan Courtyard:** Open sky, stone/cement paving, water trough & brass vessel, bench, dust particles.
- [ ] **3. Main Living Room:** Diwan, table, newspaper, CRT TV, Nov 2003 calendar, 1986 portrait, light switch.
- [ ] **4. Dining Room:** Table, 6 chairs, steel *thalis*/glasses, brass jug, room proportions for 13 chairs later.
- [ ] **5. Traditional Kitchen:** Counter, pressure cooker, brass/copper pots, masala *dabbas*, broom, Old Brass Key.
- [ ] **6. Puja Room & Mirror Alcove:** *Puja* platform, brass *diyas*, corridor mirror & draped white cotton cloth.
- [ ] **7. Protagonist's Bedroom (Upper West):** Bed, blanket, cupboard, desk, books, window.
- [ ] **8. Staircase & Upper Gallery:** 14 steps, upper landing continuity, courtyard railings.
- [ ] **9. Devendra's Study (Upper East):** Writing desk, sliding drawer, Nagra IV-S recorder, `14TH DAY` reel box, landline, desk note, archive shelves.
- [ ] **10. Storeroom & Sealed Cavity:** Trunks, almirah, sealed plaster patch & floor curb.

## E. Graphics Configurations (All 5 Modes)
- [ ] **1. Mobile — 720p Low:** Launches cleanly, noticeable shadow/scale adjustment, stays fluid; persists after restart.
- [ ] **2. Mobile — 1080p Medium:** Crisp lighting/shadows, smooth framerate; persists after restart.
- [ ] **3. Mobile — 1080p High:** Full shadows & grain/optics enabled; persists after restart.
- [ ] **4. Compatibility (`--rendering-method gl_compatibility`) — 720p Low:** Launches cleanly, mirror & optics work without artifacts; persists after restart.
- [ ] **5. Compatibility — 1080p Medium:** Playable performance, zero shader errors.

## F. Audio & Subtitles
- [ ] Stone footsteps play in *Aangan* / ground floor; warmer wood footsteps play upstairs / in study.
- [ ] Courtyard ambience (wind, distant temple bell, faint dog), Kitchen tone, and Study wall-clock tick + 50Hz hum shift cleanly by 3D distance/room.
- [ ] Nagra IV-S UI (`[E]` in Study) plays all 4 stems in sync; Scrubbing, Rewind/FF, 4 sliders, 50Hz Notch, Voice Bandpass, and Splice Repair button all audibly work.
- [ ] Settings Audio sliders (`Master`, `Environment`, `Effects`, etc.) audibly adjust volume.
- [ ] Subtitles appear cleanly and toggle/resize via Settings.
