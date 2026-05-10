extends Node3D

var _active := false

func trigger(player: Node3D) -> void:
	if _active:
		return
	_active = true
	visible = true
	modulate.a = 0.0

	if player:
		var dir := global_position - player.global_position
		dir.y = 0.0
		if dir.length() > 0.05:
			look_at(player.global_position, Vector3.UP)

	EventBus.camera_shake.emit(0.05, 2.0)
	SanityManager.sanity -= 20.0
	SpiritManager.attraction += 15.0
	JumpScareOverlay.trigger()

	var t := create_tween()
	t.tween_property(self, "modulate:a", 1.0, 0.06)
	t.tween_interval(1.1)
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(func() -> void:
		visible = false
		_active = false
	)
