extends CharacterBody3D

@export var walk_speed := 5.5
@export var sprint_speed := 8.0
@export var jump_velocity := 5.2
@export var look_sensitivity := 0.0025

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var pitch := 0.0
var camera: Camera3D

func _ready() -> void:
    camera = get_node("Head/Camera3D")
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * look_sensitivity)
        pitch = clampf(pitch - event.relative.y * look_sensitivity, deg_to_rad(-80), deg_to_rad(80))
        camera.rotation.x = pitch
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var dir := (transform.basis * Vector3(input_vec.x, 0, input_vec.y)).normalized()
    var speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
    velocity.x = move_toward(velocity.x, dir.x * speed, 18.0 * delta)
    velocity.z = move_toward(velocity.z, dir.z * speed, 18.0 * delta)
    move_and_slide()

    if Input.is_action_just_pressed("fire"):
        _hit_or_cast()
    if Input.is_action_just_pressed("interact"):
        _interact_nearby()

func _hit_or_cast() -> void:
    var from := camera.global_position
    var to := from + -camera.global_transform.basis.z * 45.0
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.exclude = [get_rid()]
    var result := get_world_3d().direct_space_state.intersect_ray(query)
    if result and result.collider is RigidBody3D:
        result.collider.apply_central_impulse(-camera.global_transform.basis.z * 11.0 + Vector3.UP * 3.5)

func _interact_nearby() -> void:
    var nearest: RigidBody3D
    var best := 3.2
    for node in get_tree().get_nodes_in_group("fish"):
        if node is RigidBody3D:
            var d := global_position.distance_to(node.global_position)
            if d < best:
                best = d
                nearest = node
    if nearest:
        var main := get_tree().current_scene
        if main.has_method("add_cash"):
            main.add_cash(10)
        nearest.queue_free()
