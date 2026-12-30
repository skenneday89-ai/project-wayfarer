# CJ-509: Three-Deck Blueprint Validation

**Status:** Validation report complete; pending user review. No corrective changes are authorized or included.
**Review date:** 2026-12-30
**Project baseline:** CJ-508d, including the user-tested and approved habitation port-end rail committed as `38d5a82`. The complete three-deck layout remains pending review of this report.

## Executive summary

The current Godot project loads `World.tscn` and creates 260 box-geometry records from `stairwell_layout.json`, plus a programmatically created D-ST pressure door. The JSON is structurally valid, object names are unique, and all geometry records have positive dimensions. The expected engineering station lengths, habitation room sequence, 2.8 m central passage, 2.4 m generator gallery, three deck elevations, and switchback stair dimensions agree with the measurable requirements in the current approved decision/state records.

This is **not** a blueprint-faithful sign-off. The three newly present PDFs are explicitly marked as proposals / not approved, and are not the later approved construction coordination set. The repository still has no authoritative post-CJ-508c three-deck coordinate schedule; `data/approved_coordinates.json` expressly leaves room-wall, door, and missing-rail endpoints unknown. Findings that depend on the proposal drawings are therefore not treated as approved-design defects.

One collision-box overlap is confirmed between the bridge operations console and armoury. The instantiated door inventory is also confirmed incomplete relative to the door schedules shown in the proposal PDFs: D-ST is the only door object created at runtime. Whether further door leaves are required remains subject to approval of an authoritative schedule.

No scene, script, geometry, or gameplay system was changed for this review. Godot was not available, so in-engine import, traversal, and visual inspection were not performed.

## Scope and method

- Read `AGENTS.md`, `docs/CURRENT_STATE.md`, `docs/DECISIONS.md`, `docs/BLUEPRINT_REGISTER.md`, `docs/CHANGELOG.md`, `tests/VALIDATION_CHECKLIST.md`, both coordinate JSON files, the project configuration, scene, and runtime scripts.
- Parsed and inventoried the geometry in `stairwell_layout.json`; checked duplicate names, center/size array shape, positive dimensions, and selected 3D axis-aligned bounding-box intersections.
- Extracted text and schedules from all three PDFs. The files are identified by their own title/footer text as proposals, not approved construction drawings.
- Compared measurable geometry to the approved decision/state records first. Proposal-only coordinates and footprints are identified separately.
- Bounding-box screening is a static geometry check only. It does not establish player clearance, visibility, navigation, or successful runtime collision behavior.

## Sources and authority

| File | Content/status printed in the PDF | SHA-256 | Use in this review |
|---|---|---|---|
| [`Wayfarer_GA-101_Bridge_Rev_B_Proposal.pdf`](../blueprints/bridge/Wayfarer_GA-101_Bridge_Rev_B_Proposal.pdf) | “DESIGN PROPOSAL - NOT YET APPROVED” | `56C10E44CF243D2A7300774661AA65AA50FD191ABD5E26BA983DAD10FC16F01F` | Proposal-only bridge layout and access schedule |
| [`Wayfarer_GA-102_Habitation_Rev_E_Circulation_Correction.pdf`](../blueprints/habitation/Wayfarer_GA-102_Habitation_Rev_E_Circulation_Correction.pdf) | “PROPOSAL FOR REVIEW - NOT APPROVED” | `B5A23D1BD49FA1D06AEDE483691F2859E18C35E5F4426F9EC8480963E669FB8B` | Proposal-only habitation plan, door schedule, and equipment schedule |
| [`Wayfarer_GA-103_Engineering_Rev_G_Proposal.pdf`](../blueprints/engineering/Wayfarer_GA-103_Engineering_Rev_G_Proposal.pdf) | “PROPOSED FOR APPROVAL” | `FDE264C6C938E687F52BCB9C7CCE7856465D7480A96800F9DEA9D796D63E1776` | Proposal-only engineering schedule and vertical coordination |

The approved authority for this comparison is the latest explicit user decisions in `docs/DECISIONS.md`, plus later corrections captured in `docs/CURRENT_STATE.md` and the CJ-508 history. For example, the approved removal of the cargo mezzanine supersedes the older proposal's L1/mezzanine references. The PDFs above do **not** establish approval of their proposed station coordinates, door locations, or equipment footprints.

## Baseline geometry inventory

- [`project.godot`](../project.godot) declares `res://World.tscn` as the main scene and Godot feature version 4.8.
- [`World.tscn`](../World.tscn) has a `CJ502World` root using `world.gd` and a `Player` using `player.gd`.
- [`world.gd`](../world.gd) reads `stairwell_layout.json`. Each JSON geometry record is created as a `StaticBody3D` with a box mesh and `CollisionShape3D`. The same script creates the D-ST door and its collision shape.
- `stairwell_layout.json` contains 260 geometry objects: 21 objects typed as guardrails, 33 ladder rungs, 5 landings, 40 stair treads, 3 walkway objects, 15 objects typed as walls, and 143 box objects without a `kind` field. The untyped objects include additional rails/equipment and still receive collision shapes through `add_box()`.
- There are no duplicate geometry names or malformed/non-positive geometry records in the parsed JSON.

