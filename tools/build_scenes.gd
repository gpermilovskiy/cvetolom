@tool
extends EditorScript
## Сборка сцен M1.1. Больше НЕ перезаписывает .gd-файлы: логика lives в game_director.gd,
## main.gd — стабильный однострочник. Внешние записи в открытые скрипты исключены.

var _root: Node

func _run() -> void:
	_build_player()
	_build_mannequin()
	_build_main()
	ProjectSettings.set_setting("application/run/main_scene", "res://src/main.tscn")
	ProjectSettings.save()
	EditorInterface.get_resource_filesystem().scan()
	for path in ["res://src/player/player.tscn", "res://src/combat/mannequin.tscn", "res://src/main.tscn"]:
		EditorInterface.reload_scene_from_path(path)
	print("Готово. Жми F5.")

func mk(parent: Node, n: Node) -> Node:
	if String(n.name).is_empty():
		n.name = n.get_class()
	parent.add_child(n)
	n.owner = _root
	return n

func save_scene(path: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(_root)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print("%s -> %s" % [path, "OK" if err == OK else "ОШИБКА %d" % err])
	_root.free()

func _zone(parent: Node, zone_name: String, color: int, pos: Vector3) -> void:
	var area := mk(parent, Area3D.new()) as Area3D
	area.name = zone_name
	area.set_script(load("res://src/combat/weak_zone.gd"))
	area.collision_layer = 4
	area.collision_mask = 0
	area.set("color_id", color)
	area.position = pos
	var zcs := mk(area, CollisionShape3D.new()) as CollisionShape3D
	var ss := SphereShape3D.new()
	ss.radius = 0.18
	zcs.shape = ss
	var ind := mk(area, MeshInstance3D.new()) as MeshInstance3D
	ind.name = "Indicator"
	var sm := SphereMesh.new()
	sm.radius = 0.12
	sm.height = 0.24
	ind.mesh = sm

func _box(parent: Node, box_name: String, size: Vector3, pos: Vector3, mat: Material) -> void:
	var csg := mk(parent, CSGBox3D.new()) as CSGBox3D
	csg.name = box_name
	csg.size = size
	csg.position = pos
	csg.use_collision = true
	csg.material = mat

func _label(parent: Node, lname: String, text: String, preset: int, l: float, t: float, r: float, b: float, align: int) -> void:
	var lb := mk(parent, Label.new()) as Label
	lb.name = lname
	lb.text = text
	lb.set_anchors_preset(preset)
	lb.offset_left = l
	lb.offset_top = t
	lb.offset_right = r
	lb.offset_bottom = b
	lb.horizontal_alignment = align as HorizontalAlignment

func _build_player() -> void:
	var root := CharacterBody3D.new()
	_root = root
	root.name = "Player"
	root.collision_layer = 8
	root.collision_mask = 3
	root.set_script(load("res://src/player/player.gd"))
	var cs := mk(root, CollisionShape3D.new()) as CollisionShape3D
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	var head := mk(root, Node3D.new()) as Node3D
	head.name = "Head"
	head.position = Vector3(0, 1.6, 0)
	var cam := mk(head, Camera3D.new()) as Camera3D
	cam.name = "Camera3D"
	cam.current = true
	cam.fov = 80
	var fl := mk(cam, SpotLight3D.new()) as SpotLight3D
	fl.name = "Flashlight"
	fl.visible = false
	fl.spot_angle = 35
	fl.spot_range = 12
	fl.light_energy = 2
	fl.shadow_enabled = false
	fl.light_color = Color("ffd9a0")
	var wp := mk(cam, Node3D.new()) as Node3D
	wp.name = "Weapon"
	wp.set_script(load("res://src/combat/hitscan_weapon.gd"))
	var ray := mk(wp, RayCast3D.new()) as RayCast3D
	ray.name = "RayCast3D"
	ray.target_position = Vector3(0, 0, -60)
	ray.collide_with_areas = true
	ray.collision_mask = 7
	ray.enabled = true
	var mz := mk(wp, OmniLight3D.new()) as OmniLight3D
	mz.name = "MuzzleLight"
	mz.light_energy = 0.0
	mz.omni_range = 3.0
	mz.light_color = Color("ffb36b")
	save_scene("res://src/player/player.tscn")

func _build_mannequin() -> void:
	var root := Node3D.new()
	_root = root
	root.name = "Mannequin"
	root.set_script(load("res://src/combat/dummy_target.gd"))
	var body := mk(root, StaticBody3D.new()) as StaticBody3D
	body.name = "Body"
	body.collision_layer = 2
	body.collision_mask = 0
	var bcs := mk(body, CollisionShape3D.new()) as CollisionShape3D
	var bc := CapsuleShape3D.new()
	bc.radius = 0.4
	bc.height = 1.8
	bcs.shape = bc
	bcs.position = Vector3(0, 0.9, 0)
	var bm := mk(body, MeshInstance3D.new()) as MeshInstance3D
	var cm := CapsuleMesh.new()
	cm.radius = 0.4
	cm.height = 1.8
	bm.mesh = cm
	bm.position = Vector3(0, 0.9, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("2a2622")
	bm.material_override = mat
	_zone(root, "ZoneHead", 0, Vector3(0, 1.7, 0))
	_zone(root, "ZoneCore", 1, Vector3(0, 1.2, 0.42))
	_zone(root, "ZoneBelly", 2, Vector3(0, 0.8, 0.42))
	save_scene("res://src/combat/mannequin.tscn")

func _build_main() -> void:
	var root := Node.new()
	_root = root
	root.name = "Main"
	root.set_script(load("res://src/main.gd"))
	var sfx := mk(root, Node.new()) as Node
	sfx.name = "Sfx"
	sfx.set_script(load("res://src/core/sfx.gd"))
	var svc := mk(root, SubViewportContainer.new()) as SubViewportContainer
	svc.name = "SubViewportContainer"
	svc.set_anchors_preset(Control.PRESET_FULL_RECT)
	svc.stretch = true
	svc.stretch_shrink = 2
	var sv := mk(svc, SubViewport.new()) as SubViewport
	sv.name = "SubViewport"
	sv.own_world_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var world := mk(sv, Node3D.new()) as Node3D
	world.name = "World"
	var fx := mk(world, Node3D.new()) as Node3D
	fx.name = "ShotFx"
	fx.set_script(load("res://src/combat/shot_fx.gd"))
	var we := mk(world, WorldEnvironment.new()) as WorldEnvironment
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0d0b08")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("1a1512")
	env.ambient_light_energy = 0.1
	env.fog_enabled = true
	env.fog_light_color = Color("241a12")
	env.fog_density = 0.06
	we.environment = env
	var lamp := mk(world, OmniLight3D.new()) as OmniLight3D
	lamp.name = "Lamp"
	lamp.position = Vector3(0, 2.6, 0)
	lamp.light_color = Color("ffb36b")
	lamp.light_energy = 2
	lamp.omni_range = 6
	var brick := StandardMaterial3D.new()
	brick.albedo_color = Color("6e4a2a")
	brick.roughness = 1.0
	_box(world, "Floor", Vector3(12, 0.5, 12), Vector3(0, -0.25, 0), brick)
	_box(world, "Ceiling", Vector3(12, 0.5, 12), Vector3(0, 3.25, 0), brick)
	_box(world, "WallN", Vector3(12, 3.5, 0.5), Vector3(0, 1.5, -6), brick)
	_box(world, "WallS", Vector3(12, 3.5, 0.5), Vector3(0, 1.5, 6), brick)
	_box(world, "WallW", Vector3(0.5, 3.5, 12), Vector3(-6, 1.5, 0), brick)
	_box(world, "WallE", Vector3(0.5, 3.5, 12), Vector3(6, 1.5, 0), brick)
	var mann := mk(world, load("res://src/combat/mannequin.tscn").instantiate()) as Node3D
	mann.position = Vector3(0, 0, -2)
	var pl := mk(world, load("res://src/player/player.tscn").instantiate()) as Node3D
	pl.position = Vector3(0, 0, 4)
	var post := mk(sv, CanvasLayer.new()) as CanvasLayer
	post.name = "PostFX"
	post.layer = 1
	var cr := mk(post, ColorRect.new()) as ColorRect
	cr.name = "ColorRect"
	cr.set_anchors_preset(Control.PRESET_FULL_RECT)
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shm := ShaderMaterial.new()
	shm.shader = load("res://src/ui/post_fx.gdshader")
	shm.set_shader_parameter("color_steps", 16.0)
	shm.set_shader_parameter("dither_amount", 0.6)
	shm.set_shader_parameter("vignette_strength", 0.45)
	shm.set_shader_parameter("grain_amount", 0.05)
	cr.material = shm
	var hud := mk(root, CanvasLayer.new()) as CanvasLayer
	hud.name = "HUD"
	hud.layer = 10
	_label(hud, "HealthLabel", "29", Control.PRESET_BOTTOM_LEFT, 16, -40, 200, -16, HORIZONTAL_ALIGNMENT_LEFT)
	_label(hud, "PromptLabel", "F фонарь · Tab сборка · M звук · F9 заново", Control.PRESET_CENTER_BOTTOM, -260, -40, 260, -16, HORIZONTAL_ALIGNMENT_CENTER)
	_label(hud, "DamageLog", "", Control.PRESET_TOP_LEFT, 16, 16, 420, 48, HORIZONTAL_ALIGNMENT_LEFT)
	_label(hud, "AmmoLabel", "", Control.PRESET_BOTTOM_RIGHT, -160, -40, -16, -16, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(hud, "WeaponLabel", "", Control.PRESET_TOP_RIGHT, -420, 16, -16, 40, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(hud, "ScrapLabel", "", Control.PRESET_TOP_RIGHT, -420, 44, -16, 68, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(hud, "ToastLabel", "", Control.PRESET_CENTER_TOP, -200, 64, 200, 96, HORIZONTAL_ALIGNMENT_CENTER)
	var mb := mk(hud, Button.new()) as Button
	mb.name = "MuteButton"
	mb.set_anchors_preset(Control.PRESET_CENTER_TOP)
	mb.offset_left = -90
	mb.offset_right = 90
	mb.offset_top = 12
	mb.offset_bottom = 40
	var panel := mk(hud, Control.new()) as Control
	panel.name = "WeaponPanel"
	panel.set_script(load("res://src/ui/weapon_panel.gd"))
	save_scene("res://src/main.tscn")