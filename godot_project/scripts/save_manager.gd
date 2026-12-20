class_name SaveManager
extends RefCounted

## Local high score persistence replacing PlayerPrefs["HighScore"] in GooglePlayServices.cs.
## Uses Godot ConfigFile at user://save.cfg.

const SAVE_PATH: String = "user://save.cfg"
const SECTION: String = "scores"
const KEY_HIGH_SCORE: String = "high_score"

var _high_score: int = 0


func load_data() -> void:
	var cfg := ConfigFile.new()
	var err: int = cfg.load(SAVE_PATH)
	if err == OK:
		_high_score = maxi(0, int(cfg.get_value(SECTION, KEY_HIGH_SCORE, 0)))
	else:
		_high_score = 0


func get_high_score() -> int:
	return _high_score


func set_high_score(score: int) -> void:
	if score > _high_score:
		_high_score = score
		var cfg := ConfigFile.new()
		cfg.set_value(SECTION, KEY_HIGH_SCORE, _high_score)
		cfg.save(SAVE_PATH)
