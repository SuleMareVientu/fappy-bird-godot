class_name ScoreDisplay
extends Node2D

## Exact port of Score.cs (./extracted/scripts/Assembly-CSharp/Score.cs).
## Supports Center alignment (InGame Large2_0..9) and Right alignment (GameOver Tiny_0..9).

enum TextAlignment {
	CENTER = 0,
	RIGHT = 1,
}

var alignment: TextAlignment = TextAlignment.CENTER
var digit_prefix: String = "Large2_" # "Large2_" or "Tiny_"
var space_width: int = GameConstants.SCORE_SPACE_WIDTH

var _sprite_lib: SpriteLibrary
var _numerals: Array[Sprite2D] = []
var _score: int = 0
var _displayed_score: int = -2147483648 # Source: Score.cs:34 (-2147483648L)


func setup(sprite_lib: SpriteLibrary, p_alignment: TextAlignment, p_digit_prefix: String, p_z_index: int) -> void:
	_sprite_lib = sprite_lib
	alignment = p_alignment
	digit_prefix = p_digit_prefix
	space_width = GameConstants.SCORE_SPACE_WIDTH

	for child in get_children():
		child.queue_free()
	_numerals.clear()

	for i in range(GameConstants.SCORE_NUMERAL_SLOTS):
		var sp := Sprite2D.new()
		sp.name = "Numeral_%d" % i
		sp.centered = true
		sp.z_as_relative = false
		sp.z_index = p_z_index
		sp.visible = false
		add_child(sp)
		_numerals.append(sp)

	_displayed_score = -2147483648
	update_score()


func set_score(score: int) -> void:
	_score = score
	update_score()


func update_score() -> void:
	if _sprite_lib == null or _numerals.is_empty():
		return
	if _score == _displayed_score:
		return

	for i in range(_numerals.size()):
		_numerals[i].visible = false

	_displayed_score = _score
	var clamped: int = GameConstants.SCORE_MAX if _displayed_score >= GameConstants.SCORE_MAX else _displayed_score
	var text: String = str(clamped)
	var total_width: float = 0.0
	var length: int = mini(text.length(), _numerals.size())
	var digit_widths: Array[float] = []

	for j in range(length):
		var ch_code: int = text.unicode_at(j) - 48
		if ch_code >= 0 and ch_code <= 9:
			var sp: Sprite2D = _numerals[j]
			var fname: String = "%s%d.png" % [digit_prefix, ch_code]
			sp.visible = true
			_sprite_lib.apply_filename(sp, fname)
			sp.position = Vector2(total_width, 0.0)
			var w: float = float(sp.texture.get_width()) if sp.texture != null else 0.0
			digit_widths.append(w)
			total_width += w
		else:
			var fallback_tex: Texture2D = _sprite_lib.get_texture("%s0.png" % digit_prefix)
			var fw: float = float(fallback_tex.get_width()) if fallback_tex != null else 0.0
			digit_widths.append(fw)
			total_width += fw

		if j < length - 1:
			total_width += float(space_width)

	var num4: float = 0.0
	var num5: float = 0.0
	match alignment:
		TextAlignment.CENTER:
			# Source: Score.cs:81-83
			num4 = -total_width * 0.5
			num5 = 0.0
		TextAlignment.RIGHT:
			# Source: Score.cs:86-88
			num4 = -total_width
			num5 = 0.5

	for k in range(length):
		var shift_x: float = num4 + digit_widths[k] * num5
		_numerals[k].position.x += shift_x
