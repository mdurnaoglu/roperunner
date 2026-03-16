extends "res://scripts/ui/BaseSelectionScene.gd"

func _ready() -> void:
	_index = GameManager.selected_player_index
	super()

func _get_items() -> Array:
	return GameManager.PLAYER_DATA.duplicate(true)

func _get_step_title() -> String:
	return "SELECT PLAYER"

func _get_step_index_text() -> String:
	return "STEP 2 / 3"

func _get_next_scene_path() -> String:
	return GameManager.ROPE_SELECTION_SCENE

func _save_selection(index: int) -> void:
	GameManager.set_selected_player(index)

func _get_confirm_text_unlocked() -> String:
	return "NEXT"

func _get_confirm_text_locked() -> String:
	return "UNLOCK"
