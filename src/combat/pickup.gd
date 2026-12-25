class_name Pickup
extends Node3D
## Выпадающая деталь: вращается, покачивается, подбирается по E в радиусе 1.5 м.
signal picked_up(part: WeaponPartDef)

const PICKUP_RADIUS := 1.5

@export var part: WeaponPartDef

@onready var _mesh: MeshInstance3D = $Mesh

var _bob_t: float = 0.0
var _collected: bool = false

func _ready() -> void:
	if part == null:
		queue_free()
		return
	_apply_color()

func _apply_color() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var color: Color = Palette.GAME_COLORS[part.color]
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2.5
	if _mesh != null:
		_mesh.material_override = mat

func _physics_process(delta: float) -> void:
	if _collected:
		return
	_bob_t += delta
	rotate_y(delta * 2.0)
	if _mesh != null:
		_mesh.position.y = sin(_bob_t * 3.0) * 0.08

func try_pickup(player: Player, from: Vector3) -> bool:
	if _collected or part == null:
		return false
	if player == null or not player.is_alive():
		return false
	if global_position.distance_to(from) > PICKUP_RADIUS:
		return false
	_collected = true
	picked_up.emit(part)
	queue_free()
	return true
