extends CanvasLayer
class_name UIManager

const ARCADE_BUTTON_SCRIPT := preload("res://scripts/ui/ArcadeButton.gd")
const DISPLAY_FONT_PATH := "res://assets/fonts/LuckiestGuy-Regular.ttf"
const BODY_FONT_PATH := "res://assets/fonts/Baloo2-SemiBold.ttf"

signal retry_requested
signal menu_requested
signal super_hook_requested

var _distance_value_label: Label
var _distance_card: Panel
var _game_over_panel: Panel
var _game_over_distance: Label
var _super_button
var _super_label: Label

var _last_distance := -1
var _display_font: FontFile
var _body_font: FontFile

func _ready() -> void:
	_display_font = _load_font(DISPLAY_FONT_PATH)
	_body_font = _load_font(BODY_FONT_PATH)
	_build_ui()

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_distance_card = Panel.new()
	_distance_card.anchor_left = 0.5
	_distance_card.anchor_right = 0.5
	_distance_card.anchor_top = 0.0
	_distance_card.anchor_bottom = 0.0
	_distance_card.offset_left = -130
	_distance_card.offset_right = 130
	_distance_card.offset_top = 28
	_distance_card.offset_bottom = 158
	_distance_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_distance_card)

	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#3d156a") * Color(1, 1, 1, 0.86)
	card_style.corner_radius_top_left = 22
	card_style.corner_radius_top_right = 22
	card_style.corner_radius_bottom_left = 22
	card_style.corner_radius_bottom_right = 22
	card_style.border_width_left = 3
	card_style.border_width_top = 3
	card_style.border_width_right = 3
	card_style.border_width_bottom = 3
	card_style.border_color = Color("#e8b2ff")
	card_style.shadow_size = 11
	card_style.shadow_offset = Vector2(0, 4)
	_distance_card.add_theme_stylebox_override("panel", card_style)

	var card_margin := MarginContainer.new()
	card_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_margin.add_theme_constant_override("margin_left", 12)
	card_margin.add_theme_constant_override("margin_right", 12)
	card_margin.add_theme_constant_override("margin_top", 10)
	card_margin.add_theme_constant_override("margin_bottom", 8)
	_distance_card.add_child(card_margin)

	var score_stack := VBoxContainer.new()
	score_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	score_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	score_stack.add_theme_constant_override("separation", 4)
	card_margin.add_child(score_stack)

	var distance_title := Label.new()
	distance_title.text = "DISTANCE"
	distance_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(distance_title, 28, Color("#f2ddff"), 2, Color("#4e1d77"), true)
	score_stack.add_child(distance_title)

	_distance_value_label = Label.new()
	_distance_value_label.text = "0 m"
	_distance_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_distance_value_label, 56, Color("#ffffff"), 5, Color("#3a145b"), true)
	score_stack.add_child(_distance_value_label)

	_game_over_panel = Panel.new()
	_game_over_panel.anchor_left = 0.5
	_game_over_panel.anchor_right = 0.5
	_game_over_panel.anchor_top = 0.5
	_game_over_panel.anchor_bottom = 0.5
	_game_over_panel.offset_left = -260
	_game_over_panel.offset_right = 260
	_game_over_panel.offset_top = -170
	_game_over_panel.offset_bottom = 210
	_game_over_panel.visible = false
	root.add_child(_game_over_panel)

	var over_style := StyleBoxFlat.new()
	over_style.bg_color = Color("#32135a") * Color(1, 1, 1, 0.95)
	over_style.corner_radius_top_left = 28
	over_style.corner_radius_top_right = 28
	over_style.corner_radius_bottom_left = 28
	over_style.corner_radius_bottom_right = 28
	over_style.border_width_left = 3
	over_style.border_width_top = 3
	over_style.border_width_right = 3
	over_style.border_width_bottom = 3
	over_style.border_color = Color("#eaadff")
	over_style.shadow_size = 16
	over_style.shadow_offset = Vector2(0, 8)
	_game_over_panel.add_theme_stylebox_override("panel", over_style)

	var over_margin := MarginContainer.new()
	over_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	over_margin.add_theme_constant_override("margin_left", 28)
	over_margin.add_theme_constant_override("margin_right", 28)
	over_margin.add_theme_constant_override("margin_top", 24)
	over_margin.add_theme_constant_override("margin_bottom", 24)
	_game_over_panel.add_child(over_margin)

	var over_stack := VBoxContainer.new()
	over_stack.add_theme_constant_override("separation", 18)
	over_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	over_margin.add_child(over_stack)

	var game_over_title := Label.new()
	game_over_title.text = "GAME OVER"
	game_over_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(game_over_title, 66, Color("#ffffff"), 6, Color("#3b155f"), true)
	over_stack.add_child(game_over_title)

	_game_over_distance = Label.new()
	_game_over_distance.text = "0 m"
	_game_over_distance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_game_over_distance, 42, Color("#f3e3ff"), 2, Color("#4a1a72"), false)
	over_stack.add_child(_game_over_distance)

	var retry_button = ARCADE_BUTTON_SCRIPT.new()
	retry_button.text = "RETRY"
	retry_button.base_color = Color("#8fd92d")
	retry_button.accent_color = Color("#f7ff98")
	retry_button.text_size = 40
	retry_button.corner_radius = 34
	retry_button.pressed.connect(func() -> void:
		emit_signal("retry_requested")
	)
	over_stack.add_child(retry_button)

	var menu_button = ARCADE_BUTTON_SCRIPT.new()
	menu_button.text = "MAIN MENU"
	menu_button.base_color = Color("#8fd92d")
	menu_button.accent_color = Color("#f7ff98")
	menu_button.text_size = 36
	menu_button.corner_radius = 34
	menu_button.pressed.connect(func() -> void:
		emit_signal("menu_requested")
	)
	over_stack.add_child(menu_button)

	_super_button = ARCADE_BUTTON_SCRIPT.new()
	_super_button.text = "⚡"
	_super_button.accent_color = Color("#f6ff95")
	_super_button.base_color = Color("#8fd92d")
	_super_button.text_size = 56
	_super_button.anchor_left = 1.0
	_super_button.anchor_right = 1.0
	_super_button.anchor_top = 1.0
	_super_button.anchor_bottom = 1.0
	_super_button.offset_left = -162
	_super_button.offset_right = -38
	_super_button.offset_top = -198
	_super_button.offset_bottom = -76
	_super_button.pressed.connect(func() -> void:
		emit_signal("super_hook_requested")
	)
	root.add_child(_super_button)

	_super_label = Label.new()
	_super_label.text = "SUPER HOOK"
	_super_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_super_label.anchor_left = 1.0
	_super_label.anchor_right = 1.0
	_super_label.anchor_top = 1.0
	_super_label.anchor_bottom = 1.0
	_super_label.offset_left = -262
	_super_label.offset_right = -34
	_super_label.offset_top = -70
	_super_label.offset_bottom = -40
	_style_label(_super_label, 22, Color("#f8ff9f"), 2, Color("#33480f"), true)
	root.add_child(_super_label)

