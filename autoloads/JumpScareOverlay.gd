extends CanvasLayer

var _bg: ColorRect
var _face: Control
var _msg: Label
var _sp: AudioStreamPlayer
var _pb: AudioStreamGeneratorPlayback

var _sound_active := false
var _snd_phase: float = 0.0
var _freq_phase: float = 0.0
var _shake_timer: float = 0.0
var _active := false

const MESSAGES: Array[String] = [
	"IT FOUND YOU",
	"YOU SHOULDN'T BE HERE",
	"TURN BACK",
	"IT'S BEHIND YOU",
	"WHY WON'T YOU LEAVE",
	"THERE IS NO ESCAPE",
	"IT KNOWS YOUR NAME",
]

func _ready() -> void:
	layer = 50
	visible = false
	_build_ui()
	_build_sound()

func _build_ui() -> void:
	_bg = ColorRect.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.color = Color(0.01, 0.0, 0.02, 1.0)
	_bg.modulate.a = 0.0
	add_child(_bg)

	# Red vignette strips on screen edges
	var el := ColorRect.new()
	el.set_anchors_preset(Control.PRESET_FULL_RECT)
	el.color = Color(0.4, 0.0, 0.0, 0.0)
	add_child(el)
	_bg.add_child(_make_edge_vignette())

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(cc)

	_face = Control.new()
	_face.custom_minimum_size = Vector2(580, 560)
	cc.add_child(_face)

	# Head / skin
	_cr(_face, V(0,   0),   V(580, 560), Color(0.06, 0.04, 0.07))
	# Skull shadow top
	_cr(_face, V(40, 0),    V(500, 60),  Color(0.03, 0.02, 0.04))

	# ---- LEFT EYE SOCKET ----
	_cr(_face, V(62,  85),  V(115, 105), Color(0.02, 0.01, 0.02))   # deep socket
	_cr(_face, V(72,  95),  V(95,  88),  Color(0.95, 0.92, 0.88))   # eyeball white
	_cr(_face, V(100, 115), V(38,  42),  Color(0.0,  0.0,  0.0))    # pupil
	_cr(_face, V(112, 127), V(14,  14),  Color(0.85, 0.82, 0.80))   # pupil shine
	# Eye veins
	_cr(_face, V(72,  98),  V(28,  3),   Color(0.55, 0.1, 0.1))
	_cr(_face, V(148, 105), V(3,   30),  Color(0.55, 0.1, 0.1))

	# ---- RIGHT EYE SOCKET ----
	_cr(_face, V(403, 85),  V(115, 105), Color(0.02, 0.01, 0.02))
	_cr(_face, V(413, 95),  V(95,  88),  Color(0.95, 0.92, 0.88))
	_cr(_face, V(441, 115), V(38,  42),  Color(0.0,  0.0,  0.0))
	_cr(_face, V(453, 127), V(14,  14),  Color(0.85, 0.82, 0.80))
	_cr(_face, V(413, 98),  V(28,  3),   Color(0.55, 0.1, 0.1))
	_cr(_face, V(409, 105), V(3,   30),  Color(0.55, 0.1, 0.1))

	# Blood tears from left eye
	_cr(_face, V(108, 183), V(8,   55),  Color(0.50, 0.02, 0.02))
	_cr(_face, V(122, 183), V(5,   38),  Color(0.40, 0.02, 0.02))
	_cr(_face, V(135, 183), V(4,   22),  Color(0.35, 0.02, 0.02))
	# Blood tears from right eye
	_cr(_face, V(448, 183), V(8,   58),  Color(0.50, 0.02, 0.02))
	_cr(_face, V(462, 183), V(5,   40),  Color(0.40, 0.02, 0.02))
	_cr(_face, V(476, 183), V(4,   24),  Color(0.35, 0.02, 0.02))

	# Nose cavity
	_cr(_face, V(258, 220), V(64,  75),  Color(0.02, 0.01, 0.02))
	_cr(_face, V(268, 260), V(20,  35),  Color(0.01, 0.0,  0.01))
	_cr(_face, V(292, 260), V(20,  35),  Color(0.01, 0.0,  0.01))

	# Cheekbones (subtle highlight)
	_cr(_face, V(52,  210), V(80,  20),  Color(0.10, 0.07, 0.10))
	_cr(_face, V(448, 210), V(80,  20),  Color(0.10, 0.07, 0.10))

	# ---- MOUTH ----
	_cr(_face, V(55,  355), V(470, 95),  Color(0.02, 0.01, 0.01))   # mouth cavity
	_cr(_face, V(55,  355), V(470, 20),  Color(0.90, 0.88, 0.85))   # upper lip
	_cr(_face, V(55,  430), V(470, 20),  Color(0.90, 0.88, 0.85))   # lower lip
	# Blood inside mouth
	_cr(_face, V(60,  375), V(460, 55),  Color(0.28, 0.02, 0.02))
	# Teeth (upper row — 7 teeth)
	for i in 7:
		_cr(_face, V(65 + i * 62, 355), V(48, 52), Color(0.92, 0.90, 0.85))
	# Teeth (lower row — 6 teeth, offset)
	for i in 6:
		_cr(_face, V(96 + i * 62, 398), V(42, 32), Color(0.88, 0.85, 0.80))
	# Gum shadows
	for i in 7:
		_cr(_face, V(65 + i * 62, 375), V(48, 8),  Color(0.35, 0.05, 0.05))
	# Blood drip from mouth
	_cr(_face, V(180, 450), V(9,  65),  Color(0.45, 0.02, 0.02))
	_cr(_face, V(310, 450), V(7,  50),  Color(0.40, 0.02, 0.02))
	_cr(_face, V(400, 450), V(10, 80),  Color(0.45, 0.02, 0.02))

	# Scratches / cracks across forehead
	_cr(_face, V(140, 35),  V(60,  4),  Color(0.25, 0.05, 0.05))
	_cr(_face, V(310, 20),  V(80,  3),  Color(0.20, 0.04, 0.04))
	_cr(_face, V(390, 48),  V(45,  3),  Color(0.20, 0.04, 0.04))

	_msg = Label.new()
	_msg.position = Vector2(0, 508)
	_msg.size = Vector2(580, 46)
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.add_theme_font_size_override("font_size", 30)
	_msg.add_theme_color_override("font_color", Color(0.95, 0.05, 0.05))
	_face.add_child(_msg)

