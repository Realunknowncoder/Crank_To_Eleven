extends Area2D

@onready var static_body_2d = $StaticBody2D
@onready var sprite_2d = $Sprite2D

var waiting_to_regen := false

func _physics_process(_delta: float) -> void:
	if waiting_to_regen and not has_overlapping_bodies():
		regen()

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and visible and $hold.is_stopped():
		$hold.start()

func _on_body_exited(_body: Node2D) -> void:
	if waiting_to_regen and not has_overlapping_bodies():
		regen()

func _on_hold_timeout() -> void:
	visible = false
	$release.start()
	$Click2.play()
	$StaticBody2D/CollisionShape2D.disabled = true

func _on_release_timeout() -> void:
	$CPUParticles2D.emitting = true
	if has_overlapping_bodies():
		waiting_to_regen = true
	else:
		regen()

func regen() -> void:
	waiting_to_regen = false
	visible = true
	$StaticBody2D/CollisionShape2D.disabled = false
