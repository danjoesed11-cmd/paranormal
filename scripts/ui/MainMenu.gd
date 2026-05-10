extends Control

@onready var start_btn: Button = $Center/VBox/StartButton
@onready var continue_btn: Button = $Center/VBox/ContinueButton
@onready var settings_btn: Button = $Center/VBox/SettingsButton
@onready var quit_btn: Button = $Center/VBox/QuitButton
@onready var title_label: Label = $Center/VBox/TitleLabel
@onready var settings_panel: Control = $SettingsPanel
@onready var master_slider: HSlider = $SettingsPanel/VBox/MasterSlider
@onready var sfx_slider: HSlider = $SettingsPanel/VBox/SFXSlider
@onready var music_slider: HSlider = $SettingsPanel/VBox/MusicSlider
@onready var close_btn: Button = $SettingsPanel/VBox/CloseButton

const GAME_SCENE := "res://scenes/world/World.tscn"

func _ready() -> void:
	continue_btn.disabled = not FileAccess.file_exists("user://save.json")

	start_btn.pressed.connect(_on_start)
	continue_btn.pressed.connect(_on_continue)
	settings_btn.pressed.connect(_on_settings)
	quit_btn.pressed.connect(get_tree().quit)
	close_btn.pressed.connect(_on_settings)

	master_slider.value_changed.connect(_on_master_volume)
	sfx_slider.value_changed.connect(_on_sfx_volume)
	music_slider.value_changed.connect(_on_music_volume)

	settings_panel.visible = false

	var t := create_tween().set_loops()
	t.tween_property(title_label, "modulate:a", 0.7, 3.0).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(title_label, "modulate:a", 1.0, 2.0).set_ease(Tween.EASE_IN_OUT)

func _on_start() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_continue() -> void:
	GameState.load_save()
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_settings() -> void:
	settings_panel.visible = not settings_panel.visible

func _on_master_volume(value: float) -> void:
	_set_bus_volume("Master", value)

func _on_sfx_volume(value: float) -> void:
	_set_bus_volume("SFX", value)

func _on_music_volume(value: float) -> void:
	_set_bus_volume("Music", value)

func _set_bus_volume(bus_name: String, value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_volume_db(idx, linear_to_db(value / 100.0))
