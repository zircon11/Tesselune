extends Control
class_name LetterSlot

@export var number: int = 0
@export var is_space: bool = false

signal slot_selected(slot: LetterSlot)

# Use tolerant lookups (won’t throw if temporarily missing)
@onready var letter_lbl: Label = get_node_or_null("Panel/Letter") as Label
@onready var number_lbl: Label = get_node_or_null("Panel/Number") as Label

func _ready() -> void:
	# If this slot represents a space, keep it inert/blank.
	if is_space:
		if letter_lbl: letter_lbl.text = ""
		if number_lbl: number_lbl.text = ""
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		return

	mouse_filter = Control.MOUSE_FILTER_PASS

	if number_lbl:
		number_lbl.text = str(number)
	else:
		push_warning("LetterSlot: missing node Panel/Number")

	if letter_lbl:
		letter_lbl.text = "_"
	else:
		push_warning("LetterSlot: missing node Panel/Letter")

func set_char(c: String) -> void:
	if not is_space and letter_lbl:
		letter_lbl.text = c

func clear() -> void:
	if not is_space and letter_lbl:
		letter_lbl.text = "_"

func _gui_input(event: InputEvent) -> void:
	if not is_space and event is InputEventMouseButton and event.pressed:
		emit_signal("slot_selected", self)
