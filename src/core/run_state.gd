class_name RunState
extends RefCounted
## Состояние забега: этаж, HP игрока, seed.

var floor_index: int = 1
var player_hp: float = 100.0
var player_max_hp: float = 100.0
var seed_value: int = 0

func reset() -> void:
	floor_index = 1
	player_hp = player_max_hp
	seed_value = randi()

func next_floor() -> void:
	floor_index += 1