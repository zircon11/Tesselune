extends Node

const SAVE_PATH: String = "user://progress.cfg"
const PUZZLES_PATH: String = "res://data/puzzles.json"

var levels: Array[Dictionary] = []
var current_level_id: int = 25
var current_puzzle: Dictionary = {}
var completed_days: PackedStringArray = PackedStringArray()

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("user://")
	_load_puzzles()
	_load_progress()

# ---------- Loading / Saving ----------
func _load_puzzles() -> void:
	if not FileAccess.file_exists(PUZZLES_PATH):
		levels = []
		return

	var f: FileAccess = FileAccess.open(PUZZLES_PATH, FileAccess.READ)
	var text: String = f.get_as_text()
	f.close()

	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary and (parsed as Dictionary).has("levels"):
		var dict_parsed: Dictionary = parsed as Dictionary
		var arr: Array = dict_parsed["levels"]
		levels = []
		for item in arr:
			if item is Dictionary:
				levels.append(item as Dictionary)
	else:
		levels = []

func _load_progress() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		var days_val: Variant = cfg.get_value("daily", "completed_days", PackedStringArray())
		if days_val is PackedStringArray:
			completed_days = days_val as PackedStringArray
		else:
			completed_days = PackedStringArray()

		var lvl_val: Variant = cfg.get_value("story", "current_level_id", 25)
		current_level_id = int(lvl_val)

func _save_progress() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("daily", "completed_days", completed_days)
	cfg.set_value("story", "current_level_id", current_level_id)
	cfg.save(SAVE_PATH)

# ---------- Public API ----------
func start_story_level(id: int) -> void:
	current_level_id = id
	current_puzzle = _build_puzzle(_find_level(id))
	_save_progress()

func start_daily_challenge(date: Dictionary = Time.get_datetime_dict_from_system()) -> void:
	var key: String = "%04d-%02d-%02d" % [date.year, date.month, date.day]
	var n: int = maxi(1, levels.size())
	var idx: int = _hash_day(key) % n
	current_puzzle = _build_puzzle(levels[idx])

func mark_daily_completed(date_str: String) -> void:
	if not completed_days.has(date_str):
		completed_days.append(date_str)
		_save_progress()

func is_daily_completed(date_str: String) -> bool:
	return completed_days.has(date_str)

# ---------- Helpers ----------
func _find_level(id: int) -> Dictionary:
	for L in levels:
		var lid_var: Variant = L.get("id", -1)
		if int(lid_var) == id:
			return L
	if levels.is_empty():
		return {}
	return levels[0]

func _hash_day(s: String) -> int:
	var h: int = 0
	var buf: PackedByteArray = s.to_utf8_buffer()
	for i in buf.size():
		var c: int = int(buf[i])
		h = int((h * 131 + c) & 0x7fffffff)
	return h

func _build_puzzle(L: Dictionary) -> Dictionary:
	if L.is_empty():
		return {}

	var phrase_var: Variant = L.get("phrase", "")
	var phrase: String = String(phrase_var)

	var letter_to_num: Dictionary = {}
	var num_to_letter: Dictionary = {}
	var next_id: int = 1

	for ch in phrase:
		if ch == " ":
			continue
		if not letter_to_num.has(ch):
			letter_to_num[ch] = next_id
			num_to_letter[next_id] = ch
			next_id += 1

	var id_var: Variant = L.get("id", 0)
	var clue_var: Variant = L.get("clue", "")

	return {
		"id": int(id_var),
		"clue": String(clue_var),
		"phrase": phrase,
		"letters_to_numbers": letter_to_num,
		"numbers_to_letters": num_to_letter
	}
