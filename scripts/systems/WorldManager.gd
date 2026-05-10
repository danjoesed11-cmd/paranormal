extends Node

@export var spirit_scenes: Array[PackedScene] = []
@export var max_active_spirits: int = 3

func _ready() -> void:
	EventBus.event_triggered.connect(_on_event)
	GameState.set_state(GameState.State.PLAYING)
	EventBus.objective_updated.emit("Find a way out.")

func _on_event(event_id: String) -> void:
	if event_id == "spirit_surge":
		_spawn_spirit()

func _spawn_spirit() -> void:
	if SpiritManager.active_spirits.size() >= max_active_spirits:
		return
	if spirit_scenes.is_empty():
		return
	var scene: PackedScene = spirit_scenes[randi() % spirit_scenes.size()]
	var spirit: Node3D = scene.instantiate()
	get_tree().current_scene.add_child(spirit)
	spirit.global_position = Vector3(randf_range(-8, 8), 0, randf_range(-8, 8))
