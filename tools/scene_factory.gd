class_name SceneFactory
extends RefCounted
## SubViewportContainer ОБЯЗАН быть mouse_filter = STOP: IGNORE ломает форвард мыши в SubViewport.
static func build_all() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://balance/enemies"))
	_build_enemy_defs()
	_build_player()
	_build_mannequin()
	_build_arena()
	_build_main()
static func _build_enemy_defs() -> void:
	var crawler := EnemyDef.new()
	crawler.id = "crawler"
	crawler.name_ru = "Ползун"
	crawler.max_hp = 200.0
	crawler.speed = 4.2
	crawler.damage = 12.0
	crawler.attack_range = 1.7
	crawler.attack_windup = 0.4
	crawler.attack_cooldown = 1.0
	crawler.scrap_min = 2
	crawler.scrap_max = 4
	crawler.part_drop_pct = 0.35
	crawler.body_radius = 0.42
	crawler.body_height = 1.5
	crawler.body_color = Color("3a2a20")
	crawler.zone_offset = Vector3(0, 1.2, -0.4)
	crawler.zone_radius = 0.2
	crawler.zone_color = Palette.WeaponColor.AMBER
	_save_res(crawler, "res://balance/enemies/crawler.tres")
	var screamer := EnemyDef.new()
	screamer.id = "screamer"
	screamer.name_ru = "Крикун"
	screamer.max_hp = 180.0
	screamer.speed = 3.2
	screamer.damage = 9.0
	screamer.attack_range = 14.0
	screamer.attack_windup = 0.6
	screamer.attack_cooldown = 2.5
	screamer.scrap_min = 2
	screamer.scrap_max = 4
	screamer.part_drop_pct = 0.35
	screamer.body_radius = 0.34
	screamer.body_height = 1.9
	screamer.body_color = Color("2b3030")
	screamer.zone_offset = Vector3(0, 1.55, -0.33)
	screamer.zone_radius = 0.17
	screamer.zone_color = Palette.WeaponColor.CYAN
	_save_res(screamer, "res://balance/enemies/screamer.tres")
static func _save_res(res: Resource, path: String) -> void:
	var err := ResourceSaver.save(res, path)
	print("%s -> %s" % [path, "OK" if err == OK else "ОШИБКА %d" % err])
static func mk(parent: Node, n: Node) -> Node:
	if String(n.name).is_empty():
		n.name = n.get_class()
	parent.add_child(n)
	return n
static func _own(node: Node, owner_root: Node) -> void:
	for c in node.get_children():
		var child := c as Node
		if child == null:
			continue
		child.owner = owner_root
		if child.scene_file_path.is_empty():
			_own(child, owner_root)
static func save_scene(root: Node, path: String) -> void:
	_own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print("%s -> %s" % [path, "OK" if err == OK else "ОШИБКА %d" % err])
	root.free()
static func _zone(parent: Node, zone_name: String, color: int, pos: Vector3) -> void:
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
static func _box(parent: Node, box_name: String, size: Vector3, pos: Vector3, mat: Material) -> void:
	var csg := mk(parent, CSGBox3D.new()) as CSGBox3D
	csg.name = box_name
	csg.size = size
	csg.position = pos
	csg.use_collision = true
	csg.material = mat
static func _label(parent: Node, lname: String, text: String, preset: int, l: float, t: float, r: float, b: float, align: int, font_size: int = 0) -> Label:
	var lb := mk(parent, Label.new()) as Label
	lb.name = lname
	lb.text = text
	lb.set_anchors_preset(preset)
	lb.offset_left = l
	lb.offset_top = t
	lb.offset_right = r
	lb.offset_bottom = b
	lb.horizontal_alignment = align as HorizontalAlignment
	if font_size > 0:
		lb.add_theme_font_size_override("font_size", font_size)
	return lb
static func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m
static func _build_player() -> void:
	var root := CharacterBody3D.new()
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
	save_scene(root, "res://src/player/player.tscn")
static func _build_mannequin() -> void:
	var root := Node3D.new()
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
	save_scene(root, "res://src/combat/mannequin.tscn")
