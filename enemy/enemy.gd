class_name Enemy
extends RigidBody3D


@export var speed: float = 5.0


func _ready() -> void:
	var direction: Vector3 = Vector3(randf() - 0.5, 0.0, randf() - 0.5).normalized()
	linear_velocity = direction * speed


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	state.linear_velocity = state.linear_velocity.normalized() * speed * Vector3(1,0,1)
