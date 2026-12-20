class_name SpriteLibrary
extends RefCounted

## Manages DaySet / NightSet sprite mapping, exact Godot Sprite2D.offset per texture,
## and the three Unity sprite animation drivers:
## - ShiftyAnimationDriver (AnimatedSpriteTimeline.cs, Scene.unity &552)
## - ClickyHandAnimationDriver (AnimatedSpriteTimeline.cs, Scene.unity &483)
## - AnimDriverFlicker (AnimatedSpriteFlicker.cs, Scene.unity &548)

const SPRITE_DIR: String = "res://assets/sprites/"

# Exact Godot Sprite2D.offset (centered = true) converted from Unity Sprite.m_Offset:
# Godot offset = (-m_Offset.x, +m_Offset.y). Default is Vector2.ZERO.
# Source: ./extracted/unity_project/ExportedProject/Assets/Sprite/*.asset (PORTING_SPEC.md Section 2.3)
const NONZERO_OFFSETS: Dictionary = {
	"Computer.png": Vector2(0.0, -16.0),
	"Computer_0.png": Vector2(0.0, -16.0),
	# Extended leftward by +80 px for wide aspect ratios (keeps original [-58.5, -25.5] locked)
	"Cord.png": Vector2(-40.0, 0.0),
	"Cord_0.png": Vector2(-40.0, 0.0),
	# Extended downward by +100 px for tall phone ratios (keeps original top edge at Y=+34 locked)
	"Desk.png": Vector2(0.0, 50.0),
	"Desk Blue Blue.png": Vector2(0.0, 50.0),
	"Desk Off.png": Vector2(0.0, 50.0),
	"Desk Pink.png": Vector2(0.0, 50.0),
	"Keyboard.png": Vector2(0.0, -4.0),
	"Keyboard Blue.png": Vector2(0.0, -4.0),
	"Keyboard Off.png": Vector2(0.0, -4.0),
	"Keyboard Pink.png": Vector2(0.0, -4.0),
	"Large2_0.png": Vector2(6.0, 0.0),
	"Large2_1.png": Vector2(4.0, 0.0),
	"Large2_2.png": Vector2(6.0, 0.0),
	"Large2_3.png": Vector2(6.0, 0.0),
	"Large2_4.png": Vector2(6.0, 0.0),
	"Large2_5.png": Vector2(6.0, 0.0),
	"Large2_6.png": Vector2(6.0, 0.0),
	"Large2_7.png": Vector2(6.0, 0.0),
	"Large2_8.png": Vector2(6.0, 0.0),
	"Large2_9.png": Vector2(6.0, 0.0),
	"Left Arm.png": Vector2(8.0, -11.0),
	"Left Arm Blue.png": Vector2(8.0, -11.0),
	"Left Arm Off.png": Vector2(8.0, -11.0),
	"Left Arm Pink.png": Vector2(8.0, -11.0),
	"Mum_0.png": Vector2(0.0, -19.0),
	"Right Arm.png": Vector2(2.5, 3.8500004),
	"Right Arm Blue.png": Vector2(2.5, 3.8500004),
	"Right Arm Off.png": Vector2(2.5, 3.8500004),
	"Right Arm Pink.png": Vector2(2.5, 3.8500004),
	"Sweat01.png": Vector2(0.0, 2.0),
	"Sweat01 Blue.png": Vector2(0.0, 2.0),
	"Sweat01 Off.png": Vector2(0.0, 2.0),
	"Sweat01 Pink.png": Vector2(0.0, 2.0),
	"Sweat02.png": Vector2(0.0, 3.0),
	"Sweat02 Blue.png": Vector2(0.0, 3.0),
	"Sweat02 Off.png": Vector2(0.0, 3.0),
	"Sweat02 Pink.png": Vector2(0.0, 3.0),
	"Sweat03.png": Vector2(0.0, 4.5),
	"Sweat03 Blue.png": Vector2(0.0, 4.5),
	"Sweat03 Off.png": Vector2(0.0, 4.5),
	"Sweat03 Pink.png": Vector2(0.0, 4.5),
	"Sweat04.png": Vector2(0.0, 5.5),
	"Sweat04 Blue.png": Vector2(0.0, 5.5),
	"Sweat04 Off.png": Vector2(0.0, 5.5),
	"Sweat04 Pink.png": Vector2(0.0, 5.5),
	"Sweat05.png": Vector2(0.0, 7.0),
	"Sweat05 Blue.png": Vector2(0.0, 7.0),
	"Sweat05 Off.png": Vector2(0.0, 7.0),
	"Sweat05 Pink.png": Vector2(0.0, 7.0),
	# Extended upward by +80 px for tall phone ratios (keeps original bottom edge at Y=+15 locked)
	"Wall.png": Vector2(0.0, -40.0),
	"Wall_0.png": Vector2(0.0, -40.0),
}

