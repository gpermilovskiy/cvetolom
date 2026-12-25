class_name Arena
extends Node3D
## Комната-арена 20x20: печёт навмеш при старте и отдаёт точки спавна.
signal nav_ready

@onready var nav_region: NavigationRegion3D = $NavRegion

func _ready() -> void:
	_bake.call_deferred()

func _bake() -> void:
	var map := get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(map, 0.2)
	NavigationServer3D.map_set_cell_height(map, 0.1)
	nav_region.bake_navigation_mesh()
	await get_tree().physics_frame
	await get_tree().physics_frame
	nav_ready.emit()

func spawn_points() -> Array[Marker3D]:
	var out: Array[Marker3D] = []
	var holder := get_node_or_null("SpawnPoints")
	if holder == null:
		return out
	for c in holder.get_children():
		var m := c as Marker3D
		if m != null:
			out.append(m)
	return out
