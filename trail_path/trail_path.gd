class_name TrailPath
extends Path3D


const TRAIL_MARKER: PackedScene = preload("uid://do167jthbpkye")
var last_trail_marker: TrailMarker
var trail_marker_count: int = 0


func spawn_trail_marker(marker_position: Vector3) -> void:
	var trail_marker: TrailMarker = TRAIL_MARKER.instantiate()
	if last_trail_marker:
		last_trail_marker.next_neighbor = trail_marker
		trail_marker.previous_neighbor = last_trail_marker
	last_trail_marker = trail_marker
	get_tree().root.add_child(trail_marker)
	trail_marker_count += 1
	trail_marker.global_position = marker_position
