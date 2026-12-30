# Project Wayfarer: mandatory AI working rules

1. Read `docs/CURRENT_STATE.md`, `docs/DECISIONS.md`, `docs/BLUEPRINT_REGISTER.md`, and `docs/CHANGELOG.md` before making changes.
2. Treat the latest **approved** blueprint for each deck and subsequent explicit user changes as authoritative. If source PDFs or coordinate schedules are absent, STOP before claiming a blueprint-faithful reconstruction.
3. Never replace approved room geometry with approximate or generic partitions. Never remove working features to fix an unrelated issue.
4. Interpret narrow requests narrowly. Identify the exact objects and files to modify; do not modify any other deck or system.
5. Preserve Godot 4.8 compatibility. Keep one canonical project, with Git history. Do not generate a fresh project for every correction.
6. For geometry changes, record coordinates, dimensions, collision settings, affected deck and reason. Use a single source of truth when available.
7. Before editing: make a checkpoint commit or branch; inspect diffs after editing. Run static checks and Godot headless import/tests if executable is available. Never claim in-engine traversal passed unless actually tested.
8. Update `docs/CHANGELOG.md` and `docs/CURRENT_STATE.md` with what changed, what was tested and what remains unverified. Only the user can approve a milestone.
9. If an archive, blueprint or previous source file is missing, say so. Never invent an earlier project's contents or claim files were preserved without comparing them.
10. For the next task: add only the final missing habitation railing between the wall and existing railing; no other walkway, bridge or engineering changes. First verify the actual CJ-508c source is present.
