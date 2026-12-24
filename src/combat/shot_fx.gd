class_name ShotFx
extends Node3D

func spawn(point: Vector3, crit: bool, pellets: int) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var from := cam.global_position - cam.global_transform.basis.z * 0.5 + Vector3(0.12, -0.12, 0)
		_tracer(from, point, crit)
	_sparks(point, crit, pellets)

func _tracer(from: Vector3, to: Vector3, crit: bool) -> void:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.02, 0.02, 1.0)
	mi.mesh = box
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.5) if crit else Color(1.0, 0.6, 0.25)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 2.0
	mi.material_override = mat
	add_child(mi)
	mi.global_position = (from + to) * 0.5
	mi.look_at(to, Vector3.UP)
	mi.scale = Vector3(1, 1, from.distance_to(to))
	var tw := create_tween()
	tw.tween_property(mi, "transparency", 1.0, 0.08)
	tw.tween_callback(mi.queue_free)

func _sparks(point: Vector3, crit: bool, pellets: int) -> void:
	var p := CPUParticles3D.new()
	p.amount = 8 + pellets * 2
	p.lifetime = 0.3
	p.one_shot = true
	p.explosiveness = 1.0
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -6, 0)
	p.scale_amount_min = 0.02
	p.scale_amount_max = 0.05
	p.color = Color(1.0, 0.9, 0.55) if crit else Color(0.85, 0.4, 0.2)
	var mesh := SphereMesh.new()
	mesh.radius = 0.02
	mesh.height = 0.04
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color.WHITE
	mesh.surface_set_material(0, mat)
	p.mesh = mesh
	add_child(p)
	p.global_position = point
	p.emitting = true
	get_tree().create_timer(0.6, true, false, true).timeout.connect(p.queue_free)