extends Node
class_name HookSpawner

@export var player_path: NodePath
@export var hook_container_path: NodePath
@export var hook_scene: PackedScene = preload("res://scenes/HookPoint.tscn")

@export var spawn_ahead_distance := 1500.0
@export var cleanup_behind_distance := 460.0
@export var initial_offset := 340.0
@export var spacing_min := 230.0
@export var spacing_max := 350.0
@export var min_vertical_offset := 220.0
@export var max_vertical_offset := 430.0
@export var wave_amplitude := 32.0
@export var rescue_trigger_offset := 130.0
@export var rescue_spawn_ahead := 280.0
@export var rescue_cooldown := 0.28
@export var max_hooks := 36
@export var pixels_per_meter := 8.5
@export var moving_start_distance_m := 200.0
@export var moving_hook_interval := 4
@export var moving_amplitude_min := 42.0
@export var moving_amplitude_max := 86.0
@export var moving_speed_min := 1.1
@export var moving_speed_max := 1.9

var _player: Node2D
var _hook_container: Node2D
var _next_spawn_x := 0.0
var _active := true
var _rng := RandomNumberGenerator.new()
var _hook_color := Color("#f1d850")
var _intro_hook_x := 0.0
var _intro_hook: Node2D
var _pattern_index := 0
var _lane_offsets := PackedFloat32Array([240.0, 300.0, 220.0, 335.0, 255.0, 315.0, 235.0, 345.0])
var _last_spawn_y := 0.0
var _start_x := 0.0
var _rescue_timer := 0.0

func _ready() -> void:
	_rng.randomize()
	if player_path != NodePath():
		_player = get_node(player_path) as Node2D
	if hook_container_path != NodePath():
		_hook_container = get_node(hook_container_path) as Node2D

func set_color(color: Color) -> void:
	_hook_color = color

func set_active(active: bool) -> void:
	_active = active

func reset(start_x: float) -> void:
	if not is_instance_valid(_hook_container):
		return
	_start_x = start_x
	for child in _hook_container.get_children():
		child.queue_free()
	_intro_hook_x = start_x + 760.0
	_intro_hook = _spawn_hook(_intro_hook_x, _player.global_position.y - 320.0, false)
	_pattern_index = 0
	_last_spawn_y = _player.global_position.y - 320.0
	_next_spawn_x = start_x + max(initial_offset, 760.0)
	_rescue_timer = 0.0

func get_intro_hook_position() -> Vector2:
	if is_instance_valid(_intro_hook):
		return _intro_hook.global_position
	if is_instance_valid(_player):
		var hooks := _hook_container.get_children()
		for hook in hooks:
			if not (hook is Node2D):
				continue
			var hook_node := hook as Node2D
			if hook_node.global_position.x > _player.global_position.x + 20.0:
				return hook_node.global_position
	return Vector2.ZERO

func spawn_super_recovery_cluster(origin: Vector2) -> Vector2:
	if not is_instance_valid(_hook_container):
		return origin + Vector2(170.0, -180.0)
	# Deterministic cluster: first hook is a guaranteed rescue pivot, next hooks
	# continue the flow so player can keep chaining after the super fling.
	var offsets: Array[Vector2] = [
		Vector2(170.0, -180.0),
		Vector2(640.0, -300.0),
		Vector2(980.0, -250.0),
		Vector2(1320.0, -320.0)
	]
	var first: Vector2 = origin + offsets[0]
	for i in range(offsets.size()):
		var pos: Vector2 = origin + offsets[i]
		var y: float = clampf(pos.y, 92.0, origin.y - 120.0)
		var hook := _spawn_hook(pos.x, y, false)
		if hook != null and hook.has_method("set_boost_multiplier"):
			var boost: float = 1.15 if i == 0 else 1.08
			hook.call("set_boost_multiplier", boost)
	return Vector2(first.x, clampf(first.y, 92.0, origin.y - 120.0))