static func _build_arena() -> void:
	var root := Node3D.new()
	root.set_script(load("res://src/world/arena.gd"))
	root.name = "Arena"
	var wall := _mat(Color("6e4a2a"))
	var floor_mat := _mat(Color("4a3222"))
	var ceil_mat := _mat(Color("241a12"))
	_box(root, "Floor", Vector3(20.5, 0.5, 20.5), Vector3(0, -0.25, 0), floor_mat)
	_box(root, "Ceiling", Vector3(20.5, 0.5, 20.5), Vector3(0, 4.75, 0), ceil_mat)
	_box(root, "WallN", Vector3(20.5, 4.5, 0.5), Vector3(0, 2.25, -10), wall)
	_box(root, "WallS", Vector3(20.5, 4.5, 0.5), Vector3(0, 2.25, 10), wall)
	_box(root, "WallW", Vector3(0.5, 4.5, 20.5), Vector3(-10, 2.25, 0), wall)
	_box(root, "WallE", Vector3(0.5, 4.5, 20.5), Vector3(10, 2.25, 0), wall)
	_box(root, "PillarNW", Vector3(1, 4.5, 1), Vector3(-4.5, 2.25, -4.5), wall)
	_box(root, "PillarNE", Vector3(1, 4.5, 1), Vector3(4.5, 2.25, -4.5), wall)
	_box(root, "PillarSW", Vector3(1, 4.5, 1), Vector3(-4.5, 2.25, 4.5), wall)
	_box(root, "PillarSE", Vector3(1, 4.5, 1), Vector3(4.5, 2.25, 4.5), wall)
	var lamp1 := mk(root, OmniLight3D.new()) as OmniLight3D
	lamp1.name = "Lamp1"
	lamp1.position = Vector3(0, 4.0, 0)
	lamp1.light_color = Color("ffb36b")
	lamp1.light_energy = 2.2
	lamp1.omni_range = 11.0
	lamp1.shadow_enabled = false
	var lamp2 := mk(root, OmniLight3D.new()) as OmniLight3D
	lamp2.name = "Lamp2"
	lamp2.position = Vector3(0, 4.0, -5.5)
	lamp2.light_color = Color("ffb36b")
	lamp2.light_energy = 1.3
	lamp2.omni_range = 7.0
	lamp2.shadow_enabled = false
	var nr := mk(root, NavigationRegion3D.new()) as NavigationRegion3D
	nr.name = "NavRegion"
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	nm.agent_radius = 0.5
	nm.agent_height = 1.8
	nm.cell_size = 0.2
	nm.cell_height = 0.1
	nr.navigation_mesh = nm
	var holder := mk(root, Node3D.new()) as Node3D
	holder.name = "SpawnPoints"
	for i in 8:
		var ang := TAU * float(i) / 8.0
		var m := mk(holder, Marker3D.new()) as Marker3D
		m.name = "Spawn%d" % i
		m.position = Vector3(cos(ang) * 8.0, 0.05, sin(ang) * 8.0)
	save_scene(root, "res://src/world/arena.tscn")
