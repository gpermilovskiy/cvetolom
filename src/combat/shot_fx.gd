class_name ShotFx
extends Node3D
## VFX выстрела на пуле: трейсеры и искры создаются один раз и переиспользуются.
## Никаких аллокаций мешей/материалов в кадре выстрела (перф-цель Deck).

const TRACER_POOL := 32
const SPARK_POOL := 16
const TRACER_LIFE := 0.08

var _tracers: Array[MeshInstance3D] = []
var _tracer_tw: Array[Tween] = []
var _tracer_idx: int = 0
var _sparks: Array[CPUParticles3D] = []
var _spark_idx: int = 0
var _mat_hit: StandardMaterial3D
var _mat_crit: StandardMaterial3D

func _ready() -> void:
	_mat_hit = _make_mat(Color(1.0, 0.6, 0.25))
	_mat_crit = _make_mat(Color(1.0, 0.85, 0.5))
	var box := BoxMesh.new()
	box.size = Vector3(0.02, 0.02, 1.0)
	for i in TRACER_POOL:
		var mi := MeshInstance3D.new()
		mi.name = "Tracer%d" % i
		mi.mesh = box
		mi.visible = false
		add_child(mi)
		_tracers.append(mi)
	_tracer_tw.resize(TRACER_POOL)
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.02
	spark_mesh.height = 0.04
	var spark_mat := StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.albedo_color = Color.WHITE
	spark_mesh.surface_set_material(0, spark_mat)
	for i in SPARK_POOL:
		var p := CPUParticles3D.new()
		p.name = "Sparks%d" % i
		p.mesh = spark_mesh
		p.emitting = false
		p.one_shot = true
		p.lifetime = 0.3
		p.explosiveness = 1.0
		p.spread = 180.0
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 5.0
		p.gravity = Vector3(0, -6, 0)
		p.scale_amount_min = 0.02
		p.scale_amount_max = 0.05
		add_child(p)
		_sparks.append(p)

func spawn(point: Vector3, crit: bool, pellets: int) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var cam_basis := cam.global_transform.basis
		var from := cam.global_position - cam_basis.z * 0.5 + cam_basis.x * 0.12 - cam_basis.y * 0.12
		_tracer(from, point, crit)
	_emit_sparks(point, crit, pellets)

func _tracer(from: Vector3, to: Vector3, crit: bool) -> void:
	var dist := from.distance_to(to)
	if dist < 0.05:
		return
	var i := _tracer_idx % _tracers.size()
	_tracer_idx += 1
	var mi := _tracers[i]
	var prev := _tracer_tw[i]
	if prev != null and prev.is_valid():
		prev.kill()
	mi.material_override = _mat_crit if crit else _mat_hit
	mi.transparency = 0.0
	mi.visible = true
	mi.global_position = (from + to) * 0.5
	var dir := (to - from).normalized()
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	mi.look_at(to, up)
	mi.scale = Vector3(1.0, 1.0, dist)
	var tw := create_tween()
	tw.tween_property(mi, "transparency", 1.0, TRACER_LIFE)
	tw.tween_callback(func() -> void: mi.visible = false)
	_tracer_tw[i] = tw

func _emit_sparks(point: Vector3, crit: bool, pellets: int) -> void:
	var p := _sparks[_spark_idx % _sparks.size()]
	_spark_idx += 1
	p.amount = 8 + pellets * 2
	p.color = Color(1.0, 0.9, 0.55) if crit else Color(0.85, 0.4, 0.2)
	p.global_position = point
	p.restart()

func _make_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 2.0
	return m
