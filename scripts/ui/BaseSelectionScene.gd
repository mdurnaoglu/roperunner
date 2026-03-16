extends Control
class_name BaseSelectionScene

const URBAN_BACKGROUND_SCRIPT := preload("res://scripts/ui/UrbanBackground.gd")
const ARCADE_BUTTON_SCRIPT := preload("res://scripts/ui/ArcadeButton.gd")

const DISPLAY_FONT_PATH := "res://assets/fonts/LuckiestGuy-Regular.ttf"
const BODY_FONT_PATH := "res://assets/fonts/Baloo2-SemiBold.ttf"

var _items: Array = []
var _index := 0

var _display_font: FontFile
var _body_font: FontFile

var _title_label: Label
var _step_label: Label
var _card: Panel
var _card_style: StyleBoxFlat
var _item_name_label: Label
var _item_subtitle_label: Label
var _description_label: Label
var _preview_center: Panel
var _preview_left: Panel
var _preview_right: Panel
var _lock_badge: Label
var _status_label: Label
var _confirm_button: Button
var _feedback_label: Label
var _difficulty_bar: ProgressBar
var _progress_bar: ProgressBar
var _area_bar: ProgressBar
var _quests_bar: ProgressBar

func _ready() -> void:
	_display_font = _load_font(DISPLAY_FONT_PATH)
	_body_font = _load_font(BODY_FONT_PATH)
	_items = _get_items()
	if _items.is_empty():
		push_warning("Selection scene has no items")
		return
	_build_scene()
	_refresh()

func _get_items() -> Array:
	return []

func _get_step_title() -> String:
	return "SELECT"

func _get_step_index_text() -> String:
	return "STEP"

func _get_next_scene_path() -> String:
	return GameManager.MAIN_MENU_SCENE

func _save_selection(index: int) -> void:
	pass

func _get_palette_for_item(item: Dictionary) -> PackedColorArray:
	if item.has("palette"):
		return PackedColorArray(item["palette"])
	if item.has("color"):
		return PackedColorArray([item["color"], Color("#452280"), Color("#140f2b")])
	return PackedColorArray([Color("#c35bff"), Color("#5123a1"), Color("#1a1437")])

