extends Control

signal key_pressed(char: String)
signal backspace_pressed
signal enter_pressed

@export var target: NodePath

@export var row_defs: PackedStringArray = [
	"QWERTYUIOP",
	"ASDFGHJKL",
    "<ZXCVBNM>"
]

# Spacing + radius
@export var h_sep: int = 12
@export var v_sep: int = 16
@export var radius: int = 14

# Margins inside the panel
@export var side_margin: int = 40
@export var vertical_padding: int = 48

# Colors
@export var color_face: Color     = Color(0.851, 0.710, 0.541, 1.0)
@export var color_text: Color     = Color(0.353, 0.180, 0.102, 1.0)
@export var color_valid: Color    = Color(0.569, 0.769, 0.424, 1.0)
@export var color_disabled: Color = Color(0.431, 0.337, 0.294, 1.0)

# Optional textures
@export var panel_texture: Texture2D
@export var face_texture: Texture2D
@export var valid_texture: Texture2D
@export var disabled_texture: Texture2D

var _valid: Dictionary = {}
var _disabled: Dictionary = {}
var _key_size: Vector2 = Vector2(64, 64)

func _ready() -> void:
	z_index = 100  # draw above most things

	if panel_texture:
		$"BG9".texture = panel_texture
		$"BG9".visible = true
		$"BGFlat".visible = false
	else:
		$"BG9".visible = false
		$"BGFlat".visible = true

	_build()
	_apply_styles()

	# Wait one frame so viewport size is valid, then place.
	await get_tree().process_frame
	_autosize_and_place()
	update_states()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_autosize_and_place()

func _build() -> void:
	var rows := $"Rows"
	for c in rows.get_children():
		c.queue_free()

	rows.add_theme_constant_override("separation", v_sep)

	for row_str in row_defs:
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", h_sep)
		rows.add_child(h)

		for ch in row_str.split(""):
			if ch == "": continue
			var b := Button.new()
			b.text = ch
			b.focus_mode = Control.FOCUS_NONE
			b.add_to_group("keyboard_key")
			b.pressed.connect(_on_key_pressed.bind(b))
			h.add_child(b)

func _apply_styles() -> void:
	var s_normal: StyleBox = _make_style(face_texture, color_face, radius)
	for b in get_tree().get_nodes_in_group("keyboard_key"):
		if b is Button:
			_apply_style(b, s_normal)
			b.add_theme_color_override("font_color", color_text)
			b.add_theme_constant_override("outline_size", 0)

func _autosize_and_place() -> void:
	# Use the viewport, not this node's current size (which may be 0 at ready).
	var vp := get_viewport().get_visible_rect().size
	var vp_w: float = vp.x

	# Determine max columns among rows
	var max_cols := 0
	for row in row_defs:
		max_cols = maxi(max_cols, row.length())

	var available_w: float = vp_w - float(side_margin * 2)
	var key_w: int = int((available_w - float((max_cols - 1) * h_sep)) / float(max_cols))
	key_w = clamp(key_w, 44, 200)
	var key_h: int = key_w
	_key_size = Vector2(key_w, key_h)

	# Apply size to all buttons
	for h in $"Rows".get_children():
		if h is HBoxContainer:
			for b in h.get_children():
				if b is Button:
					(b as Button).custom_minimum_size = _key_size

	# Total panel height
	var rows_count := row_defs.size()
	var total_h := key_h * rows_count + v_sep * (rows_count - 1) + vertical_padding * 2

	# Pin to bottom of parent
	anchor_left = 0.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	offset_top = -float(total_h)

	# Respect margins for inner containers
	$"Rows".offset_left = float(side_margin)
	$"Rows".offset_right = -float(side_margin)
	$"Rows".offset_top = float(vertical_padding)
	$"Rows".offset_bottom = -float(vertical_padding)

	$"BG9".offset_left = 16.0
	$"BG9".offset_right = -16.0
	$"BG9".offset_top = 24.0
	$"BG9".offset_bottom = -24.0
	$"BGFlat".offset_left = 16.0
	$"BGFlat".offset_right = -16.0
	$"BGFlat".offset_top = 24.0
	$"BGFlat".offset_bottom = -24.0

func _make_style(tex: Texture2D, col: Color, r: int, disabled := false) -> StyleBox:
	if tex:
		var st := StyleBoxTexture.new()
		st.texture = tex
		st.modulate = col
		st.set_expand_margin_all(8)
		st.set_content_margin_all(8)
		return st
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.corner_radius_top_left = r
	s.corner_radius_top_right = r
	s.corner_radius_bottom_left = r
	s.corner_radius_bottom_right = r
	s.set_border_width_all(1)
	s.border_color = col.lightened(0.25)
	if not disabled:
		s.shadow_size = 6
		s.shadow_color = Color(0, 0, 0, 0.35)
		s.shadow_offset = Vector2(0, 2)
	s.set_content_margin_all(12)
	return s

func _apply_style(b: Button, sb: StyleBox) -> void:
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sb)
	b.add_theme_stylebox_override("pressed", sb)

func _on_key_pressed(b: Button) -> void:
	var ch: String = b.text
	var t: Node = get_node_or_null(target)

	match ch:
		"<":
			_emit_backspace(t)
			return
		">":
			enter_pressed.emit()
			return
		_:
			if t and t.has_method("insert_text_at_caret"):
				t.insert_text_at_caret(ch)
			key_pressed.emit(ch)

func _emit_backspace(t: Node) -> void:
	if t and t.has_method("delete_char_at_caret"):
		t.delete_char_at_caret()
	elif t is LineEdit:
		var line: LineEdit = t
		var pos: int = max(line.caret_column - 1, 0)
		if pos <= line.text.length() - 1:
			line.text = line.text.substr(0, pos) + line.text.substr(pos + 1)
		line.caret_column = pos
	backspace_pressed.emit()

# Public API
func update_states(valid: Array = [], disabled: Array = []) -> void:
	_valid.clear()
	_disabled.clear()
	for v in valid: _valid[String(v)] = true
	for d in disabled: _disabled[String(d)] = true

	var s_normal: StyleBox = _make_style(face_texture, color_face, radius)
	var s_valid:  StyleBox = _make_style(valid_texture, color_valid, radius)
	var s_dis:    StyleBox = _make_style(disabled_texture, color_disabled, radius, true)

	for b in get_tree().get_nodes_in_group("keyboard_key"):
		if not (b is Button): continue
		var key: String = (b as Button).text
		if _disabled.has(key):
			(b as Button).disabled = true
			_apply_style(b, s_dis)
		else:
			(b as Button).disabled = false
			if _valid.has(key):
				_apply_style(b, s_valid)
			else:
				_apply_style(b, s_normal)
		(b as Button).add_theme_color_override("font_color", color_text)
