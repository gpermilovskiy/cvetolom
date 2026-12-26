class_name HitscanWeapon
extends Node3D
signal hit_dealt(damage: float, is_crit: bool, point: Vector3)
signal shot_fired(from: Vector3, point: Vector3, crit: bool, pellets: int)
signal dry_fired
signal ammo_changed(ammo: int, mag: int)
signal weapon_changed(stats: WeaponAssembler.Stats)
signal reload_progress(t: float, total: float, kind: int)
signal overheat_changed(heat: float, overheated: bool)
signal continuous_beam_changed(active: bool, from: Vector3, point: Vector3, crit: bool)
signal reload_timing(success: bool)
signal reload_window(center_frac: float, width_frac: float)

enum ReloadPhase { IDLE, DRUM_START, DRUM_LOAD, DRUM_END, SWAP }

class HitGroup extends RefCounted:
	var host: Node
	var damage: float = 0.0
	var crit: bool = false
	var zone: bool = false
	var color_match: bool = false

@onready var ray: RayCast3D = $RayCast3D
@onready var muzzle: OmniLight3D = $MuzzleLight

var stats: WeaponAssembler.Stats = null
var ammo: int = 0
var player_body: Player = null
var reloading: float = 0.0
var reload_total: float = 0.0
var reload_phase: ReloadPhase = ReloadPhase.IDLE
var reload_phase_time: float = 0.0
var cool: float = 0.0
var locked: bool = false
var heat: float = 0.0
var overheated: bool = false
var overheat_cool: float = 0.0
var beam_active: bool = false
var _beam_accum: float = 0.0
var _swap_attempted: bool = false
var _rng := RandomNumberGenerator.new()

const DRUM_START_S := 0.20
const DRUM_END_S := 0.10
const BEAM_TICK := 0.05
const PLASMA_HEAT_PER_SECOND := 0.30
const PLASMA_HEAT_COOL_PER_SECOND := 0.20
const SWAP_CENTER := 0.5
const SWAP_FAIL_PENALTY := 0.4
const VIEWMODEL_DIR := "res://assets/models/"
const VIEWMODEL_NAMES := {
	WeaponPartDef.BarrelKind.SHOTGUN: ["viewmodel_shotgun.tscn", "viewmodel_shotgun.glb"],
	WeaponPartDef.BarrelKind.RIFLE: ["viewmodel_rifle.tscn", "viewmodel_rifle.glb"],
	WeaponPartDef.BarrelKind.LONG: ["viewmodel_long.tscn", "viewmodel_long.glb"],
}
const TINT_EMISSION := 2.5
@export var viewmodel_offset: Vector3 = Vector3(0.24, -0.20, -0.42)
@export var viewmodel_rotation_deg: Vector3 = Vector3.ZERO
@export var viewmodel_scale: float = 1.0
var viewmodel: Node3D = null

func _ready() -> void:
	_rng.randomize()

func equip(parts: Dictionary) -> void:
	var assembled := WeaponAssembler.assemble(parts)
	if assembled == null:
		return
	ammo = assembled.mag if stats == null else mini(ammo, assembled.mag)
	stats = assembled
	_reset_reload()
	cool = 0.0
	heat = 0.0
	overheated = false
	overheat_cool = 0.0
	beam_active = false
	_refresh_viewmodel(parts)
	weapon_changed.emit(stats)
	ammo_changed.emit(ammo, stats.mag)
	overheat_changed.emit(heat, overheated)

func _process(delta: float) -> void:
	if stats == null or locked:
		return
	cool = maxf(0.0, cool - delta)
	if overheated:
		overheat_cool -= delta
		overheat_changed.emit(heat, overheated)
		if overheat_cool <= 0.0:
			overheated = false
			heat = 0.0
			overheat_changed.emit(heat, overheated)
		return
	if stats.reload_kind == WeaponPartDef.ReloadKind.NONE:
		_tick_beam(delta)
		return
	if stats.reload_kind == WeaponPartDef.ReloadKind.SINGLE and reload_phase != ReloadPhase.IDLE:
		_tick_drum(delta)
		return
	if stats.reload_kind == WeaponPartDef.ReloadKind.SWAP and reload_phase == ReloadPhase.SWAP:
		_tick_swap(delta)
		return
	if not beam_active:
		heat = maxf(0.0, heat - PLASMA_HEAT_COOL_PER_SECOND * delta)
		overheat_changed.emit(heat, overheated)
	if Input.is_action_just_pressed("fire"):
		fire()
	elif stats.reload_kind != WeaponPartDef.ReloadKind.SINGLE and stats.fire_mode == WeaponPartDef.FireMode.AUTO and Input.is_action_pressed("fire") and cool <= 0.0:
		fire()
	if Input.is_action_just_pressed("reload"):
		start_reload()

