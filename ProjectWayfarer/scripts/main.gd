extends Node3D
const ElectricalScript = preload("res://scripts/electrical_sim.gd")
const ThermalScript = preload("res://scripts/thermal_sim.gd")
const MaintenanceScript = preload("res://scripts/maintenance.gd")
const AtmosphereScript = preload("res://scripts/atmosphere.gd")
const SurvivalScript = preload("res://scripts/survival.gd")
const PlayerScript = preload("res://scripts/player.gd")
const SAVE_PATH := "user://wayfarer_p23_save.json"
var sim: ElectricalSim
var thermal: ThermalSim
var maintenance: MaintenanceSystem
var atmosphere: AtmosphereSim
var survival: SurvivalSim
var player: WayfarerPlayer
var controls: Dictionary = {}
var screens: Dictionary = {}
var door_collision: CollisionShape3D
var door_visual: MeshInstance3D
var clock := 0.0
var event_log: Array[String] = []
var last_alarm := ""
func _ready() -> void:
    sim = ElectricalScript.new()
    add_child(sim)
    thermal = ThermalScript.new()
    thermal.electrical = sim
    add_child(thermal)
    maintenance = MaintenanceScript.new()
    maintenance.electrical = sim
    add_child(maintenance)
    atmosphere = AtmosphereScript.new()
    atmosphere.electrical = sim
    add_child(atmosphere)
    survival = SurvivalScript.new()
    survival.atmosphere = atmosphere
    add_child(survival)
    _build_room()
    _build_equipment()
    _build_hud()
    player = PlayerScript.new()
    player.position = Vector3(0, 0.15, 4.5)
    player.main = self
    player.controls = controls
    add_child(player)
    player.prompt = get_node("HUD/Prompt") as Label
    sim.updated.connect(_refresh)
    thermal.updated.connect(_refresh)
    maintenance.changed.connect(_refresh)
    atmosphere.updated.connect(_refresh)
    survival.updated.connect(_refresh)
    _event("SIMULATION ONLINE")
    _refresh()
func _physics_process(dt: float) -> void:
    clock += dt
    if player != null:
        atmosphere.occupant_room = "airlock" if player.global_position.z < -0.05 else "engineering"
func survival_movement_multiplier() -> float:
    return survival.movement_multiplier()
