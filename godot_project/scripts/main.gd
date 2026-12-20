extends Node2D

## Main scene controller for Fappy Bird (Godot 4.8 port of Unity 4.3.4f1 Assets/Scene.unity).
## Constructs the exact Scene.unity hierarchy and runs deterministic Unity-order frame updates.

var _sprite_lib: SpriteLibrary
var _save_mgr: SaveManager
var _mum: MumController
var _fappy: FappyController
var _sweat: SweatController
var _speed_hint: SpeedHintController
var _tissue_box: TissueBoxController
var _ui: UIController
var _jiggle_desk: JiggleComponent
var _jiggle_computer: JiggleComponent
var _jiggle_keyboard: JiggleComponent

# Dynamic sprite bindings (refreshed at end of _process, matching DynamicSpriteRenderer.LateUpdate)
var _bg_sprite: Sprite2D
var _wall_sprite: Sprite2D
var _undies_sprite: Sprite2D
var _couch_sprite: Sprite2D
var _fappy_body_sprite: Sprite2D
var _right_arm_sprite: Sprite2D
var _left_arm_sprite: Sprite2D
var _desk_sprite: Sprite2D
var _keyboard_sprite: Sprite2D
var _computer_sprite: Sprite2D
var _cord_sprite: Sprite2D
var _hand_sprite: Sprite2D

# Frame clock matching Unity Time.time
var _elapsed_time: float = 0.0

# Pointer / touch input state (matches UIScreen.Touched/Touching & Fappy.Touch without Android double-fire)
var _touched_this_frame: bool = false
var _mouse_down: bool = false
var _mouse_pending_release: bool = false
var _active_touches: Dictionary = {} # touch_index -> Vector2 (viewport pos)
var _pending_touch_releases: Array[int] = []
var _last_pointer_screen_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	randomize()
	_configure_android_audio_bus()
	_sprite_lib = SpriteLibrary.new()
	_save_mgr = SaveManager.new()
	_save_mgr.load_data()
	_build_scene_graph()
	_sprite_lib.reset_drivers(0.0)
	_refresh_dynamic_sprites()


func _configure_android_audio_bus() -> void:
	if OS.get_name() != "Android":
		return
	var master_idx: int = AudioServer.get_bus_index("Master")
	if master_idx < 0 or AudioServer.get_bus_effect_count(master_idx) > 0:
		return
	# Amplify -> Compressor -> Limiter replicates OEM/Dolby mobile loudness leveling without clipping
	var amp := AudioEffectAmplify.new()
	amp.volume_db = GameConstants.ANDROID_MASTER_GAIN_DB
	AudioServer.add_bus_effect(master_idx, amp)
	var comp := AudioEffectCompressor.new()
	comp.threshold = GameConstants.ANDROID_COMP_THRESHOLD_DB
	comp.ratio = GameConstants.ANDROID_COMP_RATIO
	comp.attack_us = GameConstants.ANDROID_COMP_ATTACK_US
	comp.release_ms = GameConstants.ANDROID_COMP_RELEASE_MS
	AudioServer.add_bus_effect(master_idx, comp)
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = GameConstants.ANDROID_LIMITER_CEILING_DB
	AudioServer.add_bus_effect(master_idx, limiter)


