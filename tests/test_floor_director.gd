extends GutTest
## M2.3.0 «Провод этажа»: двери как выбор, переход по рёбрам графа, конец этажа.
## Тест дергает публичные сигналы (director.room_cleared) и публичные вызовы
## (choose_option/next_floor) — приватные шаги не подменяются.

const ROOM_DIR := "res://balance/rooms/"
const ROOM_FILES := ["arena_basic", "corridor_narrow", "elite_chamber", "service_hall"]

var _fd: FloorDirector = null
var _director: SpawnDirector = null
var _arena: Arena = null
var _player: Player = null

func _templates() -> Array[RoomTemplate]:
	var out: Array[RoomTemplate] = []
	for f in ROOM_FILES:
		out.append(load(ROOM_DIR + f + ".tres") as RoomTemplate)
	return out

func _floor(seed_value: int) -> FloorDirector:
	_arena = Arena.new()
	var holder := Node3D.new()
	holder.name = "SpawnPoints"
	var marker := Marker3D.new()
	holder.add_child(marker)
	_arena.add_child(holder)
	_director = SpawnDirector.new()
	_player = Player.new()
	_fd = FloorDirector.new()
	_fd.templates = _templates()
	_fd.setup(_director, _arena, _player, seed_value)
	return _fd

func after_each() -> void:
	if _fd != null:
		_fd.free()
	if _director != null:
		_director.free()
	if _arena != null:
		_arena.free()
	if _player != null:
		_player.free()
	_fd = null
	_director = null
	_arena = null
	_player = null

func test_clear_offers_doors_and_waits_for_choice() -> void:
	var fd := _floor(12345)
	var names: Array[String] = []
	fd.door_choice.connect(func(list: Array[String]) -> void: names.assign(list))
	fd.start_floor()
	assert_eq(fd.current_index(), 0, "старт с первой комнаты")
	assert_eq(fd.rooms_total() >= 4, true, "этаж 4-6 комнат")
	_director.room_cleared.emit()
	assert_gt(names.size(), 0, "двери предложены после зачистки")
	assert_eq(names[0].length() > 0, true, "имя двери не пустое")
	assert_eq(fd.current_index(), 0, "без выбора игрок остаётся в комнате")

func test_choose_option_advances_along_graph() -> void:
	var fd := _floor(777)
	fd.start_floor()
	_director.room_cleared.emit()
	fd.choose_option(0)
	assert_eq(fd.current_index(), 1, "первое ребро ведёт в комнату 1 (цепочка графа)")

func test_out_of_range_choice_is_ignored() -> void:
	var fd := _floor(42)
	fd.start_floor()
	_director.room_cleared.emit()
	fd.choose_option(5)
	assert_eq(fd.current_index(), 0, "несуществующая дверь не двигает забег")

func test_floor_walks_to_end_and_next_floor_restarts() -> void:
	var fd := _floor(999)
	var done: Array[int] = []
	fd.floor_cleared.connect(func(index: int) -> void: done.append(index))
	fd.start_floor()
	var total := fd.rooms_total()
	var guard := 0
	while done.is_empty() and guard < 12:
		guard += 1
		_director.room_cleared.emit()
		if done.is_empty():
			fd.choose_option(0)
	assert_false(done.is_empty(), "этаж проходится за<=12 шагов")
	assert_eq(done[0], 1, "завершился первый этаж")
	assert_eq(guard, total, "пройдено ровно столько комнат, сколько в этаже")
	fd.next_floor()
	assert_eq(fd.floor_index, 2, "следующий этаж")
	assert_eq(fd.current_index(), 0, "новый этаж начинается с первой комнаты")

func test_elite_room_always_requests_elite() -> void:
	var fd := _floor(3)
	var room := Room.new()
	room.template = load(ROOM_DIR + "elite_chamber.tres") as RoomTemplate
	room.floor_index = 1
	assert_true(fd._wants_elite(room), "камера элиты всегда просит элиту")
	room.template = load(ROOM_DIR + "service_hall.tres") as RoomTemplate
	room.floor_index = 20
	assert_eq(SpawnDirector.elite_chance(20), 0.35, "шанс элиты ограничен 0.35")
