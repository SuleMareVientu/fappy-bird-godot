class_name SweatController
extends RefCounted

## Exact port of Sweat.cs (./extracted/scripts/Assembly-CSharp/Sweat.cs).

var _sprite: Sprite2D
var _sprite_lib: SpriteLibrary
var _excitement: float = 0.0


func _init(sprite: Sprite2D, sprite_lib: SpriteLibrary) -> void:
	_sprite = sprite
	_sprite_lib = sprite_lib
	_excitement = 0.0
	if _sprite != null:
		_sprite.visible = false


func update(dt: float, fappy_excitement: float) -> void:
	if fappy_excitement < GameConstants.UNITY_FLOAT_EPSILON:
		_excitement = 0.0
	elif fappy_excitement < _excitement:
		_excitement = maxf(_excitement - GameConstants.SWEAT_SCALE_SPEED * dt, fappy_excitement)
	elif fappy_excitement > _excitement:
		_excitement = minf(_excitement + GameConstants.SWEAT_SCALE_SPEED * dt, fappy_excitement)

	if _sprite == null:
		return

	if _excitement > GameConstants.UNITY_FLOAT_EPSILON:
		var prev_limit: float = 0.0
		var chosen: Dictionary = {}
		for st in GameConstants.SWEAT_STATES:
			chosen = st
			if float(st["upper_limit"]) >= _excitement:
				break
			prev_limit = float(st["upper_limit"])

		if not chosen.is_empty():
			_sprite.visible = true
			_sprite_lib.apply_logical(_sprite, str(chosen["sprite_key"]))
			var denom: float = float(chosen["upper_limit"]) - prev_limit
			var t: float = (_excitement - prev_limit) / denom if denom > 0.0 else 1.0
			var sc: float = lerpf(1.0, float(chosen["upper_limit_scale"]), t)
			_sprite.scale = Vector2(sc, sc)
		else:
			_sprite.visible = false
	else:
		_sprite.visible = false
