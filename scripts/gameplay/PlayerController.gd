extends CharacterBody2D
class_name PlayerController

const SWING_CONTROLLER_SCRIPT := preload("res://scripts/gameplay/SwingController.gd")

signal fell_out

enum MotionState {
	FREE,
	SWINGING,
	DEAD
}

@export var run_speed := 340.0
@export var run_acceleration := 1040.0
@export var cruise_damping := 560.0
@export var gravity := 1820.0
@export var fall_gravity_multiplier := 1.55
@export var fail_y := 1250.0
@export var jump_impulse := 920.0
@export var super_cast_speed_boost := 1.12
@export var rotating_launch_forward_speed := 980.0
@export var rotating_launch_upward_speed := -700.0
@export var rotating_launch_assist_time := 1.25
@export var launch_assist_gravity_scale := 0.32
@export var post_launch_soft_fall_time := 0.9
@export var post_launch_max_fall_speed := 320.0

var rope_controller

var motion_state := MotionState.FREE
var swing = SWING_CONTROLLER_SCRIPT.new()

var _body_color := Color("#4be9d5")
var _hood_color := Color("#1a2030")
var _runner_phase := 0.0
var _on_intro_platform := false
var _intro_platform_y := 710.0
var _intro_platform_end_x := 0.0
var _pending_release_boost := 1.0
var _pending_spin_fling := false
var _fling_glide_timer := 0.0
var _super_cast_armed := false
var _super_cast_boost_pending := false
var _super_cast_disable_spin_next_attach := false
var _launch_assist_timer := 0.0
var _soft_fall_timer := 0.0

func _ready() -> void:
	rope_controller = get_node("RopeController")
	z_index = 8
	velocity = Vector2(run_speed, 0.0)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if motion_state == MotionState.DEAD:
		return
	if _launch_assist_timer > 0.0:
		_launch_assist_timer = maxf(0.0, _launch_assist_timer - delta)
	if _soft_fall_timer > 0.0:
		_soft_fall_timer = maxf(0.0, _soft_fall_timer - delta)

	if motion_state == MotionState.FREE:
		_update_free_motion(delta)
		var rope_result: Dictionary = rope_controller.physics_step(delta, global_position)
		if bool(rope_result.get("attached", false)):
			var boost := float(rope_result.get("boost", 1.0))
			var spin := float(rope_result.get("spin", 0.0))
			_begin_swing(Vector2(rope_result.get("pivot", global_position)), boost, spin)
		elif _super_cast_boost_pending and rope_controller.is_idle():
			_super_cast_boost_pending = false

	elif motion_state == MotionState.SWINGING:
		var swing_result: Dictionary = swing.step(delta, gravity)
		global_position = Vector2(swing_result.get("position", global_position))
		velocity = Vector2(swing_result.get("velocity", velocity))
		rope_controller.physics_step(delta, global_position)
		if swing.should_auto_release_super():
			_release_swing()

	if global_position.y > fail_y:
		_kill()

	_runner_phase += delta * clamp(abs(velocity.x) / max(run_speed, 1.0), 0.6, 2.6)
	queue_redraw()

func _update_free_motion(delta: float) -> void:
	var x_damping := cruise_damping
	if _fling_glide_timer > 0.0:
		_fling_glide_timer = maxf(0.0, _fling_glide_timer - delta)
		x_damping *= 0.28

	if velocity.x < run_speed:
		velocity.x = move_toward(velocity.x, run_speed, run_acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, run_speed, x_damping * delta)

	if _on_intro_platform and global_position.x <= _intro_platform_end_x:
		global_position.x += velocity.x * delta
		global_position.y = _intro_platform_y
		velocity.y = 0.0
		return

	var gravity_scale := fall_gravity_multiplier if velocity.y > 0.0 and not _on_intro_platform else 1.0
	if _launch_assist_timer > 0.0:
		gravity_scale = minf(gravity_scale, launch_assist_gravity_scale)
	velocity.y += gravity * gravity_scale * delta
	if _soft_fall_timer > 0.0:
		velocity.y = minf(velocity.y, post_launch_max_fall_speed)
	global_position += velocity * delta
	if _on_intro_platform and global_position.x <= _intro_platform_end_x and velocity.y >= 0.0:
		if global_position.y >= _intro_platform_y:
			global_position.y = _intro_platform_y
			velocity.y = 0.0

func handle_press() -> void:
	if motion_state == MotionState.DEAD:
		return
	if motion_state == MotionState.SWINGING:
		return
	if _super_cast_armed:
		_super_cast_armed = false
		_super_cast_boost_pending = true
		rope_controller.start_super_extension(global_position)
		return
	rope_controller.start_extension(global_position)

func handle_release() -> void:
	if motion_state == MotionState.SWINGING:
		_release_swing()
		return
	if motion_state != MotionState.FREE:
		return
	rope_controller.release_hold()

func perform_intro_jump() -> void:
	if motion_state != MotionState.FREE:
		return
	_on_intro_platform = false
	velocity.y = -jump_impulse

func set_intro_platform(enabled: bool, platform_y: float, platform_end_x: float) -> void:
	_on_intro_platform = enabled
	_intro_platform_y = platform_y
	_intro_platform_end_x = platform_end_x
	if _on_intro_platform and global_position.y > _intro_platform_y:
		global_position.y = _intro_platform_y
		velocity.y = minf(velocity.y, 0.0)

func force_intro_ground_run(platform_y: float) -> void:
	if motion_state != MotionState.FREE:
		return
	_on_intro_platform = true
	_intro_platform_y = platform_y
	global_position.y = platform_y
	velocity.y = 0.0
	velocity.x = maxf(velocity.x, run_speed)

