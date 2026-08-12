class_name Player
extends CharacterBody3D


signal trail_started
signal trail_closed(trail_curve: Curve)
signal direction_changed
var speed = 5.0
var ray_cast_hit_floor: bool
var direction: Vector3
var can_stop: bool = true
var trail_active: bool = false
var trail_csg_polygons: Array[CSGPolygon3D]
var trail_collision_polygons: Array[CollisionPolygon3D]
@onready var ray_cast: RayCast3D = $RayCast3D
@onready var trail_path: Path3D = $TrailPath
@onready var enemy_area_3d: Area3D = $EnemyArea3D

func _ready() -> void:
	direction_changed.connect(_on_direction_changed)
	trail_started.connect(_on_trail_started)
	trail_closed.connect(_on_trail_closed)


func _physics_process(_delta: float) -> void:
	move_and_slide()
	
	_process_raycast()
	
	if not trail_active:
		return
	trail_path.curve.set_point_position(trail_path.curve.point_count - 1, position)
	trail_csg_polygons[-1].depth = maxf(0.001, trail_csg_polygons[-1].global_position.distance_to(position))
	trail_collision_polygons[-1].depth = trail_csg_polygons[-1].depth
	trail_collision_polygons[-1].position.z = trail_collision_polygons[-1].depth / 2.0


func _unhandled_input(event: InputEvent) -> void:
	var previous_direction: Vector3 = direction
	if not (event.is_action_pressed(&"move_left") or \
		event.is_action_pressed(&"move_backward") or \
		event.is_action_pressed(&"move_right") or \
		event.is_action_pressed(&"move_forward")):
			return
	var input_dir: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_backward")
	var new_direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if not (not can_stop and new_direction.is_zero_approx()) \
		and direction.dot(new_direction) == 0:
		direction = new_direction
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
	get_viewport().set_input_as_handled()
	if (not previous_direction == new_direction \
		and not previous_direction.is_zero_approx()) \
		and previous_direction.dot(new_direction) <= 0.05:
		direction_changed.emit()


func _process_raycast() -> void: 
	if not ray_cast.is_colliding():
		return
	var collider: Object = ray_cast.get_collider()
	var collider_layer: int = collider.get("collision_layer")
	if collider_layer == 16: #Floor
		if not ray_cast_hit_floor:
			ray_cast_hit_floor = true
			trail_started.emit()
	elif collider_layer == 2: #Border
		if ray_cast_hit_floor:
			trail_closed.emit(trail_path.curve)
			ray_cast_hit_floor = false


func _on_direction_changed() -> void:
	if not trail_active:
		return
	trail_path.curve.add_point(position)
	var _csg_polygon_3d: CSGPolygon3D = add_trail_csg_polygon_3d()
	var _collision_polygon_3d: CollisionPolygon3D = add_trail_collision()


func _on_trail_started() -> void:
	can_stop = false
	trail_active = true
	trail_path.curve = Curve3D.new()
	trail_path.curve.add_point(position)
	trail_path.curve.add_point(position)
	var _csg_polygon_3d: CSGPolygon3D = add_trail_csg_polygon_3d()
	var _collision_polygon_3d: CollisionPolygon3D = add_trail_collision()


func _on_trail_closed(_trail_curve: Curve) -> void:
	can_stop = true
	trail_active = false
	trail_path.curve = null
	for csg_polygon_3d: CSGPolygon3D in trail_csg_polygons:
		csg_polygon_3d.queue_free()
	trail_csg_polygons.clear()
	for collision_polygon_3d: CollisionPolygon3D in trail_collision_polygons:
		collision_polygon_3d.queue_free()
	trail_collision_polygons.clear()


func add_trail_csg_polygon_3d() -> CSGPolygon3D:
	var csg_polygon_3d: CSGPolygon3D = CSGPolygon3D.new()
	csg_polygon_3d.polygon = PackedVector2Array([
		Vector2(-0.05, -0.05),
		Vector2(-0.05,  0.5 ),
		Vector2( 0.05,  0.5 ),
		Vector2( 0.05, -0.05)
	])
	csg_polygon_3d.rotation = Basis.looking_at(direction).get_euler()
	csg_polygon_3d.depth = 0.001
	trail_path.add_child(csg_polygon_3d)
	csg_polygon_3d.global_position = position
	trail_csg_polygons.append(csg_polygon_3d)
	csg_polygon_3d.position.y += -0.5
	return csg_polygon_3d


func add_trail_collision() -> CollisionPolygon3D:
	var collision_polygon_3d: CollisionPolygon3D = CollisionPolygon3D.new()
	collision_polygon_3d.polygon = PackedVector2Array([
		Vector2(-0.05, -0.05),
		Vector2(-0.05,  0.5 ),
		Vector2( 0.05,  0.5 ),
		Vector2( 0.05, -0.05)
	])
	collision_polygon_3d.rotation = Basis.looking_at(direction).get_euler()
	collision_polygon_3d.depth = 0.001
	enemy_area_3d.add_child(collision_polygon_3d)
	collision_polygon_3d.global_position = position
	trail_collision_polygons.append(collision_polygon_3d)
	collision_polygon_3d.position.y += -0.5
	collision_polygon_3d.position.z += collision_polygon_3d.depth / 2.0
	return collision_polygon_3d


#TODO destroy player
func _on_enemy_area_3d_body_entered(body: Node3D) -> void:
	print(body.name)
