# res://Tesselune/scripts/Grid.gd
extends Node2D

@export var cols: int = 6
@export var rows: int = 6
@export var cell: int = 100

const TILE_SCENE: PackedScene = preload("res://Tesselune/scenes/Tile.tscn")  # or res://Tesselune/scenes/Tile.tscn

func _ready() -> void:
	for y in range(rows):
		for x in range(cols):
			var t := TILE_SCENE.instantiate() as ColorRect
			t.grid_pos = Vector2i(x, y)
			t.position = Vector2(x * cell, y * cell)
			add_child(t)

	var view := get_viewport_rect().size
	position = view * 0.5 - Vector2(cols * cell, rows * cell) * 0.5
