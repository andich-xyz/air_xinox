class_name Enemy
extends RigidBody3D


@export var speed: float = 5.0


func _ready() -> void:
	var direction: Vector3 = Vector3(randf() - 0.5, 0.0, randf() - 0.5).normalized()
	linear_velocity = direction * speed
	#contact_monitor = true
	#max_contacts_reported = 1
	#body_entered.connect(_on_body_entered)


#func _on_body_entered(body: Node) -> void:
	#print(1)
	#linear_velocity = linear_velocity.bounce(Vector3.BACK)


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	state.linear_velocity = state.linear_velocity.normalized() * speed * Vector3(1,0,1)
	#if state.get_contact_count() == 0:
		#return
	#var contact_normal: Vector3 = state.get_contact_local_normal(0)
	#print(contact_normal)
	#print(state.linear_velocity)
	#state.linear_velocity = state.linear_velocity.reflect(contact_normal)
	#print(state.linear_velocity)