func _build_scene() -> void:
	var bg = URBAN_BACKGROUND_SCRIPT.new()
	bg.top_color = Color("#230d49")
	bg.bottom_color = Color("#6120a9")
	bg.skyline_color_far = Color("#432079")
	bg.skyline_color_near = Color("#6130a5")
	bg.glow_color = Color("#ff7be3")
	bg.scroll_speed = 12.0
	add_child(bg)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_preset(PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 18)
	root_margin.add_theme_constant_override("margin_right", 18)
	root_margin.add_theme_constant_override("margin_top", 26)
	root_margin.add_theme_constant_override("margin_bottom", 30)
	add_child(root_margin)

	var layout := VBoxContainer.new()
	layout.size_flags_vertical = SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 14)
	root_margin.add_child(layout)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	layout.add_child(top_row)

	var back_button = _make_nav_button("<")
	back_button.pressed.connect(_on_back_pressed)
	top_row.add_child(back_button)

	var heading_panel := Panel.new()
	heading_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	top_row.add_child(heading_panel)

	var heading_style := StyleBoxFlat.new()
	heading_style.bg_color = Color("#a74ef1")
	heading_style.corner_radius_top_left = 26
	heading_style.corner_radius_top_right = 26
	heading_style.corner_radius_bottom_left = 26
	heading_style.corner_radius_bottom_right = 26
	heading_style.border_width_left = 3
	heading_style.border_width_top = 3
	heading_style.border_width_right = 3
	heading_style.border_width_bottom = 3
	heading_style.border_color = Color("#efabff")
	heading_style.shadow_size = 8
	heading_style.shadow_offset = Vector2(0, 5)
	heading_panel.add_theme_stylebox_override("panel", heading_style)

	var heading_margin := MarginContainer.new()
	heading_margin.set_anchors_preset(PRESET_FULL_RECT)
	heading_margin.add_theme_constant_override("margin_left", 14)
	heading_margin.add_theme_constant_override("margin_right", 14)
	heading_margin.add_theme_constant_override("margin_top", 10)
	heading_margin.add_theme_constant_override("margin_bottom", 10)
	heading_panel.add_child(heading_margin)

	var heading := VBoxContainer.new()
	heading.add_theme_constant_override("separation", 2)
	heading_margin.add_child(heading)

	_step_label = Label.new()
	_step_label.text = _get_step_index_text()
	_step_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_step_label, 19, Color("#f4d9ff"), 2, Color("#592084"), false)
	heading.add_child(_step_label)

	_title_label = Label.new()
	_title_label.text = _get_step_title()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_title_label, 48, Color.WHITE, 5, Color("#5b1f8f"), true)
	heading.add_child(_title_label)

	var right_spacer := Control.new()
	right_spacer.custom_minimum_size = Vector2(58, 58)
	top_row.add_child(right_spacer)

	_card = Panel.new()
	_card.custom_minimum_size = Vector2(0, 520)
	_card.size_flags_horizontal = SIZE_EXPAND_FILL
	_card.size_flags_vertical = SIZE_EXPAND_FILL
	layout.add_child(_card)

	_card_style = StyleBoxFlat.new()
	_card_style.bg_color = Color("#401669")
	_card_style.corner_radius_top_left = 24
	_card_style.corner_radius_top_right = 24
	_card_style.corner_radius_bottom_left = 24
	_card_style.corner_radius_bottom_right = 24
	_card_style.border_width_left = 3
	_card_style.border_width_top = 3
	_card_style.border_width_right = 3
	_card_style.border_width_bottom = 3
	_card_style.border_color = Color("#d8a6ff")
	_card_style.shadow_size = 13
	_card_style.shadow_color = Color(0, 0, 0, 0.35)
	_card_style.shadow_offset = Vector2(0, 7)
	_card.add_theme_stylebox_override("panel", _card_style)

	var card_margin := MarginContainer.new()
	card_margin.set_anchors_preset(PRESET_FULL_RECT)
	card_margin.add_theme_constant_override("margin_left", 16)
	card_margin.add_theme_constant_override("margin_right", 16)
	card_margin.add_theme_constant_override("margin_top", 16)
	card_margin.add_theme_constant_override("margin_bottom", 16)
	_card.add_child(card_margin)

	var card_layout := VBoxContainer.new()
	card_layout.size_flags_vertical = SIZE_EXPAND_FILL
	card_layout.add_theme_constant_override("separation", 10)
	card_margin.add_child(card_layout)

	_item_name_label = Label.new()
	_item_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_item_name_label, 50, Color("#fefcff"), 4, Color("#3e145f"), true)
	card_layout.add_child(_item_name_label)

	_item_subtitle_label = Label.new()
	_item_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_item_subtitle_label, 26, Color("#edd4ff"), 2, Color("#3a125a"), false)
	card_layout.add_child(_item_subtitle_label)

	_lock_badge = Label.new()
	_lock_badge.text = "LOCKED"
	_lock_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_lock_badge, 24, Color("#ffd36f"), 2, Color("#63330b"), true)
	_lock_badge.visible = false
	card_layout.add_child(_lock_badge)

	var preview_row := HBoxContainer.new()
	preview_row.alignment = BoxContainer.ALIGNMENT_CENTER
	preview_row.add_theme_constant_override("separation", 12)
	card_layout.add_child(preview_row)

	var left_button = _make_nav_button("<")
	left_button.pressed.connect(_on_left_pressed)
	preview_row.add_child(left_button)

	var preview_cluster := HBoxContainer.new()
	preview_cluster.add_theme_constant_override("separation", 16)
	preview_row.add_child(preview_cluster)

	_preview_left = _make_orb(62)
	preview_cluster.add_child(_preview_left)

	_preview_center = _make_orb(212)
	preview_cluster.add_child(_preview_center)

	_preview_right = _make_orb(62)
	preview_cluster.add_child(_preview_right)

	var right_button = _make_nav_button(">")
	right_button.pressed.connect(_on_right_pressed)
	preview_row.add_child(right_button)

	var description_title := Label.new()
	description_title.text = "DESCRIPTION"
	_style_label(description_title, 24, Color("#ffe9ff"), 2, Color("#3d145f"), true)
	card_layout.add_child(description_title)

	_description_label = Label.new()
	_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_label(_description_label, 23, Color("#f3e4ff"), 1, Color("#351152"), false)
	card_layout.add_child(_description_label)

	var metrics_grid := GridContainer.new()
	metrics_grid.columns = 2
	metrics_grid.add_theme_constant_override("h_separation", 18)
	metrics_grid.add_theme_constant_override("v_separation", 10)
	card_layout.add_child(metrics_grid)

	var metric_difficulty: Dictionary = _make_metric_block("DIFFICULTY")
	metrics_grid.add_child(metric_difficulty["container"])
	_difficulty_bar = metric_difficulty["bar"] as ProgressBar

	var metric_progress: Dictionary = _make_metric_block("PROGRESS")
	metrics_grid.add_child(metric_progress["container"])
	_progress_bar = metric_progress["bar"] as ProgressBar

	var metric_area: Dictionary = _make_metric_block("AREA")
	metrics_grid.add_child(metric_area["container"])
	_area_bar = metric_area["bar"] as ProgressBar

	var metric_quests: Dictionary = _make_metric_block("QUESTS")
	metrics_grid.add_child(metric_quests["container"])
	_quests_bar = metric_quests["bar"] as ProgressBar

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_style_label(_status_label, 34, Color("#d7b5ff"), 2, Color("#3f155e"), true)
	layout.add_child(_status_label)

	_feedback_label = Label.new()
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_label(_feedback_label, 22, Color("#ffd980"), 2, Color("#5b2f00"), false)
	_feedback_label.visible = false
	layout.add_child(_feedback_label)

	_confirm_button = ARCADE_BUTTON_SCRIPT.new()
	_confirm_button.text = "START"
	_confirm_button.base_color = Color("#90d92c")
	_confirm_button.accent_color = Color("#f8ff99")
	_confirm_button.text_size = 46
	_confirm_button.corner_radius = 34
	_confirm_button.custom_minimum_size = Vector2(0, 96)
	_confirm_button.size_flags_horizontal = SIZE_EXPAND_FILL
	_confirm_button.pressed.connect(_on_confirm_pressed)
	layout.add_child(_confirm_button)

