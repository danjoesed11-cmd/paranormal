extends Node

@export var task_ids: Array[String] = []
@export var door_group: String = ""
@export var complete_message: String = "The way forward is open."

var _done: Array[String] = []

func _ready() -> void:
	EventBus.task_completed.connect(_on_task)
	call_deferred("_emit_initial")

func _emit_initial() -> void:
	var remaining := task_ids.size()
	EventBus.objective_updated.emit("%d task(s) remaining." % remaining)

func _on_task(task_id: String) -> void:
	if task_id not in task_ids or task_id in _done:
		return
	_done.append(task_id)
	var remaining := task_ids.size() - _done.size()
	if remaining > 0:
		EventBus.objective_updated.emit("%d thing(s) still keeping you here." % remaining)
	else:
		_unlock()

func _unlock() -> void:
	EventBus.objective_updated.emit(complete_message)
	EventBus.camera_shake.emit(0.02, 0.5)
	for door in get_tree().get_nodes_in_group(door_group):
		if door.has_method("unlock"):
			door.unlock()
		if door.has_method("toggle") and not door.is_open:
			door.toggle()
