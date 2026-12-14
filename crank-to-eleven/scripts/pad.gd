extends Area2D

@onready var animated_sprite_2d = $AnimatedSprite2D



func _on_body_entered(body):
	animated_sprite_2d.play("pressed")
	body.velocity.y=0
	body.velocity.y+=-900
	$Click1.play()


func _on_body_exited(_body):
	animated_sprite_2d.play("pushed")
