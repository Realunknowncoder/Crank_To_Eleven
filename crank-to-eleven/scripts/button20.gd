extends Button

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	disabled = true
	var tree := get_tree()
	var layer := CanvasLayer.new()
	layer.layer = 128
	var rect := ColorRect.new()
	rect.color = Color.BLACK
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.pivot_offset = get_viewport_rect().size * 0.5
	rect.scale = Vector2.ZERO
	rect.rotation = -PI * 0.5
	layer.add_child(rect)
	tree.root.add_child(layer)

	var tween := tree.create_tween().set_parallel(true)
	tween.tween_property(rect, "scale", Vector2.ONE * 1.5, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(rect, "rotation", 0.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tween.finished

	tree.change_scene_to_file("res://scenes/level-1.tscn")

	var out_tween := tree.create_tween().set_parallel(true)
	out_tween.tween_property(rect, "scale", Vector2.ZERO, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	out_tween.tween_property(rect, "rotation", PI * 0.5, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await out_tween.finished
	layer.queue_free()