func _build_scene_graph() -> void:
	# --- Main Camera (Scene.unity &160: pos=(0,0,-10), orthographic size = 69) ---
	var cam := Camera2D.new()
	cam.name = "MainCamera"
	cam.position = Vector2.ZERO
	cam.enabled = true
	add_child(cam)

	# --- Background Root (Unity (0, 1, 100) -> Godot (0, -1), z=-100) ---
	_bg_sprite = _make_sprite("Background", GameConstants.POS_BACKGROUND, GameConstants.Z_BACKGROUND)
	add_child(_bg_sprite)

	# --- Wall (Unity (0, 43.5, -10) child of Background -> Godot (0, -43.5), z=-90) ---
	_wall_sprite = _make_sprite("Wall", GameConstants.POS_WALL, GameConstants.Z_WALL)
	_bg_sprite.add_child(_wall_sprite)

	# --- MumAnchor & Mum (Unity (19.5, -52, 5) child of Wall -> Godot (19.5, 52), z=-95) ---
	var mum_anchor := Node2D.new()
	mum_anchor.name = "MumAnchor"
	mum_anchor.position = GameConstants.POS_MUM_ANCHOR
	_wall_sprite.add_child(mum_anchor)

	var mum_sprite := _make_sprite("Mum", Vector2.ZERO, GameConstants.Z_MUM)
	_sprite_lib.apply_filename(mum_sprite, "Mum_0.png")
	mum_anchor.add_child(mum_sprite)

	var angry_audio := _make_audio("AngryAudio", "res://assets/audio/Angry.wav")
	mum_sprite.add_child(angry_audio)

	# --- Undies (Unity (-36, -22.5, -10) -> Godot (-36, 22.5), z=-90) ---
	_undies_sprite = _make_sprite("Undies", GameConstants.POS_UNDIES, GameConstants.Z_UNDIES)
	_bg_sprite.add_child(_undies_sprite)

	# --- Couch (Unity (28, -5, -15) -> Godot (28, 5), z=-85) ---
	_couch_sprite = _make_sprite("Couch", GameConstants.POS_COUCH, GameConstants.Z_COUCH)
	_bg_sprite.add_child(_couch_sprite)

	# --- MumAngry (Unity (-7.5, -1, -20) -> Godot (-7.5, 1), z=-80) ---
	var mum_angry_sprite := _make_sprite("MumAngry", GameConstants.POS_MUM_ANGRY, GameConstants.Z_MUM_ANGRY)
	_sprite_lib.apply_filename(mum_angry_sprite, "MumAngry.png")
	mum_angry_sprite.visible = false
	_bg_sprite.add_child(mum_angry_sprite)

	# --- Fappy Root (Unity (20, -25, -60) -> Godot (20, 25)) ---
	var fappy_root := Node2D.new()
	fappy_root.name = "Fappy"
	fappy_root.position = GameConstants.POS_FAPPY
	_bg_sprite.add_child(fappy_root)

	_fappy_body_sprite = _make_sprite("FappyBody", Vector2.ZERO, GameConstants.Z_FAPPY_BODY)
	fappy_root.add_child(_fappy_body_sprite)

	var sweat_sprite := _make_sprite("Sweat", GameConstants.POS_SWEAT, GameConstants.Z_SWEAT)
	sweat_sprite.visible = false
	_fappy_body_sprite.add_child(sweat_sprite)

	var right_arm_anchor := Node2D.new()
	right_arm_anchor.name = "RightArmAnchor"
	right_arm_anchor.position = GameConstants.POS_RIGHT_ARM_ANCHOR
	_fappy_body_sprite.add_child(right_arm_anchor)

	_right_arm_sprite = _make_sprite("RightArm", Vector2.ZERO, GameConstants.Z_RIGHT_ARM)
	right_arm_anchor.add_child(_right_arm_sprite)

	var left_arm_anchor := Node2D.new()
	left_arm_anchor.name = "LeftArmAnchor"
	left_arm_anchor.position = GameConstants.POS_LEFT_ARM_ANCHOR
	fappy_root.add_child(left_arm_anchor)

	_left_arm_sprite = _make_sprite("LeftArm", Vector2.ZERO, GameConstants.Z_LEFT_ARM)
	left_arm_anchor.add_child(_left_arm_sprite)

	var squeak_audio := _make_audio("SqueekAudio", "res://assets/audio/Squeak.wav")
	fappy_root.add_child(squeak_audio)

	var success_audio := _make_audio("SuccessAudio", "res://assets/audio/Success PingSlideDown.wav")
	fappy_root.add_child(success_audio)

	# --- DeskAnchor & Desk Hierarchy (Unity (0, -53, -75) -> Godot (0, 53)) ---
	var desk_anchor := Node2D.new()
	desk_anchor.name = "DeskAnchor"
	desk_anchor.position = GameConstants.POS_DESK_ANCHOR
	_bg_sprite.add_child(desk_anchor)

	_desk_sprite = _make_sprite("Desk", Vector2.ZERO, GameConstants.Z_DESK)
	desk_anchor.add_child(_desk_sprite)

	var desk_audio := _make_audio("DeskJiggleAudio", "res://assets/audio/WoodPlasticRubble7.wav")
	_desk_sprite.add_child(desk_audio)

	var keyboard_anchor := Node2D.new()
	keyboard_anchor.name = "KeyboardAnchor"
	keyboard_anchor.position = GameConstants.POS_KEYBOARD_ANCHOR
	_desk_sprite.add_child(keyboard_anchor)

	_keyboard_sprite = _make_sprite("Keyboard", Vector2.ZERO, GameConstants.Z_KEYBOARD)
	keyboard_anchor.add_child(_keyboard_sprite)

	var computer_anchor := Node2D.new()
	computer_anchor.name = "ComputerAnchor"
	computer_anchor.position = GameConstants.POS_COMPUTER_ANCHOR
	_desk_sprite.add_child(computer_anchor)

	_computer_sprite = _make_sprite("Computer", Vector2.ZERO, GameConstants.Z_COMPUTER)
	computer_anchor.add_child(_computer_sprite)

	_cord_sprite = _make_sprite("Cord", GameConstants.POS_CORD, GameConstants.Z_CORD)
	_desk_sprite.add_child(_cord_sprite)

	# --- UI Root (Unity (0, 0, 0)) ---
	var ui_root := Node2D.new()
	ui_root.name = "UI"
	add_child(ui_root)

	# UI_Title
	var ui_title := Node2D.new()
	ui_title.name = "UI_Title"
	ui_root.add_child(ui_title)

	var title_sprite := _make_sprite("Title", Vector2.ZERO, GameConstants.Z_UI_DEFAULT)
	_sprite_lib.apply_filename(title_sprite, "Title.png")
	ui_title.add_child(title_sprite)

	# UI_Instructions
	var ui_instructions := Node2D.new()
	ui_instructions.name = "UI_Instructions"
	ui_root.add_child(ui_instructions)

	_hand_sprite = _make_sprite("Hand", GameConstants.POS_UI_HAND, GameConstants.Z_UI_DEFAULT)
	ui_instructions.add_child(_hand_sprite)

	# UI_InGame
	var ui_ingame := Node2D.new()
	ui_ingame.name = "UI_InGame"
	ui_root.add_child(ui_ingame)

	var ingame_score := ScoreDisplay.new()
	ingame_score.name = "Score"
	ingame_score.position = GameConstants.POS_UI_INGAME_SCORE
	ui_ingame.add_child(ingame_score)
	ingame_score.setup(_sprite_lib, ScoreDisplay.TextAlignment.CENTER, "Large2_", GameConstants.Z_SCORE_NUMERALS)

	var speed_hint_sprite := _make_sprite("SpeedHint", GameConstants.POS_UI_SPEED_HINT, GameConstants.Z_SPEED_HINT)
	speed_hint_sprite.visible = false
	ui_ingame.add_child(speed_hint_sprite)

	# UI_Busted
	var ui_busted := Node2D.new()
	ui_busted.name = "UI_Busted"
	ui_root.add_child(ui_busted)

	var busted_sprite := _make_sprite("Busted", GameConstants.POS_UI_BUSTED_SPRITE, GameConstants.Z_UI_DEFAULT)
	_sprite_lib.apply_filename(busted_sprite, "Busted.png")
	ui_busted.add_child(busted_sprite)

	# UI_GameOver
	var ui_gameover := Node2D.new()
	ui_gameover.name = "UI_GameOver"
	ui_root.add_child(ui_gameover)

	var score_box := _make_sprite("ScoreBox", GameConstants.POS_UI_SCORE_BOX, GameConstants.Z_SCORE_BOX)
	_sprite_lib.apply_filename(score_box, "ScoreBox.png")
	ui_gameover.add_child(score_box)

	var score_label := _make_sprite("Score", GameConstants.POS_UI_SCORE_LABEL, GameConstants.Z_SCORE_LABEL)
	_sprite_lib.apply_filename(score_label, "Score.png")
	score_box.add_child(score_label)

	var current_score := ScoreDisplay.new()
	current_score.name = "CurrentScore"
	current_score.position = GameConstants.POS_UI_CURRENT_SCORE
	score_box.add_child(current_score)
	current_score.setup(_sprite_lib, ScoreDisplay.TextAlignment.RIGHT, "Tiny_", GameConstants.Z_SCORE_NUMERALS)

	var best_label := _make_sprite("Best", GameConstants.POS_UI_BEST_LABEL, GameConstants.Z_UI_DEFAULT)
	_sprite_lib.apply_filename(best_label, "Best.png")
	score_box.add_child(best_label)

	var best_score := ScoreDisplay.new()
	best_score.name = "BestScore"
	best_score.position = GameConstants.POS_UI_BEST_SCORE
	score_box.add_child(best_score)
	best_score.setup(_sprite_lib, ScoreDisplay.TextAlignment.RIGHT, "Tiny_", GameConstants.Z_SCORE_NUMERALS)

	var tissue_sprite := _make_sprite("TissueBox", GameConstants.POS_UI_TISSUE_BOX, GameConstants.Z_UI_DEFAULT)
	score_box.add_child(tissue_sprite)

	var reset_btn_root := Node2D.new()
	reset_btn_root.name = "ResetButton"
	reset_btn_root.position = GameConstants.POS_UI_RESET_BUTTON
	score_box.add_child(reset_btn_root)

	var reset_btn_sprite := _make_sprite("Sprite", Vector2.ZERO, GameConstants.Z_SCORE_BOX_BUTTONS)
	_sprite_lib.apply_filename(reset_btn_sprite, "RetryButton.png")
	reset_btn_root.add_child(reset_btn_sprite)

	# --- Instantiate Controllers ---
	_mum = MumController.new(mum_sprite, mum_angry_sprite, angry_audio)
	_fappy = FappyController.new(
		_fappy_body_sprite,
		_right_arm_sprite,
		_mum,
		ingame_score,
		_sprite_lib,
		_save_mgr,
		squeak_audio,
		success_audio
	)
	_sweat = SweatController.new(sweat_sprite, _sprite_lib)
	_speed_hint = SpeedHintController.new(speed_hint_sprite, _sprite_lib)
	_tissue_box = TissueBoxController.new(tissue_sprite, _sprite_lib)

	_jiggle_desk = JiggleComponent.new(
		_desk_sprite,
		GameConstants.curve_jiggle_desk_shape(),
		GameConstants.JIGGLE_OFFSET,
		GameConstants.JIGGLE_DESK_ROT_DEG,
		GameConstants.JIGGLE_DESK_AUDIO_TRIGGER,
		desk_audio
	)
	_jiggle_computer = JiggleComponent.new(
		_computer_sprite,
		GameConstants.curve_jiggle_computer_shape(),
		GameConstants.JIGGLE_OFFSET,
		GameConstants.JIGGLE_COMPUTER_ROT_DEG
	)
	_jiggle_keyboard = JiggleComponent.new(
		_keyboard_sprite,
		GameConstants.curve_jiggle_keyboard_shape(),
		GameConstants.JIGGLE_OFFSET,
		GameConstants.JIGGLE_KEYBOARD_ROT_DEG
	)

	_ui = UIController.new(
		ui_title,
		ui_instructions,
		ui_ingame,
		ui_busted,
		ui_gameover,
		busted_sprite,
		reset_btn_root,
		reset_btn_sprite,
		current_score,
		best_score,
		_tissue_box,
		_speed_hint,
		_sprite_lib,
		_save_mgr,
		_fappy
	)
	_fappy.ui_state_requested.connect(_on_fappy_ui_state_requested)


