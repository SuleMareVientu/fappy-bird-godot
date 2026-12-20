class_name FappyController
extends RefCounted

## Exact port of Fappy.cs (./extracted/scripts/Assembly-CSharp/Fappy.cs).
## Pure deterministic state machine and stroke/excitement/decay curves.

enum State {
	IDLE,
	WAIT,
	RUNNING,
	SUCCESS,
	BUSTED,
	RESET,
}

signal ui_state_requested(ui_state: UIController.State)

var _body_sprite: Sprite2D
var _right_arm_sprite: Sprite2D
var _mum: MumController
var _score_display: ScoreDisplay
var _sprite_lib: SpriteLibrary
var _save_mgr: SaveManager
var _squeak_audio: AudioStreamPlayer
var _success_audio: AudioStreamPlayer

var _level0_balance: Dictionary
var _normal_balance: Dictionary
var _current_balance: Dictionary

var _stroke_translation_curve: UnityCurve
var _stroke_rotation_curve: UnityCurve
var _success_sink_curve: UnityCurve
var _squeak_volume_curve: UnityCurve
var _squeak_pitch_curve: UnityCurve

var body_logical_sprite: String = "FappyShiftyAnimatedSprite"

var _ignore_error: bool = false
var _stroke_count: int = 0
var _stroke_start: float = -INF
var _stroke_duration: float = 0.0
var _excitement: float = 0.0
var _score: int = 0
var _last_raw_error: float = 0.0
var _last_beat_multiplier: float = 0.0
var _state: State = State.IDLE
var _state_start_time: float = 0.0

var stroke_count: int:
	get:
		return _stroke_count

var stroke_duration: float:
	get:
		return _stroke_duration

var last_beat_multiplier: float:
	get:
		return _last_beat_multiplier

var last_raw_error: float:
	get:
		return _last_raw_error

var score: int:
	get:
		return _score

var running: bool:
	get:
		return _state == State.RUNNING

var excitement: float:
	get:
		return _excitement

var state: State:
	get:
		return _state


func _init(
	body_sprite: Sprite2D,
	right_arm_sprite: Sprite2D,
	mum: MumController,
	score_display: ScoreDisplay,
	sprite_lib: SpriteLibrary,
	save_mgr: SaveManager,
	squeak_audio: AudioStreamPlayer,
	success_audio: AudioStreamPlayer
) -> void:
	_body_sprite = body_sprite
	_right_arm_sprite = right_arm_sprite
	_mum = mum
	_score_display = score_display
	_sprite_lib = sprite_lib
	_save_mgr = save_mgr
	_squeak_audio = squeak_audio
	_success_audio = success_audio

	_level0_balance = GameConstants.create_fappy_balance(true)
	_normal_balance = GameConstants.create_fappy_balance(false)
	_current_balance = _normal_balance

	_stroke_translation_curve = GameConstants.curve_fappy_stroke_translation()
	_stroke_rotation_curve = GameConstants.curve_fappy_stroke_rotation()
	_success_sink_curve = GameConstants.curve_fappy_success_sink()
	_squeak_volume_curve = GameConstants.curve_squeak_volume()
	_squeak_pitch_curve = GameConstants.curve_squeak_pitch()

	_stroke_start = -INF
	_stroke_count = 0
	start_idle()


func get_normalised_stroke(now: float) -> float:
	if _state == State.RUNNING and _stroke_duration > 0.0:
		var elapsed: float = now - _stroke_start
		return clampf(elapsed / _stroke_duration, 0.0, 1.0)
	return 0.0


func set_score(new_score: int) -> void:
	_score = new_score
	if _score_display != null:
		_score_display.set_score(_score)


func start_idle() -> void:
	_excitement = 0.0
	_state = State.IDLE
	set_score(0)
	body_logical_sprite = "FappyShiftyAnimatedSprite"
	if _mum != null:
		_mum.start_off()


func start_wait_first_round(now: float) -> void:
	_select_random_graphic_set()
	start_wait(now)


func start_wait(now: float) -> void:
	_excitement = 0.0
	_state = State.WAIT
	_state_start_time = now
	body_logical_sprite = "FappyShiftyAnimatedSprite"
	if _mum != null:
		_mum.start_off()


func update(now: float, dt: float, touched_this_frame: bool) -> void:
	match _state:
		State.IDLE:
			pass
		State.WAIT:
			if touched_this_frame:
				_start_running(now)
				stroke(now)
		State.RUNNING:
			_update_running(now, dt, touched_this_frame)
		State.SUCCESS:
			_update_success(now)
		State.BUSTED:
			_update_busted(now)
		State.RESET:
			pass


func _start_running(now: float) -> void:
	_current_balance = _level0_balance if _score == 0 else _normal_balance
	ui_state_requested.emit(UIController.State.IN_GAME)
	body_logical_sprite = "FappyNormalSprite"
	_state = State.RUNNING
	_stroke_start = -INF
	_stroke_count = 0
	_ignore_error = true
	if _mum != null:
		_mum.start_running(now, _score)