func can_fire() -> bool:
	if stats == null or locked or overheated or cool > 0.0:
		return false
	if reload_phase == ReloadPhase.DRUM_START or reload_phase == ReloadPhase.DRUM_END:
		return false
	if reload_phase == ReloadPhase.DRUM_LOAD and ammo <= 0:
		return false
	return true

func fire() -> void:
	if not can_fire():
		return
	if stats.reload_kind == WeaponPartDef.ReloadKind.NONE:
		return
	if ammo <= 0:
		if stats.reload_kind == WeaponPartDef.ReloadKind.SINGLE:
			start_reload()
		else:
			dry_fired.emit()
			start_reload()
		return
	ammo -= 1
	ammo_changed.emit(ammo, stats.mag)
	cool = _fire_cooldown(stats)
	_flash()
	_fire_raycast(stats.damage_pellet * stats.damage_mult, false)

static func _fire_cooldown(s: WeaponAssembler.Stats) -> float:
	if s == null:
		return 0.0
	if s.reload_kind == WeaponPartDef.ReloadKind.SINGLE:
		return 0.0 if s.fire_mode == WeaponPartDef.FireMode.SEMI else 60.0 / s.rof
	return 60.0 / s.rof

func start_reload() -> void:
	if stats == null or overheated or reload_phase != ReloadPhase.IDLE:
		return
	if stats.reload_kind == WeaponPartDef.ReloadKind.SINGLE:
		if ammo >= stats.mag:
			return
		reload_phase = ReloadPhase.DRUM_START
		reload_phase_time = DRUM_START_S
		reloading = 0.0
		reload_total = DRUM_START_S + DRUM_END_S + _drum_round_time() * float(stats.mag - ammo)
		reload_progress.emit(reload_phase_time, DRUM_START_S, int(stats.reload_kind))
		return
	if stats.reload_kind == WeaponPartDef.ReloadKind.SWAP:
		if ammo >= stats.mag:
			return
		reload_phase = ReloadPhase.SWAP
		reloading = stats.reload
		reload_total = stats.reload
		_swap_attempted = false
		reload_window.emit(SWAP_CENTER, stats.perfect_window)
		reload_progress.emit(reloading, reload_total, int(stats.reload_kind))

func _drum_round_time() -> float:
	return maxf(0.12, stats.reload)

func _tick_drum(delta: float) -> void:
	if reload_phase == ReloadPhase.DRUM_START:
		reload_phase_time = maxf(0.0, reload_phase_time - delta)
		reload_progress.emit(reload_phase_time, DRUM_START_S, int(stats.reload_kind))
		if reload_phase_time <= 0.0:
			reload_phase = ReloadPhase.DRUM_LOAD
			reloading = _drum_round_time()
		return
	if reload_phase == ReloadPhase.DRUM_END:
		reload_phase_time = maxf(0.0, reload_phase_time - delta)
		reload_progress.emit(reload_phase_time, DRUM_END_S, int(stats.reload_kind))
		if reload_phase_time <= 0.0:
			_reset_reload()
			reload_progress.emit(0.0, 0.0, int(stats.reload_kind))
		return
	if Input.is_action_just_pressed("fire") and ammo >= 1:
		_reset_reload()
		reload_progress.emit(0.0, 0.0, int(stats.reload_kind))
		fire()
		return
	reloading = maxf(0.0, reloading - delta)
	if reloading <= 0.0:
		if ammo < stats.mag:
			ammo += 1
			ammo_changed.emit(ammo, stats.mag)
		if ammo < stats.mag:
			reloading = _drum_round_time()
		else:
			reload_phase = ReloadPhase.DRUM_END
			reload_phase_time = DRUM_END_S
	reload_progress.emit(reloading, _drum_round_time(), int(stats.reload_kind))

