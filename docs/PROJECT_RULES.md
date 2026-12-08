# PROJECT_RULES.md — Operational Standards & Deferred Testing Policy

## 1. Narrative & Perspective Rules
- Strict adherence to `AGENTS.md`: 100% first-person bodycam-inspired view, locked 1986/1994/2003 canon, culturally respectful distinction of *Aipan*/omens from Rawat family inventions.
- Every major revelation requires at least two independently discoverable clues (`story/MASTER_CLUE_MATRIX.csv`).

## 2. Deferred Manual Playtesting Policy (Section 13 Mandate)
- The project owner will conduct full manual gameplay testing **only after the entire game is developed**.
- **Never pause Phase 1–6 execution to ask for manual chapter-by-chapter user playtesting.**
- Instead, after every phase and milestone:
  1. Preserve a runnable intermediate build/scene.
  2. Run all automated Godot headless checks, GDScript syntax/reference validators, and Python asset/clue validators.
  3. Log verified results and any unresolved visual/subjective items honestly in `CHANGELOG.md` / phase completion reports.
  4. Never claim AI manually observed visual quality or gameplay feel in a live 3D session unless directly verified via script/logs/render checks.

## 3. Git & Documentation Hygiene
- Work on dedicated phase branches (`phase-0-foundation`, `phase-1-core-kothi`, etc.) with small, descriptive commits.
- Keep `docs/ASSET_REGISTER.csv` updated whenever any new texture, mesh, font, or audio file enters `assets/`.
- Keep `AGENTS.md` and `README.md` synchronized with any structural change.