## Measurable comparison by deck

| Deck / system | Approved measurable requirement | Current geometry | Result |
|---|---|---|---|
| Engineering | Compartment sequence: cargo 20 m, workshop/batteries 18 m, pumps 16 m, generator 24 m; deck floor Y=0 | Bulkhead stations at Z=26, 44, 60, 84; engineering floor top at Y=0; starts at Z=6. This gives exactly 20/18/16/24 m. Each bulkhead has a central X opening from 5.6 to 7.4 (1.8 m). | **Matches** the approved nominal station lengths. The 1.8 m openings are consistent with direct access; door leaves are a separate unresolved item. |
| Habitation | Room order and station bands: lab 6–18, mess/recreation 18–30, bunks 30–42, medical/hygiene 42–54, captain/docking 54–60, generator void 60–84; central passage 2.8 m; gallery 2.4 m | JSON bulkheads align at Z=18/30/42/54/60. Passage-wall collision faces are X=-1.4 and +1.4 (2.8 m clear). `GeneratorGallery` has center `[6.3,3.3,71.75]`, size `[2.4,0.2,23.5]`, giving Z=60–83.5. The cross-bridge is center `[3.0,3.3,61.0]`, size `[9.0,0.2,2.0]`. | **Broad arrangement and approved widths match.** Exact room net dimensions, all wall details, and door coordinates are not supplied by an approved coordinate schedule. |
| Bridge | Forward bridge, four command stations, operations/communications, armoury opposite starboard docking; deck floor Y=6.8 | Four station boxes exist. Forward floor spans Z=6–60 and aft floor Z=60–84. Named room divisions exist at Z=30, 36, 48, 60, and 72; docking hull opening is starboard at Z=55–57. | **Broad arrangement is represented.** Exact approved room dimensions and final partition/door schedule are unavailable. A measured equipment collision is listed below. |
| Vertical access | Three decks at Y=0, 3.4, 6.8; 170 mm riser, 280 mm tread; two-flight switchback and separate port emergency ladder | Tread centers advance 0.17 m vertically and 0.28 m longitudinally; each flight has ten treads. Stair runs occupy X=2.0–3.6 and 4.0–5.6, Z=85.5–88.3; landings cover Z=83.5–85.5 and 88.3–89.8. The L2 shaft is near X=-8.5, Z=86.5. | **Stair measurements and deck-to-deck placement agree with the current CJ-508 manifest.** The ladder location conflicts with the proposal PDFs; see source verification finding. |

The geometry also has the approved port-side habitation docking hull opening at Z=55–57 and the bridge starboard docking opening at Z=55–57. The captain's aft wall and docking-room aft wall are present at Z=60. No missing wall is confirmed from the latest approved decision record; the exact proposed wall and doorway schedule still requires an approved source.

## Findings

### Confirmed

**C-01 — Bridge equipment collision boxes overlap.**
`BRG_OpsConsole2` (center `[-7,7.4,54]`, size `[2.5,1.2,1.5]`) and `BRG_Armoury` (center `[-8,7.8,56]`, size `[2,2,3]`) have an AABB intersection of 1.25 m × 1.2 m × 0.25 m. Their overlap region is X=-8.25 to -7.0, Y=6.8 to 8.0, Z=54.5 to 54.75. Both are instantiated with collision shapes. This is a genuine geometry-level conflict; whether visual meshes are similarly overlapping should be checked in Godot.

**C-02 — D-ST is the only runtime door object.**
`world.gd` creates `D-ST_PressureDoor` at `[6.55,4.45,82.3]`, with box size `[1.8,2.1,0.15]`. It starts open (mesh hidden and collision disabled) and can be toggled. No other door object is created by `world.gd`, and the JSON has wall gaps rather than door leaves for room transitions. Thus D01, D03–D10, D-Dock, D-BRG, and D26/D44/D60/D78 have no instantiated leaves/controllers in this project. The proposal PDFs list several of these doors, but those PDFs are not approved; whether to implement any of them requires an authoritative approved schedule.

**C-03 — Cargo mezzanine/L1 is absent, consistent with the latest approved decision.**
No L1 ladder or mezzanine geometry is present. The GA-103 proposal mentions both, but the latest approved decision explicitly removes the cargo mezzanine and its ladder; this absence is not a defect against the current approved design.

### Suspected

**S-01 — Armoury/operations adjacency may obstruct local movement.**
The confirmed overlap in C-01 occurs at the shared boundary between an operations console and the armoury footprint. The collision shapes may restrict movement or appear interpenetrated. Runtime navigation and visual severity are untested.