func _tick_swap(delta: float) -> void:
	if Input.is_action_just_pressed("reload"):
		_attempt_swap_timing()
	reloading -= delta
	reload_progress.emit(reloading, reload_total, int(stats.reload_kind))
	if reloading <= 0.0:
		ammo = stats.mag
		ammo_changed.emit(ammo, stats.mag)
		_reset_reload()
		reload_progress.emit(0.0, 0.0, int(stats.reload_kind))

func _attempt_swap_timing() -> void:
	if reload_phase != ReloadPhase.SWAP or _swap_attempted or reload_total <= 0.0:
		return
	_swap_attempted = true
	var elapsed := reload_total - reloading
	if swap_success(elapsed, reload_total, stats.perfect_window):
		ammo = stats.mag
		ammo_changed.emit(ammo, stats.mag)
		_reset_reload()
		reload_progress.emit(0.0, 0.0, int(stats.reload_kind))
		reload_timing.emit(true)
	else:
		reloading += SWAP_FAIL_PENALTY
		reload_total += SWAP_FAIL_PENALTY
		reload_timing.emit(false)

static func swap_success(elapsed: float, total: float, window: float) -> bool:
	var center := total * SWAP_CENTER
	var half := total * window * 0.5
	return absf(elapsed - center) <= half

func _tick_beam(delta: float) -> void:
	if Input.is_action_pressed("fire") and not overheated:
		beam_active = true
		_beam_accum += delta
		while _beam_accum >= BEAM_TICK:
			_beam_accum -= BEAM_TICK
			_beam_tick()
			if overheated:
				break
	else:
		if beam_active:
			beam_active = false
			continuous_beam_changed.emit(false, tracer_origin(), tracer_origin(), false)
		_beam_accum = 0.0
		heat = maxf(0.0, heat - PLASMA_HEAT_COOL_PER_SECOND * delta)
		overheat_changed.emit(heat, overheated)

func _beam_tick() -> void:
	heat = minf(1.0, heat + PLASMA_HEAT_PER_SECOND * BEAM_TICK)
	if heat >= 1.0:
		overheated = true
		overheat_cool = stats.overheat_cooldown
		beam_active = false
		overheat_changed.emit(heat, overheated)
		continuous_beam_changed.emit(false, tracer_origin(), tracer_origin(), false)
		return
	overheat_changed.emit(heat, overheated)
	_fire_raycast(plasma_damage(stats.damage_pellet, heat), true)

static func plasma_damage(base: float, current_heat: float) -> float:
	return base * (0.35 + current_heat * 1.65)

func _reset_reload() -> void:
	reloading = 0.0
	reload_total = 0.0
	reload_phase_time = 0.0
	reload_phase = ReloadPhase.IDLE
	_swap_attempted = false

func is_ranged() -> bool:
	if stats == null:
		return false
	return stats.barrel_kind != WeaponPartDef.BarrelKind.SHOTGUN

func _fire_raycast(base_damage: float, continuous: bool) -> void:
	if not is_inside_tree() or ray == null:
		return
	var groups: Array[HitGroup] = []
	var total := 0.0
	var any_crit := false
	var aim_point := _camera_aim_point()
	var hit_point := aim_point
	var origin := tracer_origin()
	var aim_dir := aim_direction_from_muzzle()
	var spread_tan := tan(deg_to_rad(stats.spread))
	var best_dist := INF
	var pellets := 1 if continuous else stats.pellets
	for i in pellets:
		var right := aim_dir.cross(Vector3.UP).normalized()
		if right.length_squared() < 0.001:
			right = aim_dir.cross(Vector3.FORWARD).normalized()
		var up := right.cross(aim_dir).normalized()
		var sx := _rng.randf_range(-spread_tan, spread_tan)
		var sy := _rng.randf_range(-spread_tan, spread_tan)
		var dir := (aim_dir + right * sx + up * sy).normalized()
		ray.global_position = origin
		ray.global_transform.basis = Basis.looking_at(dir, up)
		ray.target_position = Vector3(0.0, 0.0, -stats.range_m)
		ray.force_raycast_update()
		var point := ray.get_collision_point() if ray.is_colliding() else origin + dir * stats.range_m
		var dist := ray.global_position.distance_to(point)
		if dist < best_dist:
			best_dist = dist
			hit_point = point
		if not ray.is_colliding():
			continue
		var collider: Object = ray.get_collider()
		var host := _damage_host(collider)
		if host == null:
			continue
		var zone := collider as WeakZone
		var color_match := zone != null and stats.color != Palette.WeaponColor.COLORLESS and zone.color_id == stats.color
		var dmg := CombatMath.damage(base_damage, zone != null, color_match, stats.crit_mult)
		var group := _group_for(groups, host)
		if group == null:
			group = HitGroup.new()
			group.host = host
			groups.append(group)
		group.damage += dmg
		group.crit = group.crit or color_match
		group.zone = group.zone or zone != null
		group.color_match = group.color_match or color_match
		total += dmg
		any_crit = any_crit or color_match
	if continuous:
		continuous_beam_changed.emit(true, origin, hit_point, any_crit)
	else:
		shot_fired.emit(origin, hit_point, any_crit, pellets)
	if total > 0.0:
		for group in groups:
			group.host.call("take_damage", group.damage, group.crit, group.zone, group.color_match)
		hit_dealt.emit(total, any_crit, hit_point)

