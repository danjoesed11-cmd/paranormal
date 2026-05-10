extends Node

const MAX_SANITY := 100.0
const DRAIN_PER_SPIRIT_NEARBY := 3.0
const DRAIN_IN_DARKNESS := 1.5
const DRAIN_ON_SPIRIT_TOUCH := 20.0
const RECOVER_IN_LIGHT := 2.0
const RECOVER_BREATHING := 8.0

var sanity: float = MAX_SANITY:
	set(v):
		sanity = clampf(v, 0.0, MAX_SANITY)
		EventBus.player_sanity_changed.emit(sanity)
		if sanity <= 0.0:
			EventBus.player_died.emit()

var spirits_nearby: int = 0
var in_darkness: bool = false
var is_holding_breath: bool = false

func _ready() -> void:
	EventBus.spirit_spawned.connect(_on_spirit_nearby)
	EventBus.spirit_despawned.connect(_on_spirit_left)
	EventBus.spirit_touched_player.connect(_on_touched)

func _process(delta: float) -> void:
	var drain := 0.0
	var recover := 0.0

	drain += spirits_nearby * DRAIN_PER_SPIRIT_NEARBY * delta
	if in_darkness:
		drain += DRAIN_IN_DARKNESS * delta
	if is_holding_breath:
		recover += RECOVER_BREATHING * delta
	elif not in_darkness and spirits_nearby == 0:
		recover += RECOVER_IN_LIGHT * delta

	sanity += recover - drain

func set_in_darkness(dark: bool) -> void:
	in_darkness = dark

func set_holding_breath(holding: bool) -> void:
	is_holding_breath = holding

func _on_spirit_nearby(_spirit: Node) -> void:
	spirits_nearby += 1

func _on_spirit_left(_spirit: Node) -> void:
	spirits_nearby = maxi(0, spirits_nearby - 1)

func _on_touched() -> void:
	sanity -= DRAIN_ON_SPIRIT_TOUCH

func get_normalized() -> float:
	return sanity / MAX_SANITY
