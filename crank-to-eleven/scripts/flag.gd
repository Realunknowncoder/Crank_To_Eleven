extends Area2D

@export_file("*.tscn") var scenes: Array[String] = []
var entered: bool = false
var target_body: Node2D = null
var is_transitioning: bool = false

func _physics_process(_delta: float) -> void:
	if entered and not is_transitioning and Input.is_action_just_pressed("in"):
		if scenes.is_empty():
			return
		
		is_transitioning = true
		Global.gear_rotation += 30
		Global.turns += 1
		Global.gravity_direction=1
		
		if target_body:
			target_body.play_spawn_anim = true
			target_body.set_physics_process(false)
			var tween := create_tween().set_parallel(true)
			tween.tween_property(target_body, "global_position", global_position, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
			tween.tween_property(target_body, "scale", Vector2.ZERO, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.tween_property(target_body, "rotation", TAU, 0.35)
			await tween.finished

			
		Global.current_level_index = (Global.current_level_index + 1) % scenes.size()
		get_tree().change_scene_to_file(scenes[Global.current_level_index])

func _on_body_entered(body: Node2D) -> void:
	entered = true
	target_body = body

func _on_body_exited(body: Node2D) -> void:
	if body == target_body:
		entered = false
		target_body = null
