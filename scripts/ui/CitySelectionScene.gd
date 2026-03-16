extends "res://scripts/ui/BaseSelectionScene.gd"

func _ready() -> void:
	_index = GameManager.selected_city_index
	super()

func _get_items() -> Array:
	return GameManager.CITY_DATA.duplicate(true)

func _get_step_title() -> String:
	return "SELECT CITY"

func _get_step_index_text() -> String:
	return "STEP 1 / 3"

func _get_next_scene_path() -> String:
	return GameManager.PLAYER_SELECTION_SCENE

func _save_selection(index: int) -> void:
	GameManager.set_selected_city(index)

func _get_confirm_text_unlocked() -> String:
	return "NEXT"

func _get_confirm_text_locked() -> String:
	return "PURCHASE"
