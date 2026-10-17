extends Node


const INTRO_SCENE_PATH: String = (
	"res://scenes/intro/game_intro.tscn"
)

const MAIN_MENU_SCENE_PATH: String = (
	"res://scenes/main_menu/main_menu.tscn"
)


func _ready() -> void:
	var next_scene_path: String

	if SaveManager.has_seen_intro():
		next_scene_path = MAIN_MENU_SCENE_PATH
	else:
		next_scene_path = INTRO_SCENE_PATH

	_open_scene.call_deferred(
		next_scene_path
	)


func _open_scene(
	scene_path: String
) -> void:
	var error: Error = (
		get_tree().change_scene_to_file(
			scene_path
		)
	)

	if error != OK:
		push_error(
			"Startup: failed to open scene. Error: "
			+ str(error)
		)
