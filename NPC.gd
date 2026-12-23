extends Node3D

var anim: AnimationPlayer
var anim_names := {}
var current_animation := ""
var wave_timer := 5.0

func _ready() -> void:
	anim = _find_anim_player(self)
	if anim:
		for name in anim.get_animation_list():
			anim_names[String(name).to_lower()] = StringName(name)
		_play("idle")

func _process(delta: float) -> void:
	if not anim:
		return
	wave_timer -= delta
	if wave_timer <= 0.0:
		_play("wave")
		wave_timer = 13.0

func _find_anim_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root
	for child in root.get_children():
		var found := _find_anim_player(child)
		if found:
			return found
	return null

func _play(key: String) -> void:
	if not anim_names.has(key):
		return
	var actual: StringName = anim_names[key]
	if String(actual) != current_animation:
		current_animation = String(actual)
		anim.play(actual)
		if key == "wave":
			anim.animation_finished.connect(_on_animation_finished, CONNECT_ONE_SHOT)

func _on_animation_finished(_name: StringName) -> void:
	current_animation = ""
	_play("idle")
