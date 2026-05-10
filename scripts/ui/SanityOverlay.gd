extends ColorRect

var _shader_mat: ShaderMaterial

func _ready() -> void:
	_shader_mat = material as ShaderMaterial
	EventBus.player_sanity_changed.connect(_on_sanity_changed)

func _process(_delta: float) -> void:
	_shader_mat.set_shader_parameter("time_offset", Time.get_ticks_msec() / 1000.0)

func _on_sanity_changed(value: float) -> void:
	_shader_mat.set_shader_parameter("sanity", value / 100.0)
