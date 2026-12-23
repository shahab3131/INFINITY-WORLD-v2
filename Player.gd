extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 8.0
@export var jump_velocity := 5.0
@export var acceleration := 18.0
@export var turn_speed := 10.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var anim: AnimationPlayer
var anim_names := {}
var current_animation := ""
var special_animation := false

func _ready() -> void:
	anim = _find_anim_player(self)
	if anim:
		for name in anim.get_animation_list():
			anim_names[String(name).to_lower()] = StringName(name)
		anim.animation_finished.connect(_on_animation_finished)
		_play("idle")

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("anim_wave"): _play_special("wave")
	elif Input.is_action_just_pressed("anim_punch"): _play_special("punch")
	elif Input.is_action_just_pressed("anim_cheer"): _play_special("cheer")
	elif Input.is_action_just_pressed("anim_dance"): _play_special("dance")
	elif Input.is_action_just_pressed("anim_death"): _play_special("death")

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var cam := get_viewport().get_camera_3d()
	var direction := Vector3.ZERO
	if cam:
		direction = cam.global_basis.x * input_dir.x + cam.global_basis.z * input_dir.y
	else:
		direction = Vector3(input_dir.x, 0.0, input_dir.y)
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		direction = direction.normalized()

	var running := Input.is_action_pressed("run")
	var speed := run_speed if running else walk_speed
	var control := acceleration if is_on_floor() else acceleration * 0.3
	velocity.x = move_toward(velocity.x, direction.x * speed, control * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, control * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
		_play("jump")

	if direction.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), turn_speed * delta)

	move_and_slide()

	if not special_animation:
		if not is_on_floor():
			_play("fall" if velocity.y < 0.0 else "jump")
		elif direction.length_squared() > 0.01:
			_play("run" if running else "walk")
		else:
			_play("idle")

func _find_anim_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root
	for child in root.get_children():
		var found := _find_anim_player(child)
		if found:
			return found
	return null

func _play(key: String) -> void:
	if not anim or not anim_names.has(key):
		return
	var actual: StringName = anim_names[key]
	if String(actual) != current_animation:
		current_animation = String(actual)
		anim.play(actual)

func _play_special(key: String) -> void:
	if not anim_names.has(key):
		return
	special_animation = true
	_play(key)

func _on_animation_finished(_name: StringName) -> void:
	special_animation = false
	current_animation = ""
