extends CharacterBody3D

const WALK_SPEED := 3.5
const SPRINT_SPEED := 6.0
const CROUCH_SPEED := 1.8
const JUMP_VELOCITY := 4.5
const MOUSE_SENSITIVITY := 0.002
const CROUCH_HEIGHT := 1.0
const STAND_HEIGHT := 1.8
const BOB_FREQ := 2.2
const BOB_AMP := 0.04
const SPRINT_BOB_FREQ := 3.5
const SPRINT_BOB_AMP := 0.07

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var crouch_shape: CollisionShape3D = $CrouchShape
@onready var stand_shape: CollisionShape3D = $StandShape
@onready var footstep_player: AudioStreamPlayer3D = $FootstepPlayer
@onready var breath_player: AudioStreamPlayer3D = $BreathPlayer
@onready var standing_check: RayCast3D = $StandingCheck

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _crouching := false
var _sprinting := false
var _flashlight_on := true
var _bob_time := 0.0
var _footstep_timer := 0.0
var _head_target_y := 0.0
var _holding_breath := false
var _breath_bar := 1.0
var _shake_intensity := 0.0
var _shake_timer := 0.0
var _shake_duration := 0.01

var _step_playback: AudioStreamGeneratorPlayback
var _step_active := false
var _step_phase: float = 0.0

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	flashlight.visible = _flashlight_on
	EventBus.player_died.connect(_on_died)
	EventBus.camera_shake.connect(_on_shake)
	_setup_footsteps()

func _setup_footsteps() -> void:
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.3
	footstep_player.stream = gen
	footstep_player.volume_db = 2.0
	footstep_player.play()
	_step_playback = footstep_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _process(_delta: float) -> void:
	if not _step_playback:
		return
	var frames := _step_playback.get_frames_available()
	for i in frames:
		var s := 0.0
		if _step_active:
			var t := _step_phase / 22050.0

			# Heel strike — sharp high-frequency click (~3000 Hz), very fast decay
			s  = sin(_step_phase * 0.855) * exp(-t * 160.0) * 1.3
			s += sin(_step_phase * 1.14)  * exp(-t * 220.0) * 0.5
			s += randf_range(-1.0, 1.0)   * exp(-t * 350.0) * 0.25

			# Toe tap — softer, lower pitch (~1800 Hz), 35 ms after heel
			var tp := _step_phase - 22050.0 * 0.035
			if tp > 0.0:
				var tt := tp / 22050.0
				s += sin(tp * 0.512) * exp(-tt * 110.0) * 0.75
				s += sin(tp * 0.342) * exp(-tt * 70.0)  * 0.3

			_step_phase += 1.0
			if _step_phase > 22050.0 * 0.12:
				_step_active = false
				_step_phase = 0.0
		_step_playback.push_frame(Vector2(s, s))

func _on_shake(intensity: float, duration: float) -> void:
	_shake_intensity = intensity
	_shake_duration = maxf(duration, 0.01)
	_shake_timer = duration

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		head.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))

	if event.is_action_pressed("flashlight"):
		_toggle_flashlight()

	if event.is_action_pressed("interact"):
		_try_interact()

	if event.is_action_pressed("pause"):
		GameState.set_state(
			GameState.State.PAUSED if GameState.current_state == GameState.State.PLAYING
			else GameState.State.PLAYING
		)

func _physics_process(delta: float) -> void:
	_handle_gravity(delta)
	_handle_movement(delta)
	_handle_crouch(delta)
	_handle_breath(delta)
	_handle_head_bob(delta)
	_handle_footsteps(delta)
	move_and_slide()

func _handle_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

func _handle_movement(delta: float) -> void:
	var dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var wish := (transform.basis * Vector3(dir.x, 0, dir.y)).normalized()

	_sprinting = Input.is_action_pressed("sprint") and not _crouching and dir != Vector2.ZERO
	SpiritManager.set_sprinting(_sprinting)

	var speed := SPRINT_SPEED if _sprinting else (CROUCH_SPEED if _crouching else WALK_SPEED)

	if wish != Vector3.ZERO:
		velocity.x = wish.x * speed
		velocity.z = wish.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

func _handle_crouch(delta: float) -> void:
	var want_crouch := Input.is_action_pressed("crouch")
	if want_crouch and not _crouching:
		_crouching = true
		crouch_shape.disabled = false
		stand_shape.disabled = true
	elif not want_crouch and _crouching:
		if not standing_check.is_colliding():
			_crouching = false
			crouch_shape.disabled = true
			stand_shape.disabled = false

	var target_h := CROUCH_HEIGHT if _crouching else STAND_HEIGHT
	head.position.y = lerpf(head.position.y, target_h, 10.0 * delta)

func _handle_breath(delta: float) -> void:
	_holding_breath = Input.is_action_pressed("hold_breath") and _breath_bar > 0.0
	SanityManager.set_holding_breath(_holding_breath)

	if _holding_breath:
		_breath_bar = maxf(0.0, _breath_bar - delta / 8.0)
		if not breath_player.playing:
			breath_player.play()
	else:
		_breath_bar = minf(1.0, _breath_bar + delta / 5.0)
		if breath_player.playing and _breath_bar > 0.1:
			breath_player.stop()

func _handle_head_bob(delta: float) -> void:
	var moving := velocity.length() > 0.5 and is_on_floor()
	if moving:
		var freq := SPRINT_BOB_FREQ if _sprinting else BOB_FREQ
		var amp := SPRINT_BOB_AMP if _sprinting else BOB_AMP
		_bob_time += delta * freq
		camera.position.y = sin(_bob_time) * amp
		camera.position.x = sin(_bob_time * 0.5) * amp * 0.5
	else:
		_bob_time = 0.0
		camera.position = camera.position.lerp(Vector3.ZERO, 10.0 * delta)

	if _shake_timer > 0.0:
		_shake_timer -= delta
		var t: float = _shake_timer / _shake_duration
		var s: float = _shake_intensity * t
		camera.position.x += randf_range(-s, s)
		camera.position.y += randf_range(-s, s)

func _handle_footsteps(delta: float) -> void:
	if not is_on_floor() or velocity.length() < 0.5:
		_footstep_timer = 0.0
		return
	var interval := 0.35 if _sprinting else (0.65 if _crouching else 0.5)
	_footstep_timer += delta
	if _footstep_timer >= interval:
		_footstep_timer = 0.0
		_step_active = true
		_step_phase = 0.0

func _toggle_flashlight() -> void:
	_flashlight_on = not _flashlight_on
	flashlight.visible = _flashlight_on
	SpiritManager.set_flashlight_active(_flashlight_on)

func _try_interact() -> void:
	if interact_ray.is_colliding():
		var target := interact_ray.get_collider()
		if target.has_method("interact"):
			target.interact(self)
			EventBus.player_interacted.emit(target)

func _on_died() -> void:
	set_physics_process(false)
	set_process_unhandled_input(false)
	GameState.set_state(GameState.State.DEAD)