**S-02 — Rail-to-bulkhead contacts need visual/collision review.**
`HAB_CrossBridge_PortEndRail` intersects `HAB_DockAftBulkhead_port` by 0.15 m (X) × 1.05 m (Y) × 0.10 m (Z). `HAB_CrossBridge_ForwardRail` intersects `HAB_CaptainAftBulkhead_starboard` by 3.30 m × 1.05 m × 0.11 m. These could be intentional rail-to-wall joints; box intersection alone does not establish a blocked route. Check the visible junction and player collision before accepting the railing placement.

**S-03 — Pump servicing clearance is not validated.**
The primary and backup pump footprints match the approved 8.5 m × 6.2 m size. Their Z extents are 45.2–51.4 and 52.7–58.9, leaving a 1.3 m gap. The approved decision register itself says maintenance access is not fully validated. A static spacing measurement does not establish service access around either pump.

**S-04 — Some equipment boxes are smaller or differently oriented than proposal labels.**
Examples include `BatteryEnclosure` at 5.2 × 5.0 m versus the GA-103 proposal's 8 × 6 m battery footprint; `WorkshopFabricator` at 3.8 × 3.0 m versus 6.5 × 6.5 m; `WorkshopBench` at 3 × 5 m versus a 12 × 4.5 m workbench area; and switchgear/life-support boxes at 2.2 × 3.2 m versus proposal labels of 5 × 5 m. The proposal may describe room/equipment zones rather than individual mesh boxes, so these are not confirmed dimension defects. Pump dimensions do match. The generator box is 10.5 × 12 m in X/Z, the same pair as the proposal's 12 × 10.5 m but with axes reversed.

### Requiring source verification

**V-01 — Main stair and L2 positions conflict with the attached proposal PDFs.**
The current CJ-508 manifest and JSON place the stairwell at Z=84–90 and L2 at X=-10 to -7, Z=84–90. The proposal PDFs instead call for the main stair at stations 78–84 and L2 at stations 79–82, X=-1.5 to +1.5. Those are materially different locations. The current stair geometry internally aligns to its three deck landings; the rungs are centered at X=-8.55, Z=86.465. Because the PDFs are marked proposal and later CJ-508 changes exist, this conflict cannot be called a current misalignment without the approved post-CJ-508 coordination drawing.

**V-02 — D-ST location differs from both proposal callouts.**
The runtime door is at X=6.55, Z=82.3. GA-102 Rev E proposal calls D-ST at station 78, X=+6.5; GA-101 Rev B proposal calls it at station 78, X=0. The current approved decision only confirms an interactive D-ST door, not a final coordinate. Verify the approved door station and axis before any relocation.

**V-03 — Exact room and doorway dimensions cannot be certified from these PDFs.**
The GA-102 room labels are planning envelopes and its own schedule says door positions are provisional; it also states room dimensions are not net clear dimensions. GA-101 and GA-103 likewise mark locations for coordination/review. Current approved records provide only selected nominal station extents and widths, not a complete room-wall/door coordinate schedule. Do not infer missing wall lengths or doorway coordinates from the proposal drawings.

**V-04 — EVA preparation, airlock and other proposal-only features are not resolved.**
GA-103 proposes EVA/airlock spaces and pressure-rated D26/D44/D60/D78 behavior. These objects/door systems are absent from the current geometry/runtime, but are not established as approved in the current decisions. Their inclusion or omission must be resolved against the later approved engineering revision and user decisions.

**V-05 — Upper extent of the L2 rungs needs confirmation.**
The 33 rung centers run from Y=0.3225 to 9.9225 at X=-8.55, Z=86.465. The highest deck floor is Y=6.8; the player ladder logic stops climbing above Y=8.2. The proposal says L2 is stacked through the decks but does not approve a top termination or extra ladder extent above the upper deck. Confirm whether the upper rungs are intentional before treating them as geometry to change.

**V-06 — Final physical route clearance is unverified.**
No static wall/equipment AABB intersection was found in the selected equipment-vs-structural screening, but the bridge equipment overlap in C-01 is confirmed. The 2.8 m habitation passage, 2.4 m gallery, stair treads, landings, and ladder access are represented in boxes; this does not verify walkability, head clearance, pressure-door behavior, or 3D clashes. Godot runtime traversal is still required.

## Validation performed and limitations

- Parsed `stairwell_layout.json`: valid JSON; 260 geometry records; no duplicate names, missing center/size vectors, or non-positive dimensions.
- Checked selected object AABBs and equipment-to-wall intersections. The bridge operations console/armoury overlap in C-01 was independently confirmed. Rail/bulkhead intersections in S-02 were also measured.
- Extracted PDF text and revision/status labels from each supplied blueprint.
- `godot` and `godot4` executables were not available in PATH. No Godot headless import, scene launch, in-engine visual inspection, or player traversal was run.
- No corrections are proposed for implementation in this report. Await user review/approval and, where noted, authoritative source clarification.
