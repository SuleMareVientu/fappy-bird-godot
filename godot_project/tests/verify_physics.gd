extends SceneTree

## Automated deterministic analytical verification of Fappy Bird mechanics & curves
## against the exact decompiled Unity 4.3.4f1 C# equations and Scene.unity serialized data.
## Run: Godot_v4.8-stable_win64_console.exe --headless --path ./godot_project -s res://tests/verify_physics.gd

var _failures: int = 0


func _assert_near(label: String, actual: float, expected: float, tol: float = 1e-4) -> void:
	if absf(actual - expected) > tol:
		printerr("FAIL [%s]: actual=%.6f expected=%.6f diff=%.6f" % [label, actual, expected, absf(actual - expected)])
		_failures += 1
	else:
		print("PASS [%s]: %.6f (expected %.6f)" % [label, actual, expected])


func _assert_eq(label: String, actual: Variant, expected: Variant) -> void:
	if actual != expected:
		printerr("FAIL [%s]: actual=%s expected=%s" % [label, str(actual), str(expected)])
		_failures += 1
	else:
		print("PASS [%s]: %s" % [label, str(actual)])


func _init() -> void:
	print("=== Fappy Bird Analytical & Deterministic Verification ===")
	_test_unity_curve_hermite_and_steps()
	_test_fappy_stroke_and_decay_dynamics()
	_test_mum_peek_state_machine()
	_test_score_alignment_math()
	_test_speed_hint_gradients()
	_test_sprite_offsets_and_assets()

	if _failures > 0:
		printerr("=== VERIFICATION FAILED (%d failures) ===" % _failures)
		quit(1)
	else:
		print("=== ALL DETERMINISTIC VERIFICATION CHECKS PASSED ===")
		quit(0)


func _test_unity_curve_hermite_and_steps() -> void:
	# 1. ClickyHand stepped tangent curve (Scene.unity &483)
	var hand_c: UnityCurve = GameConstants.curve_clicky_hand_timeline()
	_assert_near("ClickyHand t=0.0", hand_c.evaluate(0.0), 0.0)
	_assert_near("ClickyHand t=0.3 (step hold)", hand_c.evaluate(0.3), 0.0)
	_assert_near("ClickyHand t=0.599 (step hold)", hand_c.evaluate(0.599), 0.0)
	_assert_near("ClickyHand t=0.6 (step jump)", hand_c.evaluate(0.6), 1.0)
	_assert_near("ClickyHand t=0.8 (end)", hand_c.evaluate(0.8), 1.0)

	# 2. Shifty stepped tangent curve (Scene.unity &552)
	var shifty_c: UnityCurve = GameConstants.curve_shifty_timeline()
	_assert_near("Shifty t=2.24", shifty_c.evaluate(2.24), 0.0)
	_assert_near("Shifty t=2.25", shifty_c.evaluate(2.25), 1.0)
	_assert_near("Shifty t=3.10", shifty_c.evaluate(3.10), 1.0)
	_assert_near("Shifty t=3.11", shifty_c.evaluate(3.11), 0.0)
	_assert_near("Shifty t=3.61", shifty_c.evaluate(3.61), 1.0)

	# 3. StrokeTranslation cubic Hermite analytical check at u=0.5 (t=0.25)
	# Segment [0, 0.5]: v0=0, m0=4.4857874*0.5=2.2428937, v1=1, m1=0
	# At u=0.5: h00=0.5, h10=0.125, h01=0.5, h11=-0.125 -> v = 0.5 + 0.125*2.2428937 = 0.7803617125
	var st_c: UnityCurve = GameConstants.curve_fappy_stroke_translation()
	_assert_near("StrokeTranslation t=0.25", st_c.evaluate(0.25), 0.7803617, 1e-5)
	_assert_near("StrokeTranslation t=0.5", st_c.evaluate(0.5), 1.0, 1e-5)
	_assert_near("StrokeTranslation t=1.0", st_c.evaluate(1.0), 0.0, 1e-5)

	# 4. SuccessSink curve clamping (Scene.unity &454)
	var sink_c: UnityCurve = GameConstants.curve_fappy_success_sink()
	_assert_near("SuccessSink t=0.0", sink_c.evaluate(0.0), 0.5, 1e-5)
	_assert_near("SuccessSink t=0.25", sink_c.evaluate(0.25), -0.25, 1e-5)
	_assert_near("SuccessSink t=0.5", sink_c.evaluate(0.5), -1.0, 1e-5)
	_assert_near("SuccessSink t=1.0 (ClampForever)", sink_c.evaluate(1.0), -1.0, 1e-5)