func _make_edge_vignette() -> Control:
	var c := ColorRect.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.color = Color(0.5, 0.0, 0.0, 0.0)
	return c

func _cr(parent: Control, pos: Vector2, sz: Vector2, col: Color) -> void:
	var r := ColorRect.new()
	r.position = pos
	r.size = sz
	r.color = col
	parent.add_child(r)

func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)

func _build_sound() -> void:
	_sp = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.12
	_sp.stream = gen
	_sp.volume_db = 9.0
	add_child(_sp)
	_sp.play()

func trigger() -> void:
	if _active:
		return
	_active = true
	_shake_timer = 3.0
	_sound_active = true
	_snd_phase = 0.0
	_freq_phase = 0.0

	_msg.text = MESSAGES[randi() % MESSAGES.size()]
	visible = true
	_bg.modulate.a = 0.0
	_face.modulate.a = 0.0
	_face.scale = Vector2(1.4, 1.4)

	var t_in := create_tween()
	t_in.set_parallel(true)
	t_in.tween_property(_bg,   "modulate:a",  0.95, 0.03)
	t_in.tween_property(_face, "modulate:a",  1.0,  0.03)
	t_in.tween_property(_face, "scale",       Vector2.ONE, 0.12).set_trans(Tween.TRANS_EXPO)

	await get_tree().create_timer(2.8).timeout
	if not is_inside_tree():
		return

	var t_out := create_tween()
	t_out.set_parallel(true)
	t_out.tween_property(_bg,   "modulate:a", 0.0, 0.45)
	t_out.tween_property(_face, "modulate:a", 0.0, 0.45)
	await t_out.finished
	visible = false
	_active = false

func trigger_sound_only() -> void:
	_sound_active = true
	_snd_phase = 0.0
	_freq_phase = 0.0

func _process(delta: float) -> void:
	if not _pb:
		_pb = _sp.get_stream_playback() as AudioStreamGeneratorPlayback
	_fill_sound()
	if not _active:
		return
	if _shake_timer > 0.0:
		_shake_timer -= delta
		var s := (_shake_timer / 3.0) * 24.0
		_face.position += Vector2(randf_range(-s, s), randf_range(-s * 0.55, s * 0.55))
		_face.position = _face.position.lerp(Vector2.ZERO, 0.28)

func _fill_sound() -> void:
	if not _pb:
		return
	var frames := _pb.get_frames_available()
	for i in frames:
		var s := 0.0
		if _sound_active:
			var t := _snd_phase / 22050.0
			if t < 0.11:
				s += randf_range(-1.0, 1.0) * (1.0 - t / 0.11) * 0.92
			if t < 2.3:
				var st := t / 2.3
				var freq := lerp(4200.0, 55.0, st * st)
				_freq_phase += freq * TAU / 22050.0
				s += sin(_freq_phase) * (1.0 - st * 0.72) * 0.80
				s += sin(_freq_phase * 1.5) * (1.0 - st) * 0.20
			if t > 0.35:
				s += sin(_snd_phase * 0.017) * 0.30 * minf((t - 0.35) / 0.4, 1.0)
			_snd_phase += 1.0
			if _snd_phase > 22050.0 * 2.8:
				_sound_active = false
		_pb.push_frame(Vector2(s, s))
