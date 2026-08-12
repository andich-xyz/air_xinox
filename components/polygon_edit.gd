@tool
class_name CSGPolygonEdit
extends CSGPolygon3D


@export_tool_button("Set Default") var set_defatult_polygon: Callable = _set_default_polygon
@export_tool_button("Create Border") var create_border: Callable = _create_border
@export_tool_button("Create Border Collision") var create_border_collision: Callable = _create_border_collision
@export var offset: float = 0.0:
	set = set_offset
var default_polygon: PackedVector2Array
@onready var floor_combiner: CSGCombiner3D = %Floor
@onready var border_union: CSGCombiner3D = %BorderUnion
@onready var border_subtraction: CSGCombiner3D = %BorderSubtraction
@onready var border_sub_subtraction: CSGCombiner3D = %BorderSubSubtraction
@onready var border_collision_union: CSGCombiner3D = %BorderCollisionUnion
@onready var border_collision_subtraction: CSGCombiner3D = %BorderCollisionSubtraction
var csg_floor: CSGPolygon3D
var border_outer: CSGPolygon3D
var border_inner: CSGPolygon3D
var csg_border_collision_outer: CSGPolygon3D
var csg_border_collision_inner: CSGPolygon3D


func _ready() -> void:
	default_polygon = polygon
	csg_floor = floor_combiner.get_node_or_null(^"CSGFloor")
	border_outer = border_union.get_node_or_null(^"BorderOuter")
	border_inner = border_subtraction.get_node_or_null(^"BorderInner")
	csg_border_collision_outer = border_collision_subtraction.get_node_or_null(^"CSGBorderCollisionInner")
	csg_border_collision_inner = border_collision_subtraction.get_node_or_null(^"CSGBorderCollisionInner")
	clear_geometry()

func clear_geometry() -> void: 
	free_children(floor_combiner)
	free_children(border_union)
	free_children(border_collision_union)
	free_children(border_collision_subtraction)


func set_offset(_offset: float) -> void:
	offset = _offset
	polygon = _offset_polygon(default_polygon, offset)[0]


func _offset_polygon(_default_polygon: PackedVector2Array, _offset: float) -> Array[PackedVector2Array]:
	var new_polygon: PackedVector2Array = _default_polygon.duplicate()
	new_polygon.append(new_polygon[0])
	return Geometry2D.offset_polygon(
		new_polygon,
		_offset,
		Geometry2D.JOIN_MITER)


func _set_default_polygon() -> void:
	default_polygon = polygon
	offset = 0.0


func _create_border() -> void:
	if not border_union or not border_subtraction:
		return
	if border_inner:
		border_inner.queue_free()
	if border_outer:
		border_outer.queue_free()
	if csg_floor:
		csg_floor.queue_free()
	
	var border_outer_polygon: PackedVector2Array = _offset_polygon(default_polygon, 1.0)[0]
	var border_inner_polygon: PackedVector2Array = default_polygon
	
	border_outer = CSGPolygon3D.new()
	border_inner = CSGPolygon3D.new()
	csg_floor = CSGPolygon3D.new()
	
	border_outer.rotate_x(-PI/2)
	border_inner.rotate_x(-PI/2)
	csg_floor.rotate_x(-PI/2)
	
	border_outer.position.y = 0.5
	border_inner.position.y = 0.6
	
	border_inner.depth = 1.2
	csg_floor.depth = 0.5
	
	border_outer.polygon = border_outer_polygon
	border_inner.polygon = border_inner_polygon
	csg_floor.polygon = border_inner_polygon
	
	border_union.add_child(border_outer)
	border_subtraction.add_child(border_inner)
	floor_combiner.add_child(csg_floor)
	
	var scene_root: Node = get_tree().edited_scene_root
	border_outer.owner = scene_root
	border_inner.owner = scene_root
	csg_floor.owner = scene_root
	
	border_outer.name = "BorderOuter"
	border_inner.name = "BorderInner"
	csg_floor.name = "CSGFloor"


func _create_border_collision() -> void:
	if not border_collision_union \
		or not border_collision_subtraction \
		or not border_inner \
		or not border_outer:
		return
	
	if csg_border_collision_outer:
		csg_border_collision_outer.queue_free()
	if csg_border_collision_inner:
		csg_border_collision_inner.queue_free()
	
	csg_border_collision_outer = border_outer.duplicate()
	csg_border_collision_inner = border_inner.duplicate()
	
	csg_border_collision_inner.polygon = csg_border_collision_outer.polygon
	csg_border_collision_outer.polygon = _offset_polygon(csg_border_collision_outer.polygon, 0.1)[0]
	
	border_collision_union.add_child(csg_border_collision_outer)
	border_collision_subtraction.add_child(csg_border_collision_inner)
	
	var scene_root: Node = get_tree().edited_scene_root
	csg_border_collision_outer.owner = scene_root
	csg_border_collision_inner.owner = scene_root
	
	csg_border_collision_outer.position.y += 1.0
	csg_border_collision_inner.position.y += 1.0
	
	csg_border_collision_outer.depth += 1.0
	csg_border_collision_inner.depth += 1.0
	
	csg_border_collision_outer.name = "CSGBorderCollisionOuter"
	csg_border_collision_inner.name = "CSGBorderCollisionInner"


func free_children(node: Node) -> void:
	for child: Node in node.get_children():
		child.queue_free()


func add_to_border(csg_polygon_3d: CSGPolygon3D) -> void: 
	pass
