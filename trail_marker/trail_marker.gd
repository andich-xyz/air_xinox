class_name TrailMarker
extends Node3D

const DEFAULT_COLOR: Color = Color.BISQUE
const TRIGGERED_COLOR: Color = Color.RED
var previous_neighbor: TrailMarker
var next_neighbor: TrailMarker
@onready var mateial: StandardMaterial3D = $MeshInstance3D.material_override as StandardMaterial3D
@onready var timer: Timer = $Timer


func _ready() -> void:
	mateial.albedo_color = DEFAULT_COLOR


func _on_area_3d_body_entered(_body: Node3D) -> void:
	trigger()


func trigger() -> void: 
	mateial.albedo_color = TRIGGERED_COLOR
	timer.start()


func _on_timer_timeout() -> void:
	if previous_neighbor:
		previous_neighbor.trigger()
	if next_neighbor:
		next_neighbor.trigger()
