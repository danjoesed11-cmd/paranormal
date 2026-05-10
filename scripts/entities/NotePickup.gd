extends Interactable

@export var note_id: String = ""
@export var pickup_sfx: AudioStream

func _ready() -> void:
	interaction_prompt = "Press E to read note"

func _on_interact(_player: Node) -> void:
	if note_id.is_empty():
		return
	if pickup_sfx:
		AudioManager.play_sfx(pickup_sfx)
	GameState.collect_note(note_id)
	# Slight attraction spike — reading disturbs the spirits
	SpiritManager.attraction += 3.0
	queue_free()
