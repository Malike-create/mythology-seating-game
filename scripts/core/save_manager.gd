extends Node


const SAVE_PATH: String = "user://save.cfg"

const GENERAL_SECTION: String = "general"
const INTRO_SEEN_KEY: String = "intro_seen"


var intro_seen: bool = false


func _ready() -> void:
	load_progress()

	print(
		"SAVE MANAGER READY | Intro seen: ",
		intro_seen
	)


func load_progress() -> void:
	var config := ConfigFile.new()

	var error: Error = config.load(
		SAVE_PATH
	)

	## Если сохранения ещё нет —
	## это просто первый запуск игры.
	if error == ERR_FILE_NOT_FOUND:
		intro_seen = false
		return

	if error != OK:
		push_warning(
			"SaveManager: failed to load save file. Error: "
			+ str(error)
		)

		intro_seen = false
		return

	intro_seen = bool(
		config.get_value(
			GENERAL_SECTION,
			INTRO_SEEN_KEY,
			false
		)
	)


func save_progress() -> void:
	var config := ConfigFile.new()

	config.set_value(
		GENERAL_SECTION,
		INTRO_SEEN_KEY,
		intro_seen
	)

	var error: Error = config.save(
		SAVE_PATH
	)

	if error != OK:
		push_error(
			"SaveManager: failed to save progress. Error: "
			+ str(error)
		)


func mark_intro_seen() -> void:
	intro_seen = true

	save_progress()


func has_seen_intro() -> bool:
	return intro_seen
