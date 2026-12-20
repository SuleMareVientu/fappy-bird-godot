class_name JiggleComponent
extends RefCounted

## Exact port of Jiggle.cs (./extracted/scripts/Assembly-CSharp/Jiggle.cs).
## Applied to Desk, Computer, and Keyboard.

var _target: Node2D
var _beat_curve: UnityCurve
var _excitement_curve: UnityCurve
var _shape_curve: UnityCurve
var _offset: Vector2
var _rotation_deg: float
var _audio_trigger_point: float
var _audio: AudioStreamPlayer
var _prev_norm_stroke: float = 0.0


func _init(
	target: Node2D,
	shape_curve: UnityCurve,
	offset: Vector2,
	rotation_deg: float,
	audio_trigger_point: float = 0.0,
	audio: AudioStreamPlayer = null
) -> void:
	_target = target
	_beat_curve = GameConstants.curve_jiggle_beat_mult()
	_excitement_curve = GameConstants.curve_jiggle_excitement_mult()
	_shape_curve = shape_curve
	_offset = offset
	_rotation_deg = rotation_deg
	_audio_trigger_point = audio_trigger_point
	_audio = audio
	_prev_norm_stroke = 0.0


func update(now: float, fappy: FappyController) -> void:
	if fappy == null or _target == null:
		return
	var norm_stroke: float = fappy.get_normalised_stroke(now)
	var num: float = _beat_curve.evaluate(fappy.last_beat_multiplier)
	var num2: float = _excitement_curve.evaluate(fappy.excitement)
	var num3: float = _shape_curve.evaluate(norm_stroke)
	var num4: float = num * num2 * num3
	_target.position = _offset * num4
	# Source: Jiggle.cs:37 Quaternion.Slerp(identity, Euler(0, 0, rot), num4) -> linear angle in 2D
	_target.rotation_degrees = _rotation_deg * clampf(num4, 0.0, 1.0)
	if _audio != null and _prev_norm_stroke <= _audio_trigger_point and norm_stroke > _audio_trigger_point:
		var vol: float = num * num2 * GameConstants.JIGGLE_AUDIO_VOLUME_SCALE
		_audio.volume_db = linear_to_db(vol) if vol > 0.0 else -80.0
		_audio.play()
	_prev_norm_stroke = norm_stroke
