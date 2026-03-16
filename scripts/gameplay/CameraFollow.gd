extends Camera2D
class_name CameraFollow

@export var target_path: NodePath
@export var follow_speed := 8.8
@export var look_ahead := 220.0
@export var vertical_offset := -40.0

var _target: Node2D

func _ready() -> void:
	if target_path != NodePath():
		_target = get_node(target_path) as Node2D
	enabled = true
	make_current()
	position_smoothing_enabled = false

func set_target(target: Node2D) -> void:
	_target = target

func snap_to_target() -> void:
	if not is_instance_valid(_target):
		return
	global_position = Vector2(_target.global_position.x + look_ahead, _target.global_position.y + vertical_offset)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_target):
		return
	var desired := Vector2(_target.global_position.x + look_ahead, _target.global_position.y + vertical_offset)
	var blend := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(desired, blend)
