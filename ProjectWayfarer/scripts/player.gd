extends CharacterBody3D
class_name WayfarerPlayer
const SPEED := 4.5
const GRAVITY := 18.0
const SENSITIVITY := 0.0025
var camera: Camera3D
var ray: RayCast3D
var prompt: Label
var controls: Dictionary = {}
var main: Node
func _ready() -> void:
    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.32
    capsule.height = 1.7
    collider.shape = capsule
    collider.position.y = 0.85
    add_child(collider)
    camera = Camera3D.new()
    camera.position.y = 1.52
    camera.current = true
    add_child(camera)
    ray = RayCast3D.new()
    ray.target_position = Vector3(0, 0, -3)
    camera.add_child(ray)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * SENSITIVITY)
        camera.rotate_x(-event.relative.y * SENSITIVITY)
        camera.rotation.x = clampf(camera.rotation.x, -1.45, 1.45)
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
        elif event.keycode == KEY_E and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            ray.force_raycast_update()
            var hit := ray.get_collider()
            if controls.has(hit): main.call("execute_command", str(controls[hit]))
func _physics_process(dt: float) -> void:
    velocity.y = -GRAVITY * dt if is_on_floor() else velocity.y - GRAVITY * dt
    var direction := Vector3.ZERO
    if Input.is_key_pressed(KEY_W): direction.z -= 1.0
    if Input.is_key_pressed(KEY_S): direction.z += 1.0
    if Input.is_key_pressed(KEY_A): direction.x -= 1.0
    if Input.is_key_pressed(KEY_D): direction.x += 1.0
    direction = (global_transform.basis * direction).normalized()
    var speed_factor := float(main.call("survival_movement_multiplier"))
    velocity.x = direction.x * SPEED * speed_factor
    velocity.z = direction.z * SPEED * speed_factor
    move_and_slide()
    ray.force_raycast_update()
    var hit := ray.get_collider()
    if prompt != null:
        prompt.text = "[E] " + str(controls[hit]).replace("_", " ").to_upper() if controls.has(hit) else ""
