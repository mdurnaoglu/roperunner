extends Node
class_name ScoreSystem

signal distance_changed(new_distance_meters)

@export var pixels_per_meter := 8.5

var _start_x := 0.0
var _distance_meters := 0

func reset(start_x: float) -> void:
	_start_x = start_x
	_distance_meters = 0
	emit_signal("distance_changed", _distance_meters)

func update(player_x: float) -> int:
	var meters_float: float = (player_x - _start_x) / maxf(pixels_per_meter, 0.01)
	var next_distance: int = maxi(0, int(meters_float))
	if next_distance != _distance_meters:
		_distance_meters = next_distance
		emit_signal("distance_changed", _distance_meters)
	return _distance_meters

func get_distance() -> int:
	return _distance_meters
