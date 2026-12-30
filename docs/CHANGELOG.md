# Change log

## Setup pack (documentation only)
- Added AI working rules, decisions register, blueprint register, state tracker, coordinate placeholder, and validation checklist.
- No playable Godot files modified.

## CJ-508d
- Added exactly one habitation cross-bridge port-end railing: `HAB_CrossBridge_PortEndRail`.
- Geometry: center `[-1.5, 3.925, 61.0]`; size `[0.15, 1.05, 2.0]`; color `cyan`.
- Existing geometry, scripts, bridge deck, engineering deck, walkway dimensions and systems remain unchanged.
- Status: **USER-TESTED AND APPROVED**; committed as `38d5a82`.

## CJ-509: Three-Deck Blueprint Validation
- Added `docs/CJ-509_VALIDATION.md` with measured comparisons, classified findings, and source/runtime limitations.
- Confirmed the three PDFs currently in `blueprints/` are proposal/review copies, not approved final construction drawings.
- No geometry, scripts, or gameplay systems changed.
- Status: **STATIC VALIDATION COMPLETE; FINDINGS PENDING USER REVIEW**. No corrections authorized.

## CJ-510: Bridge console/armoury collision correction
- Moved only `BRG_OpsConsole2` in `stairwell_layout.json`.
- Old center: `[-7, 7.4, 54]`
- New center: `[-7, 7.4, 51.5]`
- Unchanged size: `[2.5, 1.2, 1.5]`
- The move stays within the existing S48-S60 port-side bridge room and away from `BRG_Armoury`.
- No other geometry or gameplay system was changed.
- JSON parsed successfully.
- Static AABB screening reported no intersection with any other geometry.
- Godot 4.8.6 headless editor import and 300-frame scene startup checks exited successfully.
- In-engine visual inspection and player traversal remain unverified.
- Status: **IMPLEMENTED; WAITING FOR USER IN-ENGINE TESTING AND APPROVAL**