func _test_fappy_stroke_and_decay_dynamics() -> void:
	var mum := MumController.new(null, null, null)
	var fappy := FappyController.new(null, null, mum, null, null, null, null, null)
	fappy.start_wait(0.0)
	_assert_eq("Fappy starts in WAIT", fappy.state, FappyController.State.WAIT)

	# First tap at t=0.0 -> Level 0, mIgnoreError=true -> rawError=0 -> beatMult=1.0, scoreExMult(0)=1.0 -> ex=0.1
	fappy.update(0.0, 0.02, true)
	_assert_eq("Fappy enters RUNNING", fappy.state, FappyController.State.RUNNING)
	_assert_near("Excitement after stroke 1", fappy.excitement, 0.1, 1e-5)
	var expected_p1: float = GameConstants.create_fappy_balance(true)["stroke_period"].evaluate(0.1)
	_assert_near("StrokeDuration after stroke 1", fappy.stroke_duration, expected_p1, 1e-5)

	# Simulate perfect on-beat strokes on Level 0 until Success (excitement >= 1.0)
	var bal0: Dictionary = GameConstants.create_fappy_balance(true)
	var analytical_ex: float = 0.1
	var t: float = 0.0
	var strokes: int = 1
	while fappy.state == FappyController.State.RUNNING and strokes < 100:
		var dur: float = (bal0["stroke_period"] as UnityCurve).evaluate(analytical_ex)
		t += dur
		# Analytical excitement gain on perfect beat (rawError = 0 -> beatMult = 1.0)
		var sc_mult: float = (bal0["score_excitement_mult"] as UnityCurve).evaluate(analytical_ex)
		analytical_ex += 0.1 * 1.0 * sc_mult
		fappy.update(t, 0.02, true)
		strokes += 1
		if analytical_ex < 1.0:
			_assert_near("Stroke %d excitement" % strokes, fappy.excitement, analytical_ex, 1e-4)

	_assert_eq("Fappy reached SUCCESS on Level 0", fappy.state, FappyController.State.SUCCESS)
	_assert_eq("Score incremented to 1", fappy.score, 1)
	print("INFO: Level 0 perfect-beat completion took %d strokes (t=%.3fs)" % [strokes, t])

	# Verify SuccessDuration = 2.0s transitions back to WAIT
	fappy.update(t + 1.99, 0.02, false)
	_assert_eq("Still SUCCESS at 1.99s", fappy.state, FappyController.State.SUCCESS)
	fappy.update(t + 2.0, 0.02, false)
	_assert_eq("Returns to WAIT at 2.0s", fappy.state, FappyController.State.WAIT)

	# Verify excitement decay when idle past mStrokeDuration
	fappy.update(100.0, 0.02, true) # stroke 1 on NormalBalance (Score=1) -> ex=0.1, dur=StrokePeriod(0.1)
	var ex_before_decay: float = fappy.excitement
	var dur_norm: float = fappy.stroke_duration
	var dt: float = 0.02
	var t_decay: float = 100.0 + dur_norm + 0.5
	var bal_n: Dictionary = GameConstants.create_fappy_balance(false)
	var expected_decay: float = 0.1 * (bal_n["excitement_decay_mult"] as UnityCurve).evaluate(ex_before_decay) * (bal_n["time_decay_mult"] as UnityCurve).evaluate(0.5) * dt
	fappy.update(t_decay, dt, false)
	_assert_near("Excitement decay step", fappy.excitement, ex_before_decay - expected_decay, 1e-5)


func _test_mum_peek_state_machine() -> void:
	var mum := MumController.new(null, null, null)
	# Deterministic rng_value = 0.0 -> Wait duration = MinWait(0.0) = 2.0s on NormalBalance
	mum.start_running(0.0, 1, 0.0)
	_assert_eq("Mum starts WAIT", mum.state, MumController.State.WAIT)
	_assert_eq("Mum cannot see in WAIT", mum.can_see, false)

	mum.update(1.99, 0.0)
	_assert_eq("Mum still WAIT at 1.99s", mum.state, MumController.State.WAIT)
	mum.update(2.0, 0.0)
	_assert_eq("Mum enters PEEK at 2.0s", mum.state, MumController.State.PEEK)

	# PeekDuration(0.0) = 0.5s, PeekThreshold = 0.73 -> can_see false at 0.36s (norm=0.72), true at 0.365s (norm=0.73)
	mum.update(2.36, 0.0)
	_assert_eq("Mum cannot see at norm=0.72", mum.can_see, false)
	mum.update(2.365, 0.0)
	_assert_eq("Mum CAN SEE at norm=0.73", mum.can_see, true)

	# At 2.50s -> STARE (duration 0.35s)
	mum.update(2.50, 0.0)
	_assert_eq("Mum enters STARE at 2.50s", mum.state, MumController.State.STARE)
	mum.update(2.85, 0.0)
	_assert_eq("Mum enters RESET at 2.85s", mum.state, MumController.State.RESET)

	# ResetDuration(0.0) = 1.0s, ResetThreshold = 0.735
	mum.update(2.85 + 0.73, 0.0)
	_assert_eq("Mum still sees at reset norm=0.73", mum.can_see, true)
	mum.update(2.85 + 0.74, 0.0)
	_assert_eq("Mum stops seeing at reset norm=0.74", mum.can_see, false)


