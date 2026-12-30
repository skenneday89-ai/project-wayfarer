extends Node3D

const COLORS := {"steel": Color(0.20,0.29,0.35), "green": Color(0.22,0.53,0.43), "amber": Color(0.72,0.44,0.16), "cyan": Color(0.25,0.63,0.70)}

func _ready() -> void:
    var f := FileAccess.open("res://stairwell_layout.json", FileAccess.READ)
    if f == null:
        push_error("Missing layout")
        return
    var data: Variant = JSON.parse_string(f.get_as_text())
    if not data is Dictionary:
        push_error("Invalid layout")
        return
    for part in data.get("geometry", []):
        if part is Dictionary:
            add_box(part)
    _create_pressure_door()
    _create_room_labels()
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-55, 30, -15)
    light.light_energy = 1.7
    add_child(light)
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.035,0.055,0.08)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.6,0.7,0.8)
    env.ambient_light_energy = 0.8
    we.environment = env
    add_child(we)

func add_box(p: Dictionary) -> void:
    var c: Array = p.get("center", [0,0,0])
    var s: Array = p.get("size", [1,1,1])
    var dims := Vector3(float(s[0]),float(s[1]),float(s[2]))
    var body := StaticBody3D.new()
    body.name = str(p.get("name", "Part"))
    body.position = Vector3(float(c[0]),float(c[1]),float(c[2]))
    add_child(body)
    var mi := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = dims
    mi.mesh = bm
    var mat := StandardMaterial3D.new()
    mat.albedo_color = COLORS.get(str(p.get("color", "steel")), Color.GRAY)
    mi.material_override = mat
    body.add_child(mi)
    var cs := CollisionShape3D.new()
    var bs := BoxShape3D.new()
    bs.size = dims
    cs.shape = bs
    body.add_child(cs)

var door_body: StaticBody3D
var door_mesh: MeshInstance3D
var door_closed := false

func _create_pressure_door() -> void:
    # D-ST at the hallway boundary, beyond the aft ladder lobby.
    door_body = StaticBody3D.new()
    door_body.name = "D-ST_PressureDoor"
    door_body.position = Vector3(6.55, 4.45, 82.3)
    add_child(door_body)
    door_mesh = MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(1.8, 2.1, 0.15)
    door_mesh.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.9, 0.45, 0.18)
    door_mesh.material_override = mat
    door_body.add_child(door_mesh)
    var col := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = mesh.size
    col.shape = box
    door_body.add_child(col)
    set_door_closed(false)

func set_door_closed(closed: bool) -> void:
    door_closed = closed
    if door_body != null:
        door_body.collision_layer = 1 if closed else 0
        door_mesh.visible = closed

func toggle_door() -> void:
    set_door_closed(not door_closed)

func _create_room_labels() -> void:
    var labels: Array = [
        ["CARGO", Vector3(0,1.6,15)], ["WORKSHOP / BATTERIES", Vector3(0,1.6,35)],
        ["PUMPS / AUXILIARIES", Vector3(0,1.6,52)], ["GENERATOR", Vector3(0,1.6,70)],
        ["LAB / GALLEY / BUNKS", Vector3(0,5.0,24)], ["MEDICAL / HYGIENE / DOCK", Vector3(0,5.0,48)],
        ["BRIDGE", Vector3(0,8.4,14)], ["OPERATIONS", Vector3(0,8.4,47)],
        ["SYSTEMS / ARMOURY", Vector3(0,8.4,70)]
    ]
    for entry in labels:
        var tag := Label3D.new()
        tag.text = str(entry[0])
        tag.position = entry[1]
        tag.font_size = 50
        tag.pixel_size = 0.01
        tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        add_child(tag)

func nearby_equipment(at: Vector3) -> String:
    var closest := 3.0
    var label := ""
    for body in get_children():
        if not body is StaticBody3D:
            continue
        var n: String = str(body.name)
        if not (n.begins_with("Generator_") or n.begins_with("PrimaryPump") or n.begins_with("BackupPump") or n.begins_with("Switchgear_") or n.begins_with("LifeSupport_") or n.begins_with("BatteryEnclosure") or n.begins_with("Workshop") or n.begins_with("BridgeStation_") or n.begins_with("OperationsConsole_") or n.begins_with("LabBench") or n.begins_with("MedicalBed") or n.begins_with("ArmouryLockers")):
            continue
        var distance: float = at.distance_to(body.global_position)
        if distance < closest:
            closest = distance
            label = n
    return label

# CJ-507 standalone engineering simulation (illustrative tuning values).
var generator_on := false
var primary_on := false
var backup_on := false
var switchgear_on := true
var life_support_on := true
var temperature_c := 24.0
var power_kw := 0.0
var coolant_flow := 0.0
var fault_latched := false
var sim_time := 0.0

func _process(delta: float) -> void:
    sim_time += delta
    coolant_flow = (1.0 if primary_on else 0.0) + (0.8 if backup_on else 0.0)
    var cooling_ok: bool = coolant_flow > 0.0
    if generator_on and not fault_latched:
        temperature_c += (2.0 - coolant_flow * 1.7) * delta
    else:
        temperature_c -= (0.6 + coolant_flow * 0.5) * delta
    temperature_c = clampf(temperature_c, 18.0, 150.0)
    if temperature_c >= 105.0:
        fault_latched = true
        generator_on = false
    power_kw = 800.0 if generator_on and switchgear_on and not fault_latched else 0.0
    if not cooling_ok and generator_on:
        power_kw *= 0.75

func engineering_target(at: Vector3) -> String:
    var points := {
        "Generator": Vector3(3.2, 1.0, 72.0),
        "Primary pump": Vector3(-1.2, 1.0, 48.3),
        "Backup pump": Vector3(-1.2, 1.0, 55.8),
        "Switchgear": Vector3(2.5, 1.0, 48.5),
        "Life support": Vector3(2.5, 1.0, 55.0)
    }
    var best := 3.3
    var selected := ""
    for name in points:
        var distance: float = at.distance_to(points[name])
        if distance < best:
            best = distance
            selected = str(name)
    return selected

func toggle_engineering(name: String) -> String:
    match name:
        "Generator":
            if fault_latched:
                return "GENERATOR FAULT LATCHED: cool below 65 C and press T near generator"
            generator_on = not generator_on
        "Primary pump": primary_on = not primary_on
        "Backup pump": backup_on = not backup_on
        "Switchgear": switchgear_on = not switchgear_on
        "Life support": life_support_on = not life_support_on
        _: return "No engineering control in range"
    return name + " toggled"

func reset_generator_fault() -> String:
    if temperature_c < 65.0:
        fault_latched = false
        return "Generator thermal fault reset"
    return "Generator too hot to reset"

func engineering_status() -> String:
    var bus: String = "ONLINE" if power_kw > 0.0 else "OFFLINE"
    var cooling: String = "PRIMARY" if primary_on else "OFF"
    if backup_on:
        cooling += " + BACKUP"
    var life: String = "ACTIVE" if life_support_on and power_kw > 0 else "UNPOWERED"
    var fault: String = " [THERMAL TRIP]" if fault_latched else ""
    return "GEN %s%s | BUS %s %.0f kW | PUMPS %s | TEMP %.1f C | LIFE %s" % ["ON" if generator_on else "OFF", fault, bus, power_kw, cooling, temperature_c, life]
