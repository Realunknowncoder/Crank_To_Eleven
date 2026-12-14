extends Area2D

var entered: bool = false
var enterer: Node2D
var fly: bool = false

func _physics_process(_delta: float) -> void:
	if entered and fly and is_instance_valid(enterer):
		if "velocity" in enterer:
			enterer.velocity= Vector2.ZERO
			enterer.velocity = Vector2(250, 0)
			

func _on_body_entered(body: Node2D) -> void:
	if "velocity" in body:
		entered = true
		enterer = body
		fly = true
		$Timer.start()
		
		if body is RigidBody2D:
			body.gravity_scale = 0.0

func _on_timer_timeout() -> void:
	if is_instance_valid(enterer) and enterer is RigidBody2D:
		enterer.gravity_scale = 1.0
		
	entered = false
	fly = false
