extends Line2D

@export var max_points: int = 30
@export var decay_speed: float = 0.02 # Seconds between removing old points

var timer: float = 0.0

func _ready() -> void:
	top_level = true
	clear_points()

func _process(delta: float) -> void:
	var player = get_parent()
	if not player:
		return
	
	add_point(player.global_position)
	
	while get_point_count() > max_points:
		remove_point(0)
	
	timer += delta
	if timer >= decay_speed:
		timer = 0.0
		if get_point_count() > 0:
			remove_point(0)
