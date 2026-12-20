class_name MumController
extends RefCounted

## Exact port of Mum.cs (./extracted/scripts/Assembly-CSharp/Mum.cs).
## Controls Mum's Wait -> Peek -> Stare -> Reset cycle and Angry state.

enum State {
	OFF,
	WAIT,
	PEEK,
	STARE,
	RESET,
	ANGRY,
}

var _mum_sprite: Sprite2D
var _angry_sprite: Sprite2D
var _angry_audio: AudioStreamPlayer

var _peek_curve: UnityCurve
var _reset_curve: UnityCurve
var _level0_balance: Dictionary
var _normal_balance: Dictionary
var _current_balance: Dictionary

var _peek_count: int = 0
var _state: State = State.OFF
var _state_start_time: float = 0.0
var _state_duration: float = 1.0
var _normalised_wait_time: float = 0.0
var _can_see: bool = false

var can_see: bool:
	get:
		return _can_see

var peeking: bool:
	get:
		return _state == State.PEEK or _state == State.STARE or _state == State.RESET

var state: State:
	get:
		return _state


func _init(mum_sprite: Sprite2D, angry_sprite: Sprite2D, angry_audio: AudioStreamPlayer) -> void:
	_mum_sprite = mum_sprite
	_angry_sprite = angry_sprite
	_angry_audio = angry_audio
	_peek_curve = GameConstants.curve_mum_peek()
	_reset_curve = GameConstants.curve_mum_reset()
	_level0_balance = GameConstants.create_mum_balance(true)
	_normal_balance = GameConstants.create_mum_balance(false)
	_current_balance = _normal_balance
	start_off()


func hear_stroke() -> void:
	# Source: Mum.cs:54-56 (empty stub in original C#)
	pass


func start_off() -> void:
	_state = State.OFF
	_can_see = false
	_reset_position()
	if _angry_audio != null:
		_angry_audio.stop()


func start_running(now: float, fappy_score: int, rng_value: float = -1.0) -> void:
	_current_balance = _level0_balance if fappy_score == 0 else _normal_balance
	_peek_count = 0
	_start_wait(now, rng_value)


func _start_wait(now: float, rng_value: float = -1.0) -> void:
	_state = State.WAIT
	_state_start_time = now
	_normalised_wait_time = randf() if rng_value < 0.0 else rng_value
	_can_see = false
	_reset_position()


func _reset_position() -> void:
	if _mum_sprite != null:
		_mum_sprite.position = Vector2.ZERO
		_mum_sprite.rotation_degrees = 0.0
		_mum_sprite.visible = true
	if _angry_sprite != null:
		_angry_sprite.visible = false


func update(now: float, fappy_excitement: float) -> void:
	var elapsed: float = now - _state_start_time
	var norm_t: float = 0.0
	if _state_duration > 0.0:
		norm_t = clampf(elapsed / _state_duration, 0.0, 1.0)
	else:
		norm_t = 1.0 if elapsed >= 0.0 else 0.0

	match _state:
		State.OFF, State.ANGRY:
			pass
		State.WAIT:
			_update_wait(now, elapsed, fappy_excitement)
		State.PEEK:
			_update_peek(now, elapsed, norm_t, fappy_excitement)
		State.STARE:
			if elapsed >= _state_duration:
				_start_reset(now, fappy_excitement)
		State.RESET:
			_update_reset(now, elapsed, norm_t)


func _update_wait(now: float, elapsed: float, fappy_excitement: float) -> void:
	var min_w: float = (_current_balance["min_wait"] as UnityCurve).evaluate(fappy_excitement)
	var max_w: float = (_current_balance["max_wait"] as UnityCurve).evaluate(fappy_excitement)
	_state_duration = lerpf(min_w, max_w, _normalised_wait_time)
	var max_peeks: int = int(_current_balance["max_peek_count"])
	if (max_peeks < 0 or _peek_count < max_peeks) and elapsed >= _state_duration:
		_start_peek(now, fappy_excitement)


func _start_peek(now: float, fappy_excitement: float) -> void:
	_state = State.PEEK
	_state_start_time = now
	_state_duration = (_current_balance["peek_duration"] as UnityCurve).evaluate(fappy_excitement)
	_peek_count += 1


func _update_peek(now: float, elapsed: float, norm_t: float, fappy_excitement: float) -> void:
	var v: float = _peek_curve.evaluate(norm_t)
	if _mum_sprite != null:
		_mum_sprite.position = GameConstants.MUM_PEEK_OFFSET * v
		_mum_sprite.rotation_degrees = v * GameConstants.MUM_ROTATION_ANGLE_DEG
	_can_see = norm_t >= float(_current_balance["peek_threshold"])
	if elapsed >= _state_duration:
		_start_stare(now, fappy_excitement)


func _start_stare(now: float, fappy_excitement: float) -> void:
	_state = State.STARE
	_state_start_time = now
	_state_duration = (_current_balance["stare_duration"] as UnityCurve).evaluate(fappy_excitement)


func _start_reset(now: float, fappy_excitement: float) -> void:
	_state = State.RESET
	_state_start_time = now
	_state_duration = (_current_balance["reset_duration"] as UnityCurve).evaluate(fappy_excitement)


func _update_reset(now: float, elapsed: float, norm_t: float) -> void:
	var v: float = _reset_curve.evaluate(norm_t)
	if _mum_sprite != null:
		_mum_sprite.position = GameConstants.MUM_PEEK_OFFSET * v
		_mum_sprite.rotation_degrees = v * GameConstants.MUM_ROTATION_ANGLE_DEG
	_can_see = norm_t < float(_current_balance["reset_threshold"])
	if elapsed >= _state_duration:
		_start_wait(now)


func set_angry() -> void:
	_state = State.ANGRY
	if _angry_sprite != null:
		_angry_sprite.visible = true
	if _mum_sprite != null:
		_mum_sprite.visible = false
	if _angry_audio != null:
		_angry_audio.play()
