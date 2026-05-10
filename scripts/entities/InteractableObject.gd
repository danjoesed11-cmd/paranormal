extends Node3D

@export var task_id: String = ""
@export var note_id: String = ""
@export var label_text: String = "[E] Examine"
@export var pickup: bool = false
@export var interact_distance: float = 2.2
@export var sanity_restore: float = 0.0
@export var attraction_reduce: float = 0.0

@onready var hint: Label3D = $HintLabel

var _used := false
var _player: Node3D = null

func _ready() -> void:
	hint.text = label_text
	hint.visible = false
	await get_tree().process_frame
	_player = get_tree().get_first_node_in_group("player")

func _process(_delta: float) -> void:
	if _used or not _player:
		return
	hint.visible = global_position.distance_to(_player.global_position) < interact_distance

func _unhandled_input(event: InputEvent) -> void:
	if _used or not _player:
		return
	if not hint.visible:
		return
	if event.is_action_pressed("interact"):
		_use()

func _use() -> void:
	_used = true
	hint.visible = false
	if note_id != "":
		GameState.collect_note(note_id)
	if task_id != "":
		EventBus.task_completed.emit(task_id)
	if sanity_restore > 0.0:
		SanityManager.sanity = minf(SanityManager.sanity + sanity_restore, 100.0)
		EventBus.screen_flash.emit(Color(0.8, 1.0, 0.8, 0.3), 0.3)
	if attraction_reduce > 0.0:
		SpiritManager.attraction = maxf(SpiritManager.attraction - attraction_reduce, 0.0)
	if pickup:
		var t := create_tween()
		t.tween_property(self, "scale", Vector3.ZERO, 0.2).set_ease(Tween.EASE_IN)
		t.tween_callback(queue_free)
