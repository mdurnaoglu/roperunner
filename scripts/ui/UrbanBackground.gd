extends Control
class_name UrbanBackground

@export var top_color := Color("#0b1223")
@export var bottom_color := Color("#1b102d")
@export var skyline_color_far := Color("#182339")
@export var skyline_color_near := Color("#253149")
@export var glow_color := Color("#33f6df")
@export var scroll_speed := 45.0

var _scroll := 0.0
var _layer_far: Array[Dictionary] = []
var _layer_near: Array[Dictionary] = []
var _stars: PackedVector2Array = PackedVector2Array()
var _star_sizes: PackedFloat32Array = PackedFloat32Array()
var _planets: Array[Dictionary] = []
var _layer_cycle := 3200.0

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_generate_layers()

func _process(delta: float) -> void:
	_scroll += scroll_speed * delta
	queue_redraw()

func _generate_layers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0xC11E7A
	_layer_far = _make_layer(rng, 56.0, 144.0, 80.0, 260.0)
	_layer_near = _make_layer(rng, 74.0, 188.0, 120.0, 410.0)
	_generate_stars(rng)
	_generate_planets(rng)

func _make_layer(rng: RandomNumberGenerator, min_width: float, max_width: float, min_height: float, max_height: float) -> Array[Dictionary]:
	var layer: Array[Dictionary] = []
	var x := 0.0
	while x < _layer_cycle:
		var width := rng.randf_range(min_width, max_width)
		var height := rng.randf_range(min_height, max_height)
		layer.append({"x": x, "w": width, "h": height})
		x += width + rng.randf_range(12.0, 42.0)
	return layer

func _draw() -> void:
	var viewport_size := size
	if viewport_size == Vector2.ZERO:
		return

	_draw_gradient(viewport_size)
	_draw_stars(viewport_size)
	_draw_planets(viewport_size)
	_draw_skyline(_layer_far, skyline_color_far, 0.42, viewport_size.y * 0.74)
	_draw_skyline(_layer_near, skyline_color_near, 0.82, viewport_size.y * 0.83)
	_draw_ground_glow(viewport_size)

func _draw_gradient(viewport_size: Vector2) -> void:
	var steps := 44
	for i in range(steps):
		var t := float(i) / float(steps - 1)
		var y := viewport_size.y * t
		var color := top_color.lerp(bottom_color, t)
		draw_rect(Rect2(0, y, viewport_size.x, viewport_size.y / steps + 1.0), color)

func _draw_skyline(layer: Array[Dictionary], color: Color, parallax: float, baseline: float) -> void:
	if layer.is_empty():
		return
	var shift := fposmod(_scroll * parallax, _layer_cycle)
	for repeat in [-1, 0, 1]:
		for item in layer:
			var x := float(item["x"]) - shift + float(repeat) * _layer_cycle
			var w := float(item["w"])
			var h := float(item["h"])
			if x + w < -120.0 or x > size.x + 120.0:
				continue
			draw_rect(Rect2(x, baseline - h, w, h + 2.0), color)

func _generate_stars(rng: RandomNumberGenerator) -> void:
	_stars = PackedVector2Array()
	_star_sizes = PackedFloat32Array()
	for i in range(86):
		_stars.append(Vector2(rng.randf_range(0.0, 1.0), rng.randf_range(0.0, 0.68)))
		_star_sizes.append(rng.randf_range(1.1, 2.9))

func _generate_planets(rng: RandomNumberGenerator) -> void:
	_planets = []
	for i in range(3):
		var planet := {
			"pos": Vector2(rng.randf_range(0.08, 0.92), rng.randf_range(0.05, 0.42)),
			"radius": rng.randf_range(28.0, 86.0),
			"hue": rng.randf_range(0.0, 0.12)
		}
		_planets.append(planet)

func _draw_stars(viewport_size: Vector2) -> void:
	for i in range(_stars.size()):
		var rel := _stars[i]
		var star_size := _star_sizes[i]
		var twinkle := 0.35 + 0.45 * (0.5 + 0.5 * sin(_scroll * 0.05 + float(i) * 0.37))
		var x := rel.x * viewport_size.x
		var y := rel.y * viewport_size.y + sin(_scroll * 0.015 + float(i)) * 1.5
		draw_circle(Vector2(x, y), star_size, Color(1, 1, 1, twinkle))

func _draw_planets(viewport_size: Vector2) -> void:
	for i in range(_planets.size()):
		var planet: Dictionary = _planets[i]
		var rel_pos: Vector2 = planet["pos"]
		var radius: float = float(planet["radius"])
		var hue_shift: float = float(planet["hue"])
		var center_x := rel_pos.x * viewport_size.x + sin(_scroll * 0.003 + float(i)) * 8.0
		var center := Vector2(center_x, rel_pos.y * viewport_size.y)
		var base_color := top_color.lerp(glow_color, 0.34 + hue_shift)
		draw_circle(center, radius, base_color * Color(1, 1, 1, 0.55))
		draw_arc(center, radius * 0.68, -PI * 0.08, PI * 0.86, 30, Color(1, 1, 1, 0.2), 3.0)
		draw_circle(center + Vector2(-radius * 0.26, -radius * 0.22), radius * 0.22, Color(1, 1, 1, 0.16))

func _draw_ground_glow(viewport_size: Vector2) -> void:
	var glow_top := viewport_size.y * 0.87
	for i in range(16):
		var t := float(i) / 15.0
		var line_color := glow_color * Color(1.0, 1.0, 1.0, 0.12 * (1.0 - t))
		draw_rect(Rect2(0, glow_top + t * 70.0, viewport_size.x, 2.0), line_color)
