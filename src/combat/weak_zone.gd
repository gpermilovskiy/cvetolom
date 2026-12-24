class_name WeakZone
extends Area3D
## Уязвимая зона. Слой коллизии 3. RayCast оружия бьёт и по Area3D.

@export var color_id: Palette.WeaponColor = Palette.WeaponColor.AMBER

func _ready() -> void:
	var indicator := get_node_or_null("Indicator") as MeshInstance3D
	if indicator == null:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Palette.GAME_COLORS[color_id]
	mat.emission_enabled = true
	mat.emission = Palette.GAME_COLORS[color_id]
	mat.emission_energy_multiplier = 2.5
	indicator.material_override = mat