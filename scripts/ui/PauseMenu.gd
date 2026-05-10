extends CanvasLayer

@onready var panel: Control = $Panel
@onready var resume_btn: Button = $Panel/VBox/ResumeButton
@onready var main_menu_btn: Button = $Panel/VBox/MainMenuButton
@onready var quit_btn: Button = $Panel/VBox/QuitButton

func _ready() -> void:
	resume_btn.pressed.connect(_on_resume)
	main_menu_btn.pressed.connect(_on_main_menu)
	quit_btn.pressed.connect(get_tree().quit)
	EventBus.pause_toggled.connect(_on_pause_toggled)
	panel.visible = false

func _on_pause_toggled(paused: bool) -> void:
	panel.visible = paused
	if paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_resume() -> void:
	GameState.set_state(GameState.State.PLAYING)

func _on_main_menu() -> void:
	GameState.set_state(GameState.State.MENU)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main/MainMenu.tscn")