func _make_nav_button(text: String) -> Button:
	var button: Button = ARCADE_BUTTON_SCRIPT.new()
	button.text = text
	button.base_color = Color("#dfd5f4")
	button.accent_color = Color("#ffffff")
	button.text_size = 42
	button.corner_radius = 31
	button.custom_minimum_size = Vector2(62, 62)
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

func _refresh() -> void:
	var item: Dictionary = _items[_index]
	var palette: PackedColorArray = _get_palette_for_item(item)
	_set_orb_palette(_preview_center, palette[0], palette[1], 1.0)
	_set_orb_palette(_preview_left, palette[1], palette[2], 0.56)
	_set_orb_palette(_preview_right, palette[0], palette[2], 0.56)
	_card_style.bg_color = palette[2].lerp(Color("#4e1f81"), 0.48)
	_card_style.border_color = palette[0].lerp(Color("#ffd8ff"), 0.56)
	_item_name_label.text = str(item.get("name", "Item"))
	_item_subtitle_label.text = str(item.get("subtitle", ""))
	_description_label.text = _get_description_for_item(item)
	_status_label.text = "%d / %d" % [_index + 1, _items.size()]

	var is_unlocked := bool(item.get("unlocked", false))
	_lock_badge.visible = not is_unlocked
	_update_metric_bars(item, is_unlocked)
	if is_unlocked:
		_confirm_button.text = _get_confirm_text_unlocked()
		_confirm_button.disabled = false
		_item_name_label.modulate = Color.WHITE
		_item_subtitle_label.modulate = Color.WHITE
		_preview_center.modulate = Color.WHITE
		_preview_left.modulate = Color.WHITE
		_preview_right.modulate = Color.WHITE
	else:
		_confirm_button.text = _get_confirm_text_locked()
		_confirm_button.disabled = false
		_item_name_label.modulate = Color("#c4b8d6")
		_item_subtitle_label.modulate = Color("#bcaecd")
		_preview_center.modulate = Color("#9da3b8")
		_preview_left.modulate = Color("#9da3b8")
		_preview_right.modulate = Color("#9da3b8")

func _get_confirm_text_unlocked() -> String:
	return "NEXT"

func _get_confirm_text_locked() -> String:
	return "UNLOCK"

func _show_locked_feedback() -> void:
	_feedback_label.text = "This selection is locked in MVP."
	_feedback_label.visible = true
	var tw := create_tween()
	tw.tween_property(_card, "position:x", _card.position.x + 8.0, 0.05)
	tw.tween_property(_card, "position:x", _card.position.x - 12.0, 0.05)
	tw.tween_property(_card, "position:x", _card.position.x + 6.0, 0.05)
	tw.tween_property(_card, "position:x", _card.position.x, 0.04)
	tw.finished.connect(func():
		var hide_tw := create_tween()
		hide_tw.tween_interval(0.65)
		hide_tw.tween_callback(func() -> void:
			_feedback_label.visible = false
		)
	)