func _load_font(path: String) -> FontFile:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as FontFile

func _style_label(label: Label, size: int, color: Color, outline_size: int, outline_color: Color, use_display_font: bool) -> void:
	var font: FontFile = _display_font if use_display_font else _body_font
	if font != null:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", outline_size)
	label.add_theme_color_override("font_outline_color", outline_color)

func set_distance(distance_m: int) -> void:
	if distance_m == _last_distance:
		return
	_last_distance = distance_m
	_distance_value_label.text = "%d m" % distance_m
	if distance_m % 5 == 0:
		var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_distance_value_label, "scale", Vector2(1.08, 1.08), 0.08)
		tw.tween_property(_distance_value_label, "scale", Vector2.ONE, 0.1)

func show_game_over(distance_m: int) -> void:
	_game_over_distance.text = "DISTANCE %d m" % distance_m
	_game_over_panel.visible = true
	set_super_hook_available(false)
	_game_over_panel.modulate = Color(1, 1, 1, 0)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_game_over_panel, "modulate", Color.WHITE, 0.2)

func set_super_hook_available(available: bool) -> void:
	if _super_button == null:
		return
	_super_button.disabled = not available
	_super_button.modulate = Color.WHITE if available else Color(1, 1, 1, 0.42)
	if _super_label != null:
		_super_label.modulate = Color.WHITE if available else Color(1, 1, 1, 0.55)
