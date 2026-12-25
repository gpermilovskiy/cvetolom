class_name DummyTarget
extends Node3D

signal died
signal damaged(amount: float, crit: bool)

@export var max_hp: float = 100.0
var hp: float = 100.0
var _dead: bool = false

func _ready() -> void:
	hp = max_hp

func take_damage(amount: float, crit: bool, _zone: bool = false, _color_match: bool = false) -> void:
	if _dead:
		return
	hp -= amount
	damaged.emit(amount, crit)
	if hp <= 0.0:
		_dead = true
		visible = false
		died.emit()
		get_tree().create_timer(3.0).timeout.connect(_respawn)

func _respawn() -> void:
	hp = max_hp
	_dead = false
	visible = true