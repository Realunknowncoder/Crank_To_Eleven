extends CharacterBody2D

const SPEED = 300.0
const ACCELERATION = 1500.0
const FRICTION = 1200.0
const AIR_RESISTANCE = 200.0
const JUMP_VELOCITY = -500.0
const JUMP_RELEASE_MULTIPLIER = 0.3
const COYOTE_TIME = 0.15
const JUMP_BUFFER_TIME = 0.15
const MAX_JUMPS = 11

@export var use_jump_counter: bool = false

@onready var camera: Camera2D = $Camera2D
@onready var deadzone_area: Area2D = $Area2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var panel = $Camera2D/Panel
@onready var label_2: Label =$Camera2D/Label2
@onready var particles: CPUParticles2D = $CPUParticles2D

static var play_spawn_anim: bool = false

var is_following := false
var is_dead := false
var is_spawning := false
var jump_count: int = 0
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var shake_strength: float = 0.0
var shake_fade: float = 5.0
var _last_gravity_dir: int = 0
var _base_particle_gravity_y: float = 0.0
var _base_particle_dir_y: float = 0.0


func _ready() -> void:
	deadzone_area.top_level = true
	deadzone_area.global_position = global_position
	camera.top_level = true
	camera.global_position = global_position
	camera.ignore_rotation = false
	floor_stop_on_slope = false
	floor_snap_length = 16.0
	platform_floor_layers = 0xFFFFFFFF
	platform_on_leave = PLATFORM_ON_LEAVE_ADD_VELOCITY
	_base_particle_gravity_y = particles.gravity.y
	_base_particle_dir_y = particles.direction.y
	label_2.visible = use_jump_counter
	_sync_gravity_direction()
	if play_spawn_anim:
		play_spawn_anim = false
		_play_spawn_effect()


func _play_spawn_effect() -> void:
	is_spawning = true
	var target_scale := scale
	scale = Vector2.ZERO
	rotation = TAU
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", target_scale, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween.finished
	is_spawning = false


func _sync_gravity_direction() -> void:
	var dir: int = Global.gravity_direction
	if dir != _last_gravity_dir:
		_last_gravity_dir = dir
		up_direction = Vector2(0, -dir)
		animated_sprite_2d.position.y = abs(animated_sprite_2d.position.y) * dir
		var target_rot: float = 180.0 if dir == -1 else 0.0
		create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).tween_property(camera, "rotation_degrees", target_rot, 0.35)
		particles.gravity.y = _base_particle_gravity_y * dir
		particles.direction.y = _base_particle_dir_y * dir
		is_following = true


func _physics_process(delta: float) -> void:
	_sync_gravity_direction()
	_process_shake(delta)
	label_2.visible = use_jump_counter
	label_2.text = "jumps_left :" + str(MAX_JUMPS - jump_count)

	if is_dead or is_spawning:
		return

	var grav_dir: int = Global.gravity_direction
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer -= delta

	velocity += get_gravity() * grav_dir * delta

	if Input.is_action_just_pressed("jump"):
		$Click1.play()
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer -= delta

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		if use_jump_counter:
			jump_count += 1
			if jump_count > MAX_JUMPS:
				label_2.text = "jumps_left :-1"
				_die()
				return
		velocity.y = JUMP_VELOCITY * grav_dir

	if Input.is_action_just_released("jump") and (velocity.y * grav_dir) < 0.0:
		velocity.y *= JUMP_RELEASE_MULTIPLIER
		$Click1.play()

	var direction := Input.get_axis("left", "right") * grav_dir
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	else:
		var current_friction = FRICTION if is_on_floor() else AIR_RESISTANCE
		velocity.x = move_toward(velocity.x, 0.0, current_friction * delta)

	move_and_slide()
	_update_animations(direction)

	if is_following:
		camera.global_position = camera.global_position.lerp(global_position, 5.0 * delta)
		deadzone_area.global_position = camera.global_position
		if camera.global_position.distance_to(global_position) < 10.0:
			is_following = false


func _update_animations(direction: float) -> void:
	if direction != 0:
		animated_sprite_2d.flip_h = (direction * Global.gravity_direction) < 0

	animated_sprite_2d.flip_v = (Global.gravity_direction == -1)

	if not is_on_floor():
		var moving_up_relative: bool = (velocity.y * Global.gravity_direction) < 0
		if moving_up_relative:
			animated_sprite_2d.play("jump")
		else:
			animated_sprite_2d.play("fall")
	else:
		if direction != 0:
			animated_sprite_2d.play("move")
		else:
			animated_sprite_2d.play("idle")


func apply_shake(strength: float) -> void:
	shake_strength = strength


func _process_shake(delta: float) -> void:
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0.0, shake_fade * delta)
		camera.offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	else:
		camera.offset = Vector2.ZERO


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == self:
		is_following = true


func _die() -> void:
	is_dead = true
	Global.has_key=false
	Global.gravity_direction = 1
	velocity = Vector2.ZERO
	$"8Bit2".play()
	animated_sprite_2d.visible = false
	particles.emitting = true
	apply_shake(15.0)
	if panel != null:
		panel.visible = true
		panel.modulate.a = 1.0
		panel.z_index = 100
		panel.move_to_front()
