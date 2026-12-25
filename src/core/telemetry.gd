class_name Telemetry
extends Node
## Запись событий забега в CSV: user://telemetry.csv (перезаписывается на каждый забег).
## Колонки фиксированы одной строкой: попадания по зонам/цветам, убийства с TTK, лут, смерти (GDD §15).

const PATH := "user://telemetry.csv"
const COLUMNS := "timestamp,event,floor,room,enemy,loot,damage,crit,zone,color_match,phase,switches,ttk_s"

var _file: FileAccess = null

func _ready() -> void:
	_file = FileAccess.open(PATH, FileAccess.WRITE)
	if _file == null:
		push_warning("Телеметрия недоступна: %s" % PATH)
		return
	_file.store_line(COLUMNS)
	_file.flush()

func log_hit(floor_idx: int, room_idx: int, enemy_id: String, damage: float, crit: bool,
		zone: bool, color_match: bool, phase: int, switches: int, ttk: float) -> void:
	_write("hit", floor_idx, room_idx, enemy_id, "", damage, crit, zone, color_match, phase, switches, ttk)

func log_kill(floor_idx: int, room_idx: int, enemy_id: String, damage: float,
		phase: int, switches: int, ttk: float) -> void:
	_write("kill", floor_idx, room_idx, enemy_id, "", damage, false, false, false, phase, switches, ttk)

func log_loot(floor_idx: int, room_idx: int, part_name: String, tier: int) -> void:
	_write("loot", floor_idx, room_idx, "", "%s (тир %d)" % [part_name, tier],
		0.0, false, false, false, 0, 0, 0.0)

func log_death(floor_idx: int, room_idx: int, cause: String) -> void:
	_write("death", floor_idx, room_idx, cause, "", 0.0, false, false, false, 0, 0, 0.0)

func _write(event: String, floor_idx: int, room_idx: int, enemy_id: String, loot: String,
		damage: float, crit: bool, zone: bool, color_match: bool, phase: int,
		switches: int, ttk: float) -> void:
	if _file == null:
		return
	_file.store_line("%.3f,%s,%d,%d,%s,%s,%.1f,%s,%s,%s,%d,%d,%.2f" % [
		Time.get_ticks_msec() / 1000.0, event, floor_idx, room_idx, enemy_id, loot,
		damage, str(crit), str(zone), str(color_match), phase, switches, ttk])
	_file.flush()
