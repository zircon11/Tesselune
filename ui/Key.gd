@tool
extends Button

signal tapped(glyph: String, role: String)

# Behavior
@export var glyph: String = "A" : set = _set_glyph
@export_enum("char", "backspace", "enter") var role: String = "char"
@export_enum("normal", "valid", "disabled") var state: String = "normal" : set = _set_state

# Look & feel
@export var radius: int = 10
@export var padding: int = 3                   # lower = smaller button
@export var key_font_size: int = 128             # lower = smaller text
@export var color_face: Color     = Color(0.851, 0.710, 0.541, 1.0)
@export var color_text: Color     = Color(0.353, 0.180, 0.102, 1.0)
@export var color_valid: Color    = Color(0.569, 0.769, 0.424, 1.0)
@export var color_disabled: Color = Color(0.431, 0.337, 0.294, 1.0)

func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	text = glyph
	_apply_state()
	if Engine.is_editor_hint():
		queue_redraw()

func _set_glyph(v: String) -> void:
	glyph = v
	text = glyph
	if Engine.is_editor_hint():
		queue_redraw()

func _set_state(v: String) -> void:
	state = v
	_apply_state()
	if Engine.is_editor_hint():
		queue_redraw()

func _apply_state() -> void:
	var base_col: Color = color_face
	if state == "valid":
		base_col = color_valid
	elif state == "disabled":
		base_col = color_disabled

	var sb: StyleBoxFlat = _make_style(base_col, radius, state == "disabled")
	disabled = (state == "disabled")

	add_theme_stylebox_override("normal", sb)
	add_theme_stylebox_override("hover", sb)
	add_theme_stylebox_override("pressed", sb)
	add_theme_color_override("font_color", color_text)
	add_theme_font_size_override("font_size", key_font_size)
	add_theme_constant_override("outline_size", 0)

func _make_style(col: Color, r: int, disabled_flag: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.corner_radius_top_left = r
	s.corner_radius_top_right = r
	s.corner_radius_bottom_left = r
	s.corner_radius_bottom_right = r
	s.set_border_width_all(1)
	s.border_color = col.lightened(0.25)
	if not disabled_flag:
		s.shadow_size = 3
		s.shadow_color = Color(0, 0, 0, 0.28)
		s.shadow_offset = Vector2(0, 2)
	s.set_content_margin_all(padding)  # main contributor to minimum size
	return s

func _pressed() -> void:
	tapped.emit(glyph, role)
