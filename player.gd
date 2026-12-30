extends CharacterBody3D

const SPEED := 3.5
const SPRINT_SPEED := 5.5
const JUMP_SPEED := 4.2
const MOUSE_SENS := 0.0025
const STEP_HEIGHT := 0.22
const SPAWNS := [Vector3(2.8, 1.0, 84.4), Vector3(2.8, 4.4, 84.4), Vector3(2.8, 7.8, 84.4)]
var pitch := 0.0
var level := 0
var collisions := 0
var hud: Label
var camera: Camera3D
var climbing := false
var inspection_text := ""
var panel_open := false
var panel: PanelContainer
var panel_status: Label
var panel_target := ""

func _ready() -> void:
    camera = Camera3D.new()
    camera.position.y = 0.62
    add_child(camera)
    camera.current = true
    var shape := CapsuleShape3D.new()
    shape.radius = 0.28
    shape.height = 1.75
    var collider := CollisionShape3D.new()
    collider.shape = shape
    add_child(collider)
    floor_snap_length = 0.26
    safe_margin = 0.015
    var canvas := CanvasLayer.new()
    add_child(canvas)
    hud = Label.new()
    hud.position = Vector2(14, 12)
    hud.add_theme_font_size_override("font_size", 17)
    canvas.add_child(hud)
    var cross := Label.new()
    cross.text = "+"
    cross.set_anchors_preset(Control.PRESET_CENTER)
    cross.position = Vector2(-5,-12)
    cross.add_theme_font_size_override("font_size", 22)
    canvas.add_child(cross)
    _create_engineering_panel(canvas)
    teleport(0)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * MOUSE_SENS)
        pitch = clampf(pitch - event.relative.y * MOUSE_SENS, -1.45, 1.45)
        camera.rotation.x = pitch
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE:
            if panel_open:
                _close_engineering_panel()
            else:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        elif event.keycode == KEY_1:
            teleport(0)
        elif event.keycode == KEY_2:
            teleport(1)
        elif event.keycode == KEY_3:
            teleport(2)
        elif event.keycode == KEY_R:
            teleport(level)
        elif event.keycode == KEY_K:
            get_parent().set_door_closed(true)
        elif event.keycode == KEY_O:
            get_parent().set_door_closed(false)
        elif event.keycode == KEY_E:
            if panel_open:
                _close_engineering_panel()
            elif _near_ladder():
                climbing = not climbing
                if climbing:
                    global_position.x = -8.5
                    global_position.z = 86.5
                    velocity = Vector3.ZERO
            elif global_position.distance_to(Vector3(6.55, global_position.y, 82.3)) < 2.2:
                get_parent().toggle_door()
            elif get_parent().engineering_target(global_position) != "":
                _open_engineering_panel(get_parent().engineering_target(global_position))
            else:
                var found: String = get_parent().nearby_equipment(global_position)
                inspection_text = ("INSPECT: " + found.replace("_", " ") + " | placeholder equipment, no live systems") if found != "" else "No equipment within inspection range"
    if event is InputEventMouseButton and event.pressed and not panel_open:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func teleport(deck: int) -> void:
    level = deck
    global_position = SPAWNS[deck]
    velocity = Vector3.ZERO
    climbing = false

func _near_ladder() -> bool:
    return abs(global_position.x + 8.5) < 1.35 and abs(global_position.z - 86.5) < 1.35

func _physics_process(delta: float) -> void:
    if panel_open:
        velocity = Vector3.ZERO
        panel_status.text = get_parent().engineering_status()
        return
    if climbing:
        # Constrained ladder travel, with collision-aware movement.
        var direction := float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S))
        velocity = Vector3(0, direction * 1.5, 0)
        move_and_slide()
        if global_position.y < 0.95 or global_position.y > 8.2:
            climbing = false
        hud.text = "CJ-505 | L2 LADDER | Y %.2f m\nW climb / S descend | E dismount\n1/2/3 spawn | K emergency close | O reopen" % global_position.y
        return
    var x := float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
    var z := float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    var wish := (global_transform.basis * Vector3(x,0,z)).normalized()
    var speed := SPRINT_SPEED if Input.is_key_pressed(KEY_SHIFT) else SPEED
    velocity.x = wish.x * speed
    velocity.z = wish.z * speed
    if is_on_floor():
        if Input.is_key_pressed(KEY_SPACE):
            velocity.y = JUMP_SPEED
        else:
            velocity.y = -0.5
    else:
        velocity.y -= 9.8 * delta
    # Try a small vertical step before normal collision movement.
    if is_on_floor() and wish.length_squared() > 0.01:
        var horizontal := Vector3(velocity.x,0,velocity.z) * delta
        var hit := KinematicCollision3D.new()
        if test_move(global_transform, horizontal, hit):
            var lifted := global_transform
            lifted.origin.y += STEP_HEIGHT
            if not test_move(lifted, horizontal):
                global_position.y += STEP_HEIGHT
    move_and_slide()
    if get_slide_collision_count() > 0:
        collisions += 1
    var deck_name := "Engineering" if global_position.y < 2.5 else ("Habitation" if global_position.y < 5.9 else "Bridge")
    hud.text = "CJ-508 | %s | Y %.2f m | contacts %d\nWASD move | mouse look | Shift sprint | Space jump\n1/2/3 deck spawn | R reset | Esc release mouse\nE open nearby control panel / inspect | K/O door\n%s\n%s" % [deck_name, global_position.y, collisions, inspection_text, get_parent().engineering_status()]

func _create_engineering_panel(canvas: CanvasLayer) -> void:
    panel = PanelContainer.new()
    panel.name = "EngineeringControlPanel"
    panel.position = Vector2(360, 120)
    panel.custom_minimum_size = Vector2(570, 330)
    canvas.add_child(panel)
    var column := VBoxContainer.new()
    panel.add_child(column)
    var title := Label.new()
    title.name = "PanelTitle"
    title.text = "WAYFARER | ENGINEERING CONTROL"
    title.add_theme_font_size_override("font_size", 22)
    column.add_child(title)
    panel_status = Label.new()
    panel_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    column.add_child(panel_status)
    var toggle := Button.new()
    toggle.text = "TOGGLE SELECTED SYSTEM"
    toggle.pressed.connect(_panel_toggle)
    column.add_child(toggle)
    var reset := Button.new()
    reset.text = "RESET GENERATOR THERMAL TRIP (below 65 C)"
    reset.pressed.connect(_panel_reset)
    column.add_child(reset)
    var close := Button.new()
    close.text = "CLOSE PANEL"
    close.pressed.connect(_close_engineering_panel)
    column.add_child(close)
    panel.visible = false

func _open_engineering_panel(target: String) -> void:
    panel_target = target
    panel_open = true
    panel.visible = true
    var title: Label = panel.get_node("VBoxContainer/PanelTitle")
    title.text = "WAYFARER | " + target.to_upper() + " CONTROL"
    panel_status.text = get_parent().engineering_status()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _close_engineering_panel() -> void:
    panel_open = false
    panel.visible = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _panel_toggle() -> void:
    inspection_text = get_parent().toggle_engineering(panel_target)
    panel_status.text = get_parent().engineering_status() + "\n" + inspection_text

func _panel_reset() -> void:
    inspection_text = get_parent().reset_generator_fault()
    panel_status.text = get_parent().engineering_status() + "\n" + inspection_text
