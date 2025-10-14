extends ColorRect
@export var grid_pos: Vector2i

var _selected := false
const BASE  := Color(0.25, 0.28, 0.34, 1.0)
const ACTIVE := Color(0.40, 0.85, 0.60, 1.0)

func _ready() -> void:
	pivot_offset = size / 2
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _on_mouse_entered() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.05, 1.05), 0.08)

func _on_mouse_exited() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ONE, 0.08)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_selected = !_selected
		color = ACTIVE if _selected else BASE
