@tool
extends EditorScript
## M2.2.1: вся сборка — в tools/scene_factory.gd. Редактор не трогаем.
func _run() -> void:
	SceneFactory.build_all()
	EditorInterface.get_resource_filesystem().scan()
	print("Готово. Переоткрой main.tscn и жми F5.")
