class_name TissueBoxController
extends RefCounted

## Exact port of TissueBox.cs (./extracted/scripts/Assembly-CSharp/TissueBox.cs).

var _sprite: Sprite2D
var _sprite_lib: SpriteLibrary


func _init(sprite: Sprite2D, sprite_lib: SpriteLibrary) -> void:
	_sprite = sprite
	_sprite_lib = sprite_lib
	set_score(0)


func set_score(score: int) -> void:
	if _sprite == null or _sprite_lib == null:
		return
	if score == 0:
		_sprite_lib.apply_filename(_sprite, "TissueClosed.png")
	elif score >= GameConstants.TISSUE_EMPTY_THRESHOLD:
		_sprite_lib.apply_filename(_sprite, "TissueEmpty.png")
	else:
		_sprite_lib.apply_filename(_sprite, "TissueOpen.png")
