extends Node2D
class_name HookPoint

@export var attach_radius := 34.0
@export var base_color := Color("#f1d850")

var _phase := 0.0
var _is_moving_x := false
var _move_anchor := Vector2.ZERO
var _move_amplitude := 0.0
var _move_speed := 0.0
var _move_phase := 0.0
var _boost_multiplier := 1.0

func _ready() -> void:
	add_to_group("hooks")
	_phase = randf() * TAU

func _process(delta: float) -> void:
	_phase += delta * 2.3
	if _is_moving_x:
		_move_phase += _move_speed * delta
		global_position = Vector2(
			_move_anchor.x + sin(_move_phase) * _move_amplitude,
			_move_anchor.y
		)
	queue_redraw()

func get_attach_radius() -> float:
	return attach_radius

func get_boost_multiplier() -> float:
	return _boost_multiplier

func get_spin_angular_speed() -> float:
	return 0.0

func set_color(color: Color) -> void:
	base_color = color
	queue_redraw()

func set_boost_multiplier(value: float) -> void:
	_boost_multiplier = maxf(1.0, value)

func set_horizontal_mover(center: Vector2, amplitude: float, speed: float, start_phase: float = 0.0) -> void:
	_is_moving_x = true
	_move_anchor = center
	_move_amplitude = maxf(8.0, amplitude)
	_move_speed = maxf(0.2, speed)
	_move_phase = start_phase
	global_position = center

func set_rotating(center: Vector2, _radius: float, _angular_speed: float, start_angle: float = 0.0) -> void:
	# Backward compatibility for old spawner calls.
	set_horizontal_mover(center, 54.0, 1.4, start_angle)

func _draw() -> void:
	var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(_phase))
	var glow := base_color * Color(1.0, 1.0, 1.0, 0.24 * pulse)
	draw_circle(Vector2.ZERO, attach_radius + 7.0, glow)
	var core_color := base_color.lightened(0.22) if _is_moving_x else base_color.lightened(0.1)
	draw_circle(Vector2.ZERO, attach_radius * 0.58, core_color)
	draw_arc(Vector2.ZERO, attach_radius, 0.0, TAU, 28, base_color.lightened(0.35), 4.0, true)

	if _is_moving_x:
		var arm_color := base_color.lightened(0.55)
		var arm_length := attach_radius + 8.0
		draw_line(Vector2(-arm_length, 0), Vector2(arm_length, 0), arm_color, 3.0, true)
		draw_circle(Vector2(-arm_length, 0), 3.0, arm_color)
		draw_circle(Vector2(arm_length, 0), 3.0, arm_color)
