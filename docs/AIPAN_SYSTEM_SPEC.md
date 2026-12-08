# AIPAN_SYSTEM_SPEC.md — Threshold Art & Household Complicity Mechanics

## 1. Cultural & Narrative Framing
- **Traditional Aipan:** Authentic Kumaoni ritual art painted using *geru* (red ochre clay base) and *biswar* (white rice-flour paste) on thresholds and *puja* spaces for auspicious occasions. Never framed as dark magic or cursed art.
- **Fictional Story Element:** On Day 2, after guiding Aarav through a genuine-feeling traditional border, Dadi asks him to paint **one extra straight white line (*rekha*)** beneath the border—a private boundary mark Devendra invented in 1986 to demarcate the sealed lower passage.

## 2. Interactive Mechanics (`systems/interaction/`)

### A. Day 2 — Preparing & Drawing the Aipan
1. **Material Gathering:** Player collects *geru* bowl and *biswar* (rice paste) cup from Dadi in the kitchen.
2. **Guided Brush Strokes (First-Person Look-Down View):**
   - Step 1: Apply red *geru* rectangle smoothly over the damp slate step (mouse drag / hold LMB along guide).
   - Step 2: Trace the traditional white lotus/geometric border dots using steady pointer movement.
   - Step 3: Dadi interrupts verbally (*"Neeche ek seedhi rekha bhi kheench de, beta"*). Player draws the **straight line** beneath the motif (`story_flags.aipan_extra_line_drawn = true`).

### B. Day 3 — Corridor Plaster Sealing (Complicity Task #2)
- Player mixes cement/lime in a steel bucket, scoops onto a trowel, and physically fills 3 plaster gaps + **the hidden ventilation slit** behind the corridor cupboard (`corridor_vent_sealed = true`).
- On Day 7, cracks appear along those exact coordinates, allowing chisel removal.

### C. Days 5 & 13 — Chairs, Brass Vessels & Ritual Offerings
- **Day 5:** Carrying wooden chairs into position; subtle audio cue when dragging chair #13 near the wall.
- **Day 13:** Placing 13 steel *thalis*, brass *diyas*, white cloth, and flowers in full first-person physical placement (carry-and-set animations with visible player hands).
