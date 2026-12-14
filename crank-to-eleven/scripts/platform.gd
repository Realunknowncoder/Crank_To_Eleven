extends AnimatableBody2D

@onready var animatable_body_2d_2: AnimatableBody2D = $"../AnimatableBody2D2"
@onready var animatable_body_2d: AnimatableBody2D = $"."
@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"

func _ready() -> void:
	animatable_body_2d.sync_to_physics = true
	if animatable_body_2d_2:
		animatable_body_2d_2.sync_to_physics = true
	if animation_player:
		animation_player.callback_mode_process = AnimationPlayer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
