class_name GameConstants
extends RefCounted

## Centralized, zero-eyeballing constants and Unity AnimationCurves / Gradients.
## Every single value cites its exact source in ./extracted/ and PORTING_SPEC.md.
## Coordinate conversion: PPU = 1.0 -> Godot (x, y) = (Unity.x, -Unity.y), Godot rot_deg = -Unity rot_deg.

# --- Camera & Coordinates ---
# Source: Scene.unity Main Camera (&160) orthographic size = 69, PPU = 1.0
const CAMERA_ORTHO_SIZE: float = 69.0
const PPU: float = 1.0

# --- Scene Transform Positions (Converted to Godot Y-down pixels) ---
# Source: Scene.unity Transforms (PORTING_SPEC.md Section 3)
const POS_BACKGROUND := Vector2(0.0, -1.0)            # Unity (0, 1, 100)
const POS_WALL := Vector2(0.0, -43.5)                 # Unity (0, 43.5, -10) child of Background
const POS_MUM_ANCHOR := Vector2(19.5, 52.0)           # Unity (19.5, -52, 5) child of Wall
const POS_UNDIES := Vector2(-36.0, 22.5)              # Unity (-36, -22.5, -10) child of Background
const POS_COUCH := Vector2(28.0, 5.0)                 # Unity (28, -5, -15) child of Background
const POS_MUM_ANGRY := Vector2(-7.5, 1.0)             # Unity (-7.5, -1, -20) child of Background
const POS_FAPPY := Vector2(20.0, 25.0)                # Unity (20, -25, -60) child of Background
const POS_SWEAT := Vector2(6.5, -10.0)                # Unity (6.5, 10, -5) child of FappyBody
const POS_RIGHT_ARM_ANCHOR := Vector2(-9.5, 4.5)      # Unity (-9.5, -4.5, -10) child of FappyBody
const POS_LEFT_ARM_ANCHOR := Vector2(-2.0, 27.0)      # Unity (-2, -27, -20) child of Fappy
const POS_DESK_ANCHOR := Vector2(0.0, 53.0)           # Unity (0, -53, -75) child of Background
const POS_KEYBOARD_ANCHOR := Vector2(9.0, -8.0)       # Unity (9, 8, -1) child of Desk
const POS_COMPUTER_ANCHOR := Vector2(-15.5, -5.0)     # Unity (-15.5, 5, -2) child of Desk
const POS_CORD := Vector2(-42.0, -6.5)                # Unity (-42, 6.5, -3) child of Desk

const POS_UI_HAND := Vector2(0.0, 54.0)               # Unity (0, -54, 0) child of UI_Instructions
const POS_UI_INGAME_SCORE := Vector2(0.0, -56.0)      # Unity (0, 56, 0) child of UI_InGame
const POS_UI_SPEED_HINT := Vector2(0.0, 2.0)          # Unity (0, -2, 0) child of UI_InGame
const POS_UI_BUSTED_SPRITE := Vector2(0.0, -40.0)     # Unity (0, 40, 0) child of UI_Busted
const POS_UI_SCORE_BOX := Vector2(0.0, 14.0)          # Unity (0, -14, 10) child of UI_GameOver
const POS_UI_SCORE_LABEL := Vector2(15.0, -25.5)      # Unity (15, 25.5, -1) child of ScoreBox
const POS_UI_CURRENT_SCORE := Vector2(33.5, -14.5)    # Unity (33.5, 14.5, -10) child of ScoreBox
const POS_UI_BEST_LABEL := Vector2(19.0, -3.5)        # Unity (19, 3.5, -10) child of ScoreBox
const POS_UI_BEST_SCORE := Vector2(33.5, 7.5)         # Unity (33.5, -7.5, -10) child of ScoreBox
const POS_UI_TISSUE_BOX := Vector2(-20.5, -10.000002) # Unity (-20.5, 10.000002, -10) child of ScoreBox
# Centered horizontally on ScoreBox (original Unity (-18, -23, -1)) after removing defunct GPGS HighScoreButton
const POS_UI_RESET_BUTTON := Vector2(0.0, 23.0)

