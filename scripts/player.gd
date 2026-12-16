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
    if OS.has_feature("mobile"):
        _setup_touch()
    else:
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
    if touch_move.length() > 0.05:
        input_vec = touch_move
    var dir := (transform.basis * Vector3(input_vec.x, 0, input_vec.y)).normalized()
    var speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) or touch_move.length() > 0.9 else walk_speed
    velocity.x = move_toward(velocity.x, dir.x * speed, 18.0 * delta)
    velocity.z = move_toward(velocity.z, dir.z * speed, 18.0 * delta)
    move_and_slide()

    if spin_left > 0.0:
        var step := minf(spin_left, delta * TAU * 2.0)
        rotate_y(step)
        spin_left -= step
    if Input.is_action_just_pressed("fire"):
        _hit_or_cast()
        if is_instance_valid(touch_ui):
            Input.action_release("fire")
    if Input.is_action_just_pressed("interact"):
        _interact_nearby()

func _hit_or_cast() -> void:
    var from := camera.global_position
    var to := from + -camera.global_transform.basis.z * 45.0
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.exclude = [get_rid()]
    var result := get_world_3d().direct_space_state.intersect_ray(query)
    if result and result.collider is RigidBody3D:
        result.collider.apply_central_impulse(-camera.global_transform.basis.z * (11.0 + charge * 15.0) + Vector3.UP * 3.5)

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

var touch_move := Vector2.ZERO
var move_id := -1
var look_id := -1
var move_origin := Vector2.ZERO
var touch_ui: Control
var knob: Label
var charge := 0.0
var fire_id := -1
var fire_start := 0
var spin_left := 0.0
var buttons: Dictionary = {}
var editing := false
var config := ConfigFile.new()

func _setup_touch() -> void:
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)
    touch_ui = Control.new()
    layer.add_child(touch_ui)
    touch_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    touch_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
    config.load("user://hud.cfg")
    _touch_button("jump", "ПРЫЖОК", Vector2(0.88, 0.70))
    _touch_button("fire", "УДАР", Vector2(0.89, 0.48))
    _touch_button("interact", "ВЗЯТЬ", Vector2(0.73, 0.82))
    _touch_button("spin", "360°", Vector2(0.72, 0.58))
    _touch_button("edit", "HUD", Vector2(0.91, 0.12))
    knob = Label.new()
    knob.text = "●"
    knob.add_theme_font_size_override("font_size", 64)
    knob.modulate = Color(1,1,1,0.65)
    knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
    touch_ui.add_child(knob)
    knob.position = get_viewport().get_visible_rect().size * Vector2(0.15,0.75)
    var hint := Label.new()
    hint.text = "+"
    hint.add_theme_font_size_override("font_size", 28)
    hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
    touch_ui.add_child(hint)
    hint.position = get_viewport().get_visible_rect().size * 0.5 - Vector2(8,16)

func _touch_button(action: String, title: String, pos: Vector2) -> void:
    var b := Button.new()
    b.text = title
    b.mouse_filter = Control.MOUSE_FILTER_IGNORE
    b.focus_mode = Control.FOCUS_NONE
    b.add_theme_font_size_override("font_size", 23)
    b.size = Vector2(136,76)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.04,0.12,0.18,0.72)
    style.set_corner_radius_all(24)
    style.set_border_width_all(2)
    style.border_color = Color(0.8,0.95,1,0.65)
    b.add_theme_stylebox_override("normal",style)
    touch_ui.add_child(b)
    b.position = config.get_value("positions",action,get_viewport().get_visible_rect().size * pos - b.size * 0.5)
    buttons[action] = b

var drag_id := -1
var drag_button: Button

func _input(event: InputEvent) -> void:
    if not is_instance_valid(touch_ui):
        return
    if event is InputEventScreenTouch:
        if event.pressed:
            for action in buttons:
                var b: Button = buttons[action]
                if b.get_rect().has_point(event.position):
                    if action == "edit":
                        editing = not editing
                        b.text = "ГОТОВО" if editing else "HUD"
                        if not editing:
                            config.save("user://hud.cfg")
                    elif editing:
                        drag_id = event.index
                        drag_button = b
                    elif action == "spin":
                        spin_left = TAU
                    elif action == "fire":
                        fire_id = event.index
                        fire_start = Time.get_ticks_msec()
                    else:
                        Input.action_press(action)
                        b.set_meta("finger",event.index)
                    return
            if editing:
                return
            if event.position.x < get_viewport().get_visible_rect().size.x * 0.45 and move_id == -1:
                move_id = event.index
                move_origin = event.position
                knob.position = event.position - Vector2(20,40)
            elif look_id == -1:
                look_id = event.index
        else:
            if event.index == move_id:
                move_id = -1
                touch_move = Vector2.ZERO
                knob.position = get_viewport().get_visible_rect().size * Vector2(0.15,0.75)
            if event.index == look_id:
                look_id = -1
            if event.index == fire_id:
                fire_id = -1
                charge = clampf(float(Time.get_ticks_msec()-fire_start)/1000.0,0.0,1.0)
                Input.action_press("fire")
            if event.index == drag_id:
                drag_id = -1
                drag_button = null
            for action in buttons:
                var b: Button = buttons[action]
                if b.get_meta("finger",-1) == event.index:
                    Input.action_release(action)
                    b.remove_meta("finger")
    elif event is InputEventScreenDrag:
        if event.index == drag_id and is_instance_valid(drag_button):
            drag_button.position += event.relative
            for action in buttons:
                if buttons[action] == drag_button:
                    config.set_value("positions",action,drag_button.position)
        elif event.index == move_id:
            touch_move = ((event.position-move_origin)/90.0).limit_length()
            knob.position = move_origin + touch_move * 90.0 - Vector2(20,40)
        elif event.index == look_id:
            rotate_y(-event.relative.x * 0.004)
            pitch = clampf(pitch-event.relative.y*0.004,-1.39,1.39)
            camera.rotation.x = pitch

func _process(_delta: float) -> void:
    if fire_id != -1:
        buttons["fire"].text = "%d%%" % int(clampf(float(Time.get_ticks_msec()-fire_start)/1000.0,0.0,1.0)*100.0)
    elif buttons.has("fire"):
        buttons["fire"].text = "УДАР"
