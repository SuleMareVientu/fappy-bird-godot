class_name UIController
extends RefCounted

## Exact port of UI.cs, TitleUI.cs, BustedUI.cs, BustedMessage.cs, GameOverUI.cs, and UIButton.cs.

enum State {
	INVALID = 0,
	TITLE = 1,
	INSTRUCTIONS = 2,
	IN_GAME = 3,
	BUSTED = 4,
	GAME_OVER = 5,
}

var _ui_title: Node2D
var _ui_instructions: Node2D
var _ui_ingame: Node2D
var _ui_busted: Node2D
var _ui_gameover: Node2D

var _busted_sprite: Sprite2D
var _reset_button_root: Node2D
var _reset_button_sprite: Sprite2D

var _current_score_display: ScoreDisplay
var _best_score_display: ScoreDisplay
var _tissue_box: TissueBoxController
var _speed_hint: SpeedHintController
var _sprite_lib: SpriteLibrary
var _save_mgr: SaveManager
var _fappy: FappyController

var _busted_slide_curve: UnityCurve
var _gameover_slide_curve: UnityCurve

var _state: State = State.INVALID
var _title_enable_time: float = 0.0
var _title_touched: bool = false
var _busted_enable_time: float = 0.0
var _gameover_enable_time: float = 0.0
var _touching_reset: bool = false

var state: State:
	get:
		return _state


func _init(
	ui_title: Node2D,
	ui_instructions: Node2D,
	ui_ingame: Node2D,
	ui_busted: Node2D,
	ui_gameover: Node2D,
	busted_sprite: Sprite2D,
	reset_button_root: Node2D,
	reset_button_sprite: Sprite2D,
	current_score_display: ScoreDisplay,
	best_score_display: ScoreDisplay,
	tissue_box: TissueBoxController,
	speed_hint: SpeedHintController,
	sprite_lib: SpriteLibrary,
	save_mgr: SaveManager,
	fappy: FappyController
) -> void:
	_ui_title = ui_title
	_ui_instructions = ui_instructions
	_ui_ingame = ui_ingame
	_ui_busted = ui_busted
	_ui_gameover = ui_gameover
	_busted_sprite = busted_sprite
	_reset_button_root = reset_button_root
	_reset_button_sprite = reset_button_sprite
	_current_score_display = current_score_display
	_best_score_display = best_score_display
	_tissue_box = tissue_box
	_speed_hint = speed_hint
	_sprite_lib = sprite_lib
	_save_mgr = save_mgr
	_fappy = fappy

	_busted_slide_curve = GameConstants.curve_busted_slide_on()
	_gameover_slide_curve = GameConstants.curve_gameover_slide_on()

	_ui_title.visible = false
	_ui_instructions.visible = false
	_ui_ingame.visible = false
	_ui_busted.visible = false
	_ui_gameover.visible = false
	switch_state(State.TITLE, 0.0)


func switch_state(new_state: State, now: float) -> void:
	if new_state == _state:
		return

	match _state:
		State.TITLE:
			_ui_title.visible = false
		State.INSTRUCTIONS:
			_ui_instructions.visible = false
		State.IN_GAME:
			_ui_ingame.visible = false
		State.BUSTED:
			_ui_busted.visible = false
		State.GAME_OVER:
			_set_touching_reset(false, false, now)
			_ui_gameover.visible = false

	_state = new_state

	match _state:
		State.TITLE:
			_ui_title.visible = true
			_title_enable_time = now
			_title_touched = false
		State.INSTRUCTIONS:
			_ui_instructions.visible = true
			if _fappy != null:
				_fappy.set_score(0)
				_fappy.start_wait_first_round(now)
		State.IN_GAME:
			_ui_ingame.visible = true
			if _speed_hint != null:
				_speed_hint.on_enable(now)
		State.BUSTED:
			_ui_busted.visible = true
			_busted_enable_time = now
			_select_random_busted_message()
			# Source: BustedUI.cs:12 (negate Unity local Y for Godot Y-down)
			_ui_busted.position = Vector2(0.0, -_busted_slide_curve.evaluate(0.0))
		State.GAME_OVER:
			_ui_gameover.visible = true
			_gameover_enable_time = now
			_touching_reset = false
			# Source: GameOverUI.cs:40 (negate Unity local Y for Godot Y-down)
			_ui_gameover.position = Vector2(0.0, -_gameover_slide_curve.evaluate(0.0))
			if _fappy != null:
				if _current_score_display != null:
					_current_score_display.set_score(_fappy.score)
				if _tissue_box != null:
					_tissue_box.set_score(_fappy.score)
			if _save_mgr != null and _best_score_display != null:
				_best_score_display.set_score(_save_mgr.get_high_score())


