class_name WeakZone
extends Area3D
## Уязвимая зона. Слой коллизии 3 (бит 4). RayCast оружия бьёт и по Area3D.
## Форма дублирует цвет всегда (▲ AMBER, ● CYAN, ■ GREEN) — читаемость без цвета, §8 правил.
## Телеграф смены цвета — пульс эмиссии и масштаба (2 Гц), без стробоскопа.

const EMISSION_BASE := 2.5
const EMISSION_TELEGRAPH := 6.0
const SCALE_TELEGRAPH := 1.25
const INDICATOR_TO_SHAPE := 0.6

@export var color_id: Palette.WeaponColor = Palette.WeaponColor.AMBER

var _mat: StandardMaterial3D = null
var _indicator: MeshInstance3D = null
var _telegraph: float = 0.0

func _ready() -> void:
	_indicator = get_node_or_null("Indicator") as MeshInstance3D
	if _indicator == null:
		return
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_indicator.material_override = _mat
	_apply_color()
	_apply_telegraph()

func set_color_id(value: int) -> void:
	if value == int(color_id):
		return
	color_id = value as Palette.WeaponColor
	_apply_color()

func set_telegraph(k: float) -> void:
	var target := clampf(k, 0.0, 1.0)
	if is_equal_approx(target, _telegraph):
		return
	_telegraph = target
	_apply_telegraph()

func _apply_color() -> void:
	if _mat == null or _indicator == null:
		return
	var col: Color = Palette.GAME_COLORS[color_id]
	_mat.albedo_color = col
	_mat.emission_enabled = true
	_mat.emission = col
	_indicator.mesh = _build_shape()
	_apply_telegraph()

func _apply_telegraph() -> void:
	if _mat == null or _indicator == null:
		return
	_mat.emission_energy_multiplier = lerpf(EMISSION_BASE, EMISSION_TELEGRAPH, _telegraph)
	_indicator.scale = Vector3.ONE * lerpf(1.0, SCALE_TELEGRAPH, _telegraph)

func _build_shape() -> Mesh:
	var r := shape_radius() * INDICATOR_TO_SHAPE
	match int(color_id):
		int(Palette.WeaponColor.AMBER):
			var prism := CylinderMesh.new()
			prism.top_radius = r
			prism.bottom_radius = r
			prism.height = r * 2.2
			prism.radial_segments = 3
			return prism
		int(Palette.WeaponColor.GREEN):
			var box := BoxMesh.new()
			box.size = Vector3(r * 1.8, r * 1.8, r * 1.8)
			return box
		_:
			var sphere := SphereMesh.new()
			sphere.radius = r
			sphere.height = r * 2.0
			return sphere

func shape_radius() -> float:
	for child in get_children():
		var cs := child as CollisionShape3D
		if cs == null:
			continue
		var sphere := cs.shape as SphereShape3D
		if sphere != null:
			return sphere.radius
	return 0.18