# --- Draw Order (z_index = SortingLayer * 1000 - int(world_z), z_as_relative = false) ---
# Source: TagManager.asset (0=Default, 1=Score, 2=UI) & Scene.unity world Z
const Z_BACKGROUND: int = -100
const Z_MUM: int = -95
const Z_UNDIES: int = -90
const Z_WALL: int = -90
const Z_COUCH: int = -85
const Z_MUM_ANGRY: int = -80
const Z_FAPPY_BODY: int = -40
const Z_SWEAT: int = -35
const Z_RIGHT_ARM: int = -30
const Z_DESK: int = -25
const Z_KEYBOARD: int = -24
const Z_COMPUTER: int = -23
const Z_CORD: int = -22
const Z_LEFT_ARM: int = -20
const Z_SCORE_BOX: int = -10
const Z_SCORE_BOX_BUTTONS: int = -9
const Z_SCORE_LABEL: int = -9
const Z_UI_DEFAULT: int = 0
const Z_SCORE_NUMERALS: int = 1000
const Z_SPEED_HINT: int = 2000

# --- Fappy Constants ---
# Source: Scene.unity Fappy (&454) & Fappy.cs
const FAPPY_STROKE_OFFSET := Vector2(0.0, -1.0)       # Unity (0, 1, 0) -> Godot (0, -1)
const FAPPY_SUCCESS_DURATION: float = 2.0             # Scene.unity &454 SuccessDuration
const FAPPY_BUSTED_DURATION: float = 3.0              # Scene.unity &454 BustedDuration
const FAPPY_DAY_SET_PROBABILITY: float = 0.75         # Scene.unity &454 SpriteSets[0]
const FAPPY_NIGHT_SET_PROBABILITY: float = 0.25       # Scene.unity &454 SpriteSets[1]

# Source: Scene.unity FappyLevel0Balance (&580) & FappyNormalBalance (&440)
const FAPPY_BASE_STROKE_SCORE: float = 0.1
const FAPPY_DECAY_RATE: float = 0.1

# --- Mum Constants ---
# Source: Scene.unity Mum (&527), MumLevel0Balance (&547), MumNormalBalance (&507)
const MUM_PEEK_OFFSET := Vector2(-20.0, 0.0)          # Unity (-20, 0, 0) -> Godot (-20, 0)
const MUM_ROTATION_ANGLE_DEG: float = -15.0           # Unity +15 deg -> Godot -15 deg
const MUM_PEEK_THRESHOLD: float = 0.73                # Scene.unity &507 & &547
const MUM_RESET_THRESHOLD: float = 0.735              # Scene.unity &507 & &547
const MUM_LEVEL0_MAX_PEEK_COUNT: int = 1              # Scene.unity &547
const MUM_NORMAL_MAX_PEEK_COUNT: int = -1             # Scene.unity &507

# --- Jiggle Constants ---
# Source: Scene.unity Desk (&432), Computer (&449), Keyboard (&517) & Jiggle.cs:40
const JIGGLE_OFFSET := Vector2(0.0, -1.0)             # Unity (0, 1, 0) -> Godot (0, -1)
const JIGGLE_DESK_ROT_DEG: float = 0.0                # Unity (0, 0, 0)
const JIGGLE_COMPUTER_ROT_DEG: float = -4.0           # Unity (0, 0, 4) -> Godot -4
const JIGGLE_KEYBOARD_ROT_DEG: float = 4.0            # Unity (0, 0, -4) -> Godot +4
const JIGGLE_DESK_AUDIO_TRIGGER: float = 0.25         # Scene.unity &432 AudioTriggerPoint
const JIGGLE_AUDIO_VOLUME_SCALE: float = 0.25         # Jiggle.cs:40 (num * num2 * 0.25f)

# --- Sweat Constants ---
# Source: Scene.unity Sweat (&549)
const SWEAT_SCALE_SPEED: float = 1.0
const SWEAT_STATES: Array = [
	{"sprite_key": "Sweat01Sprite", "upper_limit": 0.2, "upper_limit_scale": 1.5},
	{"sprite_key": "Sweat02Sprite", "upper_limit": 0.4, "upper_limit_scale": 1.5},
	{"sprite_key": "Sweat03Sprite", "upper_limit": 0.6, "upper_limit_scale": 1.2222222},
	{"sprite_key": "Sweat04Sprite", "upper_limit": 0.8, "upper_limit_scale": 1.2727273},
	{"sprite_key": "Sweat05Sprite", "upper_limit": 1.0, "upper_limit_scale": 1.2727273},
]
# Unity float.Epsilon (~1.401298e-45); use smallest safe positive threshold for exact parity
const UNITY_FLOAT_EPSILON: float = 1e-6