func _material(c: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = c
    return m
func _box(name_: String, pos: Vector3, size: Vector3, color: Color, solid: bool = true) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = name_
    body.position = pos
    add_child(body)
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_node.mesh = mesh
    mesh_node.material_override = _material(color)
    body.add_child(mesh_node)
    if solid:
        var collision := CollisionShape3D.new()
        var box := BoxShape3D.new()
        box.size = size
        collision.shape = box
        body.add_child(collision)
    return body
func _label(name_: String, pos: Vector3, text_: String, font_size_: int = 28) -> Label3D:
    var l := Label3D.new()
    l.name = name_
    l.position = pos
    l.text = text_
    l.font_size = font_size_
    l.pixel_size = 0.004
    l.modulate = Color(0.62, 0.96, 0.90)
    l.no_depth_test = true
    add_child(l)
    return l
func _panel(title: String, pos: Vector3, actions: Array) -> void:
    _box(title + "_panel", pos, Vector3(2.5, 1.55, 0.12), Color(0.07, 0.13, 0.17), false)
    _label(title + "_title", pos + Vector3(0, 0.6, 0.13), title, 31)
    for i in range(actions.size()):
        var action: String = str(actions[i])
        var x := (float(i % 3) - 1.0) * 0.73
        var y := 0.19 - floorf(float(i) / 3.0) * 0.62
        var button := _box("button_" + action, pos + Vector3(x, y, 0.21), Vector3(0.47, 0.31, 0.2), Color(0.15, 0.61, 0.73))
        controls[button] = action
        _label("tag_" + action, pos + Vector3(x, y - 0.25, 0.34), action.to_upper(), 16)
func _build_room() -> void:
    _box("Floor", Vector3(0, -0.2, 0), Vector3(16, 0.4, 18), Color(0.2, 0.25, 0.29))
    _box("Ceiling", Vector3(0, 4.5, 0), Vector3(16, 0.3, 18), Color(0.14, 0.19, 0.23))
    _box("NorthWall", Vector3(0, 2.2, -9), Vector3(16, 4.5, 0.35), Color(0.24, 0.30, 0.34))
    _box("SouthWall", Vector3(0, 2.2, 9), Vector3(16, 4.5, 0.35), Color(0.24, 0.30, 0.34))
    _box("WestWall", Vector3(-8, 2.2, 0), Vector3(0.35, 4.5, 18), Color(0.18, 0.24, 0.28))
    _box("EastWall", Vector3(8, 2.2, 0), Vector3(0.35, 4.5, 18), Color(0.18, 0.24, 0.28))
    _box("BulkheadLeft", Vector3(-4.6, 2.2, 0), Vector3(6.8, 4.5, 0.35), Color(0.37, 0.34, 0.28))
    _box("BulkheadRight", Vector3(4.6, 2.2, 0), Vector3(6.8, 4.5, 0.35), Color(0.37, 0.34, 0.28))
    var door := _box("AirlockDoor", Vector3(0, 2.0, 0), Vector3(2.4, 4.0, 0.3), Color(0.62, 0.40, 0.18))
    door_visual = door.get_child(0) as MeshInstance3D
    door_collision = door.get_child(1) as CollisionShape3D
    _box("GeneratorHousing", Vector3(-4.7, 1.1, 4.5), Vector3(3.0, 2.2, 2.1), Color(0.36, 0.41, 0.44))
    _box("PumpA", Vector3(3.2, 0.8, 5.2), Vector3(1.8, 1.6, 1.6), Color(0.25, 0.4, 0.45))
    _box("PumpB", Vector3(6.0, 0.8, 5.2), Vector3(1.7, 1.6, 1.6), Color(0.23, 0.36, 0.44))
    _box("BatteryBank", Vector3(-5.1, 0.8, 7.0), Vector3(1.8, 1.6, 1.5), Color(0.30, 0.35, 0.26))
    _box("StoresCabinet", Vector3(4.7, 0.8, 7.0), Vector3(2.1, 1.6, 1.5), Color(0.36, 0.34, 0.25))
    _box("LifeSupportUnit", Vector3(-5.0, 1.1, -6.0), Vector3(2.5, 2.2, 1.5), Color(0.23, 0.37, 0.39))
    _box("Galley", Vector3(4.8, 0.9, -5.2), Vector3(2.0, 1.8, 1.4), Color(0.30, 0.35, 0.32))
    _box("Bunk", Vector3(4.5, 0.4, -2.5), Vector3(2.2, 0.8, 1.0), Color(0.22, 0.31, 0.38))
    _box("MedicalBay", Vector3(-4.7, 0.9, -2.6), Vector3(2.0, 1.8, 1.4), Color(0.38, 0.34, 0.34))
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.05, 0.07, 0.09)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.85, 0.92, 1.0)
    env.ambient_light_energy = 0.85
    world.environment = env
    add_child(world)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-65, 25, 0)
    light.light_energy = 0.85
    add_child(light)
