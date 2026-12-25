class_name Room
extends RefCounted
## Комната как данные прогрессии: шаблон, этаж, скейлинг бюджета, состояние.
var template: RoomTemplate
var floor_index: int = 1
var cleared: bool = false

func scaled_budget() -> int:
	var base := template.enemy_budget_base + template.enemy_budget_per_floor * (floor_index - 1)
	return int(ceili(base * pow(1.18, floor_index - 1)))

func is_elite() -> bool:
	return template.type == RoomTemplate.Type.ELITE

func is_alternate() -> bool:
	return is_elite() or floor_index % 3 == 0
