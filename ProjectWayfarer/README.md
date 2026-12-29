# Project Wayfarer P2.3: Crew Survival

**Complete, standalone Godot 4.8 project.** No patch or upgrade installer required.

## Installation
1. Extract this ZIP into a new folder.
2. In Godot 4.8 Project Manager select **Import**.
3. Select the extracted `ProjectWayfarer/project.godot`.
4. Press **F5** to play.

## Controls
WASD walk; mouse look; E use blue control buttons when close; Esc release mouse.

## Included systems
- P1 electrical generation, batteries, power buses, pump redundancy and faults.
- P1 thermal simulation, overheating alarms and protective shutdown.
- P2.1 tools, spare parts, isolation, component replacement and commissioning.
- P2.2 engineering and airlock atmosphere, leaks, door, life support and gas reserves.
- P2.3 hunger, hydration, fatigue, hygiene, health, food/water supplies, sleep and medical treatment.
- JSON save/load for all major simulation state using the DATA terminal.

## P2.3 testing
1. In the northern compartment, find the GALLEY controls. Use TAKE_FOOD, then EAT. Repeat with TAKE_WATER and DRINK.
2. At CREW REST, use RATE to cycle 1x, 4x and 0.25x. At 4x, watch needs decrease. Use SLEEP and WASH to recover.
3. At MEDICAL, use MEDICAL to restore health using finite supplies.
4. Trigger AIRLOCK_LEAK with the bulkhead closed. Remain in the airlock as pressure falls; health should decrease once pressure or oxygen is unsafe.
5. Restore a safe atmosphere using the life-support system. Observe reduced movement speed if health becomes very low.
6. Use SAVE at the DATA panel in engineering, change survival or equipment state, then LOAD and verify restoration.
7. Verify P2.1 repairs: collect TOOLKIT and SPARE from STORES, inject PUMP-A fault, open breaker, turn off pump request, and use ACCESS_A four times.

## Scope
This is a greybox prototype with simplified environmental physiology, instant rest/meal/treatment interactions, and no permanent death. Survival rate is adjustable for testing. Save files use schema version 3 and do not import earlier prototype saves.

## Validation
ZIP integrity and file references were checked. Godot was not installed in the generation environment, so launch and gameplay must be validated in your Godot 4.8 installation.