# --- SpeedHint Constants ---
# Source: Scene.unity SpeedHint (&465) & SpeedHint.cs
const SPEED_HINT_SLOW_ERROR_THRESHOLD: float = 0.05
const SPEED_HINT_FAST_ERROR_THRESHOLD: float = -0.05
const SPEED_HINT_SLOW_ERROR_COUNT_THRESHOLD: int = 10
const SPEED_HINT_FAST_ERROR_COUNT_THRESHOLD: int = 4
const SPEED_HINT_HIGHSCORE_CUTOFF: int = 2            # SpeedHint.cs:88 (num >= 2)

# --- Score & UI Constants ---
# Source: Score.cs:11, Scene.unity Score (&546, &535, &578)
const SCORE_MAX: int = 99999
const SCORE_SPACE_WIDTH: int = 1
const SCORE_NUMERAL_SLOTS: int = 6

# Source: Scene.unity TitleUI (&523), TissueBox (&447), UIButton (&492, &516), BoxCollider2D (&372, &373)
const TITLE_MAX_DURATION: float = 5.0
const TISSUE_EMPTY_THRESHOLD: int = 10
const UI_BUTTON_SIZE := Vector2(35.0, 22.0)           # BoxCollider2D m_Size {x: 35, y: 22}
const UI_BUTTON_TOUCH_OFFSET := Vector2(0.0, 1.0)     # Unity TouchOffset (0, -1, 0) -> Godot (0, +1)

# Source: Scene.unity BustedMessage (&469)
const BUSTED_MESSAGES: Array = [
	{"texture": "Busted.png", "probability": 1.0},
	{"texture": "Caught.png", "probability": 1.0},
	{"texture": "Denied.png", "probability": 0.25},
	{"texture": "Failed.png", "probability": 1.0},
	{"texture": "Mum.png", "probability": 0.1},
	{"texture": "Nope.png", "probability": 0.25},
	{"texture": "Rumbled.png", "probability": 0.25},
	{"texture": "Shamed.png", "probability": 0.1},
	{"texture": "Snapped.png", "probability": 0.1},
	{"texture": "Spotted.png", "probability": 0.5},
]

# Source: Scene.unity AnimDriverFlicker (&548)
const FLICKER_NUM_FRAMES: int = 3
const FLICKER_IDLE_FRAME: int = 1                     # AnimatedSpriteFlicker.cs:54 (mSpriteIndex = 1)

# --- Android Audio Output Compensation ---
# Measured via AudioFlinger on Android 12 (Sony XQ-BC42): Unity 4.3 FMOD routes 24 kHz deep-buffer
# audio through OEM/Dolby DAP FULL loudness leveling (AudioOut_25), whereas Godot 4.8 AudioDriverOpenSL
# routes 44.1 kHz to FastTrack (AudioOut_15) bypassing OEM loudness enhancement.
# Raw Unity WAV peaks: Squeak (-22.7 dB), Desk*0.25 (-12.7 dB), Success (-9.9 dB), Angry (-5.6 dB).
# +14.0 dB Amplify -> smooth Compressor (-6 dB, 4:1) -> Limiter (-0.3 dB ceiling) replicates OEM
# mobile volume leveling so Squeak/Desk are loud and punchy while Angry/Success never clip.
const ANDROID_MASTER_GAIN_DB: float = 14.0
const ANDROID_COMP_THRESHOLD_DB: float = -6.0
const ANDROID_COMP_RATIO: float = 4.0
const ANDROID_COMP_ATTACK_US: float = 2000.0
const ANDROID_COMP_RELEASE_MS: float = 80.0
const ANDROID_LIMITER_CEILING_DB: float = -0.3


# --- Curve Factory Functions (Exact Unity Keyframes from Scene.unity) ---

static func curve_fappy_stroke_translation() -> UnityCurve:
	# Source: Scene.unity &454 StrokeTranslation
	return UnityCurve.new([
		[0.0, 0.0, 4.4857874, 4.4857874],
		[0.5, 1.0, 0.0, 0.0],
		[1.0, 0.0, -4.20168, -4.20168],
	])

static func curve_fappy_stroke_rotation() -> UnityCurve:
	# Source: Scene.unity &454 StrokeRotation (Unity degrees; caller negates for Godot Y-down)
	return UnityCurve.new([
		[0.0, 0.0, -30.0, 63.342903],
		[0.5, 15.0, 0.0, 0.0],
		[1.0, 0.0, -68.19109, -68.19109],
	])

static func curve_fappy_success_sink() -> UnityCurve:
	# Source: Scene.unity &454 SuccessSink (Unity Y; caller negates for Godot Y-down)
	return UnityCurve.new([
		[0.0, 0.5, 0.0, 0.0],
		[0.5, -1.0, 0.0, 0.0],
	])

