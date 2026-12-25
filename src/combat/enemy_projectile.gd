class_name EnemyProjectile
extends Area3D
## Снаряд Крикуна: летит по прямой, бьёт игрока, гаснет о мир.
## Цвет — фиолет Изнанки (#7a4fd0): геймплейные цвета зон мир не использует.
const SPEED := 12.0
const LIFE := 2.5

var damage: float = 9.0
var _dir: Vector3 = Vector3.FORWARD
var _life: float = LIFE

func _ready() -> void:
	collision_layer = 0
	collision_mask = 9
	monitoring = true
	var cs := CollisionShape3D.new()
	cs.name = "Collision"
	var sphere := SphereShape3D.new()
	sphere.radius = 0.18
	cs.shape = sphere
	add_child(cs)
	var mesh := SphereMesh.new()
	mesh.radius = 0.11
	mesh.height = 0.22
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("7a4fd0")
	mat.emission_enabled = true
	mat.emission = Color("7a4fd0")
	mat.emission_energy_multiplier = 3.0
	var mi := MeshInstance3D.new()
	mi.name = "Body"
	mi.mesh = mesh
	mi.material_override = mat
	add_child(mi)
	body_entered.connect(_on_body_entered)

func launch(dir: Vector3) -> void:
	_dir = dir.normalized()

func _physics_process(delta: float) -> void:
	global_position += _dir * SPEED * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		(body as Player).take_damage(damage)
	queue_free()
