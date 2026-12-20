class_name SpeedHintController
extends RefCounted

## Exact port of SpeedHint.cs (./extracted/scripts/Assembly-CSharp/SpeedHint.cs).

enum Bias {
	SLOW,
	ON_TIME,
	FAST,
}

var _sprite: Sprite2D
var _sprite_lib: SpriteLibrary
var _slow_gradient: UnityCurve.UnityGradient
var _fast_gradient: UnityCurve.UnityGradient

var _last_stroke_count: int = 0
var _error_count: int = 0
var _current_gradient: UnityCurve.UnityGradient = null
var _state_start_time: float = 0.0
var _current_bias: Bias = Bias.ON_TIME
var _state: Bias = Bias.ON_TIME


func _init(sprite: Sprite2D, sprite_lib: SpriteLibrary) -> void:
	_sprite = sprite
	_sprite_lib = sprite_lib
	_slow_gradient = GameConstants.gradient_speed_hint_slow()
	_fast_gradient = GameConstants.gradient_speed_hint_fast()
	on_enable(0.0)


func on_enable(now: float) -> void:
	_last_stroke_count = 0
	_error_count = 0
	_current_bias = Bias.ON_TIME
	_change_state(Bias.ON_TIME, now)


func update(now: float, fappy: FappyController, mum: MumController, high_score: int) -> void:
	if fappy == null or _sprite == null:
		return

	var mum_peeking: bool = mum.peeking if mum != null else false
	if (not fappy.running) or fappy.score != 0 or mum_peeking or high_score >= GameConstants.SPEED_HINT_HIGHSCORE_CUTOFF:
		_current_bias = Bias.ON_TIME
		_error_count = 0
	elif fappy.stroke_count != _last_stroke_count:
		_last_stroke_count = fappy.stroke_count
		var raw_err: float = fappy.last_raw_error
		if raw_err > GameConstants.SPEED_HINT_SLOW_ERROR_THRESHOLD:
			if _current_bias == Bias.SLOW:
				_error_count += 1
			else:
				_current_bias = Bias.SLOW
				_error_count = 1
		elif raw_err < GameConstants.SPEED_HINT_FAST_ERROR_THRESHOLD:
			if _current_bias == Bias.FAST:
				_error_count += 1
			else:
				_current_bias = Bias.FAST
				_error_count = 1
		elif _current_bias != Bias.ON_TIME:
			_current_bias = Bias.ON_TIME
			_error_count = 0

	var target_state: Bias = Bias.ON_TIME
	if _current_bias == Bias.SLOW:
		if _error_count > GameConstants.SPEED_HINT_SLOW_ERROR_COUNT_THRESHOLD:
			target_state = Bias.SLOW
	elif _current_bias == Bias.FAST and _error_count > GameConstants.SPEED_HINT_FAST_ERROR_COUNT_THRESHOLD:
		target_state = Bias.FAST

	if _state != target_state:
		_change_state(target_state, now)

	if _current_gradient != null:
		var period: float = fappy.stroke_duration * 2.0
		if period > 0.0:
			if now >= _state_start_time + period:
				_state_start_time = now
			var t: float = (now - _state_start_time) / period
			_sprite.modulate = _current_gradient.evaluate(t)


func _change_state(new_state: Bias, now: float) -> void:
	_state = new_state
	match _state:
		Bias.SLOW:
			_sprite.visible = true
			_sprite_lib.apply_filename(_sprite, "Slower.png")
			_current_gradient = _slow_gradient
		Bias.ON_TIME:
			_sprite.visible = false
			_current_gradient = null
		Bias.FAST:
			_sprite.visible = true
			_sprite_lib.apply_filename(_sprite, "Faster.png")
			_current_gradient = _fast_gradient
	_state_start_time = now
