class_name GameMode
extends Node


@export var level_datas: Array[LevelData]
@onready var level_editor: CSGPolygonEdit = %LevelEditor
var current_level: int = 0


func _ready() -> void:
	await owner.ready
	if level_datas.is_empty():
		push_error("LevelData not specified")
		return
	switch_level(level_datas[current_level])
	level_editor.hide()


func switch_level(level_data: LevelData) -> void:
	level_editor.polygon = level_data.level_area_geometry
	level_editor.set_defatult_polygon.call()
	level_editor.create_border.call()
	level_editor.create_border_collision.call()



func _on_player_trail_closed(trail_curve: Curve) -> void:
	pass