func _physics_process(_delta: float) -> void:
	if not _active:
		return
	if not is_instance_valid(_player) or not is_instance_valid(_hook_container):
		return

	_rescue_timer = maxf(0.0, _rescue_timer - _delta)

	while _next_spawn_x < _player.global_position.x + spawn_ahead_distance:
		_spawn_rhythm_hook(_next_spawn_x)
		var speed_factor := clampf((_player as CharacterBody2D).velocity.x / 420.0, 0.78, 1.18) if _player is CharacterBody2D else 1.0
		var base_spacing := _rng.randf_range(spacing_min, spacing_max)
		_next_spawn_x += base_spacing * speed_factor

	_ensure_rescue_hook()

	for hook in _hook_container.get_children():
		if not (hook is Node2D):
			continue
		if (hook as Node2D).global_position.x < _player.global_position.x - cleanup_behind_distance:
			hook.queue_free()

	if _hook_container.get_child_count() > max_hooks:
		var removable := _hook_container.get_children()
		removable.sort_custom(func(a, b): return (a as Node2D).global_position.x < (b as Node2D).global_position.x)
		var extra := _hook_container.get_child_count() - max_hooks
		for i in range(extra):
			(removable[i] as Node).queue_free()

func _spawn_rhythm_hook(spawn_x: float) -> Node2D:
	var lane_offset := _lane_offsets[_pattern_index % _lane_offsets.size()]
	_pattern_index += 1
	var y := _player.global_position.y - lane_offset
	y += sin(spawn_x * 0.0065) * wave_amplitude
	var swing_continuity_bias := (_last_spawn_y - y) * 0.22
	y += swing_continuity_bias
	y = clampf(y, 92.0, _player.global_position.y - 145.0)
	_last_spawn_y = y
	var hook := _spawn_hook(spawn_x, y, true)
	if hook == null:
		return null
	var spawn_distance_m: float = (spawn_x - _start_x) / maxf(pixels_per_meter, 0.01)
	var should_move: bool = spawn_distance_m >= moving_start_distance_m and _pattern_index % max(moving_hook_interval, 1) == 0
	if should_move and hook.has_method("set_horizontal_mover"):
		var center := hook.global_position
		var amplitude: float = _rng.randf_range(moving_amplitude_min, moving_amplitude_max)
		var speed: float = _rng.randf_range(moving_speed_min, moving_speed_max)
		hook.call("set_horizontal_mover", center, amplitude, speed, _rng.randf_range(0.0, TAU))
		if hook.has_method("set_boost_multiplier"):
			hook.call("set_boost_multiplier", 1.06)
	return hook

func _ensure_rescue_hook() -> void:
	if _rescue_timer > 0.0:
		return
	var lowest_forward_hook_y := -INF
	var has_forward_hook := false
	var has_near_rescue_candidate := false
	for hook in _hook_container.get_children():
		if not (hook is Node2D):
			continue
		var hook_node := hook as Node2D
		if hook_node.global_position.x < _player.global_position.x + 24.0:
			continue
		if hook_node.global_position.x <= _player.global_position.x + rescue_spawn_ahead + 140.0:
			has_near_rescue_candidate = true
		has_forward_hook = true
		lowest_forward_hook_y = maxf(lowest_forward_hook_y, hook_node.global_position.y)

	var player_y := _player.global_position.y
	var needs_rescue := (not has_forward_hook) or player_y > lowest_forward_hook_y + rescue_trigger_offset
	if not needs_rescue:
		return
	if has_near_rescue_candidate:
		return

	var rescue_x := maxf(_next_spawn_x - 120.0, _player.global_position.x + rescue_spawn_ahead)
	var rescue_y := clampf(player_y - 210.0, 120.0, player_y - 130.0)
	_spawn_hook(rescue_x, rescue_y, false)
	_rescue_timer = rescue_cooldown

func _spawn_hook(spawn_x: float, forced_y: float = INF, add_jitter: bool = true) -> Node2D:
	if hook_scene == null:
		return null
	var hook = hook_scene.instantiate()
	if hook == null or not (hook is Node2D):
		return null
	var hook_node := hook as Node2D
	var vertical := _rng.randf_range(min_vertical_offset, max_vertical_offset)
	var wave := sin(spawn_x * 0.0082) * wave_amplitude
	var y := _player.global_position.y - vertical + wave
	if forced_y != INF:
		y = forced_y
	y = clamp(y, 90.0, _player.global_position.y - 150.0)
	var spawn_jitter := _rng.randf_range(-30.0, 34.0) if add_jitter else 0.0
	hook_node.global_position = Vector2(spawn_x + spawn_jitter, y)
	if hook_node.has_method("set_color"):
		hook_node.call("set_color", _hook_color)
	_hook_container.add_child(hook_node)
	return hook_node