# Source: Scene.unity DaySet (&545) & NightSet (&531) (PORTING_SPEC.md Section 4.8)
const DAY_STATIC: Dictionary = {
	"BackgroundSprite": "Background.png",
	"WallSprite": "Wall_0.png",
	"CouchSprite": "Couch_0.png",
	"ComputerSprite": "Computer_0.png",
	"CordSprite": "Cord_0.png",
	"UndiesSprite": "Undies_0.png",
	"DeskSprite": "Desk.png",
	"KeyBoardSprite": "Keyboard.png",
	"FappyNormalSprite": "Fappy.png",
	"FappyShiftySprite": "FappyShiftyEyes.png",
	"FappySuccessSprite": "FappySuccess.png",
	"FappyBustedSprite": "FappyBusted.png",
	"LeftArmSprite": "Left Arm.png",
	"RightArmSprite": "Right Arm.png",
	"Sweat01Sprite": "Sweat01.png",
	"Sweat02Sprite": "Sweat02.png",
	"Sweat03Sprite": "Sweat03.png",
	"Sweat04Sprite": "Sweat04.png",
	"Sweat05Sprite": "Sweat05.png",
}

const NIGHT_STATIC: Dictionary = {
	"BackgroundSprite": "Background_0.png",
	"WallSprite": "Wall.png",
	"CouchSprite": "Couch.png",
	"ComputerSprite": "Computer.png",
	"CordSprite": "Cord.png",
	"UndiesSprite": "Undies.png",
	"FappyBustedSprite": "FappyBusted.png",
}

# Order: [0=Off, 1=Blue, 2=Pink] matching Scene.unity AnimatedSpriteSource arrays
const NIGHT_FLICKER: Dictionary = {
	"DeskSprite": ["Desk Off.png", "Desk Blue Blue.png", "Desk Pink.png"],
	"KeyBoardSprite": ["Keyboard Off.png", "Keyboard Blue.png", "Keyboard Pink.png"],
	"FappyNormalSprite": ["Fappy Off.png", "Fappy Blue.png", "Fappy Pink.png"],
	"FappyShiftySprite": ["FappyShiftyEyes Off.png", "FappyShiftyEyes Blue.png", "FappyShiftyEyes Pink.png"],
	"FappySuccessSprite": ["FappySuccess Off.png", "FappySuccess Blue.png", "FappySuccess Pink.png"],
	"LeftArmSprite": ["Left Arm Off.png", "Left Arm Blue.png", "Left Arm Pink.png"],
	"RightArmSprite": ["Right Arm Off.png", "Right Arm Blue.png", "Right Arm Pink.png"],
	"Sweat01Sprite": ["Sweat01 Off.png", "Sweat01 Blue.png", "Sweat01 Pink.png"],
	"Sweat02Sprite": ["Sweat02 Off.png", "Sweat02 Blue.png", "Sweat02 Pink.png"],
	"Sweat03Sprite": ["Sweat03 Off.png", "Sweat03 Blue.png", "Sweat03 Pink.png"],
	"Sweat04Sprite": ["Sweat04 Off.png", "Sweat04 Blue.png", "Sweat04 Pink.png"],
	"Sweat05Sprite": ["Sweat05 Off.png", "Sweat05 Blue.png", "Sweat05 Pink.png"],
}

const DAY_CLICKY_HAND: Array[String] = ["Hand.png", "HandClick_0.png"]
const NIGHT_CLICKY_HAND: Array[String] = ["Hand_0.png", "HandClick.png"]

var is_night_set: bool = false

var _tex_cache: Dictionary = {}

# AnimatedSpriteTimeline state for ShiftyAnimationDriver (&552)
var _shifty_curve: UnityCurve
var _shifty_period: float = 4.0
var _shifty_loop_start: float = 0.0
var shifty_index: int = 0

# AnimatedSpriteTimeline state for ClickyHandAnimationDriver (&483)
var _hand_curve: UnityCurve
var _hand_period: float = 0.8
var _hand_loop_start: float = 0.0
var hand_index: int = 0

