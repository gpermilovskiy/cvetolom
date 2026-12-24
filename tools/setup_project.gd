@tool
extends EditorScript
## Проверка/донастройка проекта. Запуск: Файл > Запустить (Ctrl+Shift+X).
## Отчёт дублируется в build/settings_report.txt.

const TARGET := {
	"display/window/size/viewport_width": 1280,
	"display/window/size/viewport_height": 800,
	"display/window/stretch/mode": "disabled",
	"rendering/anti_aliasing/quality/msaa_3d": 0,
	"rendering/textures/canvas_textures/default_texture_filter": 0,
	"internationalization/locale/fallback": "ru",
	"layer_names/3d_physics/layer_1": "world",
	"layer_names/3d_physics/layer_2": "enemy_body",
	"layer_names/3d_physics/layer_3": "weak_zone",
	"layer_names/3d_physics/layer_4": "player",
}
const REPORT := "res://build/settings_report.txt"

func _run() -> void:
	var lines: Array[String] = []
	var changed := 0
	for path in TARGET:
		var cur = ProjectSettings.get_setting(path) if ProjectSettings.has_setting(path) else null
		if cur == null or cur != TARGET[path]:
			ProjectSettings.set_setting(path, TARGET[path])
			changed += 1
			lines.append("ИСПРАВЛЕНО  %s: %s -> %s" % [path, cur, TARGET[path]])
		else:
			lines.append("OK          %s = %s" % [path, cur])
	if ResourceLoader.exists("res://src/main.tscn"):
		ProjectSettings.set_setting("application/run/main_scene", "res://src/main.tscn")
		lines.append("Главная сцена: res://src/main.tscn")
	else:
		lines.append("Главной сцены ещё нет (src/main.tscn) — для шага 3 это нормально.")
	ProjectSettings.save()
	lines.append("Рендерер: %s" % ProjectSettings.get_setting("rendering/renderer/rendering_method"))
	lines.append("Изменено: %d. Окно 1280x800 применится при F5, не к окну редактора." % changed)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var f := FileAccess.open(REPORT, FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lines))
		f.close()
		lines.append("Отчёт: " + ProjectSettings.globalize_path(REPORT))
	for l in lines:
		print(l)