static func _build_main() -> void:
	var root := Node.new()
	root.name = "Main"
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	root.set_script(load("res://src/core/game_director.gd"))
	var sfx := mk(root, Node.new()) as Node
	sfx.name = "Sfx"
	sfx.set_script(load("res://src/core/sfx.gd"))
	sfx.process_mode = Node.PROCESS_MODE_ALWAYS
	var dir := mk(root, Node.new()) as Node
	dir.name = "SpawnDirector"
	dir.set_script(load("res://src/world/spawn_director.gd"))
	dir.process_mode = Node.PROCESS_MODE_PAUSABLE
	dir.set("crawler_def", load("res://balance/enemies/crawler.tres"))
	dir.set("screamer_def", load("res://balance/enemies/screamer.tres"))
	var svc := mk(root, SubViewportContainer.new()) as SubViewportContainer
	svc.name = "SubViewportContainer"
	svc.set_anchors_preset(Control.PRESET_FULL_RECT)
	svc.stretch = true
	svc.stretch_shrink = 2
	svc.mouse_filter = Control.MOUSE_FILTER_STOP
	var sv := mk(svc, SubViewport.new()) as SubViewport
	sv.name = "SubViewport"
	sv.own_world_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var world := mk(sv, Node3D.new()) as Node3D
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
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
	var arena_node := mk(world, load("res://src/world/arena.tscn").instantiate()) as Node3D
	arena_node.name = "Arena"
	var pl := mk(world, load("res://src/player/player.tscn").instantiate()) as Node3D
	pl.name = "Player"
	pl.position = Vector3(0, 0, 7)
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
	hud.process_mode = Node.PROCESS_MODE_ALWAYS
	var flash := mk(hud, ColorRect.new()) as ColorRect
	flash.name = "DamageFlash"
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.color = Color(0.55, 0.06, 0.03, 0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cross := mk(hud, ColorRect.new()) as ColorRect
	cross.name = "Crosshair"
	cross.size = Vector2(4, 4)
	cross.color = Color(1, 1, 1)
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.offset_left = -2
	cross.offset_top = -2
	cross.offset_right = 2
	cross.offset_bottom = 2
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rbar := mk(hud, ColorRect.new()) as ColorRect
	rbar.name = "ReloadBar"
	rbar.size = Vector2(160, 8)
	rbar.color = Color("ffb36b")
	rbar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	rbar.offset_left = -80
	rbar.offset_top = -70
	rbar.offset_right = 80
	rbar.offset_bottom = -62
	rbar.visible = false
	rbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label(hud, "HealthLabel", "HP 100", Control.PRESET_BOTTOM_LEFT, 16, -40, 200, -16, HORIZONTAL_ALIGNMENT_LEFT)
	_label(hud, "VersionLabel", "M2.2.2", Control.PRESET_BOTTOM_LEFT, 16, -66, 200, -46, HORIZONTAL_ALIGNMENT_LEFT, 12).modulate = Color(1, 1, 1, 0.55)
	_label(hud, "WaveLabel", "", Control.PRESET_CENTER_TOP, -220, 46, 220, 74, HORIZONTAL_ALIGNMENT_CENTER, 18)
	_label(hud, "PromptLabel", "F фонарь · Tab сборка · M звук · F9 заново", Control.PRESET_CENTER_BOTTOM, -260, -40, 260, -16, HORIZONTAL_ALIGNMENT_CENTER)
	_label(hud, "DamageLog", "", Control.PRESET_TOP_LEFT, 16, 16, 420, 48, HORIZONTAL_ALIGNMENT_LEFT)
	_label(hud, "AmmoLabel", "", Control.PRESET_BOTTOM_RIGHT, -160, -40, -16, -16, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(hud, "WeaponLabel", "", Control.PRESET_TOP_RIGHT, -420, 16, -16, 40, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(hud, "ScrapLabel", "", Control.PRESET_TOP_RIGHT, -420, 44, -16, 68, HORIZONTAL_ALIGNMENT_RIGHT)
	_label(hud, "ToastLabel", "", Control.PRESET_CENTER_TOP, -240, 84, 240, 116, HORIZONTAL_ALIGNMENT_CENTER)
	_label(hud, "ReloadLabel", "", Control.PRESET_CENTER_BOTTOM, -80, -90, 80, -72, HORIZONTAL_ALIGNMENT_CENTER, 14)
	_label(hud, "HeatLabel", "", Control.PRESET_CENTER_BOTTOM, -80, -110, 80, -92, HORIZONTAL_ALIGNMENT_CENTER, 14)
	_label(hud, "PickupPrompt", "", Control.PRESET_CENTER_TOP, -160, 120, 160, 148, HORIZONTAL_ALIGNMENT_CENTER, 18)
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
	var ds := mk(hud, Control.new()) as Control
	ds.name = "DeathScreen"
	ds.set_anchors_preset(Control.PRESET_FULL_RECT)
	ds.mouse_filter = Control.MOUSE_FILTER_STOP
	ds.process_mode = Node.PROCESS_MODE_ALWAYS
	ds.visible = false
	var bg := mk(ds, ColorRect.new()) as ColorRect
	bg.name = "Bg"
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.03, 0.02, 0.02, 0.82)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label(ds, "Title", "ТЫ МЁРТВ", Control.PRESET_CENTER, -320, -80, 320, 8, HORIZONTAL_ALIGNMENT_CENTER, 64).modulate = Color("c9452f")
	_label(ds, "Hint", "F9 — начать заново", Control.PRESET_CENTER, -320, 16, 320, 48, HORIZONTAL_ALIGNMENT_CENTER, 20)
	var rb := mk(ds, Button.new()) as Button
	rb.name = "RestartButton"
	rb.text = "Заново (F9)"
	rb.set_anchors_preset(Control.PRESET_CENTER)
	rb.offset_left = -110
	rb.offset_top = 64
	rb.offset_right = 110
	rb.offset_bottom = 104
	save_scene(root, "res://src/main.tscn")
