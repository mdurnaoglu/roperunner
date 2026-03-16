extends RefCounted
class_name SwingController

var active := false
var pivot := Vector2.ZERO
var rope_length := 220.0
var theta := 0.0
var angular_velocity := 0.0
var angular_damping := 0.998
var max_angular_speed := 10.5
var spin_drive_accel := 0.0
var _last_velocity := Vector2.ZERO
var _super_active := false
var _super_accumulated_angle := 0.0
var _super_prev_theta := 0.0
var _super_release_boost := 1.36
var _super_target_angle := TAU

func attach(pivot_position: Vector2, player_position: Vector2, incoming_velocity: Vector2, hook_spin_speed: float = 0.0) -> void:
	pivot = pivot_position
	rope_length = max(player_position.distance_to(pivot_position), 72.0)
	var radial := (player_position - pivot_position) / rope_length
	theta = atan2(radial.x, radial.y)
	var tangent := Vector2(cos(theta), -sin(theta))
	angular_velocity = clampf(incoming_velocity.dot(tangent) / rope_length, -max_angular_speed, max_angular_speed)
	spin_drive_accel = clampf(hook_spin_speed * 0.42, -3.2, 3.2)
	angular_velocity = clampf(angular_velocity + spin_drive_accel * 0.22, -max_angular_speed, max_angular_speed)
	_super_active = false
	_super_accumulated_angle = 0.0
	_super_prev_theta = theta
	_last_velocity = tangent * angular_velocity * rope_length
	active = true

func start_super_spin(direction: float = 1.0, turns: float = 2.0) -> void:
	if not active:
		return
	_super_active = true
	_super_accumulated_angle = 0.0
	_super_prev_theta = theta
	var signed := 1.0 if direction >= 0.0 else -1.0
	angular_velocity = signed * maxf(absf(angular_velocity), 9.2)
	spin_drive_accel += signed * 2.2
	_super_release_boost = 1.36
	_super_target_angle = TAU * maxf(1.0, turns)

func start_rotating_hook_fling(direction: float = 1.0) -> void:
	if not active:
		return
	_super_active = true
	_super_accumulated_angle = 0.0
	_super_prev_theta = theta
	var signed := 1.0 if direction >= 0.0 else -1.0
	angular_velocity = signed * maxf(absf(angular_velocity), 8.6)
	spin_drive_accel += signed * 2.6
	_super_release_boost = 1.32
	_super_target_angle = PI * 0.72

func step(delta: float, gravity_force: float) -> Dictionary:
	if not active:
		return {"position": Vector2.ZERO, "velocity": Vector2.ZERO}

	var angular_accel := -(gravity_force / rope_length) * sin(theta)
	var drive_factor: float = 0.4 + 0.6 * absf(cos(theta))
	angular_accel += spin_drive_accel * drive_factor
	angular_velocity += angular_accel * delta
	angular_velocity *= pow(angular_damping, delta * 60.0)
	angular_velocity = clampf(angular_velocity, -max_angular_speed, max_angular_speed)
	theta += angular_velocity * delta
	if _super_active:
		var delta_theta := absf(wrapf(theta - _super_prev_theta, -PI, PI))
		_super_accumulated_angle += delta_theta
		_super_prev_theta = theta

	var radial := Vector2(sin(theta), cos(theta))
	var tangent := Vector2(cos(theta), -sin(theta))
	var position := pivot + radial * rope_length
	_last_velocity = tangent * angular_velocity * rope_length
	return {"position": position, "velocity": _last_velocity}

func should_auto_release_super() -> bool:
	return _super_active and _super_accumulated_angle >= _super_target_angle

func release_velocity() -> Vector2:
	active = false
	if _super_active:
		_last_velocity *= _super_release_boost
	spin_drive_accel = 0.0
	_super_active = false
	_super_accumulated_angle = 0.0
	_super_target_angle = TAU
	return _last_velocity

func clear() -> void:
	active = false
	spin_drive_accel = 0.0
	_super_active = false
	_super_accumulated_angle = 0.0
	_super_target_angle = TAU
	_last_velocity = Vector2.ZERO
