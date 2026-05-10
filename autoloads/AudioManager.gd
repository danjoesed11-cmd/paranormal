extends Node

const BUS_MASTER := "Master"
const BUS_AMBIENT := "Ambient"
const BUS_SFX := "SFX"
const BUS_MUSIC := "Music"

var _ambient_player: AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _music_player_b: AudioStreamPlayer
var _active_music := "a"

func _ready() -> void:
	_ambient_player = _make_player(BUS_MASTER)
	_music_player   = _make_player(BUS_MASTER)
	_music_player_b = _make_player(BUS_MASTER)
	EventBus.player_sanity_changed.connect(_on_sanity_changed)

func play_ambient(stream: AudioStream, fade_in: float = 2.0) -> void:
	_ambient_player.stream = stream
	_ambient_player.volume_db = -80.0
	_ambient_player.play()
	var t := create_tween()
	t.tween_property(_ambient_player, "volume_db", 0.0, fade_in)

func stop_ambient(fade_out: float = 2.0) -> void:
	var t := create_tween()
	t.tween_property(_ambient_player, "volume_db", -80.0, fade_out)
	t.tween_callback(_ambient_player.stop)

func crossfade_music(stream: AudioStream, duration: float = 3.0) -> void:
	var outgoing := _music_player if _active_music == "a" else _music_player_b
	var incoming := _music_player_b if _active_music == "a" else _music_player
	_active_music = "b" if _active_music == "a" else "a"
	incoming.stream = stream
	incoming.volume_db = -80.0
	incoming.play()
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(incoming, "volume_db", 0.0, duration)
	t.tween_property(outgoing, "volume_db", -80.0, duration)
	t.chain().tween_callback(outgoing.stop)

func play_sfx_at(stream: AudioStream, position: Vector3, pitch: float = 1.0) -> void:
	if not stream:
		return
	var player := AudioStreamPlayer3D.new()
	add_child(player)
	player.stream = stream
	player.pitch_scale = pitch
	player.global_position = position
	player.play()
	player.finished.connect(player.queue_free)

func play_sfx(stream: AudioStream, pitch: float = 1.0) -> void:
	if not stream:
		return
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = stream
	player.pitch_scale = pitch
	player.play()
	player.finished.connect(player.queue_free)

func _on_sanity_changed(value: float) -> void:
	var pitch: float = lerp(0.85, 1.0, value / 100.0)
	_music_player.pitch_scale = pitch
	_music_player_b.pitch_scale = pitch

func _make_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p
