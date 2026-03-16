extends Node2D
class_name IntroPlatform

@export var base_color := Color("#304262")
@export var edge_color := Color("#5ee6da")
@export var thickness := 34.0

var _start_x := 0.0
var _end_x := 520.0
var _y := 760.0

func _ready() -> void:
	z_index = 2

func configure(start_x: float, end_x: float, y: float) -> void:
	_start_x = start_x
	_end_x = end_x
	_y = y
	queue_redraw()

func _draw() -> void:
	var width := _end_x - _start_x
	if width <= 1.0:
		return
	draw_rect(Rect2(_start_x, _y, width, thickness), base_color)
	draw_rect(Rect2(_start_x, _y - 4.0, width, 4.0), edge_color)