func _camera_aim_point() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return _ray_end()
	return camera.global_position - camera.global_transform.basis.z * stats.range_m

func tracer_origin() -> Vector3:
	return muzzle.global_position if muzzle != null else global_position

func aim_direction_from_muzzle() -> Vector3:
	return (_camera_aim_point() - tracer_origin()).normalized()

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

func _flash() -> void:
	muzzle.light_energy = 4.0
	var tw := create_tween()
	tw.tween_property(muzzle, "light_energy", 0.0, 0.07)

static func viewmodel_candidates(kind: WeaponPartDef.BarrelKind, explicit: String) -> PackedStringArray:
	var candidates := PackedStringArray()
	if not explicit.is_empty():
		candidates.append(explicit)
		return candidates
	if VIEWMODEL_NAMES.has(kind):
		for file_name in VIEWMODEL_NAMES[kind]:
			candidates.append(VIEWMODEL_DIR + String(file_name))
	return candidates

static func viewmodel_path(kind: WeaponPartDef.BarrelKind, explicit: String) -> String:
	for candidate in viewmodel_candidates(kind, explicit):
		if ResourceLoader.exists(candidate):
			return candidate
	return ""

func _refresh_viewmodel(parts: Dictionary) -> void:
	if stats == null:
		return
	var barrel := parts.get(WeaponPartDef.Slot.BARREL) as WeaponPartDef
	var explicit := "" if barrel == null else barrel.viewmodel
	var path := viewmodel_path(stats.barrel_kind, explicit)
	if viewmodel != null and String(viewmodel.get_meta("source", "")) == path:
		_apply_viewmodel_tint()
		return
	_clear_viewmodel()
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	var scene := load(path) as PackedScene
	if scene == null:
		return
	viewmodel = scene.instantiate() as Node3D
	if viewmodel == null:
		return
	viewmodel.name = "Viewmodel"
	viewmodel.set_meta("source", path)
	viewmodel.position = viewmodel_offset
	viewmodel.rotation_degrees = viewmodel_rotation_deg
	viewmodel.scale = Vector3.ONE * viewmodel_scale
	add_child(viewmodel)
	_align_muzzle()
	_apply_viewmodel_tint()

func _clear_viewmodel() -> void:
	if viewmodel == null:
		return
	remove_child(viewmodel)
	viewmodel.queue_free()
	viewmodel = null

func _align_muzzle() -> void:
	if viewmodel == null or muzzle == null:
		return
	var marker := viewmodel.find_child("Muzzle", true, false) as Node3D
	if marker == null:
		return
	if is_inside_tree():
		muzzle.position = to_local(marker.global_position)
	else:
		muzzle.position = viewmodel.position + marker.position

func _apply_viewmodel_tint() -> void:
	if viewmodel == null or stats == null:
		return
	var tint := viewmodel.find_child("Tint", true, false) as MeshInstance3D
	if tint == null:
		return
	var mat := StandardMaterial3D.new()
	var col: Color = Palette.GAME_COLORS[stats.color]
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = TINT_EMISSION
	tint.material_override = mat
