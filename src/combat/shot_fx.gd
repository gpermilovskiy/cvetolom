class_name ShotFx
extends Node3D
## Пулинг трассеров/искр + один персистентный луч для плазмы.
const TRACER_POOL := 24
const SPARK_POOL := 64
var _tracers: Array[MeshInstance3D] = []
var _sparks: Array[CPUParticles3D] = []
var _t_idx: int = 0
var _s_idx: int = 0
var _beam: MeshInstance3D = null

func _ready() -> void:
	for i in TRACER_POOL:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.02, 0.02, 1.0)
		mi.mesh = bm
		mi.visible = false
		mi.material_override = _unshaded(Color("ffd9a0"))
		add_child(mi)
		_tracers.append(mi)
	for i in SPARK_POOL:
		var p := CPUParticles3D.new()
		p.emitting = false
		p.one_shot = true
		p.amount = 6
		p.lifetime = 0.25
		p.explosiveness = 1.0
		p.spread = 60.0
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 5.0
		p.mesh = SphereMesh.new()
		(p.mesh as SphereMesh).radius = 0.02
		(p.mesh as SphereMesh).height = 0.04
		add_child(p)
		_sparks.append(p)
	_beam = MeshInstance3D.new()
	_beam.name = "Beam"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.03
	cm.bottom_radius = 0.03
	cm.height = 1.0
	_beam.mesh = cm
	_beam.material_override = _unshaded(Color("7a4fd0"))
	_beam.visible = false
	add_child(_beam)

func _unshaded(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 2.0
	return m

func spawn(from: Vector3, point: Vector3, crit: bool, pellets: int) -> void:
	var t := _tracers[_t_idx % _tracers.size()]
	_t_idx += 1
	t.visible = true
	t.global_position = (from + point) * 0.5
	t.look_at(point, Vector3.UP)
	t.scale = Vector3(1, 1, from.distance_to(point))
	var tw := create_tween()
	tw.tween_property(t, "visible", false, 0.06)
	var s := _sparks[_s_idx % _sparks.size()]
	_s_idx += 1
	s.global_position = point
	s.emitting = true

func set_beam(active: bool, from: Vector3, to: Vector3, crit: bool) -> void:
	if _beam == null:
		return
	_beam.visible = active
	if not active:
		return
	var dist := from.distance_to(to)
	_beam.global_position = (from + to) * 0.5
	_beam.look_at(to, Vector3.UP)
	_beam.rotate_object_local(Vector3.RIGHT, PI / 2.0)
	_beam.scale = Vector3(1, dist, 1)
	var m := _beam.material_override as StandardMaterial3D
	m.albedo_color = Color("e69f00") if crit else Color("7a4fd0")
	m.emission = m.albedo_color
