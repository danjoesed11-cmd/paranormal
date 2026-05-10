extends Area3D

@export var ghost_path: NodePath
@export var one_shot: bool = true

var _fired := false
var _ghost: Node3D

func _ready() -> void:
	body_entered.connect(_on_enter)
	if ghost_path:
		_ghost = get_node(ghost_path)

func _on_enter(body: Node3D) -> void:
	if _fired and one_shot:
		return
	if not body.is_in_group("player"):
		return
	_fired = true
	if _ghost and _ghost.has_method("trigger"):
		_ghost.trigger(body)