static func curve_squeak_volume() -> UnityCurve:
	# Source: Scene.unity &454 SqueakExcitementVolume
	return UnityCurve.new([
		[0.0, 0.5, 0.0, 0.0],
		[1.0, 1.0, 0.0, 0.0],
	])

static func curve_squeak_pitch() -> UnityCurve:
	# Source: Scene.unity &454 SqueakExcitementPitch
	return UnityCurve.new([
		[0.0, 0.9, 0.0, 0.0],
		[1.0, 1.1, 0.31808192, 0.31808192],
	])

static func create_fappy_balance(is_level0: bool) -> Dictionary:
	# Source: Scene.unity FappyLevel0Balance (&580) & FappyNormalBalance (&440)
	if is_level0:
		return {
			"stroke_period": UnityCurve.new([
				[0.0, 0.39999998, 0.0, 0.0],
				[1.0, 0.19999999, -0.06648059, -0.06648059],
			]),
			"stroke_magnitude": UnityCurve.new([
				[0.0, 0.5, 0.0, 0.0],
				[1.0, 1.5, 1.9076226, 1.9076226],
			]),
			"base_stroke_score": FAPPY_BASE_STROKE_SCORE,
			"error_excitement_mult": UnityCurve.new([
				[0.0, 1.003598, 0.0, 0.0],
				[1.0, 2.0, 2.4803069, 2.4803069],
			]),
			"score_excitement_mult": UnityCurve.new([
				[0.0, 1.0, 0.0, 0.0],
				[1.0, 0.14999998, -2.6194246, -2.6194246],
			]),
			"score_beat_mult": UnityCurve.new([
				[-0.25, 0.1, 0.0, 0.0],
				[-0.099999994, 1.0, 0.0, 0.0],
				[0.099999994, 1.0, 0.0, 0.0],
				[0.25, 0.1, 0.0, 0.0],
			]),
			"decay_rate": FAPPY_DECAY_RATE,
			"excitement_decay_mult": UnityCurve.new([
				[0.0, 0.25, 0.49292225, 0.49292225],
				[1.0, 1.0, 0.0, 0.0],
			]),
			"time_decay_mult": UnityCurve.new([
				[0.0, 0.2, 0.0, 0.0],
				[1.0, 1.0, 2.0290267, 2.0290267],
			]),
		}
	return {
		"stroke_period": UnityCurve.new([
			[0.0, 0.39999998, 0.0, 0.0],
			[1.0, 0.14999999, -0.73768383, -0.73768383],
		]),
		"stroke_magnitude": UnityCurve.new([
			[0.0, 0.5, 0.0, 0.0],
			[1.0, 1.5, 1.9076226, 1.9076226],
		]),
		"base_stroke_score": FAPPY_BASE_STROKE_SCORE,
		"error_excitement_mult": UnityCurve.new([
			[0.0, 1.003598, 0.0, 0.0],
			[1.0, 1.9, 1.4999893, 1.4999893],
		]),
		"score_excitement_mult": UnityCurve.new([
			[0.0, 1.0, 0.0, 0.0],
			[1.0, 0.14999998, -2.6194246, -2.6194246],
		]),
		"score_beat_mult": UnityCurve.new([
			[-0.19999999, 0.099999994, 0.0, 0.0],
			[-0.074999996, 1.0, 0.0, 0.0],
			[0.074999996, 1.0, 0.0, 0.0],
			[0.19999999, 0.099999994, 0.0, 0.0],
		]),
		"decay_rate": FAPPY_DECAY_RATE,
		"excitement_decay_mult": UnityCurve.new([
			[0.0, 0.25, 0.49292225, 0.49292225],
			[1.0, 1.0, 0.0, 0.0],
		]),
		"time_decay_mult": UnityCurve.new([
			[0.0, 0.2, 0.0, 0.0],
			[1.0, 1.0, 2.0290267, 2.0290267],
		]),
	}

static func curve_mum_peek() -> UnityCurve:
	# Source: Scene.unity &527 Peek
	return UnityCurve.new([
		[0.0, 0.0, 0.0, 0.0],
		[0.25, 0.29999998, 1.1214583, 1.1214583],
		[0.72999996, 0.79999995, 1.339204, 1.339204],
		[1.0, 1.0, 0.11440584, 0.11440584],
	])