func _on_fappy_ui_state_requested(ui_state: UIController.State) -> void:
	_ui.switch_state(ui_state, _elapsed_time)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var ev := event as InputEventScreenTouch
		if ev.pressed:
			_touched_this_frame = true
			_pending_touch_releases.erase(ev.index)
			_active_touches[ev.index] = ev.position
			_last_pointer_screen_pos = ev.position
		else:
			# Preserve at least one frame of Touching() when press+release happen in the same frame
			if _touched_this_frame and _active_touches.has(ev.index):
				if not _pending_touch_releases.has(ev.index):
					_pending_touch_releases.append(ev.index)
			else:
				_active_touches.erase(ev.index)
	elif event is InputEventScreenDrag:
		var ev := event as InputEventScreenDrag
		_active_touches[ev.index] = ev.position
		_last_pointer_screen_pos = ev.position
	elif event is InputEventMouseButton:
		var ev := event as InputEventMouseButton
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_touched_this_frame = true
				_mouse_down = true
				_mouse_pending_release = false
				_last_pointer_screen_pos = ev.position
			else:
				if _touched_this_frame and _mouse_down:
					_mouse_pending_release = true
				else:
					_mouse_down = false
	elif event is InputEventMouseMotion:
		if _mouse_down:
			_last_pointer_screen_pos = (event as InputEventMouseMotion).position
	elif event is InputEventKey:
		var ev := event as InputEventKey
		if ev.pressed and not ev.echo and (ev.keycode == KEY_SPACE or ev.keycode == KEY_ENTER):
			_touched_this_frame = true


