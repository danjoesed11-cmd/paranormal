extends CanvasLayer

@onready var sanity_bar: ProgressBar = $SanityBar
@onready var attraction_indicator: Control = $AttractionIndicator
@onready var objective_label: Label = $ObjectiveLabel
@onready var crosshair: TextureRect = $Crosshair
@onready var interact_hint: Label = $InteractHint
@onready var note_popup: Panel = $NotePopup
@onready var note_text: RichTextLabel = $NotePopup/NoteText

var _note_tween: Tween

func _ready() -> void:
	EventBus.player_sanity_changed.connect(_on_sanity_changed)
	EventBus.attraction_level_changed.connect(_on_attraction_changed)
	EventBus.objective_updated.connect(_on_objective_updated)
	EventBus.note_collected.connect(_on_note_collected)
	note_popup.modulate.a = 0.0

func _on_sanity_changed(value: float) -> void:
	sanity_bar.value = value
	# Bar tints red as sanity drops
	var col := Color.from_hsv(lerp(0.0, 0.35, value / 100.0), 0.8, 0.9)
	sanity_bar.modulate = col

func _on_attraction_changed(level: float) -> void:
	# Pulse the attraction indicator — spirits sense you more strongly
	var norm := level / 100.0
	attraction_indicator.modulate = Color(1.0, 1.0 - norm, 1.0 - norm, 0.6 + norm * 0.4)
	attraction_indicator.scale = Vector2.ONE * (0.8 + norm * 0.4)

func _on_objective_updated(text: String) -> void:
	objective_label.text = text
	objective_label.modulate.a = 1.0

func _on_note_collected(note_id: String) -> void:
	var note_data := _load_note(note_id)
	if note_data.is_empty():
		return
	note_text.text = note_data
	if _note_tween:
		_note_tween.kill()
	_note_tween = create_tween()
	_note_tween.tween_property(note_popup, "modulate:a", 1.0, 0.4)
	_note_tween.tween_interval(6.0)
	_note_tween.tween_property(note_popup, "modulate:a", 0.0, 0.6)

func _load_note(note_id: String) -> String:
	var path := "res://data/notes/%s.txt" % note_id
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)
