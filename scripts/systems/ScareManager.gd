extends Node

var _lights: Array[Node] = []
var _timer := 0.0
var _next_at: float

func _ready() -> void:
	_next_at = randf_range(4.0, 9.0)
	await get_tree().process_frame
	_lights = get_tree().get_nodes_in_group("flickerable")

func _process(delta: float) -> void:
	if GameState.current_state != GameState.State.PLAYING:
		return
	_timer += delta
	if _timer >= _next_at:
		_timer = 0.0
		_next_at = randf_range(7.0, 18.0)
		_pick_scare()

func _pick_scare() -> void:
	match randi() % 6:
		0, 3: _flicker()
		1:    _power_cut()
		2:    _flicker()
		4:    _bang_scare()
		5:    _flicker()

func _flicker() -> void:
	var count := randi_range(3, 9)
	var t := create_tween()
	for i in count:
		t.tween_callback(func() -> void: _set_lights(false))
		t.tween_interval(randf_range(0.03, 0.10))
		t.tween_callback(func() -> void: _set_lights(true))
		t.tween_interval(randf_range(0.04, 0.18))

func _power_cut() -> void:
	var t := create_tween()
	t.tween_callback(func() -> void: _set_lights(false))
	t.tween_interval(randf_range(2.0, 4.5))
	t.tween_callback(func() -> void: _set_lights(true))
	SanityManager.sanity -= 5.0

func _bang_scare() -> void:
	EventBus.camera_shake.emit(0.03, 0.8)
	JumpScareOverlay.trigger_sound_only()
	SanityManager.sanity -= 5.0

func _set_lights(on: bool) -> void:
	for l in _lights:
		if l is Light3D:
			l.visible = on
