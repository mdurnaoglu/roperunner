extends Node

const MAIN_MENU_SCENE := "res://scenes/MainMenuScene.tscn"
const CITY_SELECTION_SCENE := "res://scenes/CitySelectionScene.tscn"
const PLAYER_SELECTION_SCENE := "res://scenes/PlayerSelectionScene.tscn"
const ROPE_SELECTION_SCENE := "res://scenes/RopeSelectionScene.tscn"
const GAME_SCENE := "res://scenes/GameScene.tscn"

const CITY_DATA := [
	{
		"id": "istanbul",
		"name": "Istanbul",
		"subtitle": "Unlocked",
		"palette": [Color("#f18f3b"), Color("#2ec9c0"), Color("#1a1e30")],
		"unlocked": true
	},
	{
		"id": "new_york",
		"name": "New York",
		"subtitle": "Unlocked",
		"palette": [Color("#3d84f7"), Color("#f2d447"), Color("#141b2f")],
		"unlocked": true
	},
	{
		"id": "dubai",
		"name": "Dubai",
		"subtitle": "Unlocked",
		"palette": [Color("#f8c25b"), Color("#aa58ff"), Color("#211530")],
		"unlocked": true
	},
	{
		"id": "london",
		"name": "London",
		"subtitle": "Purchase to Unlock",
		"palette": [Color("#6f738a"), Color("#9e6df5"), Color("#141419")],
		"unlocked": false
	}
]

const PLAYER_DATA := [
	{
		"id": "player_1",
		"name": "Runner Red",
		"subtitle": "Free",
		"unlocked": true,
		"color": Color("#ef444b"),
		"hoodie_color": Color("#ef444b"),
		"pants_color": Color("#b5e7ef"),
		"shoe_color": Color("#2e2d4f"),
		"skin_color": Color("#f4c4a8"),
		"hair_color": Color("#3a2548")
	},
	{
		"id": "player_2",
		"name": "Runner Amber",
		"subtitle": "Free",
		"unlocked": true,
		"color": Color("#f19a3c"),
		"hoodie_color": Color("#f19a3c"),
		"pants_color": Color("#bde3f6"),
		"shoe_color": Color("#2e2d4f"),
		"skin_color": Color("#f2be9f"),
		"hair_color": Color("#33203f")
	},
	{
		"id": "player_3",
		"name": "Runner Neon",
		"subtitle": "Unlock Required",
		"unlocked": false,
		"color": Color("#3ee6c4"),
		"hoodie_color": Color("#3ee6c4"),
		"pants_color": Color("#a5d8f4"),
		"shoe_color": Color("#26294a"),
		"skin_color": Color("#eeb58f"),
		"hair_color": Color("#2d1c39")
	},
	{
		"id": "player_4",
		"name": "Runner Violet",
		"subtitle": "Unlock Required",
		"unlocked": false,
		"color": Color("#9f73ff"),
		"hoodie_color": Color("#9f73ff"),
		"pants_color": Color("#b8d7f0"),
		"shoe_color": Color("#25284b"),
		"skin_color": Color("#f1bf9f"),
		"hair_color": Color("#2b1b38")
	},
	{
		"id": "player_5",
		"name": "Runner Shadow",
		"subtitle": "Unlock Required",
		"unlocked": false,
		"color": Color("#6f7a8f"),
		"hoodie_color": Color("#6f7a8f"),
		"pants_color": Color("#9fc6da"),
		"shoe_color": Color("#1f223d"),
		"skin_color": Color("#e5b291"),
		"hair_color": Color("#24162f")
	}
]

const ROPE_DATA := [
	{"id": "rope_1", "name": "Rope 1", "subtitle": "Steel Chain", "unlocked": true, "color": Color("#7b90a8")},
	{"id": "rope_2", "name": "Rope 2", "subtitle": "Gold Chain", "unlocked": true, "color": Color("#e4ba52")},
	{"id": "rope_3", "name": "Rope 3", "subtitle": "Neon Rope", "unlocked": false, "color": Color("#39f0e4")},
	{"id": "rope_4", "name": "Rope 4", "subtitle": "Electric Rope", "unlocked": false, "color": Color("#8d93ff")},
	{"id": "rope_5", "name": "Rope 5", "subtitle": "Heavy Black Chain", "unlocked": false, "color": Color("#2d3340")}
]

var selected_city_index := 0
var selected_player_index := 0
var selected_rope_index := 0

func goto_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)

func get_city(index: int) -> Dictionary:
	if index < 0 or index >= CITY_DATA.size():
		return CITY_DATA[0]
	return CITY_DATA[index]

func get_player(index: int) -> Dictionary:
	if index < 0 or index >= PLAYER_DATA.size():
		return PLAYER_DATA[0]
	return PLAYER_DATA[index]

func get_rope(index: int) -> Dictionary:
	if index < 0 or index >= ROPE_DATA.size():
		return ROPE_DATA[0]
	return ROPE_DATA[index]

func set_selected_city(index: int) -> void:
	if index >= 0 and index < CITY_DATA.size():
		selected_city_index = index

func set_selected_player(index: int) -> void:
	if index >= 0 and index < PLAYER_DATA.size():
		selected_player_index = index

func set_selected_rope(index: int) -> void:
	if index >= 0 and index < ROPE_DATA.size():
		selected_rope_index = index

func get_selected_city() -> Dictionary:
	return get_city(selected_city_index)

func get_selected_player() -> Dictionary:
	return get_player(selected_player_index)

func get_selected_rope() -> Dictionary:
	return get_rope(selected_rope_index)
