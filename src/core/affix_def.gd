class_name AffixDef
extends Resource

enum Stat { DAMAGE_PCT, ROF_PCT, PELLETS_PCT, MAG_ADD, RELOAD_PCT, CRIT_PCT }

@export var stat: Stat = Stat.DAMAGE_PCT
@export var value: float = 0.0
@export var label_ru: String = ""