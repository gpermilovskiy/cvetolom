class_name Enemy
extends CharacterBody3D
## База врага: HP, зона, навигация, телеграф атаки. Геометрия строится из EnemyDef.
signal died(enemy: Enemy)
signal damaged(amount: float)
signal hit_taken(amount: float, crit: bool, zone: bool, color_match: bool)
signal attacked(kind: String)

const FLASH_TIME := 0.12
const TELEGRAPH_PULSE_HZ := 2.0

@export var def: EnemyDef

var hp: float = 0.0
var target: Player = null
var _dead: bool = false
var _zone: WeakZone = null
var _phase_t: float = 0.0
var _phase_index: int = 0
var _color_switches: int = 0
var _windup: float = 0.0
var _cooldown: float = 0.0
var _flash_t: float = 0.0
var _mat: StandardMaterial3D
var _agent: NavigationAgent3D

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	if def == null:
		push_error("Enemy без EnemyDef")
		return
	hp = def.max_hp
	_build_body()
	_build_agent()

func setup(p: Player) -> void:
	target = p

func is_alive() -> bool:
	return not _dead

func phase_index() -> int:
	return _phase_index

func color_switches() -> int:
	return _color_switches

func zone_color() -> Palette.WeaponColor:
	if def == null:
		return Palette.WeaponColor.AMBER
	return def.zone_color_at(_phase_t)

func take_damage(amount: float, crit: bool, zone: bool = false, color_match: bool = false) -> void:
	if _dead:
		return
	hp -= amount
	_flash_t = FLASH_TIME
	damaged.emit(amount)
	hit_taken.emit(amount, crit, zone, color_match)
	if hp <= 0.0:
		die()

func die() -> void:
	if _dead:
		return
	_dead = true
	hp = 0.0
	collision_layer = 0
	collision_mask = 0
	set_physics_process(false)
	died.emit(self)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3(0.1, 0.1, 0.1), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)

func _physics_process(delta: float) -> void:
	if _dead or def == null:
		return
	_tick_phase(delta)
	_tick_tint(delta)
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
	if target == null or not target.is_alive():
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	var dist := to_target.length()
	_tick_attack(delta, dist)
	if _windup > 0.0:
		velocity.x = 0.0
		velocity.z = 0.0
	elif dist > def.attack_range:
		_agent.target_position = target.global_position
		var next := _agent.get_next_path_position()
		var dir := next - global_position
		dir.y = 0.0
		if dir.length() < 0.05:
			dir = to_target
		if dir.length() > 0.001:
			dir = dir.normalized()
		velocity.x = dir.x * def.speed
		velocity.z = dir.z * def.speed
		look_at(global_position + dir, Vector3.UP)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		look_at(global_position + to_target.normalized(), Vector3.UP)
	move_and_slide()

func _tick_attack(delta: float, dist: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _windup > 0.0:
		_windup -= delta
		if _windup <= 0.0:
			_strike(dist)
			attacked.emit(_strike_kind())
			_cooldown = def.attack_cooldown
		return
	if _cooldown <= 0.0 and dist <= def.attack_range:
		_windup = def.attack_windup

func _strike(_dist: float) -> void:
	pass

func _strike_kind() -> String:
	return "melee"

func _tick_phase(delta: float) -> void:
	if _zone == null or def == null or not def.has_phases():
		return
	_phase_t += delta
	var idx := def.phase_index_at(_phase_t)
	if idx != _phase_index:
		_phase_index = idx
		_color_switches += 1
		_zone.set_color_id(int(def.zone_color_at(_phase_t)))
	var k := 0.0
	if def.in_telegraph_at(_phase_t):
		k = 0.5 + 0.5 * sin(TAU * TELEGRAPH_PULSE_HZ * _phase_t)
	_zone.set_telegraph(k)

func _tick_tint(delta: float) -> void:
	_flash_t = maxf(0.0, _flash_t - delta)
	if _mat == null:
		return
	var k_wind := 0.0
	if def.attack_windup > 0.001 and _windup > 0.0:
		k_wind = _windup / def.attack_windup
	var k_flash := _flash_t / FLASH_TIME
	var k := maxf(k_wind, k_flash)
	if k <= 0.001:
		_mat.emission_enabled = false
		return
	_mat.emission_enabled = true
	_mat.emission = Color.WHITE if k_flash >= k_wind else Color(0.9, 0.15, 0.1)
	_mat.emission_energy_multiplier = 2.0 * k

func _build_body() -> void:
	var cap := CapsuleShape3D.new()
	cap.radius = def.body_radius
	cap.height = def.body_height
	var cs := CollisionShape3D.new()
	cs.name = "Collision"
	cs.shape = cap
	cs.position = Vector3(0, def.body_height * 0.5, 0)
	add_child(cs)
	var mesh := CapsuleMesh.new()
	mesh.radius = def.body_radius
	mesh.height = def.body_height
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = def.body_color
	_mat.roughness = 1.0
	var mi := MeshInstance3D.new()
	mi.name = "Body"
	mi.mesh = mesh
	mi.position = cs.position
	mi.material_override = _mat
	add_child(mi)
	_zone = WeakZone.new()
	_zone.name = "Zone"
	_zone.collision_layer = 4
	_zone.collision_mask = 0
	_zone.color_id = def.zone_color_at(0.0)
	_zone.position = def.zone_offset
	var zcs := CollisionShape3D.new()
	zcs.name = "CollisionShape3D"
	var sphere := SphereShape3D.new()
	sphere.radius = def.zone_radius
	zcs.shape = sphere
	_zone.add_child(zcs)
	var ind := MeshInstance3D.new()
	ind.name = "Indicator"
	_zone.add_child(ind)
	add_child(_zone)

func _build_agent() -> void:
	_agent = NavigationAgent3D.new()
	_agent.name = "NavAgent"
	_agent.radius = def.body_radius
	_agent.height = def.body_height
	_agent.path_desired_distance = 0.5
	_agent.target_desired_distance = maxf(0.6, def.attack_range * 0.8)
	add_child(_agent)
