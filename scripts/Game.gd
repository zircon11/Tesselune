extends Control

const SLOT_SCENE: PackedScene = preload("res://scenes/ui/LetterSlot.tscn")

@onready var clue_lbl: Label          = get_node_or_null("Margin/VBox/Clue")       as Label
@onready var phrase_grid: GridContainer = get_node_or_null("Margin/VBox/PhraseGrid") as GridContainer
@onready var keyboard: GridContainer  = get_node_or_null("Margin/VBox/Keyboard")   as GridContainer
@onready var check_btn: Button        = get_node_or_null("Margin/VBox/CheckBtn")   as Button
@onready var GS: Node                 = get_node("/root/GameState")

var slots: Array[LetterSlot] = []
var selected: LetterSlot = null

func _ready() -> void:
	assert(clue_lbl != null, "Missing node at Margin/VBox/Clue")
	assert(phrase_grid != null, "Missing node at Margin/VBox/PhraseGrid")
	assert(keyboard != null, "Missing node at Margin/VBox/Keyboard")
	assert(check_btn != null, "Missing node at Margin/VBox/CheckBtn")

	var P: Dictionary = GS.current_puzzle
	if P.is_empty():
		clue_lbl.text = "No puzzle loaded"
		return

	clue_lbl.text = String(P["clue"])
	_build_phrase(P)
	_build_keyboard()
	check_btn.pressed.connect(_on_check)

func _build_phrase(P: Dictionary) -> void:
	phrase_grid.columns = 10
	slots.clear()

	var phrase: String = String(P["phrase"])
	for ch in phrase:
		if ch == " ":
			# lightweight spacer for word gaps
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(20, 20)
			phrase_grid.add_child(spacer)
			continue
		var num: int = int(P["letters_to_numbers"][ch])
		var s: LetterSlot = SLOT_SCENE.instantiate() as LetterSlot
		s.number = num
		s.connect("slot_selected", Callable(self, "_on_slot_selected"))
		phrase_grid.add_child(s)
		slots.append(s)

func _build_keyboard() -> void:
	for row in ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]:
		for ch in row:
			var b := Button.new()
			b.text = ch
			b.pressed.connect(_on_key_pressed.bind(ch))
			keyboard.add_child(b)

func _on_slot_selected(s: LetterSlot) -> void:
	selected = s

func _on_key_pressed(ch: String) -> void:
	if selected != null:
		selected.set_char(ch)

func _on_check() -> void:
	var P: Dictionary = GS.current_puzzle
	for node in phrase_grid.get_children():
		var s := node as LetterSlot
		if s != null and not s.is_space:
			var expected: String = String(P["numbers_to_letters"][s.number])
			var typed: String = s.get_node("Panel/Letter").text
			if typed != expected:
				_flash_wrong()
				return
	_solved()

func _flash_wrong() -> void:
	self.modulate = Color(1, 0.75, 0.75)
	await get_tree().create_timer(0.2).timeout
	self.modulate = Color.WHITE

func _solved() -> void:
	var dt := Time.get_datetime_dict_from_system()
	var today := "%04d-%02d-%02d" % [dt.year, dt.month, dt.day]
	GS.mark_daily_completed(today)

	var dlg := AcceptDialog.new()
	dlg.title = "Great!"
	dlg.dialog_text = "Puzzle solved 🎉"
	add_child(dlg)
	dlg.popup_centered()
