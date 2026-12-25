class_name FloorDirector
extends Node
## Последовательность комнат этажа по графу: двери как выбор 1/2, скейлинг, Изнанка.
signal room_started(index: int, total: int, name_ru: String)
signal room_cleared(index: int, total: int)
signal door_choice(names: Array[String])
signal floor_cleared(floor_index: int)
signal alternate_tint(enabled: bool)

@export var templates: Array[RoomTemplate] = []

var floor_index: int = 1
var _graph: RoomGraph
var _rooms: Array[Room] = []
var _current: int = 0
var _options: Array[int] = []
var _director: SpawnDirector
var _arena: Arena
var _player: Player
var _rng := RandomNumberGenerator.new()
var _base_seed: int = 0
var _started: bool = false

func setup(director: SpawnDirector, arena: Arena, player: Player, base_seed: int) -> void:
	_director = director
	_arena = arena
	_player = player
	_base_seed = base_seed
	if not _director.room_cleared.is_connected(_on_room_cleared):
		_director.room_cleared.connect(_on_room_cleared)

func start_floor() -> void:
	_build_floor()
	_started = true
	_enter_room(0)

func current_index() -> int:
	return _current

func current_room() -> Room:
	if _rooms.is_empty():
		return null
	return _rooms[_current]

func rooms_total() -> int:
	return _rooms.size()

func choose_option(pos: int) -> void:
	if pos < 0 or pos >= _options.size():
		return
	var target := _options[pos]
	_options.clear()
	_enter_room(target)

func next_floor() -> void:
	floor_index += 1
	start_floor()

func _build_floor() -> void:
	var seed_value := _base_seed + floor_index * 7919
	_rng.seed = seed_value
	_graph = RoomGraph.generate(templates, seed_value)
	_rooms.clear()
	for n in _graph.nodes:
		var room := Room.new()
		room.template = n.template
		room.floor_index = floor_index
		_rooms.append(room)
	_current = 0
	_options.clear()

func _enter_room(index: int) -> void:
	_current = index
	var room := _rooms[index]
	_director.setup(_player, _arena.spawn_points(), _arena, _rng.randi())
	_director.start_with_budget(room.scaled_budget(), _wants_elite(room))
	alternate_tint.emit(room.is_alternate())
	room_started.emit(index, _rooms.size(), room.template.name_ru)

func _wants_elite(room: Room) -> bool:
	if room.is_elite():
		return true
	return _rng.randf() < SpawnDirector.elite_chance(floor_index)

func _on_room_cleared() -> void:
	if not _started:
		return
	var room := _rooms[_current]
	if room.cleared:
		return
	room.cleared = true
	room_cleared.emit(_current, _rooms.size())
	_options = _graph.options_from(_current)
	if _options.is_empty():
		_started = false
		floor_cleared.emit(floor_index)
	else:
		var names: Array[String] = []
		for o in _options:
			names.append(_rooms[o].template.name_ru)
		door_choice.emit(names)
