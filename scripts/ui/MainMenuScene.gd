extends Control

const URBAN_BACKGROUND_SCRIPT := preload("res://scripts/ui/UrbanBackground.gd")
const ARCADE_BUTTON_SCRIPT := preload("res://scripts/ui/ArcadeButton.gd")

const DISPLAY_FONT_PATH := "res://assets/fonts/LuckiestGuy-Regular.ttf"
const BODY_FONT_PATH := "res://assets/fonts/Baloo2-SemiBold.ttf"

var _display_font: FontFile
var _body_font: FontFile

func _ready() -> void:
	_display_font = _load_font(DISPLAY_FONT_PATH)
	_body_font = _load_font(BODY_FONT_PATH)
	_build_scene()

func _build_scene() -> void:
	var bg = URBAN_BACKGROUND_SCRIPT.new()
	bg.top_color = Color("#250d4d")
	bg.bottom_color = Color("#5e1aa7")
	bg.skyline_color_far = Color("#4a1f7e")
	bg.skyline_color_near = Color("#6930b1")
	bg.glow_color = Color("#ff7ce3")
	bg.scroll_speed = 14.0
	add_child(bg)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_preset(PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 42)
	root_margin.add_theme_constant_override("margin_right", 42)
	root_margin.add_theme_constant_override("margin_top", 58)
	root_margin.add_theme_constant_override("margin_bottom", 56)
	add_child(root_margin)

	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 22)
	root_margin.add_child(layout)

	var title_ribbon := Panel.new()
	title_ribbon.custom_minimum_size = Vector2(0, 148)
	title_ribbon.size_flags_horizontal = SIZE_EXPAND_FILL
	layout.add_child(title_ribbon)

	var ribbon_style := StyleBoxFlat.new()
	ribbon_style.bg_color = Color("#a750f4")
	ribbon_style.corner_radius_top_left = 36
	ribbon_style.corner_radius_top_right = 36
	ribbon_style.corner_radius_bottom_left = 36
	ribbon_style.corner_radius_bottom_right = 36
	ribbon_style.border_width_left = 4
	ribbon_style.border_width_top = 4
	ribbon_style.border_width_right = 4
	ribbon_style.border_width_bottom = 4
	ribbon_style.border_color = Color("#f2a7ff")
	ribbon_style.shadow_size = 14
	ribbon_style.shadow_offset = Vector2(0, 8)
	title_ribbon.add_theme_stylebox_override("panel", ribbon_style)

	var ribbon_margin := MarginContainer.new()
	ribbon_margin.set_anchors_preset(PRESET_FULL_RECT)
	ribbon_margin.add_theme_constant_override("margin_left", 18)
	ribbon_margin.add_theme_constant_override("margin_right", 18)
	ribbon_margin.add_theme_constant_override("margin_top", 20)
	ribbon_margin.add_theme_constant_override("margin_bottom", 20)
	title_ribbon.add_child(ribbon_margin)

	var title := Label.new()
	title.text = "ROPE RUNNER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(title, 74, Color("#fdfbff"), 6, Color("#5b1c8e"), true)
	ribbon_margin.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Swing fast. Win bigger rewards."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(subtitle, 34, Color("#f5d5ff"), 3, Color("#4a176f"), false)
	layout.add_child(subtitle)

	var feature_card := Panel.new()
	feature_card.custom_minimum_size = Vector2(0, 152)
	feature_card.size_flags_horizontal = SIZE_EXPAND_FILL
	layout.add_child(feature_card)

	var feature_style := StyleBoxFlat.new()
	feature_style.bg_color = Color("#4f1d82") * Color(1, 1, 1, 0.92)
	feature_style.corner_radius_top_left = 28
	feature_style.corner_radius_top_right = 28
	feature_style.corner_radius_bottom_left = 28
	feature_style.corner_radius_bottom_right = 28
	feature_style.border_width_left = 3
	feature_style.border_width_top = 3
	feature_style.border_width_right = 3
	feature_style.border_width_bottom = 3
	feature_style.border_color = Color("#d6a5ff")
	feature_card.add_theme_stylebox_override("panel", feature_style)

	var feature_margin := MarginContainer.new()
	feature_margin.set_anchors_preset(PRESET_FULL_RECT)
	feature_margin.add_theme_constant_override("margin_left", 18)
	feature_margin.add_theme_constant_override("margin_right", 18)
	feature_margin.add_theme_constant_override("margin_top", 14)
	feature_margin.add_theme_constant_override("margin_bottom", 14)
	feature_card.add_child(feature_margin)

	var feature_label := Label.new()
	feature_label.text = "Rocket-style selection flow is live.\nPick city, runner, and rope before launch."
	feature_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feature_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feature_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_label(feature_label, 30, Color("#f7f0ff"), 2, Color("#40165d"), false)
	feature_margin.add_child(feature_label)

	layout.add_child(_make_button("START", Color("#f8ff96"), _on_play_pressed))
	layout.add_child(_make_button("TUTORIAL", Color("#9cf8ff"), _on_tutorial_pressed))
	layout.add_child(_make_button("SHOP", Color("#ffd677"), _on_shop_pressed))
	layout.add_child(_make_button("MORE", Color("#f7a3ff"), _on_more_pressed))

	var footer := Label.new()
	footer.text = "Hold to cast rope. Tap while swinging to release and keep momentum."
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_style_label(footer, 24, Color("#e8c7ff"), 2, Color("#3d145f"), false)
	layout.add_child(footer)

func _make_button(text: String, accent: Color, on_pressed: Callable) -> Button:
	var button = ARCADE_BUTTON_SCRIPT.new()
	button.text = text
	button.base_color = Color("#8fd92b")
	button.accent_color = accent
	button.text_size = 48
	button.corner_radius = 36
	button.custom_minimum_size = Vector2(0, 104)
	button.pressed.connect(on_pressed)
	return button

func _style_label(label: Label, size: int, color: Color, outline_size: int, outline_color: Color, use_display_font: bool) -> void:
	var font: FontFile = _display_font if use_display_font else _body_font
	if font != null:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", outline_size)
	label.add_theme_color_override("font_outline_color", outline_color)

func _load_font(path: String) -> FontFile:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as FontFile

func _open_placeholder(title: String, message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = title
	dialog.dialog_text = message
	dialog.add_theme_font_size_override("font_size", 28)
	if _body_font != null:
		dialog.add_theme_font_override("font", _body_font)
	add_child(dialog)
	dialog.popup_centered_ratio(0.75)

func _on_play_pressed() -> void:
	GameManager.goto_scene(GameManager.CITY_SELECTION_SCENE)

func _on_tutorial_pressed() -> void:
	_open_placeholder("Tutorial", "Hold to extend your rope. If it hits a hook, you swing. Tap again while swinging to release and carry momentum.")

func _on_shop_pressed() -> void:
	_open_placeholder("Shop", "Shop content is a placeholder in this MVP. Locked runners and ropes are ready for future unlock flow.")

func _on_more_pressed() -> void:
	_open_placeholder("More", "More options coming soon. Core gameplay feel and progression flow are implemented first.")
