class_name HitscanWeapon
extends Node3D

signal hit_dealt(damage: float, is_crit: bool, point: Vector3)
signal shot_fired(point: Vector3, crit: bool, pellets: int)
signal dry_fired
signal ammo_changed(ammo: int, mag: int)
signal weapon_changed(stats: WeaponAssembler.Stats)

@onready var ray: RayCast3D = $RayCast3D
@onready var muzzle: OmniLight3D = $MuzzleLight

var stats: WeaponAssembler.Stats
var ammo: int = 0
var reloading: float = 0.0
var cool: float = 0.0
var locked: bool = false
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func equip(parts: Dictionary) -> void:
	stats = WeaponAssembler.assemble(parts)
	if stats == null:
		return
	ammo = stats.mag
	reloading = 0.0
	cool = 0.0
	weapon_changed.emit(stats)
	ammo_changed.emit(ammo, stats.mag)

func _process(delta: float) -> void:
	if stats == null or locked:
		return
	if reloading > 0.0:
		reloading -= delta
		if reloading <= 0.0:
			ammo = stats.mag
			ammo_changed.emit(ammo, stats.mag)
		return
	cool -= delta
	if Input.is_action_just_pressed("fire"):
		fire()
	elif stats.fire_mode == WeaponPartDef.FireMode.AUTO and Input.is_action_pressed("fire") and cool <= 0.0:
		fire()

func start_reload() -> void:
	if stats == null or reloading > 0.0 or ammo == stats.mag:
		return
	reloading = stats.reload

func fire() -> void:
	if stats == null or reloading > 0.0 or locked:
		return
	if ammo <= 0:
		dry_fired.emit()
		start_reload()
		return
	ammo -= 1
	cool = 60.0 / stats.rof
	ammo_changed.emit(ammo, stats.mag)
	muzzle.light_energy = 4.0
	var tw := create_tween()
	tw.tween_property(muzzle, "light_energy", 0.0, 0.07)
	var total := 0.0
	var any_crit := false
	var hit_point := ray.global_position - ray.global_transform.basis.z * stats.range_m
	var last_collider: Object = null
	var spread_tan := tan(deg_to_rad(stats.spread)) * stats.range_m
	for i in stats.pellets:
		ray.target_position = Vector3(
			_rng.randf_range(-spread_tan, spread_tan),
			_rng.randf_range(-spread_tan, spread_tan),
			-stats.range_m)
		ray.force_raycast_update()
		if not ray.is_colliding():
			continue
		last_collider = ray.get_collider()
		var zone := last_collider as WeakZone
		var color_match := zone != null and zone.color_id == stats.color
		total += CombatMath.damage(stats.damage, zone != null, color_match, stats.crit_mult)
		any_crit = any_crit or (zone != null and color_match)
		hit_point = ray.get_collision_point()
	shot_fired.emit(hit_point, any_crit, stats.pellets)
	if total > 0.0:
		var target: Node = last_collider as Node
		while target != null and not target.has_method("take_damage"):
			target = target.get_parent()
		if target != null:
			target.call("take_damage", total, any_crit)
		hit_dealt.emit(total, any_crit, hit_point)