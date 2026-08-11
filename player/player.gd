class_name Player
extends CharacterBody3D


signal trail_started
signal trail_closed
signal direction_changed
@export var trail_marker_interval: float = 0.1
var speed = 5.0
var ray_cast_hit_floor: bool
var direction: Vector3
var can_stop: bool = true
var trail_active: bool = false
var last_point: int = 0
@onready var ray_cast: RayCast3D = $RayCast3D
@onready var trail_path: TrailPath = $TrailPath


func _physics_process(_delta: float) -> void:
	_handle_movement()
	move_and_slide()
	
	_process_raycast()
	
	if not trail_active:
		return
	trail_path.curve.set_point_position(last_point, position)
	_process_path_length()


func _handle_movement() -> void:
	var input_dir: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_backward")
	var new_direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if (not direction == new_direction \
		and not direction.is_zero_approx() \
		and not new_direction.is_zero_approx()) \
		and direction.dot(new_direction) == 0:
		direction_changed.emit()
	if not (not can_stop and new_direction.is_zero_approx()) \
		and direction.dot(new_direction) == 0:
		direction = new_direction
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)


func _process_raycast() -> void: 
	if not ray_cast.is_colliding():
		return
	var collider: Object = ray_cast.get_collider()
	var collider_layer: int = collider.get("collision_layer")
	if collider_layer == 2: #Border
		if ray_cast_hit_floor:
			trail_closed.emit()
			ray_cast_hit_floor = false
	elif collider_layer == 16: #Floor
		if not ray_cast_hit_floor:
			ray_cast_hit_floor = true
			trail_started.emit()


func _on_trail_closed() -> void:
	can_stop = true
	trail_active = false
	get_tree().call_group("trail_marker", "queue_free")
	trail_path.curve = null


func _on_direction_changed() -> void:
	if not trail_active:
		return
	trail_path.curve.add_point(position)
	last_point += 1


func _on_trail_started() -> void:
	can_stop = false
	trail_active = true
	trail_path.curve = Curve3D.new()
	trail_path.curve.add_point(position)
	trail_path.curve.add_point(position)
	trail_path.spawn_trail_marker(position)
	last_point = 1


func _process_path_length() -> void: 
	var supposed_marker_count: int = 1 + int(trail_path.curve.get_baked_length() / trail_marker_interval)
	if supposed_marker_count > trail_path.trail_marker_count:
		trail_path.spawn_trail_marker(position)
