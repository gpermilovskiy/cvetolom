class_name EnemyDef
extends Resource
## Данные врага (баланс + габариты/цвет зоны). Источник истины — .tres в balance/enemies.
## M2.3 «Фазовый цвет»: zone_phases задаёт цикл смены цвета зоны; пусто или 1 цвет — статичная зона.
## Формулы фаз живут здесь (данные и их арифметика рядом, тестируются без дерева сцены).
@export var id: String = ""
@export var name_ru: String = ""
@export var max_hp: float = 100.0
@export var speed: float = 4.0
@export var damage: float = 10.0
@export var attack_range: float = 1.7
@export var attack_windup: float = 0.4
@export var attack_cooldown: float = 1.0
@export var scrap_min: int = 2
@export var scrap_max: int = 4
@export var part_drop_pct: float = 0.35
@export var body_radius: float = 0.4
@export var body_height: float = 1.6
@export var body_color: Color = Color("2a2622")
@export var zone_offset: Vector3 = Vector3(0, 1.3, -0.4)
@export var zone_radius: float = 0.2
@export var zone_color: Palette.WeaponColor = Palette.WeaponColor.AMBER
@export var zone_phases: Array[int] = []
@export var phase_time: float = 4.0
@export var phase_telegraph: float = 0.5
@export var is_elite: bool = false
@export var elite_loot_mult: float = 2.0

func has_phases() -> bool:
	return zone_phases.size() > 1 and phase_time > 0.0

func cycle_time() -> float:
	if not has_phases():
		return 0.0
	return phase_time * float(zone_phases.size())

func phase_index_at(t: float) -> int:
	if not has_phases():
		return 0
	var count := zone_phases.size()
	return int(floor(maxf(0.0, t) / phase_time)) % count

func zone_color_at(t: float) -> Palette.WeaponColor:
	if not has_phases():
		return zone_color
	return zone_phases[phase_index_at(t)] as Palette.WeaponColor

func time_into_phase(t: float) -> float:
	if not has_phases():
		return 0.0
	return fposmod(maxf(0.0, t), phase_time)

func time_to_phase_end(t: float) -> float:
	if not has_phases():
		return 0.0
	return phase_time - time_into_phase(t)

func in_telegraph_at(t: float) -> bool:
	if not has_phases() or phase_telegraph <= 0.0:
		return false
	return time_into_phase(t) >= phase_time - phase_telegraph
