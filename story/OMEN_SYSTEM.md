# TERAHVI — Omen & Cultural Distinction System (`OMEN_SYSTEM.md`)

> **Core Design Mandate:** Traditional Indian/Kumaoni beliefs and household customs must be depicted with cultural respect and psychological nuance. **Not every superstition turns out to be supernatural.** Different characters hold different attitudes toward them, and the horror arises from the player's growing inability to tell coincidence from pattern.

---

## 1. Ground Rules for Cultural Representation

1. **No False "Black Magic" Framing:** Authentic Kumaoni *Aipan* and Hindu funeral/mourning practices are never framed as evil, cursed, or occult. Where the story requires an eerie boundary mechanic, it is explicitly tied to **Devendra Rawat's private, fictional modifications** (e.g., his straight *rekha* beneath the *Aipan*, or his private 1986 register).
2. **No Universal Generalizations:** Beliefs like stopping for a black cat or avoiding sweeping after dusk vary widely across Indian households, regions, and generations. They are presented specifically as **Kaka and Dadi's household worldview**—not universal Kumaoni dogma.
3. **Coincidence vs. Contamination:** Some omens (like the black cat on Day 1) remain completely mundane. Others overlap ambiguously with the Rawats' hidden guilt.

---

## 2. The Seven Recurring Omens

| # | Omen / Custom | Cultural Context & Worldview | In-Game Implementation | Supernatural or Mundane? |
| :-: | :--- | :--- | :--- | :--- |
| **1** | **Black Cat Crossing the Path** | Associated in various Indian folk traditions with delaying a journey until someone else crosses first (never universal; Kaka treats it seriously). | **Day 1** (Mountain road in Ambassador—causes delay reaching *ghat*) & **Day 2** (Bazaar lane). Player can choose to wait respectfully with Kaka or step forward impatiently. | **100% Mundane.** The cat is just a cat—yet Kaka uses it to stall Aarav on Day 1, blurring superstition with guilt. |
| **2** | **Stepping on Discarded *Nimbu-Mirchi*** | Lemon-and-green-chilli charms are commonly hung at shops/doorways against *nazar* (evil eye); discarded ones at crossroads are traditionally avoided. | **Day 2:** Player accidentally crushes one in the bazaar. **Day 4:** Player can choose to step over a fresh one (Meera notices the behavioural change). | **Ambiguous.** On Day 2, a crushed charm appears inside the Rawat threshold later—possibly tracked on Aarav's own shoe mud, or placed as a subtle warning. |
| **3** | ***Nazar Utarna*** (Salt & Chillies) | Common household protective gesture performed by elders when someone returns unsettled or after long absence. | **Day 2 / Day 5:** Dadi circles salt and red chillies around Aarav's head and disposes of them outside; warms the family relationship and makes Dadi feel deeply human. | **100% Mundane & Loving.** Shows Dadi genuinely cares for Dev's wellbeing even while hiding the truth. |
| **4** | **Sneezing Immediately Before Departure** | Some traditional households pause and sit briefly (*"baith jao, paani piyo"*) before leaving if someone sneezes at the doorway. | **Day 4 / Day 6:** Dadi or Kaka makes Aarav pause for 10 seconds before heading to the bazaar or school, creating natural pacing tension. | **100% Mundane.** Pure household realism that slows the player down when they're eager to investigate. |
| **5** | **Refusing to Sweep After Sunset** | Traditional belief in many Indian homes against sweeping dust out after dusk (*Lakshmi* / household prosperity customs; Kamla follows it strictly). | **Day 3:** Kamla refuses to sweep the corridor at dusk. Later at night, Aarav hears slow broom bristles scraping behind the sealed wall. | **Ambiguous / Psychological.** Kamla refuses out of habit; the sound behind the wall echoes an old 1986 memory/recording rather than an evil spirit. |
| **6** | **Covered Mirrors During Mourning** | Cloth coverings over mirrors appear in various mourning traditions (`[CONSULTATION REQUIRED: Confirm exact Kumaoni prevalence vs family adaptation]`). | **Days 1–13:** Every mirror in Rawat Kothi is draped in white cotton. Players who repeatedly inspect mirrors trigger subtle behavioural tracking (cloth rises slightly higher/shorter across days without animation). | **Psychological & Narrative.** Officially mourning custom; actually Devendra couldn't bear seeing Dev's reflection or letting Dev compare faces. |
| **7** | **Announcing Name at the *Dehleez*** | **Fictional Rawat Family Rule** (explicitly distinct from genuine Kumaoni custom). | **Nights 2–12:** Crossing the main wooden threshold after midnight prompts `Announce "Aarav"` / `Remain Silent` / (late-game) `Announce "Dev"`. | **Central Interactive Mystery.** Shapes NPC warmth/formality, unlocks the hidden room on Day 12, and triggers the Day 10 pre-emptive voice scare. |

---

## 3. Character Belief Matrix

- **Kaka (Mahendra):** Deeply superstitious (*black cat*, *nimbu-mirchi*, *nazar*). Uses omens both sincerely and as emotional armor against his own guilt.
- **Dadi (Savitri):** Traditional and ritualistic; believes unmourned grief clings to a home, so feeding and naming matter.
- **Kamla:** Practical adherence to domestic taboos (no sweeping after sunset, avoiding the study).
- **Panditji:** Disciplined scriptural focus; explicitly separates true *Aipan*/rites from Devendra's private distortions.
- **Meera:** Modern skeptic; points out that Aarav/Dev used to laugh at all of it—and notices when fear starts changing him.
- **Aarav / Dev:** Scientific rationalist at Day 1; gradually forced to question whether memory and acoustics obey physical rules.
