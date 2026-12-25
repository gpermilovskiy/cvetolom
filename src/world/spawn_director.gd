class_name SpawnDirector
extends Node
## Волны комнаты: бюджет задаётся извне (start_with_budget) или по этажу (start).
signal wave_started(index: int, total: int, count: int)
signal alive_changed(remaining: int)
signal enemy_spawned(enemy: Enemy)
signal enemy_died(enemy: Enemy)
signal room_cleared

@export var crawler_def: EnemyDef
@export var screamer_def: EnemyDef
@export var elite_def: EnemyDef
@export var crawler_cost: int = 1
@export var screamer_cost: int = 2
@export var wave_max: int = 5
@export var wave_pause: float = 1.5

var _player: Player = null
var _parent: Node3D = null
var _points: Array[Marker3D] = []
var _rng := RandomNumberGenerator.new()
var _waves: Array[int] = []
var _wave_index: int = 0
var _alive: Array[Enemy] = []
var _spawn_cursor: int = 0
var _running: bool = false
var _want_elite: bool = false

static func total_budget(floor_index: int) -> int:
	return 8 + 3 * floor_index

static func elite_chance(floor_index: int) -> float:
	return minf(0.05 * float(floor_index), 0.35)

static func split_waves(budget: int, per_wave_max: int) -> Array[int]:
	var out: Array[int] = []
	var left := budget
	while left > 0:
		var w := mini(left, per_wave_max)
		out.append(w)
		left -= w
	return out

static func compose_wave(budget: int, rng: RandomNumberGenerator, cost_melee: int, cost_ranged: int) -> Array[int]:
	var costs: Array[int] = []
	var left := budget
	while left > 0:
		if left >= cost_ranged and rng.randf() < 0.4:
			costs.append(cost_ranged)
			left -= cost_ranged
		else:
			costs.append(cost_melee)
			left -= cost_melee
	return costs

func setup(player: Player, points: Array[Marker3D], parent: Node3D, seed_value: int) -> void:
	_player = player
	_points = points
	_parent = parent
	_rng.seed = seed_value

func start(floor_index: int) -> void:
	start_with_budget(total_budget(floor_index))

func start_with_budget(budget: int, elite_room: bool = false) -> void:
	if _running or _player == null or _parent == null:
		return
	_waves = split_waves(budget, wave_max)
	_wave_index = 0
	_spawn_cursor = 0
	_want_elite = elite_room
	_running = true
	_start_next_wave()

func wants_elite() -> bool:
	return _want_elite

func remaining() -> int:
	return _alive.size()

func _start_next_wave() -> void:
	if not _running:
		return
	if _wave_index >= _waves.size():
		_running = false
		room_cleared.emit()
		return
	var budget := _waves[_wave_index]
	var costs := compose_wave(budget, _rng, crawler_cost, screamer_cost)
	var elite: Enemy = null
	if _wave_index == 0 and _want_elite:
		elite = _spawn_elite()
		if elite != null:
			_alive.append(elite)
	wave_started.emit(_wave_index, _waves.size(), costs.size() + (1 if elite != null else 0))
	for cost in costs:
		var enemy := _spawn_enemy(cost == screamer_cost)
		if enemy != null:
			_alive.append(enemy)
	alive_changed.emit(_alive.size())
	_wave_index += 1

func _spawn_enemy(ranged: bool) -> Enemy:
	var enemy: Enemy
	if ranged:
		enemy = EnemyScreamer.new()
		enemy.def = screamer_def
	else:
		enemy = EnemyCrawler.new()
		enemy.def = crawler_def
	if enemy.def == null:
		enemy.free()
		return null
	_parent.add_child(enemy)
	enemy.global_position = _pick_point().global_position
	enemy.setup(_player)
	enemy.died.connect(_on_enemy_died)
	enemy_spawned.emit(enemy)
	return enemy

func _spawn_elite() -> Enemy:
	if elite_def == null or _player == null or _parent == null:
		return null
	var enemy := EnemyHooker.new()
	enemy.def = elite_def
	_parent.add_child(enemy)
	enemy.global_position = _pick_point().global_position
	enemy.setup(_player)
	enemy.died.connect(_on_enemy_died)
	enemy_spawned.emit(enemy)
	return enemy

func _pick_point() -> Marker3D:
	var pts: Array[Marker3D] = []
	pts.assign(_points)
	pts.sort_custom(func(a: Marker3D, b: Marker3D) -> bool:
		return a.global_position.distance_squared_to(_player.global_position) > b.global_position.distance_squared_to(_player.global_position))
	var m := pts[_spawn_cursor % pts.size()]
	_spawn_cursor += 1
	return m

func _on_enemy_died(enemy: Enemy) -> void:
	_alive.erase(enemy)
	enemy_died.emit(enemy)
	alive_changed.emit(_alive.size())
	if not _running:
		return
	if not _alive.is_empty():
		return
	if _wave_index >= _waves.size():
		_running = false
		room_cleared.emit()
	else:
		get_tree().create_timer(wave_pause).timeout.connect(_start_next_wave)
