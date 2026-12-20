class_name UnityCurve
extends RefCounted

## Exact mathematical re-implementation of Unity 4.3.4f1 AnimationCurve & Gradient evaluation.
## Supports ClampForever (m_PreInfinity = 2, m_PostInfinity = 2), cubic Hermite segments,
## and stepped/constant segments when outSlope or inSlope is +/-INF.
## Source: Scene.unity AnimationCurve / Gradient serialized structs (PORTING_SPEC.md Section 2.5).

class Keyframe:
	var time: float
	var value: float
	var in_slope: float
	var out_slope: float

	func _init(p_time: float, p_value: float, p_in_slope: float = 0.0, p_out_slope: float = 0.0) -> void:
		time = p_time
		value = p_value
		in_slope = p_in_slope
		out_slope = p_out_slope


var keys: Array[Keyframe] = []


func _init(key_tuples: Array = []) -> void:
	for k in key_tuples:
		keys.append(Keyframe.new(float(k[0]), float(k[1]), float(k[2]), float(k[3])))


func get_end_time() -> float:
	if keys.is_empty():
		return 0.0
	return keys[keys.size() - 1].time


func evaluate(t: float) -> float:
	var n: int = keys.size()
	if n == 0:
		return 0.0
	if n == 1 or t <= keys[0].time:
		return keys[0].value
	if t >= keys[n - 1].time:
		return keys[n - 1].value

	for i in range(n - 1):
		var k0: Keyframe = keys[i]
		var k1: Keyframe = keys[i + 1]
		if t >= k0.time and t <= k1.time:
			if t == k1.time:
				return k1.value
			# Unity 4.x stepped/constant tangent behavior when either tangent is infinite
			if is_inf(k0.out_slope) or is_inf(k1.in_slope):
				return k0.value
			var dt: float = k1.time - k0.time
			if dt <= 0.0:
				return k0.value
			var u: float = (t - k0.time) / dt
			var u2: float = u * u
			var u3: float = u2 * u
			var h00: float = 2.0 * u3 - 3.0 * u2 + 1.0
			var h10: float = u3 - 2.0 * u2 + u
			var h01: float = -2.0 * u3 + 3.0 * u2
			var h11: float = u3 - u2
			var m0: float = k0.out_slope * dt
			var m1: float = k1.in_slope * dt
			return h00 * k0.value + h10 * m0 + h01 * k1.value + h11 * m1

	return keys[n - 1].value


class UnityGradient:
	extends RefCounted

	## Each color_key: [t: float, color: Color]; each alpha_key: [t: float, alpha: float]
	var color_keys: Array = []
	var alpha_keys: Array = []

	func _init(p_color_keys: Array, p_alpha_keys: Array) -> void:
		color_keys = p_color_keys
		alpha_keys = p_alpha_keys

	func evaluate(t: float) -> Color:
		var tc: float = clampf(t, 0.0, 1.0)
		var rgb: Color = _eval_rgb(tc)
		var a: float = _eval_alpha(tc)
		return Color(rgb.r, rgb.g, rgb.b, a)

	func _eval_rgb(t: float) -> Color:
		var n: int = color_keys.size()
		if n == 0:
			return Color.WHITE
		if n == 1 or t <= float(color_keys[0][0]):
			return color_keys[0][1]
		if t >= float(color_keys[n - 1][0]):
			return color_keys[n - 1][1]
		for i in range(n - 1):
			var t0: float = float(color_keys[i][0])
			var t1: float = float(color_keys[i + 1][0])
			if t >= t0 and t <= t1:
				var frac: float = 0.0 if t1 == t0 else (t - t0) / (t1 - t0)
				var c0: Color = color_keys[i][1]
				var c1: Color = color_keys[i + 1][1]
				return c0.lerp(c1, frac)
		return color_keys[n - 1][1]

	func _eval_alpha(t: float) -> float:
		var n: int = alpha_keys.size()
		if n == 0:
			return 1.0
		if n == 1 or t <= float(alpha_keys[0][0]):
			return float(alpha_keys[0][1])
		if t >= float(alpha_keys[n - 1][0]):
			return float(alpha_keys[n - 1][1])
		for i in range(n - 1):
			var t0: float = float(alpha_keys[i][0])
			var t1: float = float(alpha_keys[i + 1][0])
			if t >= t0 and t <= t1:
				var frac: float = 0.0 if t1 == t0 else (t - t0) / (t1 - t0)
				return lerpf(float(alpha_keys[i][1]), float(alpha_keys[i + 1][1]), frac)
		return float(alpha_keys[n - 1][1])