func update(now: float, touched_this_frame: bool, is_touching: bool, world_touch_pos: Vector2) -> void:
	match _state:
		State.TITLE:
			_update_title(now, touched_this_frame, is_touching)
		State.BUSTED:
			var t: float = now - _busted_enable_time
			_ui_busted.position = Vector2(0.0, -_busted_slide_curve.evaluate(t))
		State.GAME_OVER:
			_update_gameover(now, is_touching, world_touch_pos)


func _update_title(now: float, touched_this_frame: bool, is_touching: bool) -> void:
	# Source: TitleUI.cs:24-40
	if now - _title_enable_time >= GameConstants.TITLE_MAX_DURATION:
		switch_state(State.INSTRUCTIONS, now)
	elif not _title_touched:
		if touched_this_frame:
			_title_touched = true
	elif not is_touching:
		switch_state(State.INSTRUCTIONS, now)


func _update_gameover(now: float, is_touching: bool, world_touch_pos: Vector2) -> void:
	# Source: GameOverUI.cs:56-68
	var t: float = now - _gameover_enable_time
	_ui_gameover.position = Vector2(0.0, -_gameover_slide_curve.evaluate(t))
	if is_touching:
		_set_touching_reset(_is_hitting_reset_button(world_touch_pos), false, now)
	else:
		_set_touching_reset(false, true, now)


func _is_hitting_reset_button(world_pos: Vector2) -> bool:
	# Exact BoxCollider2D (35 x 22, center = (0, 0)) overlap test in world space
	if _reset_button_root == null:
		return false
	var half: Vector2 = GameConstants.UI_BUTTON_SIZE * 0.5
	var center: Vector2 = _reset_button_root.global_position
	return absf(world_pos.x - center.x) <= half.x and absf(world_pos.y - center.y) <= half.y


func _set_touching_reset(pressed: bool, click: bool, now: float) -> void:
	# Source: GameOverUI.cs:71-85
	var was_touching: bool = _touching_reset
	_touching_reset = pressed
	if _reset_button_sprite != null:
		_reset_button_sprite.position = GameConstants.UI_BUTTON_TOUCH_OFFSET if _touching_reset else Vector2.ZERO
	if was_touching and not _touching_reset and click:
		switch_state(State.INSTRUCTIONS, now)


func _select_random_busted_message() -> void:
	# Source: BustedMessage.cs:31-69
	if _busted_sprite == null or _sprite_lib == null:
		return
	var total: float = 0.0
	for item in GameConstants.BUSTED_MESSAGES:
		var p: float = float(item["probability"])
		if p > 0.0:
			total += p
	if total <= 0.0:
		return
	var roll: float = randf() * total
	var acc: float = 0.0
	var chosen_tex: String = str(GameConstants.BUSTED_MESSAGES[0]["texture"])
	for item in GameConstants.BUSTED_MESSAGES:
		var p: float = float(item["probability"])
		if p > 0.0:
			if not (acc <= roll):
				break
			chosen_tex = str(item["texture"])
			acc += p
	_sprite_lib.apply_filename(_busted_sprite, chosen_tex)
