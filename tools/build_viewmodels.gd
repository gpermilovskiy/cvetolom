@tool
extends EditorScript
## Генерирует вьюмодели в assets/models/ из Night-Shift-10-Free-CC0.
## Запуск: редактор → вкладка Script → открыть этот файл → Файл → «Выполнить».
## Исходные GLB имеют +Y up, muzzle вдоль -X; сцена ориентирует оружие вглубь (-Z).
## CC0 1.0, автор Polyy.ai; см. docs/ASSETS_LICENSES.md.

const OUT_DIR := "res://assets/models/"
const BASE := "res://assets/models/Night-Shift-10-Free-CC0/Standard/"
## Вид ствола → GLB, длина по X из Inventory.csv, масштаб к удобному экранному размеру.
const MODELS := {
	"shotgun": {"file": "Shotguns & sport/Switchyard.glb", "scale": 0.48, "muzzle_x": -0.752928, "muzzle_y": 0.061647, "muzzle_z": 0.0},
	"rifle": {"file": "Automatics/Transit.glb", "scale": 0.72, "muzzle_x": -0.543355, "muzzle_y": 0.137555, "muzzle_z": -0.000001},
	"long": {"file": "Rifles/Timber.glb", "scale": 0.52, "muzzle_x": -0.626848, "muzzle_y": 0.112063, "muzzle_z": -0.006504},
}

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	for kind in MODELS:
		_build(String(kind), MODELS[kind] as Dictionary)
	EditorInterface.get_resource_filesystem().scan()
	print("Вьюмодели Night Shift готовы: %d сцены в %s" % [MODELS.size(), OUT_DIR])

func _build(kind: String, config: Dictionary) -> void:
	var source_path := BASE + String(config["file"])
	var source := load(source_path) as PackedScene
	if source == null:
		push_error("GLB не загрузился: " + source_path)
		return
	var root := Node3D.new()
	root.name = "Viewmodel"
	var imported := source.instantiate() as Node3D
	if imported == null:
		push_error("Корень GLB не Node3D: " + source_path)
		root.free()
		return
	imported.name = "ImportedModel"
	imported.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	var model_scale := float(config["scale"])
	imported.scale = Vector3.ONE * model_scale
	root.add_child(imported)
	imported.owner = root
	var marker := Marker3D.new()
	marker.name = "Muzzle"
	# Исходный muzzle по -X; после поворота импортированной модели -90° по Y он лежит по -Z.
	marker.position = Vector3(
		float(config["muzzle_z"]) * model_scale,
		float(config["muzzle_y"]) * model_scale,
		float(config["muzzle_x"]) * model_scale)
	root.add_child(marker)
	marker.owner = root
	var packed := PackedScene.new()
	var scene_path := OUT_DIR + "viewmodel_" + kind + ".tscn"
	if packed.pack(root) != OK:
		push_error("Не упаковалось: " + kind)
		root.free()
		return
	var err := ResourceSaver.save(packed, scene_path)
	root.free()
	print("%s -> %s (save=%d) | scale=%.2f | muzzle=%s" % [kind, scene_path, err, model_scale, str(marker.position)])
