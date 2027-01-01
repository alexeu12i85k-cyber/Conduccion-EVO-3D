extends CharacterBody3D

var drive_input := 0.0
var steer_input := 0.0
var current_speed := 0.0
var steering_angle := 0.0
const MAX_SPEED := 31.0
const REVERSE_SPEED := 9.0
const ACCELERATION := 12.0
const BRAKING := 23.0
const DRAG := 3.2
const STEER_RATE := 1.65

func _physics_process(delta: float) -> void:
    var target_speed := MAX_SPEED if drive_input > 0.0 else -REVERSE_SPEED if drive_input < 0.0 else 0.0
    var rate := ACCELERATION if absf(target_speed) > absf(current_speed) else BRAKING
    if is_zero_approx(drive_input):
        rate = DRAG
    current_speed = move_toward(current_speed, target_speed, rate * delta)
    var steer_strength := clampf(absf(current_speed) / 7.0, 0.0, 1.0)
    steering_angle = move_toward(steering_angle, steer_input, STEER_RATE * delta)
    rotate_y(-steering_angle * steer_strength * delta * signf(current_speed))
    var forward := -global_transform.basis.z
    velocity.x = forward.x * current_speed
    velocity.z = forward.z * current_speed
    velocity.y = -9.8
    move_and_slide()
    if absf(global_position.x) > 5.8:
        current_speed = move_toward(current_speed, 0.0, 12.0 * delta)
        global_position.x = clampf(global_position.x, -5.8, 5.8)
