extends ColorRect

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color(1, 1, 1, 0)
	EventBus.screen_flash.connect(_on_flash)

func _on_flash(flash_color: Color, duration: float) -> void:
	color = flash_color
	var t := create_tween()
	t.tween_property(self, "color:a", 0.0, duration * 3.0).set_ease(Tween.EASE_OUT)