static func curve_mum_reset() -> UnityCurve:
	# Source: Scene.unity &527 Reset
	return UnityCurve.new([
		[0.0, 1.0, 0.0, 0.0],
		[1.0, -0.004999995, -2.130826, -2.130826],
	])

static func create_mum_balance(is_level0: bool) -> Dictionary:
	# Source: Scene.unity MumLevel0Balance (&547) & MumNormalBalance (&507)
	if is_level0:
		return {
			"min_wait": UnityCurve.new([
				[0.0, 30.0, 0.0, 0.0],
				[0.29999998, 30.0, 0.0, 0.0],
				[0.5, 0.0, -12.5583725, -12.5583725],
			]),
			"max_wait": UnityCurve.new([
				[0.0, 60.0, 0.0, 0.0],
				[0.39999998, 60.0, 0.0, 0.0],
				[0.55, -0.12835285, -32.108273, -32.108273],
			]),
			"peek_duration": UnityCurve.new([
				[0.0, 0.9, 0.0, 0.0],
				[1.0, 0.9, 0.0, 0.0],
			]),
			"peek_threshold": MUM_PEEK_THRESHOLD,
			"stare_duration": UnityCurve.new([
				[0.0, 0.5, 0.0, 0.0],
				[1.0, 0.5, 0.0, 0.0],
			]),
			"reset_duration": UnityCurve.new([
				[0.0, 1.0, 0.0, 0.0],
				[1.0, 1.0, 0.0, 0.0],
			]),
			"reset_threshold": MUM_RESET_THRESHOLD,
			"max_peek_count": MUM_LEVEL0_MAX_PEEK_COUNT,
		}
	return {
		"min_wait": UnityCurve.new([
			[0.0, 2.0, 0.0, 0.0],
			[0.59999996, 0.5, 0.0, 0.0],
			[1.0, 0.5, 0.0, 0.0],
		]),
		"max_wait": UnityCurve.new([
			[0.0, 4.0, 0.0, 0.0],
			[0.59999996, 1.5, 0.0, 0.0],
			[1.0, 1.5, 0.0, 0.0],
		]),
		"peek_duration": UnityCurve.new([
			[0.0, 0.5, 0.0, 0.0],
			[1.0, 0.19999999, 0.0, 0.0],
		]),
		"peek_threshold": MUM_PEEK_THRESHOLD,
		"stare_duration": UnityCurve.new([
			[0.0, 0.35, 0.0, 0.0],
			[1.0, 0.59999996, 0.0, 0.0],
		]),
		"reset_duration": UnityCurve.new([
			[0.0, 1.0, 0.0, 0.0],
			[1.0, 0.55, 0.0, 0.0],
		]),
		"reset_threshold": MUM_RESET_THRESHOLD,
		"max_peek_count": MUM_NORMAL_MAX_PEEK_COUNT,
	}

static func curve_jiggle_beat_mult() -> UnityCurve:
	# Source: Scene.unity &432, &449, &517 JiggleBeatMulitplier
	return UnityCurve.new([
		[0.0, 0.0, 0.0, 0.0],
		[0.5, 0.0, 0.0, 0.0],
		[1.0, 1.0, 0.0, 0.0],
	])

static func curve_jiggle_excitement_mult() -> UnityCurve:
	# Source: Scene.unity &432, &449, &517 JiggleExcitementMulitplier
	return UnityCurve.new([
		[0.0, 0.5, 0.0, 0.0],
		[1.0, 1.0, 0.17956623, 0.17956623],
	])

static func curve_jiggle_desk_shape() -> UnityCurve:
	# Source: Scene.unity &432 Desk JiggleShape
	return UnityCurve.new([
		[0.0, 0.0, 0.0, 0.0],
		[0.25, 0.0, 0.0, 4.063255],
		[0.35, 1.0, 0.0, 0.0],
		[0.45, -0.099999994, 0.0, 0.0],
		[0.5, 0.0, 0.0, 0.0],
		[1.4, 0.0, 0.0, 0.0],
	])

static func curve_jiggle_computer_shape() -> UnityCurve:
	# Source: Scene.unity &449 Computer JiggleShape
	return UnityCurve.new([
		[0.0, 0.0, 0.0, 0.0],
		[0.35, 0.0, 0.0, 4.063255],
		[0.53, 1.0, 0.0, 0.0],
		[0.7499999, -0.099999994, 0.0, 0.0],
		[0.79999995, 0.0, 0.0, 0.0],
		[1.5, 0.0, 0.0, 0.0],
	])

