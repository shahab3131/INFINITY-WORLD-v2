extends Node3D

const KNIGHT = preload("res://characters/blocky_03_knight.glb")
const PRINCESS = preload("res://characters/blocky_19_princess.glb")
const PLAYER_SCRIPT = preload("res://Player.gd")
const NPC_SCRIPT = preload("res://NPC.gd")

var player_body: CharacterBody3D
var npc_root: Node3D
var camera: Camera3D
var selection_layer: CanvasLayer

func _ready() -> void:
	_build_world()
	_show_selection()

func _build_world() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.27, 0.43, 0.25)
	plane.material = mat
	ground.mesh = plane
	add_child(ground)

	var ground_body := StaticBody3D.new()
	var ground_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 0.2, 60)
	ground_shape.shape = box
	ground_shape.position.y = -0.1
	ground_body.add_child(ground_shape)
	add_child(ground_body)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.22, 0.45, 0.78)
	sky_mat.sky_horizon_color = Color(0.65, 0.82, 0.94)
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.7, 0.7)
	world_env.environment = env
	add_child(world_env)

func _show_selection() -> void:
	selection_layer = CanvasLayer.new()
	add_child(selection_layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-210, -125)
	panel.size = Vector2(420, 250)
	selection_layer.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "INFINITY WORLD"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Choose your hero — the other character becomes an NPC"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(subtitle)

	var knight_button := Button.new()
	knight_button.text = "Play as Knight"
	knight_button.custom_minimum_size = Vector2(0, 48)
	knight_button.pressed.connect(func(): _start_game(true))
	layout.add_child(knight_button)

	var princess_button := Button.new()
	princess_button.text = "Play as Princess"
	princess_button.custom_minimum_size = Vector2(0, 48)
	princess_button.pressed.connect(func(): _start_game(false))
	layout.add_child(princess_button)

func _start_game(choose_knight: bool) -> void:
	if is_instance_valid(selection_layer):
		selection_layer.queue_free()

	player_body = CharacterBody3D.new()
	player_body.name = "Player"
	player_body.set_script(PLAYER_SCRIPT)
	var capsule := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.35
	capsule_shape.height = 1.8
	capsule.shape = capsule_shape
	capsule.position.y = 0.9
	player_body.add_child(capsule)

	var player_scene: PackedScene = KNIGHT if choose_knight else PRINCESS
	var npc_scene: PackedScene = PRINCESS if choose_knight else KNIGHT
	var player_model := player_scene.instantiate()
	player_model.name = "HeroModel"
	player_body.add_child(player_model)
	player_model.position = Vector3.ZERO
	add_child(player_body)

	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0, 4.0, 7.0)
	camera.look_at_from_position(Vector3(0, 4.0, 7.0), Vector3(0, 1.0, 0), Vector3.UP)
	player_body.add_child(camera)
	camera.current = true

	npc_root = Node3D.new()
	npc_root.name = "NPC"
	npc_root.set_script(NPC_SCRIPT)
	npc_root.position = Vector3(3.0, 0.0, -2.0)
	var npc_model := npc_scene.instantiate()
	npc_model.name = "NPCModel"
	npc_root.add_child(npc_model)
	add_child(npc_root)

	_show_controls_hint()

func _show_controls_hint() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.position = Vector2(16, 16)
	label.text = "WASD: Move   Shift: Run   Space: Jump\nQ: Wave   E: Punch   C: Cheer   T: Dance   K: Death"
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(label)
