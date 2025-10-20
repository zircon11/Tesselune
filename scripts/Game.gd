extends Control

var SLOT_SCENE: PackedScene = null

@onready var clue_lbl: Label        = $Margin/Clue
@onready var GS: Node               = get_node_or_null("/root/GameState")

var phrase_grid: GridContainer = null
var slots: Array = []
var selected: Node = null

func _ready() -> void:
	# Ensure PhraseGrid exists under Margin
	phrase_grid = $Margin.get_node_or_null("PhraseGrid") as GridContainer
	if phrase_grid == null:
		phrase_grid = GridContainer.new()
		phrase_grid.name = "PhraseGrid"
		phrase_grid.columns = 10
		phrase_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		phrase_grid.size_flags_vertical = Control.SIZE_FILL
		$Margin.add_child(phrase_grid)
		$Margin.move_child(phrase_grid, 1) # right after Clue


	
	# Load puzzle
	var P: Dictionary = {}
	if GS != null and ("current_puzzle" in GS):
		P = GS.current_puzzle
	if P.is_empty():
		clue_lbl.text = "No puzzle loaded"
		return

	clue_lbl.text = String(P["clue"])
	_build_phrase(P)

func _build_phrase(P: Dictionary) -> void:
	phrase_grid.columns = 10
	slots.clear()
	for n in phrase_grid.get_children():
		n.queue_free()

	var phrase: String = String(P["phrase"])
	for ch in phrase:
		if ch == " ":
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(5, 5)
			spacer.set_meta("is_space", true)
			phrase_grid.add_child(spacer)
			continue
		var num: int = int(P["letters_to_numbers"][ch])
		var s: Node = _make_slot(num)
		phrase_grid.add_child(s)
		slots.append(s)

func _make_slot(num: int) -> Node:
	if SLOT_SCENE != null:
		var s := SLOT_SCENE.instantiate()
		if _has_prop(s, "number"):
			s.set("number", num)
		else:
			s.set_meta("number", num)
		if s.has_signal("slot_selected"):
			s.connect("slot_selected", Callable(self, "_on_slot_selected"))
		return s

	# --- Fallback slot if scene path differs ---
	var root := Control.new()
	root.custom_minimum_size = Vector2(72, 72)
	root.focus_mode = Control.FOCUS_ALL
	root.set_meta("number", num)

	var panel := Panel.new(); panel.name = "Panel"; root.add_child(panel)
	var letter := Label.new()
	letter.name = "Letter"
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	letter.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(letter)

	root.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_on_slot_selected(root)
	)
	return root

func _has_prop(obj: Object, prop: String) -> bool:
	# Works for script-exported properties
	var plist := obj.get_property_list()
	for p in plist:
		if p.has("name") and String(p["name"]) == prop:
			return true
	return false

func _on_slot_selected(s: Node) -> void:
	selected = s

func _on_key_pressed(ch: String) -> void:
	if selected == null: return
	if selected.has_method("set_char"):
		selected.call("set_char", ch)
	else:
		var label := selected.get_node_or_null("Panel/Letter") as Label
		if label: label.text = ch

func _on_backspace() -> void:
	if selected == null: return
	if selected.has_method("set_char"):
		selected.call("set_char", "")
	else:
		var label := selected.get_node_or_null("Panel/Letter") as Label
		if label: label.text = ""

func _on_check() -> void:
	var P: Dictionary = {}
	if GS != null and ("current_puzzle" in GS):
		P = GS.current_puzzle
	if P.is_empty(): return

	for node in phrase_grid.get_children():
		if node.get_meta("is_space", false): continue

		var num_val: int = -1
		if _has_prop(node, "number"):
			num_val = int(node.get("number"))
		elif node.has_meta("number"):
			num_val = int(node.get_meta("number"))

		var expected: String = String(P["numbers_to_letters"][num_val])
		var typed: String = ""
		var lab := node.get_node_or_null("Panel/Letter") as Label
		if lab:
			typed = lab.text
		elif node.has_method("get_char"):
			typed = String(node.call("get_char"))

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
	if GS != null and GS.has_method("mark_daily_completed"):
		GS.mark_daily_completed(today)

	var dlg := AcceptDialog.new()
	dlg.title = "Great!"
	dlg.dialog_text = "Puzzle solved 🎉"
	add_child(dlg)
	dlg.popup_centered()