func _test_score_alignment_math() -> void:
	# Verify Large2_ (Center alignment) & Tiny_ (Right alignment) digit positions match Score.cs
	var lib := SpriteLibrary.new()
	var sc := ScoreDisplay.new()
	sc.setup(lib, ScoreDisplay.TextAlignment.CENTER, "Large2_", GameConstants.Z_SCORE_NUMERALS)
	sc.set_score(10) # "1" (w=8) + space(1) + "0" (w=12) => totalWidth = 21 -> shift = -10.5
	var n0: Sprite2D = sc.get_node("Numeral_0") as Sprite2D
	var n1: Sprite2D = sc.get_node("Numeral_1") as Sprite2D
	_assert_near("InGame Score '10' digit0 x", n0.position.x, -10.5, 1e-4)
	_assert_near("InGame Score '10' digit1 x", n1.position.x, -1.5, 1e-4)
	sc.free()

	var sc_r := ScoreDisplay.new()
	sc_r.setup(lib, ScoreDisplay.TextAlignment.RIGHT, "Tiny_", GameConstants.Z_SCORE_NUMERALS)
	sc_r.set_score(10) # "1" (w=4) + space(1) + "0" (w=5) => totalWidth = 10 -> d0=-10+2=-8, d1=-5+2.5=-2.5
	var r0: Sprite2D = sc_r.get_node("Numeral_0") as Sprite2D
	var r1: Sprite2D = sc_r.get_node("Numeral_1") as Sprite2D
	_assert_near("GameOver Score '10' digit0 x", r0.position.x, -8.0, 1e-4)
	_assert_near("GameOver Score '10' digit1 x", r1.position.x, -2.5, 1e-4)
	sc_r.free()


func _test_speed_hint_gradients() -> void:
	var sg: UnityCurve.UnityGradient = GameConstants.gradient_speed_hint_slow()
	var c0: Color = sg.evaluate(0.25)
	var c1: Color = sg.evaluate(0.75)
	_assert_near("SlowGradient t=0.25 R", c0.r, 51.0 / 255.0, 1e-4)
	_assert_near("SlowGradient t=0.25 A", c0.a, 1.0, 1e-4)
	_assert_near("SlowGradient t=0.75 R", c1.r, 254.0 / 255.0, 1e-4)
	_assert_near("SlowGradient t=0.75 A", c1.a, 1.0, 1e-4)


func _test_sprite_offsets_and_assets() -> void:
	var lib := SpriteLibrary.new()
	_assert_eq("Mum_0 offset", lib.get_offset("Mum_0.png"), Vector2(0.0, -19.0))
	_assert_eq("Right Arm offset", lib.get_offset("Right Arm.png"), Vector2(2.5, 3.8500004))
	_assert_eq("Left Arm offset", lib.get_offset("Left Arm.png"), Vector2(8.0, -11.0))
	_assert_eq("Sweat05 offset", lib.get_offset("Sweat05.png"), Vector2(0.0, 7.0))
	_assert_eq("Large2_1 offset", lib.get_offset("Large2_1.png"), Vector2(4.0, 0.0))
	_assert_eq("Wall_0 fullscreen offset", lib.get_offset("Wall_0.png"), Vector2(0.0, -40.0))
	_assert_eq("Desk fullscreen offset", lib.get_offset("Desk.png"), Vector2(0.0, 50.0))
	_assert_eq("Cord_0 fullscreen offset", lib.get_offset("Cord_0.png"), Vector2(-40.0, 0.0))
	_assert_eq("Title texture loaded", lib.get_texture("Title.png") != null, true)
	_assert_eq("ScoreBox texture loaded", lib.get_texture("ScoreBox.png") != null, true)

	# Verify UIController GameOver ResetButton press & release transitions to INSTRUCTIONS
	var n_title := Node2D.new()
	var n_inst := Node2D.new()
	var n_game := Node2D.new()
	var n_bust := Node2D.new()
	var n_over := Node2D.new()
	var btn_root := Node2D.new()
	btn_root.position = Vector2(0.0, 37.0)
	var btn_sp := Sprite2D.new()
	btn_root.add_child(btn_sp)
	n_over.add_child(btn_root)
	var ui := UIController.new(n_title, n_inst, n_game, n_bust, n_over, null, btn_root, btn_sp, null, null, null, null, lib, null, null)
	ui.switch_state(UIController.State.GAME_OVER, 0.0)
	ui.update(1.0, false, true, Vector2(0.0, 37.0))
	_assert_eq("ResetButton pressed offset", btn_sp.position, GameConstants.UI_BUTTON_TOUCH_OFFSET)
	ui.update(1.02, false, false, Vector2(0.0, 37.0))
	_assert_eq("ResetButton release offset reset", btn_sp.position, Vector2.ZERO)
	_assert_eq("ResetButton click -> INSTRUCTIONS", ui.state, UIController.State.INSTRUCTIONS)
	for node in [n_title, n_inst, n_game, n_bust, n_over]:
		node.free()
