extends Node2D

@onready var background = $BackgroundLayer/UrbanBackground
@onready var city_backdrop = $BackgroundLayer/CityBackdrop
@onready var player = $World/Player
@onready var hook_spawner = $World/HookSpawner
@onready var camera_follow = $World/Camera2D
@onready var intro_platform = $World/IntroPlatform
@onready var score_system = $ScoreSystem
@onready var ui_manager = $UIManager

const INTRO_DISTANCE_M := 50
const SUPER_HOOK_UNLOCK_DISTANCE_M := 150
const ISTANBUL_BG_CANDIDATES := [
	"res://assets/backgrounds/istanbul_bg.png",
	"res://assets/backgrounds/istanbul_bg.jpg",
	"res://assets/backgrounds/istanbul_bg.jpeg",
	"res://assets/backgrounds/istanbul_bg.webp",
	"res://assets/backgrounds/istanbul.png",
	"res://assets/backgrounds/istanbul.jpg",
	"res://assets/backgrounds/istanbul.jpeg",
	"res://assets/backgrounds/istanbul.webp"
]

var _game_over := false
var _intro_triggered := false
var _intro_cast_started := false
var _allow_player_input := false
var _intro_player_y := 710.0
var _intro_platform_y := 766.0
var _intro_platform_end_x := 0.0
var _intro_force_release_timer := -1.0
var _pointer_held := false
var _super_hook_available := false
var _super_hook_used := false

func _ready() -> void:
	_apply_selected_cosmetics()
	_reset_run()

	player.fell_out.connect(_on_player_fell_out)
	score_system.distance_changed.connect(func(distance: int) -> void:
		ui_manager.set_distance(distance)
	)
	ui_manager.retry_requested.connect(_on_retry_requested)
	ui_manager.menu_requested.connect(_on_menu_requested)
	ui_manager.super_hook_requested.connect(_on_super_hook_requested)

func _physics_process(_delta: float) -> void:
	if _game_over:
		return
	if not _intro_triggered:
		player.force_intro_ground_run(_intro_player_y)
		player.fail_y = 99999.0
	else:
		player.fail_y = camera_follow.global_position.y + 620.0
		if _intro_force_release_timer >= 0.0:
			_intro_force_release_timer -= _delta
			if _intro_force_release_timer <= 0.0:
				_intro_force_release_timer = -1.0
				if not _pointer_held:
					player.handle_release()
					player.velocity.x = maxf(player.velocity.x, player.run_speed * 1.1)
	var distance_m: int = score_system.update(player.global_position.x)
	_update_super_hook_unlock(distance_m)
	_run_intro_sequence(distance_m)

