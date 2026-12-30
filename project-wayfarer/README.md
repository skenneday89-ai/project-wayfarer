# Project Wayfarer: Repository Governance Pack

This pack is **documentation and development safeguards**, not a replacement Godot game. Copy its contents into the root of the existing `project-wayfarer` repository. It intentionally does not include `project.godot`, scenes, scripts or assets, so it cannot overwrite the playable build.

## First-time setup
1. Back up the currently working CJ-508c Godot project and copy its actual files into your local Git checkout (if not already present).
2. Copy this pack's folders/files into the repository root. Merge folders, do not replace the whole repository.
3. Read `docs/CURRENT_STATE.md` and `docs/DECISIONS.md`; compare against the actual CJ-508c build.
4. Place the original approved PDFs in `blueprints/` and update `docs/BLUEPRINT_REGISTER.md` with their exact filenames and SHA-256 hashes.
5. Commit a baseline before making any geometry changes.
6. Ask the AI to read `AGENTS.md`, `docs/CURRENT_STATE.md`, `docs/DECISIONS.md`, and `docs/BLUEPRINT_REGISTER.md` before editing.

## Important
The approved drawing PDFs and CJ-508c project archive were **not available to this pack's generator**. This pack records the decisions known from the project discussion, not a verified reconstruction of the exact coordinates or source files. Do not mark it as geometry-validated.

Suggested baseline commit: `git add . && git commit -m "Add Wayfarer project governance and approved design register"`