func cast_rope_to_point(target_point: Vector2) -> void:
	if motion_state != MotionState.FREE:
		return
	rope_controller.start_extension_to_point(global_position, target_point)

func activate_super_hook(_max_distance: float = 0.0) -> bool:
	if motion_state == MotionState.DEAD:
		return false
	_super_cast_armed = true
	_super_cast_boost_pending = false
	_super_cast_disable_spin_next_attach = true
	return true

func activate_super_hook_to_point(_pivot: Vector2) -> bool:
	# Backward-compatible entry point for existing callers.
	if motion_state == MotionState.DEAD:
		return false
	_super_cast_armed = true
	_super_cast_boost_pending = false
	_super_cast_disable_spin_next_attach = true
	return true

func attach_to_nearest_forward_hook(max_distance: float = 520.0) -> bool:
	var chosen_hook := _find_best_forward_hook(max_distance)
	if chosen_hook == null:
		return false
	var hook_spin := 0.0
	if chosen_hook.has_method("get_spin_angular_speed"):
		hook_spin = float(chosen_hook.call("get_spin_angular_speed"))
	_begin_swing(chosen_hook.global_position, 1.0, hook_spin)
	return true

func _find_best_forward_hook(max_distance: float, prefer_above: bool = false) -> Node2D:
	var chosen_hook: Node2D = null
	var best_score := INF
	var hooks := get_tree().get_nodes_in_group("hooks")
	for hook_node in hooks:
		if not (hook_node is Node2D):
			continue
		var hook := hook_node as Node2D
		var to_hook := hook.global_position - global_position
		if to_hook.x < 40.0:
			continue
		if prefer_above and to_hook.y > -40.0:
			continue
		var distance := to_hook.length()
		if distance > max_distance:
			continue
		var score := distance + absf(to_hook.y) * 0.35
		if score < best_score:
			best_score = score
			chosen_hook = hook
	return chosen_hook

func _begin_swing(pivot: Vector2, boost: float = 1.0, hook_spin: float = 0.0) -> void:
	motion_state = MotionState.SWINGING
	_pending_release_boost = maxf(1.0, boost)
	if _super_cast_disable_spin_next_attach:
		hook_spin = 0.0
		_super_cast_disable_spin_next_attach = false
	_pending_spin_fling = absf(hook_spin) > 0.01
	if _super_cast_boost_pending:
		_pending_release_boost = maxf(_pending_release_boost, super_cast_speed_boost)
		_super_cast_boost_pending = false
	swing.attach(pivot, global_position, velocity, hook_spin)
	if _pending_spin_fling:
		swing.start_rotating_hook_fling(signf(hook_spin))
	rope_controller.attach_to(pivot, swing.rope_length)

func _release_swing() -> void:
	if motion_state != MotionState.SWINGING:
		return
	motion_state = MotionState.FREE
	velocity = swing.release_velocity()
	velocity.x = maxf(velocity.x * 1.05 * _pending_release_boost, run_speed * 0.9)
	if _pending_spin_fling:
		# Rotating hooks should launch forward-upward and then lose speed gradually.
		velocity = Vector2(
			maxf(velocity.x, rotating_launch_forward_speed),
			minf(velocity.y, rotating_launch_upward_speed)
		)
		_fling_glide_timer = 0.9
		_launch_assist_timer = maxf(_launch_assist_timer, rotating_launch_assist_time)
		_soft_fall_timer = maxf(_soft_fall_timer, post_launch_soft_fall_time + 0.35)
	_pending_release_boost = 1.0
	_pending_spin_fling = false
	if velocity.y > 240.0:
		velocity.y = 240.0
	rope_controller.detach()

func set_player_data(data: Dictionary) -> void:
	_body_color = Color(data.get("color", Color("#4be9d5")))
	queue_redraw()

func set_rope_data(data: Dictionary) -> void:
	rope_controller.configure_from_data(data)

func reset_run(start_position: Vector2) -> void:
	global_position = start_position
	velocity = Vector2(run_speed, 0.0)
	motion_state = MotionState.FREE
	_fling_glide_timer = 0.0
	_super_cast_armed = false
	_super_cast_boost_pending = false
	_super_cast_disable_spin_next_attach = false
	_pending_spin_fling = false
	_launch_assist_timer = 0.0
	_soft_fall_timer = 0.0
	rope_controller.detach()
	swing.clear()
	queue_redraw()

func kill_for_game_over() -> void:
	if motion_state == MotionState.DEAD:
		return
	_kill(false)

func _kill(emit: bool = true) -> void:
	motion_state = MotionState.DEAD
	rope_controller.detach()
	swing.clear()
	if emit:
		emit_signal("fell_out")

func _draw() -> void:
	var bob := 1.6 * sin(_runner_phase * 6.2) if motion_state == MotionState.FREE else 0.0

	draw_circle(Vector2(0, 26), 22.0, _body_color.darkened(0.2))
	draw_circle(Vector2(0, 2 + bob), 18.0, _hood_color)
	draw_circle(Vector2(0, 26), 16.0, _body_color)
	draw_rect(Rect2(-11.0, 18.0, 22.0, 26.0), _body_color)
	draw_rect(Rect2(-7.0, -2.0 + bob, 14.0, 8.0), Color("#f8fbff"), true)

	var stride := 9.0 * sin(_runner_phase * 12.0)
	draw_line(Vector2(-8, 43), Vector2(-13 + stride, 56), Color("#0f1521"), 4.0, true)
	draw_line(Vector2(8, 43), Vector2(13 - stride, 56), Color("#0f1521"), 4.0, true)

	draw_circle(Vector2(0, 53), 5.0, Color(0, 0, 0, 0.32))