func _unhandled_input(event: InputEvent) -> void:
	if _game_over:
		return
	if not _allow_player_input:
		return

	if event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if touch_event.pressed:
			player.handle_press()
		else:
			player.handle_release()
		return

	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse_event.pressed:
			player.handle_press()
		else:
			player.handle_release()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_pointer_held = (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			_pointer_held = mouse_event.pressed

	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_R:
			_on_retry_requested()

func _reset_run() -> void:
	_game_over = false
	_intro_triggered = false
	_intro_cast_started = false
	_allow_player_input = false
	_intro_force_release_timer = -1.0
	_pointer_held = false
	_super_hook_available = false
	_super_hook_used = false
	player.reset_run(Vector2(120.0, _intro_player_y))
	camera_follow.global_position = Vector2(330.0, 620.0)
	camera_follow.set_target(player)

	hook_spawner.set_active(true)
	hook_spawner.reset(player.global_position.x)
	_intro_platform_end_x = player.global_position.x + float(INTRO_DISTANCE_M) * score_system.pixels_per_meter
	player.set_intro_platform(true, _intro_player_y, _intro_platform_end_x)
	intro_platform.configure(player.global_position.x - 80.0, _intro_platform_end_x + 110.0, _intro_platform_y)
	score_system.reset(player.global_position.x)
	ui_manager.set_distance(0)
	ui_manager.set_super_hook_available(false)

func _run_intro_sequence(distance_m: int) -> void:
	if _intro_triggered:
		return
	if distance_m < INTRO_DISTANCE_M:
		player.set_intro_platform(true, _intro_player_y, _intro_platform_end_x)
		return
	_intro_triggered = true
	_allow_player_input = true
	player.set_intro_platform(false, _intro_player_y, _intro_platform_end_x)
	player.velocity.x = maxf(player.velocity.x, player.run_speed)
	player.perform_intro_jump()
	if _intro_cast_started:
		return
	_intro_cast_started = true
	if _game_over:
		return
	var intro_hook_pos: Vector2 = hook_spawner.get_intro_hook_position()
	if intro_hook_pos != Vector2.ZERO:
		player.cast_rope_to_point(intro_hook_pos)
		_intro_force_release_timer = 0.95 if not _pointer_held else -1.0
		return
	var attached: bool = player.attach_to_nearest_forward_hook(760.0)
	if attached:
		_intro_force_release_timer = 0.8 if not _pointer_held else -1.0
		return
	player.handle_press()
	_intro_force_release_timer = 0.65 if not _pointer_held else -1.0

func _apply_selected_cosmetics() -> void:
	var city: Dictionary = GameManager.get_selected_city()
	var city_id: String = str(city.get("id", ""))
	var palette: Array = city.get("palette", [Color("#f18f3b"), Color("#2ec9c0"), Color("#121a2b")])
	var palette_primary: Color = palette[0]
	var palette_accent: Color = palette[1]
	var palette_dark: Color = palette[2]

	background.top_color = palette_dark.darkened(0.38)
	background.bottom_color = palette_dark.lightened(0.08)
	background.skyline_color_far = palette_dark.lightened(0.13)
	background.skyline_color_near = palette_dark.lightened(0.23)
	background.glow_color = palette_accent

	city_backdrop.visible = false
	if city_id == "istanbul":
		var texture: Texture2D = null
		for candidate_path in ISTANBUL_BG_CANDIDATES:
			if ResourceLoader.exists(candidate_path):
				texture = load(candidate_path) as Texture2D
				if texture != null:
					break
		if texture != null:
			city_backdrop.texture = texture
			city_backdrop.modulate = Color(1, 1, 1, 1.0)
			city_backdrop.visible = true
			city_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			city_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			city_backdrop.z_index = 1
			city_backdrop.move_to_front()
			background.modulate = Color(1, 1, 1, 0.12)
		else:
			background.modulate = Color.WHITE
	else:
		background.modulate = Color.WHITE

	hook_spawner.set_color(palette_primary.lightened(0.18))

	player.set_player_data(GameManager.get_selected_player())
	player.set_rope_data(GameManager.get_selected_rope())

func _on_player_fell_out() -> void:
	if _game_over:
		return
	_game_over = true
	hook_spawner.set_active(false)
	player.kill_for_game_over()
	ui_manager.show_game_over(score_system.get_distance())

func _on_retry_requested() -> void:
	GameManager.goto_scene(GameManager.GAME_SCENE)

func _on_menu_requested() -> void:
	GameManager.goto_scene(GameManager.MAIN_MENU_SCENE)

func _on_super_hook_requested() -> void:
	if _game_over or not _super_hook_available:
		return
	_intro_triggered = true
	_allow_player_input = true
	_intro_force_release_timer = -1.0
	player.set_intro_platform(false, _intro_player_y, _intro_platform_end_x)
	if not player.activate_super_hook():
		return
	_super_hook_available = false
	_super_hook_used = true
	ui_manager.set_super_hook_available(false)

func _update_super_hook_unlock(distance_m: int) -> void:
	if _super_hook_used:
		return
	var should_unlock := distance_m >= SUPER_HOOK_UNLOCK_DISTANCE_M
	if should_unlock == _super_hook_available:
		return
	_super_hook_available = should_unlock
	ui_manager.set_super_hook_available(_super_hook_available)
