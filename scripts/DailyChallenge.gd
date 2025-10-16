extends Control

const MAIN_MENU_SCENE := "res://scenes/MainMenu.tscn"

@onready var title_lbl: Label   = get_node_or_null("Center/VBox/Title") as Label
@onready var start_btn: Button  = get_node_or_null("Center/VBox/StartDaily") as Button
@onready var back_btn: Button   = get_node_or_null("BackBtn") as Button
@onready var GS: Node           = get_node("/root/GameState")

var today_str: String = ""

func _ready() -> void:
	assert(title_lbl != null, "Title not found at Center/VBox/Title")
	assert(start_btn != null, "StartDaily not found at Center/VBox/StartDaily")
	if back_btn:
		back_btn.pressed.connect(_go_back)

	var dt := Time.get_datetime_dict_from_system()
	today_str = "%04d-%02d-%02d" % [dt.year, dt.month, dt.day]
	title_lbl.text = "Daily Challenge — %s" % today_str
	start_btn.pressed.connect(_on_start)

func _on_start() -> void:
	GS.start_daily_challenge()
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _go_back() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _unhandled_input(event: InputEvent) -> void:
	# Android back / ESC maps to ui_cancel by default
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_go_back()
