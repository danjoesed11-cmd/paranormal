extends AnimatableBody3D

@export var open_angle: float = 85.0
@export var locked: bool = false
@export var group_name: String = ""

@onready var proximity_area: Area3D = $ProximityArea
@onready var hint_label: Label3D = $HintLabel

var is_open := false
var is_moving := false
var _player_nearby := false

func _ready() -> void:
	sync_to_physics = false
	proximity_area.body_entered.connect(_on_enter)
	proximity_area.body_exited.connect(_on_exit)
	hint_label.visible = false
	_refresh_hint()
	if group_name != "":
		add_to_group(group_name)

func _unhandled_input(event: InputEvent) -> void:
	if _player_nearby and event.is_action_pressed("interact") and not is_moving:
		if locked:
			EventBus.objective_updated.emit("It won't open. Something is holding it shut.")
			EventBus.camera_shake.emit(0.01, 0.25)
		else:
			toggle()

func toggle() -> void:
	if locked:
		return
	is_moving = true
	is_open = not is_open
	var target := open_angle if is_open else 0.0
	var t := create_tween()
	t.tween_property(self, "rotation_degrees:y", target, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
	t.tween_callback(func() -> void: is_moving = false)

func unlock() -> void:
	locked = false
	_refresh_hint()

func _refresh_hint() -> void:
	hint_label.text = "LOCKED" if locked else "[E]  Open / Close"
	hint_label.modulate = Color(1, 0.3, 0.3, 1) if locked else Color(0.9, 0.85, 1.0, 1.0)

func _on_enter(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		hint_label.visible = true

func _on_exit(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		hint_label.visible = false