# AnimatedSpriteFlicker state for AnimDriverFlicker (&548)
var _flicker_min_curve: UnityCurve
var _flicker_max_curve: UnityCurve
var flicker_index: int = 1
var _flicker_frame_start: float = 0.0
var _flicker_norm_dur: float = 0.0


func _init() -> void:
	_shifty_curve = GameConstants.curve_shifty_timeline()
	_shifty_period = _shifty_curve.get_end_time()
	_hand_curve = GameConstants.curve_clicky_hand_timeline()
	_hand_period = _hand_curve.get_end_time()
	_flicker_min_curve = GameConstants.curve_flicker_min()
	_flicker_max_curve = GameConstants.curve_flicker_max()
	flicker_index = randi_range(0, GameConstants.FLICKER_NUM_FRAMES - 1)
	_flicker_norm_dur = randf()


func reset_drivers(now: float) -> void:
	_shifty_loop_start = now
	_hand_loop_start = now
	_flicker_frame_start = now
	shifty_index = roundi(_shifty_curve.evaluate(0.0) * 1.0)
	hand_index = roundi(_hand_curve.evaluate(0.0) * 1.0)


func update_drivers(now: float, fappy_running: bool, fappy_excitement: float) -> void:
	# ShiftyAnimationDriver (AnimatedSpriteTimeline.cs:25-40)
	var st: float = now - _shifty_loop_start
	if st >= _shifty_period:
		_shifty_loop_start = now
		st = 0.0
	shifty_index = roundi(_shifty_curve.evaluate(st) * 1.0)

	# ClickyHandAnimationDriver (AnimatedSpriteTimeline.cs:25-40)
	var ht: float = now - _hand_loop_start
	if ht >= _hand_period:
		_hand_loop_start = now
		ht = 0.0
	hand_index = roundi(_hand_curve.evaluate(ht) * 1.0)

	# AnimDriverFlicker (AnimatedSpriteFlicker.cs:31-56)
	if fappy_running:
		var min_d: float = _flicker_min_curve.evaluate(fappy_excitement)
		var max_d: float = _flicker_max_curve.evaluate(fappy_excitement)
		var dur: float = lerpf(min_d, max_d, _flicker_norm_dur)
		if now >= _flicker_frame_start + dur:
			var r: int = randi_range(0, GameConstants.FLICKER_NUM_FRAMES - 2)
			if r < flicker_index:
				flicker_index = r
			else:
				flicker_index = r + 1
			_flicker_frame_start = now
			_flicker_norm_dur = randf()
	else:
		flicker_index = GameConstants.FLICKER_IDLE_FRAME


func get_texture(filename: String) -> Texture2D:
	if _tex_cache.has(filename):
		return _tex_cache[filename]
	var tex: Texture2D = load(SPRITE_DIR + filename) as Texture2D
	_tex_cache[filename] = tex
	return tex


func get_offset(filename: String) -> Vector2:
	return NONZERO_OFFSETS.get(filename, Vector2.ZERO)


func resolve_filename(logical_key: String) -> String:
	if logical_key == "FappyShiftyAnimatedSprite":
		var sub_key: String = "FappyNormalSprite" if shifty_index == 0 else "FappyShiftySprite"
		return resolve_filename(sub_key)
	if logical_key == "ClickyHandAnimatedSprite":
		var idx: int = clampi(hand_index, 0, 1)
		return NIGHT_CLICKY_HAND[idx] if is_night_set else DAY_CLICKY_HAND[idx]
	if is_night_set:
		if NIGHT_FLICKER.has(logical_key):
			var arr: Array = NIGHT_FLICKER[logical_key]
			return arr[clampi(flicker_index, 0, arr.size() - 1)]
		if NIGHT_STATIC.has(logical_key):
			return NIGHT_STATIC[logical_key]
	return DAY_STATIC.get(logical_key, "")


func apply_logical(sprite: Sprite2D, logical_key: String) -> void:
	var fname: String = resolve_filename(logical_key)
	if fname.is_empty():
		return
	apply_filename(sprite, fname)


func apply_filename(sprite: Sprite2D, filename: String) -> void:
	var tex: Texture2D = get_texture(filename)
	if sprite.texture != tex:
		sprite.texture = tex
	var off: Vector2 = get_offset(filename)
	if sprite.offset != off:
		sprite.offset = off
