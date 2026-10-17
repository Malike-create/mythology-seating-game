extends Control

const MAIN_MENU_SCENE_PATH: String = (
	"res://scenes/main_menu/main_menu.tscn"
)

@onready var story_screen: VBoxContainer = (
	$ContentCenter/IntroVBox
)

@onready var gameplay_screen: VBoxContainer = (
	$ContentCenter/GameplayIntroVBox
)

@onready var goal_screen: VBoxContainer = (
	$ContentCenter/GoalIntroVBox
)


@onready var story_next_button: Button = (
	$ContentCenter/IntroVBox/NextButton
)

@onready var gameplay_next_button: Button = (
	$ContentCenter/GameplayIntroVBox/NextButton
)

@onready var start_button: Button = (
	$ContentCenter/GoalIntroVBox/NextButton
)


func _ready() -> void:
	story_screen.visible = true
	gameplay_screen.visible = false
	goal_screen.visible = false

	if not story_next_button.pressed.is_connected(
		_on_story_next_pressed
	):
		story_next_button.pressed.connect(
			_on_story_next_pressed
		)

	if not gameplay_next_button.pressed.is_connected(
		_on_gameplay_next_pressed
	):
		gameplay_next_button.pressed.connect(
			_on_gameplay_next_pressed
		)

	if not start_button.pressed.is_connected(
		_on_start_pressed
	):
		start_button.pressed.connect(
			_on_start_pressed
		)

	story_next_button.grab_focus()

	print("GAME INTRO READY")


func _on_story_next_pressed() -> void:
	story_screen.visible = false
	gameplay_screen.visible = true

	gameplay_next_button.grab_focus()


func _on_gameplay_next_pressed() -> void:
	gameplay_screen.visible = false
	goal_screen.visible = true

	start_button.grab_focus()


func _on_start_pressed() -> void:
	start_button.disabled = true

	SaveManager.mark_intro_seen()

	print("GAME INTRO COMPLETE")

	_open_main_menu.call_deferred()


func _open_main_menu() -> void:
	var error: Error = (
		get_tree().change_scene_to_file(
			MAIN_MENU_SCENE_PATH
		)
	)

	if error != OK:
		start_button.disabled = false

		push_error(
			"GameIntro: failed to open main menu. Error: "
			+ str(error)
		)
