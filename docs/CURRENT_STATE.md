# Current development state

**Working baseline:** CJ-508d.

**User-confirmed:** bridge stairwell railings were removed successfully; habitation passage improved. Previous user tests confirmed stairs, ladder, pressure door, navigation and equipment interactions in earlier milestones, but regression status in CJ-508c has not been independently verified.

**CJ-508d:** Added exactly one habitation cross-bridge port-end railing: `HAB_CrossBridge_PortEndRail` at center `[-1.5, 3.925, 61.0]`, size `[0.15, 1.05, 2.0]`, cyan. User-tested and approved; committed as `38d5a82`.

**Status:** The CJ-508d railing correction is user-tested and approved. The complete three-deck layout is not yet approved; broader runtime regression validation remains unverified.

**CJ-509:** Static three-deck validation report completed at `docs/CJ-509_VALIDATION.md`. Findings are pending user review; no geometry, scripts, or gameplay systems changed. Corrections require explicit approval.

**CJ-510:** The confirmed bridge equipment collision was corrected by moving only `BRG_OpsConsole2` from `[-7, 7.4, 54]` to `[-7, 7.4, 51.5]`; size remains `[2.5, 1.2, 1.5]`. The new position is within the existing S48-S60 port-side bridge room. Static AABB screening found no intersection with the armoury, walls, doorways or other geometry. `stairwell_layout.json` parsed successfully. Godot 4.8.6 headless editor import and 300-frame scene startup checks exited successfully; visual inspection and player traversal remain unverified.

**Next action:** wait for user in-engine testing and approval of CJ-510. The complete three-deck layout remains unapproved for broader milestone sign-off.

**Constraints:** Godot 4.8; three decks; 96 m ship length; 22 m maximum beam; approved room arrangements preserved. No new engineering features until geometry correction is accepted.