func _build_equipment() -> void:
    _panel("GEN-01", Vector3(-4.7, 2.5, 5.8), ["generator", "up", "down", "fault_gen", "access_gen"])
    _panel("PUMP-A", Vector3(3.1, 2.4, 6.2), ["breaker", "pump", "fault_a", "access_a"])
    _panel("PUMP-B", Vector3(6.0, 2.4, 6.2), ["backup_auto", "backup_breaker", "fault_b", "access_b"])
    _panel("THERMAL", Vector3(-1.2, 2.4, 8.7), ["heater", "auto", "ack", "reset"])
    _panel("BATTERY", Vector3(-5.1, 2.5, 8.0), ["battery"])
    _panel("STORES", Vector3(4.7, 2.4, 8.0), ["toolkit", "spare"])
    _panel("DATA", Vector3(1.8, 2.4, 8.7), ["save", "load"])
    _panel("LIFE SUPPORT", Vector3(-5.0, 2.5, -5.1), ["life_support", "atmo_auto", "airlock_valve"])
    _panel("AIRLOCK", Vector3(4.0, 2.5, -8.7), ["airlock_leak", "engineering_leak", "door"])
    _panel("DOOR", Vector3(0, 2.6, 0.52), ["door"])
    _panel("GALLEY", Vector3(4.8, 2.45, -4.35), ["take_food", "eat", "take_water", "drink"])
    _panel("CREW REST", Vector3(4.5, 2.2, -1.75), ["sleep", "wash", "rate"])
    _panel("MEDICAL", Vector3(-4.7, 2.45, -1.75), ["medical"])
    screens["engineering"] = _label("EngineeringDisplay", Vector3(0, 3.65, 8.65), "", 25)
    screens["atmosphere"] = _label("AtmosphereDisplay", Vector3(0, 3.7, -8.7), "", 25)
    screens["maintenance"] = _label("MaintenanceDisplay", Vector3(-5.1, 3.6, 5.9), "", 23)
    screens["survival"] = _label("SurvivalDisplay", Vector3(4.7, 3.65, -8.65), "", 23)
func _build_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "HUD"
    add_child(layer)
    var hint := Label.new()
    hint.text = "WAYFARER P2.3 | WASD move | Mouse look | E operate | Esc cursor"
    hint.position = Vector2(20, 18)
    layer.add_child(hint)
    var condition := Label.new()
    condition.name = "Condition"
    condition.position = Vector2(20, 48)
    condition.add_theme_font_size_override("font_size", 17)
    layer.add_child(condition)
    var prompt := Label.new()
    prompt.name = "Prompt"
    prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
    prompt.position = Vector2(-135, -80)
    prompt.add_theme_font_size_override("font_size", 22)
    layer.add_child(prompt)
    var cross := Label.new()
    cross.text = "+"
    cross.set_anchors_preset(Control.PRESET_CENTER)
    cross.position = Vector2(-5, -12)
    cross.add_theme_font_size_override("font_size", 24)
    layer.add_child(cross)
func execute_command(action: String) -> void:
    if action == "save":
        save_state()
        return
    if action == "load":
        load_state()
        return
    if action in ["generator", "up", "down", "breaker", "pump", "battery", "backup_auto", "backup_breaker", "fault_a", "fault_b", "fault_gen", "life_support"]:
        if action == "generator" and thermal.thermal_trip:
            _event("GENERATOR BLOCKED: THERMAL TRIP")
            return
        sim.command(action)
    elif action in ["heater", "auto", "ack", "reset"]:
        thermal.command(action)
    elif action in ["toolkit", "spare", "access_gen", "access_a", "access_b"]:
        maintenance.command(action)
    elif action in ["door", "airlock_leak", "engineering_leak", "airlock_valve", "atmo_auto"]:
        atmosphere.command(action)
        _sync_door()
    elif action in ["take_food", "eat", "take_water", "drink", "sleep", "wash", "medical", "rate"]:
        survival.command(action)
    _event(action)
    _refresh()
func _sync_door() -> void:
    door_collision.disabled = atmosphere.door_open
    door_visual.visible = not atmosphere.door_open
func _event(message: String) -> void:
    event_log.push_front("%05.1f %s" % [clock, message.to_upper()])
    if event_log.size() > 5: event_log.resize(5)
