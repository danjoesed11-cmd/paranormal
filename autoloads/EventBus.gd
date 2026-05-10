extends Node

# Player
signal player_sanity_changed(value: float)
signal player_died()
signal player_interacted(target: Node)
signal player_entered_trigger(trigger_id: String)

# Spirits
signal spirit_spawned(spirit: Node)
signal spirit_despawned(spirit: Node)
signal spirit_spotted(spirit: Node)
signal spirit_touched_player()
signal attraction_level_changed(level: float)

# World
signal note_collected(note_id: String)
signal room_entered(room_id: String)
signal event_triggered(event_id: String)
signal game_saved()
signal game_loaded()

# UI
signal pause_toggled(paused: bool)
signal objective_updated(text: String)
signal camera_shake(intensity: float, duration: float)
signal screen_flash(color: Color, duration: float)
signal task_completed(task_id: String)
