class_name HitscanWeapon
extends Node3D
## Хитскан-оружие. Урон за выстрел делится на дробины; каждая дробина
## накапливается в свою цель, поэтому дробовик бьёт по нескольким врагам сразу.

signal hit_dealt(damage: float, is_crit: bool, point: Vector3)
signal shot_fired(point: Vector3, crit: bool, pellets: int)
signal dry_fired
signal ammo_changed(ammo: int, mag: int)
signal weapon_changed(stats: WeaponAssembler.Stats)

## Накопитель урона по одной цели за выстрел.
class HitGroup extends RefCounted:
	var host: Node
	var damage: float = 0.0
	var crit: bool = false

@onready var ray: RayCast3D = $RayCast3D
@onready var muzzle: OmniLight3D = $MuzzleLight

var stats: WeaponAssembler.Stats = null
var ammo: int = 0
var reloading: float = 0.0
var cool: float = 0.0
var locked: bool = false
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func equip(parts: Dictionary) -> void:
	var s := WeaponAssembler.assemble(parts)
	if s == null:
		return
	# Свап не дозаряжает: патроны переносятся и обрезаются новым размером магазина.
	if stats == null:
		ammo = s.mag
	else:
		ammo = mini(ammo, s.mag)
	stats = s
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
	_flash()
	var groups: Array[HitGroup] = []
	var total := 0.0
	var any_crit := false
	var hit_point := _ray_end()
	var best_dist := INF
	var spread_tan := tan(deg_to_rad(stats.spread)) * stats.range_m
	for i in stats.pellets:
		ray.target_position = Vector3(
			_rng.randf_range(-spread_tan, spread_tan),
			_rng.randf_range(-spread_tan, spread_tan),
			-stats.range_m)
		ray.force_raycast_update()
		if not ray.is_colliding():
			continue
		var point := ray.get_collision_point()
		var dist := ray.global_position.distance_to(point)
		if dist < best_dist:
			best_dist = dist
			hit_point = point
		var collider: Object = ray.get_collider()
		var host := _damage_host(collider)
		if host == null:
			continue
		var zone := collider as WeakZone
		var color_match := zone != null and zone.color_id == stats.color
		var dmg := CombatMath.damage(stats.damage_pellet, zone != null, color_match, stats.crit_mult)
		var group := _group_for(groups, host)
		if group == null:
			group = HitGroup.new()
			group.host = host
			groups.append(group)
		group.damage += dmg
		group.crit = group.crit or color_match
		total += dmg
		any_crit = any_crit or color_match
	shot_fired.emit(hit_point, any_crit, stats.pellets)
	if total <= 0.0:
		return
	for group in groups:
		group.host.call("take_damage", group.damage, group.crit)
	hit_dealt.emit(total, any_crit, hit_point)

func _flash() -> void:
	muzzle.light_energy = 4.0
	var tw := create_tween()
	tw.tween_property(muzzle, "light_energy", 0.0, 0.07)

func _ray_end() -> Vector3:
	return ray.global_position - ray.global_transform.basis.z * stats.range_m

func _damage_host(collider: Object) -> Node:
	var node := collider as Node
	while node != null:
		if node.has_method("take_damage"):
			return node
		node = node.get_parent()
	return null

func _group_for(groups: Array[HitGroup], host: Node) -> HitGroup:
	for group in groups:
		if group.host == host:
			return group
	return null