func _make_orb(diameter: float) -> Panel:
	var orb := Panel.new()
	orb.custom_minimum_size = Vector2(diameter, diameter)
	var orb_style := StyleBoxFlat.new()
	var radius: int = int(round(diameter * 0.5))
	orb_style.bg_color = Color("#be71ff")
	orb_style.corner_radius_top_left = radius
	orb_style.corner_radius_top_right = radius
	orb_style.corner_radius_bottom_left = radius
	orb_style.corner_radius_bottom_right = radius
	orb_style.border_width_left = 3
	orb_style.border_width_top = 3
	orb_style.border_width_right = 3
	orb_style.border_width_bottom = 3
	orb_style.border_color = Color("#f0d0ff")
	orb_style.shadow_size = 14
	orb_style.shadow_color = Color(0, 0, 0, 0.32)
	orb_style.shadow_offset = Vector2(0, 7)
	orb.add_theme_stylebox_override("panel", orb_style)
	return orb

func _set_orb_palette(orb: Panel, primary: Color, secondary: Color, amount: float) -> void:
	var style := orb.get_theme_stylebox("panel")
	var orb_style: StyleBoxFlat = style as StyleBoxFlat
	if orb_style == null:
		return
	var blend: float = clampf(amount, 0.0, 1.0)
	orb_style.bg_color = primary.lerp(secondary, 0.28).lightened(0.1 * blend)
	orb_style.border_color = primary.lerp(Color("#fbe7ff"), 0.6)

func _make_metric_block(title: String) -> Dictionary:
	var block := VBoxContainer.new()
	block.add_theme_constant_override("separation", 5)
	block.size_flags_horizontal = SIZE_EXPAND_FILL

	var label := Label.new()
	label.text = title
	_style_label(label, 22, Color("#ffe7ff"), 2, Color("#3d145f"), true)
	block.add_child(label)

	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 100
	bar.custom_minimum_size = Vector2(0, 16)
	bar.size_flags_horizontal = SIZE_EXPAND_FILL
	_style_metric_bar(bar)
	block.add_child(bar)

	return {"container": block, "bar": bar}

func _style_metric_bar(bar: ProgressBar) -> void:
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color("#7b61b5")
	bg_style.corner_radius_top_left = 8
	bg_style.corner_radius_top_right = 8
	bg_style.corner_radius_bottom_left = 8
	bg_style.corner_radius_bottom_right = 8
	bar.add_theme_stylebox_override("background", bg_style)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color("#8bd92b")
	fill_style.corner_radius_top_left = 8
	fill_style.corner_radius_top_right = 8
	fill_style.corner_radius_bottom_left = 8
	fill_style.corner_radius_bottom_right = 8
	fill_style.border_width_left = 2
	fill_style.border_width_top = 2
	fill_style.border_width_right = 2
	fill_style.border_width_bottom = 2
	fill_style.border_color = Color("#f1ff9a")
	bar.add_theme_stylebox_override("fill", fill_style)

func _update_metric_bars(item: Dictionary, is_unlocked: bool) -> void:
	_difficulty_bar.value = _metric_value(item, 19, 38.0, 92.0)
	if is_unlocked:
		_progress_bar.value = _metric_value(item, 53, 26.0, 81.0)
	else:
		_progress_bar.value = _metric_value(item, 53, 8.0, 38.0)
	_area_bar.value = _metric_value(item, 87, 34.0, 93.0)
	if is_unlocked:
		_quests_bar.value = _metric_value(item, 101, 22.0, 79.0)
	else:
		_quests_bar.value = _metric_value(item, 101, 5.0, 32.0)

func _metric_value(item: Dictionary, salt: int, min_value: float, max_value: float) -> float:
	var id_key := str(item.get("id", item.get("name", "item")))
	var hashed: int = abs(int(hash("%s:%d" % [id_key, salt])))
	var t: float = float(hashed % 100) / 100.0
	return lerpf(min_value, max_value, t)

func _get_description_for_item(item: Dictionary) -> String:
	var item_name := str(item.get("name", "this option"))
	if bool(item.get("unlocked", false)):
		return "Race through %s and chain perfect swings for bigger rewards." % item_name
	return "Unlock %s to open premium routes and event bonuses." % item_name

func _on_back_pressed() -> void:
	GameManager.goto_scene(GameManager.MAIN_MENU_SCENE)

func _on_left_pressed() -> void:
	if _items.is_empty():
		return
	_index = wrapi(_index - 1, 0, _items.size())
	_refresh()

func _on_right_pressed() -> void:
	if _items.is_empty():
		return
	_index = wrapi(_index + 1, 0, _items.size())
	_refresh()

func _on_confirm_pressed() -> void:
	if _items.is_empty():
		return
	var item: Dictionary = _items[_index]
	if not bool(item.get("unlocked", false)):
		_show_locked_feedback()
		return
	_save_selection(_index)
	GameManager.goto_scene(_get_next_scene_path())