func _update_running(now: float, dt: float, touched_this_frame: bool) -> void:
	if touched_this_frame:
		stroke(now)
	elif _mum != null and _mum.can_see:
		_ignore_error = true

	if _state != State.RUNNING or not (_stroke_start >= 0.0):
		return

	var elapsed: float = now - _stroke_start
	var norm_t: float = clampf(elapsed / _stroke_duration, 0.0, 1.0) if _stroke_duration > 0.0 else 0.0

	if _right_arm_sprite != null:
		var mag: float = (_current_balance["stroke_magnitude"] as UnityCurve).evaluate(_excitement)
		# Source: Fappy.cs:212-213 (negate rotation for Godot Y-down)
		_right_arm_sprite.rotation_degrees = -(_stroke_rotation_curve.evaluate(norm_t) * mag)
		_right_arm_sprite.position = GameConstants.FAPPY_STROKE_OFFSET * (_stroke_translation_curve.evaluate(norm_t) * mag)

	if elapsed > _stroke_duration:
		var ex_decay: float = (_current_balance["excitement_decay_mult"] as UnityCurve).evaluate(_excitement)
		var time_decay: float = (_current_balance["time_decay_mult"] as UnityCurve).evaluate(elapsed - _stroke_duration)
		var decay: float = float(_current_balance["decay_rate"]) * ex_decay * time_decay * dt
		_excitement = maxf(0.0, _excitement - decay)


func stroke(now: float) -> void:
	if _mum != null and _mum.can_see:
		_start_busted(now)
		return

	_stroke_count += 1
	if _ignore_error:
		_last_raw_error = 0.0
		_ignore_error = false
	else:
		var elapsed: float = now - _stroke_start
		_last_raw_error = _stroke_duration - elapsed

	var err_mult: float = (_current_balance["error_excitement_mult"] as UnityCurve).evaluate(_excitement)
	var stroke_error: float = _last_raw_error * err_mult
	_last_beat_multiplier = (_current_balance["score_beat_mult"] as UnityCurve).evaluate(stroke_error)
	var score_ex_mult: float = (_current_balance["score_excitement_mult"] as UnityCurve).evaluate(_excitement)
	var delta_ex: float = float(_current_balance["base_stroke_score"]) * _last_beat_multiplier * score_ex_mult
	_excitement += delta_ex

	if _excitement >= 1.0:
		_start_success(now)
		return

	_stroke_start = now
	_stroke_duration = (_current_balance["stroke_period"] as UnityCurve).evaluate(_excitement)

	if _squeak_audio != null:
		var vol: float = _squeak_volume_curve.evaluate(_excitement)
		_squeak_audio.volume_db = linear_to_db(vol) if vol > 0.0 else -80.0
		_squeak_audio.pitch_scale = _squeak_pitch_curve.evaluate(_excitement)
		_squeak_audio.play()

	if _mum != null:
		_mum.hear_stroke()


func _start_success(now: float) -> void:
	if _mum != null:
		_mum.start_off()
	_state = State.SUCCESS
	body_logical_sprite = "FappySuccessSprite"
	_excitement = 0.0
	set_score(_score + 1)
	if _save_mgr != null:
		_save_mgr.set_high_score(_score)
	_state_start_time = now
	if _success_audio != null:
		_success_audio.play()
	_reset_wing()


func _update_success(now: float) -> void:
	var norm_t: float = clampf((now - _state_start_time) / GameConstants.FAPPY_SUCCESS_DURATION, 0.0, 1.0)
	if _body_sprite != null:
		# Source: Fappy.cs:297 (negate Unity local Y for Godot Y-down)
		_body_sprite.position = Vector2(0.0, -_success_sink_curve.evaluate(norm_t))
	if now - _state_start_time >= GameConstants.FAPPY_SUCCESS_DURATION:
		if _body_sprite != null:
			_body_sprite.position = Vector2.ZERO
		start_wait(now)


func _start_busted(now: float) -> void:
	_state = State.BUSTED
	_state_start_time = now
	body_logical_sprite = "FappyBustedSprite"
	_excitement = 0.0
	if _mum != null:
		_mum.set_angry()
	_reset_wing()
	if _save_mgr != null:
		_save_mgr.set_high_score(_score)
	_select_default_graphic_set()
	ui_state_requested.emit(UIController.State.BUSTED)


func _update_busted(now: float) -> void:
	if now - _state_start_time >= GameConstants.FAPPY_BUSTED_DURATION:
		_start_reset()


func _start_reset() -> void:
	_state = State.RESET
	ui_state_requested.emit(UIController.State.GAME_OVER)


func _reset_wing() -> void:
	if _right_arm_sprite != null:
		_right_arm_sprite.rotation_degrees = 0.0
		_right_arm_sprite.position = Vector2.ZERO


func _select_default_graphic_set() -> void:
	if _sprite_lib != null:
		_sprite_lib.is_night_set = false


func _select_random_graphic_set() -> void:
	if _sprite_lib == null:
		return
	# Source: Fappy.cs:342-375 (DaySet = 0.75, NightSet = 0.25)
	var total: float = GameConstants.FAPPY_DAY_SET_PROBABILITY + GameConstants.FAPPY_NIGHT_SET_PROBABILITY
	var roll: float = randf() * total
	_sprite_lib.is_night_set = roll > GameConstants.FAPPY_DAY_SET_PROBABILITY