func _is_touching() -> bool:
	return _mouse_down or not _active_touches.is_empty()


func _get_world_touch_pos() -> Vector2:
	var screen_pos: Vector2 = _last_pointer_screen_pos
	if not _active_touches.is_empty():
		var keys: Array = _active_touches.keys()
		screen_pos = _active_touches[keys[keys.size() - 1]]
	return get_viewport().get_canvas_transform().affine_inverse() * screen_pos


func _process(delta: float) -> void:
	_elapsed_time += delta
	var touched: bool = _touched_this_frame
	_touched_this_frame = false
	var touching: bool = _is_touching()
	var world_pos: Vector2 = _get_world_touch_pos()

	# 1. Update sprite animation drivers (Shifty, ClickyHand, Night Flicker)
	_sprite_lib.update_drivers(_elapsed_time, _fappy.running, _fappy.excitement)

	# 2. Update UI, Fappy, Mum, Jiggles, Sweat, SpeedHint
	_ui.update(_elapsed_time, touched, touching, world_pos)
	_fappy.update(_elapsed_time, delta, touched)
	_mum.update(_elapsed_time, _fappy.excitement)
	_jiggle_desk.update(_elapsed_time, _fappy)
	_jiggle_computer.update(_elapsed_time, _fappy)
	_jiggle_keyboard.update(_elapsed_time, _fappy)
	_sweat.update(delta, _fappy.excitement)
	if _ui.state == UIController.State.IN_GAME:
		_speed_hint.update(_elapsed_time, _fappy, _mum, _save_mgr.get_high_score())

	# 3. LateUpdate equivalent: apply resolved Day/Night/Animated sprites
	_refresh_dynamic_sprites()

	# 4. Flush deferred same-frame touch/mouse releases so next frame triggers OnClick / Title release
	if _mouse_pending_release:
		_mouse_down = false
		_mouse_pending_release = false
	if not _pending_touch_releases.is_empty():
		for idx in _pending_touch_releases:
			_active_touches.erase(idx)
		_pending_touch_releases.clear()


