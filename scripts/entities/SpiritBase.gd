extends CharacterBody3D
class_name SpiritBase

enum State { DORMANT, WANDERING, STALKING, LURKING, CHARGING, FLEEING }

@export var spirit_name: String = "Unknown Spirit"
@export var move_speed: float = 2.0
@export var stalk_speed: float = 1.2
@export var charge_speed: float = 8.0
@export var detection_radius: float = 12.0
@export var touch_radius: float = 1.2
@export var can_be_seen: bool = true        # some spirits are invisible
@export var flees_from_light: bool = false  # some spirits retreat when flashlit

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var detection_area: Area3D = $DetectionArea
@onready var audio: AudioStreamPlayer3D = $Audio
@onready var anim: AnimationPlayer = $AnimationPlayer

var state: State = State.DORMANT
var player: Node3D = null
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _state_timer := 0.0

func _ready() -> void:
	SpiritManager.register_spirit(self)
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	_enter_state(State.WANDERING)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	_state_timer += delta
	_tick_state(delta)
	move_and_slide()

func _tick_state(delta: float) -> void:
	match state:
		State.DORMANT:
			_tick_dormant(delta)
		State.WANDERING:
			_tick_wandering(delta)
		State.STALKING:
			_tick_stalking(delta)
		State.LURKING:
			_tick_lurking(delta)
		State.CHARGING:
			_tick_charging(delta)
		State.FLEEING:
			_tick_fleeing(delta)

func _tick_dormant(_delta: float) -> void:
	velocity = Vector3.ZERO

func _tick_wandering(delta: float) -> void:
	if nav_agent.is_navigation_finished():
		_pick_wander_point()
	_move_toward_target(move_speed)

func _tick_stalking(delta: float) -> void:
	if player:
		nav_agent.target_position = player.global_position
	_move_toward_target(stalk_speed)
	if player and global_position.distance_to(player.global_position) < touch_radius:
		_enter_state(State.CHARGING)

func _tick_lurking(_delta: float) -> void:
	velocity = velocity.lerp(Vector3.ZERO, 0.2)
	if _state_timer > randf_range(3.0, 8.0):
		_enter_state(State.STALKING)

func _tick_charging(_delta: float) -> void:
	if player:
		nav_agent.target_position = player.global_position
	_move_toward_target(charge_speed)
	if player and global_position.distance_to(player.global_position) < touch_radius:
		_on_touch_player()

func _tick_fleeing(delta: float) -> void:
	_move_toward_target(charge_speed)
	if _state_timer > 4.0:
		_enter_state(State.WANDERING)

func _enter_state(new_state: State) -> void:
	state = new_state
	_state_timer = 0.0
	_on_state_entered(new_state)

func _on_state_entered(new_state: State) -> void:
	match new_state:
		State.WANDERING:
			_pick_wander_point()
		State.LURKING:
			velocity = Vector3.ZERO
		State.FLEEING:
			if player:
				var flee_dir := (global_position - player.global_position).normalized()
				nav_agent.target_position = global_position + flee_dir * 20.0

func _move_toward_target(speed: float) -> void:
	if nav_agent.is_navigation_finished():
		return
	var next := nav_agent.get_next_path_position()
	var dir := (next - global_position).normalized()
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if dir.length() > 0.1:
		var look_target := global_position + Vector3(dir.x, 0, dir.z)
		look_at(look_target, Vector3.UP)

func _pick_wander_point() -> void:
	var offset := Vector3(randf_range(-10, 10), 0, randf_range(-10, 10))
	nav_agent.target_position = global_position + offset

func notify_flashlight_hit() -> void:
	if flees_from_light:
		_enter_state(State.FLEEING)
	SpiritManager.notify_spirit_spotted(self)

func _on_touch_player() -> void:
	EventBus.spirit_touched_player.emit()
	_enter_state(State.LURKING)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player = body
		if state == State.WANDERING or state == State.DORMANT:
			_enter_state(State.STALKING)

func _on_body_exited(body: Node3D) -> void:
	if body == player:
		player = null
		if state == State.STALKING:
			_enter_state(State.LURKING)

func _exit_tree() -> void:
	SpiritManager.unregister_spirit(self)
