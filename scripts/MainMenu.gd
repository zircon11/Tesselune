extends Control

@onready var play_btn: Button  = get_node_or_null("Center/VBox/PlayLevelBtn") as Button
@onready var daily_btn: Button = get_node_or_null("Center/VBox/DailyBtn")   as Button
@onready var GS: Node          = get_node("/root/GameState")

func _ready() -> void:
	assert(play_btn != null,  "PlayLevelBtn not found at Center/VBox/PlayLevelBtn")
	assert(daily_btn != null, "DailyBtn not found at Center/VBox/DailyBtn")

	var lvl:int = GS.current_level_id
	play_btn.text = "Play Level %d" % lvl
	play_btn.pressed.connect(_on_play)

	daily_btn.text = "Daily Challenge"
	daily_btn.pressed.connect(_on_daily)

func _on_play() -> void:
	GS.start_story_level(GS.current_level_id)
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_daily() -> void:
	get_tree().change_scene_to_file("res://scenes/DailyChallenge.tscn")