func _refresh() -> void:
    if sim == null or atmosphere == null or screens.is_empty(): return
    var current_alarm := atmosphere.hazard(atmosphere.occupant_room)
    if current_alarm != last_alarm:
        last_alarm = current_alarm
        if current_alarm != "NORMAL": _event(current_alarm)
    var engineering: Dictionary = atmosphere.rooms["engineering"]
    var airlock: Dictionary = atmosphere.rooms["airlock"]
    screens["engineering"].text = "GEN %s %.0f kW | BUS %.0f/%.0f kW\nBATTERY %.1f kWh | A %s | B %s\nTHERMAL %.1f C: %s\nEVENTS: %s" % ["ON" if sim.generator_running else "OFF", sim.generator_output_kw, sim.bus_supplied_kw, sim.bus_demand_kw, sim.battery_charge_kwh, "FAULT" if sim.primary.faulted else ("RUN" if sim.primary.running else "STOP"), "FAULT" if sim.backup.faulted else ("RUN" if sim.backup.running else "STOP"), thermal.temperature_c, thermal.alarm_text(), event_log[0] if not event_log.is_empty() else "NONE"]
    screens["atmosphere"].text = "ENGINEERING %.1f kPa | O2 %.1f%% | CO2 %.2f kPa\nAIRLOCK %.1f kPa | O2 %.1f%% | CO2 %.2f kPa\nDOOR %s | AIRLOCK FEED %s | LIFE SUPPORT %s\nO2 RESERVE %.1f | N2 RESERVE %.1f\nAIRLOCK LEAK %s | ENGINEERING LEAK %s" % [atmosphere.pressure("engineering"), atmosphere.oxygen_fraction("engineering") * 100.0, float(engineering["co2"]), atmosphere.pressure("airlock"), atmosphere.oxygen_fraction("airlock") * 100.0, float(airlock["co2"]), "OPEN" if atmosphere.door_open else "SEALED", "OPEN" if atmosphere.isolation_valve_open else "CLOSED", "RUN" if atmosphere.life_support_enabled and sim.life_support_running else "OFF", atmosphere.oxygen_reserve, atmosphere.nitrogen_reserve, "YES" if bool(airlock["leak"]) else "NO", "YES" if bool(engineering["leak"]) else "NO"]
    screens["maintenance"].text = "GEN %.0f%% | PUMP-A %.0f%% | PUMP-B %.0f%%\nTOOLS %s | SPARES %d | STORES %d\nGEN %s | A %s | B %s\n%s" % [sim.generator.health * 100.0, sim.primary.health * 100.0, sim.backup.health * 100.0, "YES" if maintenance.toolkit else "NO", maintenance.spares, maintenance.stock_remaining, maintenance.stage_text("generator"), maintenance.stage_text("primary"), maintenance.stage_text("backup"), maintenance.status]
    screens["survival"].text = "CREW SURVIVAL\nFOOD %.0f | WATER %.0f | REST %.0f\nHYGIENE %.0f | HEALTH %.0f\nCARRY FOOD %d / WATER %d\nSTORES FOOD %d / WATER %d / MED %d\nRATE x%.2f | %s" % [survival.hunger, survival.hydration, survival.fatigue, survival.hygiene, survival.health, survival.food_carried, survival.water_carried, survival.food_stock, survival.water_stock, survival.medical_stock, survival.rate_multiplier, survival.status]
    var label := get_node_or_null("HUD/Condition") as Label
    if label != null:
        label.text = "LOCATION: %s | PRESSURE %.1f kPa | O2 PARTIAL %.1f kPa | CO2 %.2f kPa | %s" % [atmosphere.occupant_room.to_upper(), atmosphere.pressure(atmosphere.occupant_room), float(atmosphere.rooms[atmosphere.occupant_room]["o2"]), float(atmosphere.rooms[atmosphere.occupant_room]["co2"]), current_alarm]
func _equipment_data(e: ShipEquipment) -> Dictionary:
    return {"health": e.health, "faulted": e.faulted, "isolated": e.isolated}
func _pump_data(p: CoolantPump) -> Dictionary:
    var d := _equipment_data(p)
    d["requested"] = p.requested
    d["breaker_closed"] = p.breaker_closed
    return d
