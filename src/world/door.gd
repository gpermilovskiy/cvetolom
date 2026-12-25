class_name Door
extends Node3D
## Дверь: закрыта по умолчанию, открывается по сигналу.

signal opened
signal closed

@onready var _mesh: MeshInstance3D = $Mesh
@onready var _collision: StaticBody3D = $Collision

var _is_open: bool = false

func _ready() -> void:
	close()

func open() -> void:
	if _is_open:
		return
	_is_open = true
	var tw := create_tween()
	tw.tween_property(_mesh, "position:y", 4.0, 0.5)
	tw.tween_callback(func() -> void:
		_collision.process_mode = Node.PROCESS_MODE_DISABLED
		opened.emit())

func close() -> void:
	if not _is_open:
		return
	_is_open = false
	_collision.process_mode = Node.PROCESS_MODE_INHERIT
	_mesh.position.y = 0.0
	closed.emit()