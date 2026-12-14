extends Area2D

var entered = false
var enterer: CharacterBody2D
var bounce_tween: Tween

func _process(delta):
	if Input.is_action_just_pressed("jump") and entered == true:
		enterer.velocity.y = -800 * Global.gravity_direction
		$"8Bit1".play()
		_play_bounce_tween()

func _play_bounce_tween() -> void:
	if bounce_tween and bounce_tween.is_running():
		bounce_tween.kill()
	
	bounce_tween = create_tween()
	bounce_tween.tween_property($Sprite2D, "scale", Vector2(1.3, 0.7), 0.05)
	bounce_tween.tween_property($Sprite2D, "scale", Vector2(0.8, 1.3), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	bounce_tween.tween_property($Sprite2D, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _on_body_entered(body: Node2D):
	if body is CharacterBody2D:
		entered = true
		enterer = body

func _on_body_exited(body: Node2D):
	if body == enterer:
		entered = false
		enterer = null
