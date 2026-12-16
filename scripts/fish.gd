extends RigidBody3D

var struggle_clock := 0.0

func _ready() -> void:
    add_to_group("fish")
    contact_monitor = true
    max_contacts_reported = 4

func _physics_process(delta: float) -> void:
    struggle_clock += delta
    if struggle_clock >= 1.1 and linear_velocity.length() < 1.5:
        struggle_clock = 0.0
        apply_central_impulse(Vector3(randf_range(-2, 2), randf_range(2.5, 4.5), randf_range(-2, 2)))