func _refresh_dynamic_sprites() -> void:
	_sprite_lib.apply_logical(_bg_sprite, "BackgroundSprite")
	_sprite_lib.apply_logical(_wall_sprite, "WallSprite")
	_sprite_lib.apply_logical(_undies_sprite, "UndiesSprite")
	_sprite_lib.apply_logical(_couch_sprite, "CouchSprite")
	_sprite_lib.apply_logical(_fappy_body_sprite, _fappy.body_logical_sprite)
	_sprite_lib.apply_logical(_right_arm_sprite, "RightArmSprite")
	_sprite_lib.apply_logical(_left_arm_sprite, "LeftArmSprite")
	_sprite_lib.apply_logical(_desk_sprite, "DeskSprite")
	_sprite_lib.apply_logical(_keyboard_sprite, "KeyBoardSprite")
	_sprite_lib.apply_logical(_computer_sprite, "ComputerSprite")
	_sprite_lib.apply_logical(_cord_sprite, "CordSprite")
	_sprite_lib.apply_logical(_hand_sprite, "ClickyHandAnimatedSprite")


func _make_sprite(node_name: String, pos: Vector2, z_idx: int) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.position = pos
	sp.centered = true
	sp.z_as_relative = false
	sp.z_index = z_idx
	return sp


func _make_audio(node_name: String, stream_path: String) -> AudioStreamPlayer:
	var ap := AudioStreamPlayer.new()
	ap.name = node_name
	ap.stream = load(stream_path) as AudioStream
	return ap
