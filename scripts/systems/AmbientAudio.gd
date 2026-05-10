extends AudioStreamPlayer

const SAMPLE_RATE := 22050.0
const DRONE_A := 36.0
const DRONE_B := 39.5

var _playback: AudioStreamGeneratorPlayback
var _phase: float = 0.0
var _sanity: float = 1.0

func _ready() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = SAMPLE_RATE
	gen.buffer_length = 0.12
	stream = gen
	bus = "Master"
	volume_db = -4.0
	play()
	EventBus.player_sanity_changed.connect(func(v: float) -> void: _sanity = v / 100.0)

func _process(_delta: float) -> void:
	if not _playback:
		_playback = get_stream_playback() as AudioStreamGeneratorPlayback
		if not _playback:
			return
	_fill()

func _fill() -> void:
	var frames := _playback.get_frames_available()
	for i: int in frames:
		var t: float = (_phase + i) / SAMPLE_RATE

		var drone: float = sin(t * DRONE_A * TAU) * 0.16
		drone += sin(t * DRONE_B * TAU) * 0.12
		drone += sin(t * DRONE_A * 2.0 * TAU) * 0.04

		var bpm: float = lerp(60.0, 145.0, 1.0 - _sanity)
		var heart_vol: float = clampf((0.8 - _sanity) / 0.8, 0.0, 1.0)
		var beat_len: float = 60.0 / bpm
		var bp: float = fmod(t, beat_len)
		var heart: float = 0.0
		if bp < 0.055:
			heart = sin(bp / 0.055 * PI) * 0.75 * heart_vol
		elif bp > 0.085 and bp < 0.140:
			heart = sin((bp - 0.085) / 0.055 * PI) * 0.45 * heart_vol

		var whisper_vol: float = clampf((0.5 - _sanity) / 0.5, 0.0, 1.0)
		var whisper: float = randf_range(-1.0, 1.0) * 0.055 * whisper_vol

		var out: float = drone + heart + whisper
		_playback.push_frame(Vector2(out, out))

	_phase += frames
