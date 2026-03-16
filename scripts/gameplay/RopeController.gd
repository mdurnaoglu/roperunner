extends Node2D
class_name RopeController

enum RopeState {
	IDLE,
	EXTENDING,
	RETRACTING,
	ATTACHED
}

@export var max_length := 460.0
@export var extend_speed := 1150.0
@export var retract_speed := 1700.0
@export var super_max_length := 10000.0
@export var super_extend_speed_multiplier := 1.45
@export var super_attach_boost := 1.12
@export var aim_angle_degrees := -42.0
@export var attach_radius := 34.0
@export var rope_width := 8.0

var state := RopeState.IDLE

var _origin := Vector2.ZERO
var _tip_position := Vector2.ZERO
var _attach_point := Vector2.ZERO
var _current_length := 0.0
var _rope_color := Color("#7b90a8")
var _extension_direction := Vector2.RIGHT
var _target_hook: Node2D
var _has_forced_target_point := false
var _forced_target_point := Vector2.ZERO
var _super_cast_active := false

var _line: Line2D

func _ready() -> void:
	z_index = -2
	_line = Line2D.new()
	_line.width = rope_width
	_line.default_color = _rope_color
	_line.joint_mode = Line2D.LINE_JOINT_ROUND
	_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_line.end_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(_line)

func configure_from_data(rope_data: Dictionary) -> void:
	_rope_color = Color(rope_data.get("color", Color("#7b90a8")))
	if is_instance_valid(_line):
		_line.default_color = _rope_color

func start_extension(origin: Vector2) -> void:
	_start_extension_internal(origin, false)

func start_super_extension(origin: Vector2) -> void:
	_start_extension_internal(origin, true)

func _start_extension_internal(origin: Vector2, super_mode: bool) -> void:
	if state == RopeState.ATTACHED:
		return
	_super_cast_active = super_mode
	_origin = origin
	_current_length = 0.0
	_tip_position = origin
	var search_length := super_max_length if _super_cast_active else max_length
	_target_hook = _find_best_target_hook(origin, search_length)
	_has_forced_target_point = false
	if is_instance_valid(_target_hook):
		_extension_direction = (_target_hook.global_position - _origin).normalized()
	else:
		_extension_direction = _aim_direction()
	state = RopeState.EXTENDING
	_update_visuals()

func start_extension_to_point(origin: Vector2, target_point: Vector2) -> void:
	if state == RopeState.ATTACHED:
		return
	_super_cast_active = false
	_origin = origin
	_current_length = 0.0
	_tip_position = origin
	_target_hook = null
	_has_forced_target_point = true
	_forced_target_point = target_point
	var to_target := _forced_target_point - _origin
	_extension_direction = to_target.normalized() if to_target.length_squared() > 0.0001 else _aim_direction()
	state = RopeState.EXTENDING
	_update_visuals()

func release_hold() -> void:
	if state == RopeState.EXTENDING:
		state = RopeState.RETRACTING

func attach_to(point: Vector2, length_override: float = -1.0) -> void:
	_attach_point = point
	_target_hook = null
	_has_forced_target_point = false
	_super_cast_active = false
	if length_override > 0.0:
		_current_length = length_override
	else:
		_current_length = _origin.distance_to(_attach_point)
	state = RopeState.ATTACHED
	_update_visuals()

func detach() -> void:
	state = RopeState.IDLE
	_current_length = 0.0
	_target_hook = null
	_has_forced_target_point = false
	_super_cast_active = false
	_update_visuals()

func is_attached() -> bool:
	return state == RopeState.ATTACHED

func is_idle() -> bool:
	return state == RopeState.IDLE

