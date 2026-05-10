extends Node3D
class_name Interactable

@export var interaction_prompt: String = "Press E to interact"
@export var one_shot: bool = true

var _used := false

func interact(player: Node) -> void:
	if _used and one_shot:
		return
	_used = true
	_on_interact(player)

func _on_interact(_player: Node) -> void:
	pass
