class_name RoomTemplate
extends Resource
## Шаблон комнаты: геометрия + сокеты дверей + тип.

enum Type { ARENA, CORRIDOR, ELITE, SERVICE }

@export var id: String = ""
@export var name_ru: String = ""
@export var type: Type = Type.ARENA
@export var size_m: Vector2 = Vector2(20, 20)
@export var enemy_budget_base: int = 11
@export var enemy_budget_per_floor: int = 3
@export var door_sockets: Array[Transform3D] = []
@export var spawn_points: Array[Vector3] = []
@export var is_mirrored: bool = false