extends Node

enum State { MENU, PLAYING, PAUSED, DEAD, CUTSCENE }

var current_state: State = State.MENU
var collected_notes: Array[String] = []
var triggered_events: Array[String] = []
var current_chapter: int = 0
var play_time: float = 0.0

func _process(delta: float) -> void:
	if current_state == State.PLAYING:
		play_time += delta

func set_state(new_state: State) -> void:
	current_state = new_state
	if new_state == State.PAUSED:
		get_tree().paused = true
		EventBus.pause_toggled.emit(true)
	elif new_state == State.PLAYING:
		get_tree().paused = false
		EventBus.pause_toggled.emit(false)

func collect_note(note_id: String) -> void:
	if note_id not in collected_notes:
		collected_notes.append(note_id)
		EventBus.note_collected.emit(note_id)

func trigger_event(event_id: String) -> bool:
	if event_id in triggered_events:
		return false
	triggered_events.append(event_id)
	EventBus.event_triggered.emit(event_id)
	return true

func has_triggered(event_id: String) -> bool:
	return event_id in triggered_events

func save() -> void:
	var data := {
		"notes": collected_notes,
		"events": triggered_events,
		"chapter": current_chapter,
		"play_time": play_time,
	}
	var file := FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	EventBus.game_saved.emit()

func load_save() -> bool:
	if not FileAccess.file_exists("user://save.json"):
		return false
	var file := FileAccess.open("user://save.json", FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	collected_notes = data.get("notes", [])
	triggered_events = data.get("events", [])
	current_chapter = data.get("chapter", 0)
	play_time = data.get("play_time", 0.0)
	EventBus.game_loaded.emit()
	return true