func save_state() -> void:
    var data := {
        "version": 3,
        "electrical": {
            "generator_running": sim.generator_running,
            "generator_setpoint_kw": sim.generator_setpoint_kw,
            "battery_charge_kwh": sim.battery_charge_kwh,
            "battery_enabled": sim.battery_enabled,
            "backup_auto": sim.backup_auto,
            "life_support_requested": sim.life_support_requested,
            "generator": _equipment_data(sim.generator),
            "primary": _pump_data(sim.primary),
            "backup": _pump_data(sim.backup)
        },
        "thermal": {"temperature_c": thermal.temperature_c, "heat_source_enabled": thermal.heat_source_enabled, "automatic_protection": thermal.automatic_protection, "thermal_trip": thermal.thermal_trip, "alarm_acknowledged": thermal.alarm_acknowledged},
        "maintenance": {"toolkit": maintenance.toolkit, "spares": maintenance.spares, "stock_remaining": maintenance.stock_remaining, "stage": maintenance.stage.duplicate()},
        "atmosphere": atmosphere.save_data(),
        "survival": survival.save_data()
    }
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f == null:
        _event("SAVE FAILED")
        return
    f.store_string(JSON.stringify(data, "  "))
    f.close()
    _event("STATE SAVED")
    _refresh()
func _restore_equipment(e: ShipEquipment, d: Dictionary) -> void:
    e.health = clampf(float(d.get("health", 1.0)), 0.0, 1.0)
    e.faulted = bool(d.get("faulted", false))
    e.isolated = bool(d.get("isolated", false))
func _restore_pump(p: CoolantPump, d: Dictionary) -> void:
    _restore_equipment(p, d)
    p.requested = bool(d.get("requested", false))
    p.breaker_closed = bool(d.get("breaker_closed", true))
    p.running = false
func load_state() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        _event("NO SAVE FOUND")
        return
    var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if f == null:
        _event("LOAD FAILED")
        return
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    f.close()
    if not (parsed is Dictionary):
        _event("INVALID SAVE")
        return
    var d: Dictionary = parsed
    if int(d.get("version", 0)) != 3:
        _event("INCOMPATIBLE SAVE VERSION")
        return
    var e: Dictionary = d.get("electrical", {})
    var t: Dictionary = d.get("thermal", {})
    var m: Dictionary = d.get("maintenance", {})
    sim.generator_running = bool(e.get("generator_running", true))
    sim.generator_setpoint_kw = clampf(float(e.get("generator_setpoint_kw", 70.0)), 0.0, sim.GENERATOR_MAX_KW)
    sim.battery_charge_kwh = clampf(float(e.get("battery_charge_kwh", 10.0)), 0.0, sim.BATTERY_CAPACITY_KWH)
    sim.battery_enabled = bool(e.get("battery_enabled", true))
    sim.backup_auto = bool(e.get("backup_auto", true))
    sim.life_support_requested = bool(e.get("life_support_requested", true))
    _restore_equipment(sim.generator, e.get("generator", {}))
    _restore_pump(sim.primary, e.get("primary", {}))
    _restore_pump(sim.backup, e.get("backup", {}))
    thermal.temperature_c = clampf(float(t.get("temperature_c", 40.0)), 22.0, 300.0)
    thermal.heat_source_enabled = bool(t.get("heat_source_enabled", true))
    thermal.automatic_protection = bool(t.get("automatic_protection", true))
    thermal.thermal_trip = bool(t.get("thermal_trip", false))
    thermal.alarm_acknowledged = bool(t.get("alarm_acknowledged", false))
    maintenance.toolkit = bool(m.get("toolkit", false))
    maintenance.spares = maxi(0, int(m.get("spares", 0)))
    maintenance.stock_remaining = clampi(int(m.get("stock_remaining", 3)), 0, 3)
    var stages: Dictionary = m.get("stage", {})
    for key in maintenance.stage.keys():
        maintenance.stage[key] = clampi(int(stages.get(key, 0)), 0, 3)
    maintenance.status = "MAINTENANCE RESTORED"
    atmosphere.load_data(d.get("atmosphere", {}))
    survival.load_data(d.get("survival", {}))
    if thermal.thermal_trip or sim.generator.faulted: sim.generator_running = false
    _sync_door()
    _event("STATE LOADED")
    _refresh()
