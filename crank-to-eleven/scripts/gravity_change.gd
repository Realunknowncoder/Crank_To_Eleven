extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if not (body is CharacterBody2D):
		return
	if "is_dead" in body and body.is_dead:
		return

	if body.has_meta("is_flipping") and body.get_meta("is_flipping"):
		return

	if Global.gravity_direction == 1:
		Global.gravity_direction = -1
		body.velocity.y -= 1000.0
		animate_gravity_flip(body, 180.0)
	elif Global.gravity_direction == -1:
		Global.gravity_direction = 1
		body.velocity.y += 1000.0
		animate_gravity_flip(body, 0.0)

func animate_gravity_flip(body: Node2D, target_angle: float) -> void:
	body.set_meta("is_flipping", true)
	
	var tween := create_tween().set_parallel(true)
	
	tween.tween_property(body, "rotation_degrees", target_angle, 0.25)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)
		
	tween.tween_property(body, "scale", Vector2(0.7, 1.35), 0.12)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)
		
	tween.chain().tween_property(body, "scale", Vector2(1.0, 1.0), 0.13)\
		.set_trans(Tween.TRANS_BOUNCE)\
		.set_ease(Tween.EASE_OUT)

	tween.finished.connect(func(): body.set_meta("is_flipping", false))


	if body.has_method("_sync_gravity_direction"):
		body._sync_gravity_direction()

	print(Global.gravity_direction)
