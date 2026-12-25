@tool
extends EditorScript
## Генерирует 4 шаблона комнат в balance/rooms/.

const DIR := "res://balance/rooms/"

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_save_arena()
	_save_corridor()
	_save_elite()
	_save_service()
	EditorInterface.get_resource_filesystem().scan()
	print("Шаблоны комнат готовы: 4 файла.")

func _save_arena() -> void:
	var t := RoomTemplate.new()
	t.id = "arena_basic"
	t.name_ru = "Арена базовая"
	t.type = RoomTemplate.Type.ARENA
	t.size_m = Vector2(20, 20)
	t.enemy_budget_base = 11
	t.enemy_budget_per_floor = 3
	t.door_sockets = [Transform3D().translated(Vector3(10, 0, 0)), Transform3D().translated(Vector3(-10, 0, 0))]
	t.spawn_points = [Vector3(0, 0, 5), Vector3(5, 0, -5), Vector3(-5, 0, -5)]
	ResourceSaver.save(t, DIR + "arena_basic.tres")
	print("arena_basic.tres -> OK")

func _save_corridor() -> void:
	var t := RoomTemplate.new()
	t.id = "corridor_narrow"
	t.name_ru = "Коридор узкий"
	t.type = RoomTemplate.Type.CORRIDOR
	t.size_m = Vector2(8, 30)
	t.enemy_budget_base = 6
	t.enemy_budget_per_floor = 2
	t.door_sockets = [Transform3D().translated(Vector3(0, 0, 15)), Transform3D().translated(Vector3(0, 0, -15))]
	t.spawn_points = [Vector3(0, 0, 10), Vector3(0, 0, -10)]
	ResourceSaver.save(t, DIR + "corridor_narrow.tres")
	print("corridor_narrow.tres -> OK")

func _save_elite() -> void:
	var t := RoomTemplate.new()
	t.id = "elite_chamber"
	t.name_ru = "Камера элиты"
	t.type = RoomTemplate.Type.ELITE
	t.size_m = Vector2(25, 25)
	t.enemy_budget_base = 20
	t.enemy_budget_per_floor = 5
	t.door_sockets = [Transform3D().translated(Vector3(12, 0, 0)), Transform3D().translated(Vector3(-12, 0, 0))]
	t.spawn_points = [Vector3(0, 0, 8), Vector3(8, 0, -8), Vector3(-8, 0, -8)]
	ResourceSaver.save(t, DIR + "elite_chamber.tres")
	print("elite_chamber.tres -> OK")

func _save_service() -> void:
	var t := RoomTemplate.new()
	t.id = "service_hall"
	t.name_ru = "Сервисный зал"
	t.type = RoomTemplate.Type.SERVICE
	t.size_m = Vector2(15, 15)
	t.enemy_budget_base = 5
	t.enemy_budget_per_floor = 1
	t.door_sockets = [Transform3D().translated(Vector3(7, 0, 0)), Transform3D().translated(Vector3(-7, 0, 0))]
	t.spawn_points = [Vector3(0, 0, 5)]
	ResourceSaver.save(t, DIR + "service_hall.tres")
	print("service_hall.tres -> OK")