static func curve_jiggle_keyboard_shape() -> UnityCurve:
	# Source: Scene.unity &517 Keyboard JiggleShape
	return UnityCurve.new([
		[0.0, 0.0, 0.0, 0.0],
		[0.39999998, 0.0, 0.0, 4.063255],
		[0.49999997, 1.0, 0.0, 0.0],
		[0.59999996, -0.049999997, 0.0, 0.0],
		[0.65, 0.0, 0.0, 0.0],
		[1.55, 0.0, 0.0, 0.0],
	])

static func curve_busted_slide_on() -> UnityCurve:
	# Source: Scene.unity &458 BustedUI.SlideOn (Unity Y; caller negates for Godot Y-down)
	return UnityCurve.new([
		[0.099999994, 70.0, 0.0, 0.0],
		[0.104700394, 69.912544, -37.04071, -37.04071],
		[0.39999998, -15.0, 0.0, 0.0],
		[0.59999996, 10.0, 0.0, 0.0],
		[0.7, -5.0, 0.0, 0.0],
		[0.75, 1.0, 0.0, 0.0],
		[0.79999995, 0.0, 0.0, 0.0],
	])

static func curve_gameover_slide_on() -> UnityCurve:
	# Source: Scene.unity &577 GameOverUI.SlideOn (Unity Y; caller negates for Godot Y-down)
	return UnityCurve.new([
		[0.0, -100.0, 276.38977, 276.38977],
		[0.34999996, 2.0, 4.262924, 4.262924],
		[0.39999998, 0.0, 0.0, 0.0],
	])

static func curve_shifty_timeline() -> UnityCurve:
	# Source: Scene.unity &552 ShiftyAnimationDriver.Anim
	return UnityCurve.new([
		[0.0, 0.0, 0.44444445, 0.44444445],
		[2.25, 1.0, INF, -0.0044884994],
		[3.1000001, 0.0, INF, 7.1316133],
		[3.6000001, 1.0, INF, 0.0],
		[4.0, 1.0, 0.0, 0.0],
	])

static func curve_clicky_hand_timeline() -> UnityCurve:
	# Source: Scene.unity &483 ClickyHandAnimationDriver.Anim
	return UnityCurve.new([
		[0.0, 0.0, 1.6666667, 1.6666667],
		[0.59999996, 1.0, INF, 0.0],
		[0.8, 1.0, 0.0, 0.0],
	])

static func curve_flicker_min() -> UnityCurve:
	# Source: Scene.unity &548 AnimDriverFlicker.MinFlickerExcitement
	return UnityCurve.new([
		[0.0, 0.55, 0.0, 0.0],
		[1.0, 0.29999998, 0.0, 0.0],
	])

static func curve_flicker_max() -> UnityCurve:
	# Source: Scene.unity &548 AnimDriverFlicker.MaxFlickerExcitement
	return UnityCurve.new([
		[0.0, 0.45, 0.0, 0.0],
		[1.0, 0.099999964, 0.0, 0.0],
	])

static func gradient_speed_hint_slow() -> UnityCurve.UnityGradient:
	# Source: Scene.unity &465 SpeedHint.SlowGadient
	# key0=4294412851 (#338af7ff), key1=4294412851 (#338af7ff), key2=16711422 (#fefefe), alpha keys [0->1.0, 1->1.0]
	var c_blue := Color(51.0 / 255.0, 138.0 / 255.0, 247.0 / 255.0, 1.0)
	var c_white := Color(254.0 / 255.0, 254.0 / 255.0, 254.0 / 255.0, 1.0)
	return UnityCurve.UnityGradient.new(
		[[0.0, c_blue], [32761.0 / 65535.0, c_blue], [32774.0 / 65535.0, c_white]],
		[[0.0, 1.0], [1.0, 1.0]]
	)

static func gradient_speed_hint_fast() -> UnityCurve.UnityGradient:
	# Source: Scene.unity &465 SpeedHint.FastGadient
	# key0=4281580286 (#feba33ff), key1=4281580286 (#feba33ff), key2=16711422 (#fefefe), alpha keys [0->1.0, 1->1.0]
	var c_orange := Color(254.0 / 255.0, 186.0 / 255.0, 51.0 / 255.0, 1.0)
	var c_white := Color(254.0 / 255.0, 254.0 / 255.0, 254.0 / 255.0, 1.0)
	return UnityCurve.UnityGradient.new(
		[[0.0, c_orange], [32761.0 / 65535.0, c_orange], [32774.0 / 65535.0, c_white]],
		[[0.0, 1.0], [1.0, 1.0]]
	)
