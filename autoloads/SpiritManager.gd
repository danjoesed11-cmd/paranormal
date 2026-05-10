extends Node

# The core mechanic: the player passively attracts spirits.
# Attraction grows over time and spikes when player looks at spirits,
# uses the flashlight near them, or makes noise (sprinting/interacting).

const MAX_ATTRACTION := 100.0
const BASE_ATTRACTION_RATE := 0.5
const FLASHLIGHT_ATTRACTION_RATE := 4.0
const SPRINT_ATTRACTION_RATE := 2.0
const SPIRIT_SPOTTED_SPIKE := 8.0
const ATTRACTION_DECAY := 0.2

var attraction: float = 0.0:
	set(v):
		attraction = clampf(v, 0.0, MAX_ATTRACTION)
		EventBus.attraction_level_changed.emit(attraction)

var active_spirits: Array[Node] = []
var _flashlight_on: bool = false
var _sprinting: bool = false

func _process(delta: float) -> void:
	var rate := BASE_ATTRACTION_RATE
	if _flashlight_on:
		rate += FLASHLIGHT_ATTRACTION_RATE
	if _sprinting:
		rate += SPRINT_ATTRACTION_RATE

	attraction += rate * delta

	_maybe_spawn_spirit()

func set_flashlight_active(on: bool) -> void:
	_flashlight_on = on

func set_sprinting(on: bool) -> void:
	_sprinting = on

func notify_spirit_spotted(spirit: Node) -> void:
	attraction += SPIRIT_SPOTTED_SPIKE
	EventBus.spirit_spotted.emit(spirit)

func register_spirit(spirit: Node) -> void:
	active_spirits.append(spirit)
	EventBus.spirit_spawned.emit(spirit)

func unregister_spirit(spirit: Node) -> void:
	active_spirits.erase(spirit)
	EventBus.spirit_despawned.emit(spirit)

func get_normalized() -> float:
	return attraction / MAX_ATTRACTION

func _maybe_spawn_spirit() -> void:
	# High attraction triggers world-level spirit events via EventBus.
	# Actual spawning is handled by WorldManager in each scene.
	if attraction >= MAX_ATTRACTION:
		EventBus.event_triggered.emit("spirit_surge")
		attraction = MAX_ATTRACTION * 0.6
