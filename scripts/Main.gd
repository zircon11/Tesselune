# res://scripts/Main.gd
extends Node2D

const GRID_SCENE: PackedScene = preload("res://Tesselune/scenes/Grid.tscn")  # <-- adjust path if yours is res://Tesselune/scenes/...

func _ready() -> void:
	var grid: Node2D = GRID_SCENE.instantiate()
	add_child(grid)
