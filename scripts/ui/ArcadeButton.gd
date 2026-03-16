extends Button
class_name ArcadeButton

const DISPLAY_FONT_PATH := "res://assets/fonts/LuckiestGuy-Regular.ttf"

@export var accent_color := Color("#33f6df")
@export var base_color := Color("#1a2436")
@export var text_size := 40
@export var corner_radius := 26

var _tween: Tween

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pivot_offset = size * 0.5
	if is_zero_approx(custom_minimum_size.x) and is_zero_approx(custom_minimum_size.y):
		custom_minimum_size = Vector2(360.0, 98.0)

	var display_font: FontFile = _load_display_font()
	if display_font != null:
		add_theme_font_override("font", display_font)
	add_theme_font_size_override("font_size", text_size)
	add_theme_color_override("font_color", Color("#f8fcff"))
	add_theme_color_override("font_focus_color", Color.WHITE)
	add_theme_color_override("font_hover_color", Color.WHITE)
	add_theme_color_override("font_pressed_color", Color("#f8fcff"))
	add_theme_color_override("font_disabled_color", Color("#dee7f2"))
	add_theme_constant_override("outline_size", 5)
	add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.48))

	var normal_style := _make_style(base_color, accent_color, 0)
	var hover_style := _make_style(base_color.lightened(0.08), accent_color.lightened(0.12), 1)
	var pressed_style := _make_style(base_color.darkened(0.14), accent_color.darkened(0.08), 0)
	var disabled_style := _make_style(Color("#7c89a4"), Color("#d5dded"), 0)

	add_theme_stylebox_override("normal", normal_style)
	add_theme_stylebox_override("hover", hover_style)
	add_theme_stylebox_override("focus", hover_style)
	add_theme_stylebox_override("pressed", pressed_style)
	add_theme_stylebox_override("disabled", disabled_style)

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)

func _load_display_font() -> FontFile:
	if not ResourceLoader.exists(DISPLAY_FONT_PATH):
		return null
	return load(DISPLAY_FONT_PATH) as FontFile

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		pivot_offset = size * 0.5

func _make_style(fill: Color, border: Color, expand: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_width_left = 4
	style.border_width_top = 4
	style.border_width_right = 4
	style.border_width_bottom = 4
	style.border_color = border.lightened(0.1)
	style.corner_radius_top_left = corner_radius
	style.corner_radius_top_right = corner_radius
	style.corner_radius_bottom_left = corner_radius
	style.corner_radius_bottom_right = corner_radius
	style.expand_margin_left = expand
	style.expand_margin_top = expand
	style.expand_margin_right = expand
	style.expand_margin_bottom = expand
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 7)
	return style

func _animate_scale(target: Vector2, duration: float) -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", target, duration)

func _on_mouse_entered() -> void:
	if disabled:
		return
	_animate_scale(Vector2(1.03, 1.03), 0.1)

func _on_mouse_exited() -> void:
	if disabled:
		return
	_animate_scale(Vector2.ONE, 0.12)

func _on_button_down() -> void:
	if disabled:
		return
	_animate_scale(Vector2(0.97, 0.97), 0.07)

func _on_button_up() -> void:
	if disabled:
		return
	_animate_scale(Vector2(1.02, 1.02), 0.08)