func physics_step(delta: float, origin: Vector2) -> Dictionary:
	_origin = origin
	var did_attach := false
	var pivot := Vector2.ZERO
	var attach_boost := 1.0
	var attach_spin := 0.0

	if state == RopeState.EXTENDING:
		var current_max_length := super_max_length if _super_cast_active else max_length
		var current_extend_speed := extend_speed * (super_extend_speed_multiplier if _super_cast_active else 1.0)
		if _has_forced_target_point:
			var to_forced := _forced_target_point - _origin
			if to_forced.length_squared() > 0.0001:
				_extension_direction = to_forced.normalized()
		if is_instance_valid(_target_hook):
			var to_target := _target_hook.global_position - _origin
			if to_target.length_squared() > 0.0001:
				_extension_direction = to_target.normalized()
		_current_length = min(current_max_length, _current_length + current_extend_speed * delta)
		_tip_position = _origin + _extension_direction * _current_length
		var hook: Node2D = null
		if _has_forced_target_point:
			var forced_distance := _origin.distance_to(_forced_target_point)
			if _current_length + attach_radius >= forced_distance:
				did_attach = true
				pivot = _forced_target_point
				_attach_point = pivot
				_target_hook = null
				_has_forced_target_point = false
				state = RopeState.ATTACHED
				_current_length = _origin.distance_to(_attach_point)
				_super_cast_active = false
				_update_visuals()
				return {"attached": did_attach, "pivot": pivot, "boost": attach_boost, "spin": attach_spin}
		if is_instance_valid(_target_hook):
			var target_radius := _get_hook_radius(_target_hook)
			var target_distance := _origin.distance_to(_target_hook.global_position)
			if _current_length + target_radius >= target_distance:
				hook = _target_hook
		if hook == null:
			hook = _find_hook_at_tip(_tip_position)
		if hook != null:
			did_attach = true
			pivot = hook.global_position
			attach_boost = _get_hook_boost(hook)
			if _super_cast_active:
				attach_boost = maxf(attach_boost, super_attach_boost)
			attach_spin = _get_hook_spin(hook)
			_attach_point = pivot
			_target_hook = null
			state = RopeState.ATTACHED
			_current_length = _origin.distance_to(_attach_point)
			_super_cast_active = false
		elif _current_length >= current_max_length - 0.01:
			state = RopeState.RETRACTING

	elif state == RopeState.RETRACTING:
		_current_length = move_toward(_current_length, 0.0, retract_speed * delta)
		_tip_position = _origin + _extension_direction * _current_length
		if _current_length <= 0.01:
			state = RopeState.IDLE

	elif state == RopeState.ATTACHED:
		_tip_position = _attach_point
		_current_length = _origin.distance_to(_attach_point)

	_update_visuals()
	return {"attached": did_attach, "pivot": pivot, "boost": attach_boost, "spin": attach_spin}

func get_attach_point() -> Vector2:
	return _attach_point

func _aim_direction() -> Vector2:
	return Vector2.RIGHT.rotated(deg_to_rad(aim_angle_degrees)).normalized()

func _find_best_target_hook(origin: Vector2, search_length: float = -1.0) -> Node2D:
	if search_length <= 0.0:
		search_length = max_length
	var hooks := get_tree().get_nodes_in_group("hooks")
	var best_hook: Node2D = null
	var best_score := INF
	for hook_node in hooks:
		if not (hook_node is Node2D):
			continue
		if not is_instance_valid(hook_node):
			continue
		var hook := hook_node as Node2D
		var to_hook := hook.global_position - origin
		if to_hook.x < 20.0:
			continue
		if to_hook.y > 170.0:
			continue
		var distance := to_hook.length()
		if distance > search_length + attach_radius:
			continue
		var score := distance + absf(to_hook.y) * 0.38
		if score < best_score:
			best_score = score
			best_hook = hook
	return best_hook

func _get_hook_radius(hook: Node2D) -> float:
	var radius := attach_radius
	if hook.has_method("get_attach_radius"):
		radius = float(hook.call("get_attach_radius"))
	return radius

func _get_hook_boost(hook: Node2D) -> float:
	var boost := 1.0
	if hook.has_method("get_boost_multiplier"):
		boost = float(hook.call("get_boost_multiplier"))
	return maxf(1.0, boost)

func _get_hook_spin(hook: Node2D) -> float:
	var spin := 0.0
	if hook.has_method("get_spin_angular_speed"):
		spin = float(hook.call("get_spin_angular_speed"))
	return spin

func _find_hook_at_tip(tip: Vector2) -> Node2D:
	var hooks := get_tree().get_nodes_in_group("hooks")
	for hook_node in hooks:
		if not (hook_node is Node2D):
			continue
		if not is_instance_valid(hook_node):
			continue
		var hook := hook_node as Node2D
		if hook.global_position.x < _origin.x + 16.0:
			continue
		var radius := _get_hook_radius(hook)
		if hook.global_position.distance_to(tip) <= radius:
			return hook
	return null

func _update_visuals() -> void:
	if not is_instance_valid(_line):
		return

	if state == RopeState.IDLE:
		_line.clear_points()
		queue_redraw()
		return

	var start := to_local(_origin)
	var end_point := to_local(_tip_position if state != RopeState.ATTACHED else _attach_point)
	_line.points = PackedVector2Array([start, end_point])

	var pulse := 0.66 + 0.34 * sin(Time.get_ticks_msec() * 0.012)
	if state == RopeState.EXTENDING:
		_line.default_color = _rope_color.lerp(Color("#f1fdff"), pulse * 0.35)
	else:
		_line.default_color = _rope_color

	queue_redraw()

func _draw() -> void:
	if state == RopeState.IDLE:
		return
	var tip_local := to_local(_tip_position if state != RopeState.ATTACHED else _attach_point)
	var core := Color("#d4d7de")
	if state == RopeState.EXTENDING:
		core = _rope_color.lightened(0.2)
	draw_circle(tip_local, 11.0, core)
	draw_circle(tip_local, 15.0, core * Color(1, 1, 1, 0.25))
