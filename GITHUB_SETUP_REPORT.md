# GITHUB_SETUP_REPORT.md — TERAHVI: THE THIRTEENTH DAY

> **Status:** Connected, Pushed, and Verified on GitHub (No Force Push, Complete History Preserved)

---

## 1. Repository & Local Configuration
- **Repository URL:** `https://github.com/ShreyGUPTA0924/TERAHVI-THE-THIRTEENTH-DAY.git`
- **Local Project Path:** `C:\Users\Shrey Gupts\Desktop\Horror Game\TERAHVI`
- **Remote Name & URL:** `origin` → `https://github.com/ShreyGUPTA0924/TERAHVI-THE-THIRTEENTH-DAY.git` (verified via `git remote -v` for both `fetch` and `push`).

---

## 2. Branches Pushed & HEAD Commit Hashes

| Branch | Tracking Remote | Commit Hash at Push | Milestone Description |
| :--- | :--- | :---: | :--- |
| `phase-0-foundation` | `origin/phase-0-foundation` | `62b100e` | Phase 0 foundation (`bd1b923`), compatibility baseline (`b4712d1`), and Pre-Phase 1 Audit (`62b100e`) |
| `phase-1-kothi-shell` | `origin/phase-1-kothi-shell` | `8fd8c24` | Phase 1 10-zone Rawat Kothi, menus, PBR textures, spatial audio, and measured benchmarks |
| `main` | `origin/main` | `ca18ee7` | Established as stable Phase 1 QA starting point (`phase-1-qa-review` at `ca18ee7`) |
| `phase-1-qa-review` | `origin/phase-1-qa-review` | `ca18ee7` → report commit | Phase 1 QA (`716565a`), `.gitignore` hardening (`ca18ee7`), plus this setup report |

- **Main Branch Starting Point:** `ca18ee7b7caf20466c0c0236820207939ccd3fe4` (created cleanly from the reviewed Phase 1 QA milestone after verifying remote `main` did not exist).
- **Ancestry Verified:** `bd1b923` → `b4712d1` → `62b100e` (`phase-0-foundation`) → `8fd8c24` (`phase-1-kothi-shell`) → `716565a` → `ca18ee7` (`main` / `phase-1-qa-review`).

---

## 3. Git Ignore & Repository Hygiene Changes
Updated `.gitignore` (`ca18ee7`) to explicitly exclude:
- Godot caches & editor metadata: `.godot/`, `*.import`, `.mono/`, `export_presets.cfg.bak`
- Temporary & OS files: `*.tmp`, `*.bak`, `*.swp`, `*~`, `.DS_Store`, `Thumbs.db`
- Python caches & temp audio: `__pycache__/`, `_tmp/`, `*.pyc`
- Logs & crash dumps: `*.log`, `*.dmp`, `*.mdmp`, `crash_*.txt`
- Built exports & templates: `builds/*.exe`, `builds/*.pck`, `builds/**/*.exe`, `builds/**/*.pck`, `*.exe`, `*.pck`, `*.tpz`
- Large local benchmark outputs: `benchmark_results/`, `*.benchmark.json`

*(Preserved all `.gd`, `.tscn`, `.gdshader`, `.tres`, `assets/`, `story/`, `docs/`, `project.godot`, `export_presets.cfg`, and QA documentation/batch scripts. Note: Godot-generated `.translation` and `.uid` sidecar metadata files previously committed in `716565a` were left intact without modifying history.)*

---

## 4. Files Deliberately Excluded from GitHub
- `builds/Phase1_QA/TERAHVI_Phase1_QA.exe` (`109,128,192` bytes) and `builds/Phase1_QA/TERAHVI_Phase1_QA.pck` (`7,858,884` bytes) — kept locally for manual QA testing, excluded from Git via `.gitignore`.
- Godot 4.7.2 Windows export templates (`%APPDATA%\Godot\export_templates\4.7.2.stable\`) — external to repository.
- `.godot/` cache and `*.import` files — excluded via `.gitignore`.

---

## 5. Push Verification & Blockers
- **Push Verification:** `git push -u origin ...` succeeded with exit code `0` for `phase-0-foundation`, `phase-1-kothi-shell`, `phase-1-qa-review`, and `main`. `git ls-remote origin` confirmed all four remote branch refs on GitHub (`62b100e`, `8fd8c24`, `ca18ee7`).
- **Blockers / Incomplete Operations:** None.
