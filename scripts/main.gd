extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const FISH_SCRIPT = preload("res://scripts/fish.gd")
const OCEAN_SHADER = preload("res://shaders/ocean.gdshader")

var player: CharacterBody3D
var hud_label: Label
var fish_scene_nodes: Array[Node3D] = []
var cash := 0

func _ready() -> void:
    _setup_environment()
    _create_ocean()
    _create_island()
    _create_player()
    _create_fish(Vector3(4, 0.8, -8))
    _create_fish(Vector3(-5, 0.8, -12))
    _create_hud()

func _setup_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.08, 0.25, 0.48)
    sky_mat.sky_horizon_color = Color(0.65, 0.82, 0.9)
    sky.sky_material = sky_mat
    env.sky = sky
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.glow_enabled = true
    env.glow_intensity = 0.35
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.68, 0.78)
    env.ambient_light_energy = 0.65
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 80.0
    add_child(sun)

func _create_ocean() -> void:
    var water := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(500, 500)
    plane.subdivide_width = 128
    plane.subdivide_depth = 128
    water.mesh = plane
    water.position.y = -0.35
    var mat := ShaderMaterial.new()
    mat.shader = OCEAN_SHADER
    water.material_override = mat
    add_child(water)

func _create_island() -> void:
    var ground := StaticBody3D.new()
    ground.position = Vector3(0, -2.0, 0)
    var mesh := MeshInstance3D.new()
    var island_mesh := CylinderMesh.new()
    island_mesh.top_radius = 18.0
    island_mesh.bottom_radius = 18.0
    island_mesh.height = 4.0
    mesh.mesh = island_mesh
    var sand := StandardMaterial3D.new()
    sand.albedo_color = Color(0.78, 0.66, 0.43)
    sand.roughness = 0.95
    mesh.material_override = sand
    ground.add_child(mesh)
    var shape_node := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = 18.0
    shape.height = 4.0
    shape_node.shape = shape
    ground.add_child(shape_node)
    add_child(ground)

    var rock := MeshInstance3D.new()
    var rock_mesh := SphereMesh.new()
    rock_mesh.radius = 5.5
    rock_mesh.height = 8.0
    rock.mesh = rock_mesh
    rock.position = Vector3(0, 3.2, 4)
    var rock_mat := StandardMaterial3D.new()
    rock_mat.albedo_color = Color(0.24, 0.29, 0.3)
    rock_mat.roughness = 1.0
    rock.material_override = rock_mat
    add_child(rock)

func _create_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 2.2, 0)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.8
    collision.shape = capsule
    player.add_child(collision)

    var camera_pivot := Node3D.new()
    camera_pivot.name = "Head"
    camera_pivot.position.y = 0.65
    player.add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.current = true
    camera.position = Vector3(0, 0, 0)
    camera_pivot.add_child(camera)
    player.set_meta("camera_path", NodePath("Head/Camera3D"))
    add_child(player)

func _create_fish(pos: Vector3) -> void:
    var fish := RigidBody3D.new()
    fish.name = "Fish"
    fish.add_to_group("fish")
    fish.set_script(FISH_SCRIPT)
    fish.position = pos
    fish.mass = 1.8
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 0.48
    collision.shape = shape
    fish.add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.42
    mesh.height = 0.8
    visual.mesh = mesh
    var fish_mat := StandardMaterial3D.new()
    fish_mat.albedo_color = Color(0.92, 0.39, 0.24)
    fish_mat.metallic = 0.25
    fish_mat.roughness = 0.28
    visual.material_override = fish_mat
    fish.add_child(visual)
    add_child(fish)
    fish_scene_nodes.append(fish)

func _create_hud() -> void:
    var layer := CanvasLayer.new()
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(340, 112)
    layer.add_child(panel)
    hud_label = Label.new()
    hud_label.text = "HOW TO FISH  |  $0\nWASD — движение · мышь — обзор\nF — удар/заброс · E — подобрать рыбу"
    panel.add_child(hud_label)
    add_child(layer)

func _process(_delta: float) -> void:
    if is_instance_valid(hud_label):
        hud_label.text = "HOW TO FISH  |  $%d\nWASD — движение · мышь — обзор\nF — импульс · E — продать ближайшую рыбу" % cash

func add_cash(amount: int) -> void:
    cash += amount
