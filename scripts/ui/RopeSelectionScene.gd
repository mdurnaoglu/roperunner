extends "res://scripts/ui/BaseSelectionScene.gd"

func _ready() -> void:
	_index = GameManager.selected_rope_index
	super()

func _get_items() -> Array:
	return GameManager.ROPE_DATA.duplicate(true)

func _get_step_title() -> String:
	return "SELECT ROPE"

func _get_step_index_text() -> String:
	return "STEP 3 / 3"

func _get_next_scene_path() -> String:
	return GameManager.GAME_SCENE

func _save_selection(index: int) -> void:
	GameManager.set_selected_rope(index)

func _get_confirm_text_unlocked() -> String:
	return "START RUN"

func _get_confirm_text_locked() -> String:
	return "UNLOCK"
