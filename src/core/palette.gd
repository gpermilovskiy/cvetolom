class_name Palette
extends RefCounted
## Два независимых цветовых канала:
## 1) Стихия (WeaponColor) — модификация урона рамы, крит по зоне; форма-глиф дублирует.
## 2) Редкость (TierColor) — внешний вид лута (сфера, имя детали); определяется тиром.
enum WeaponColor { AMBER, CYAN, GREEN, COLORLESS }

const GAME_COLORS := {
	WeaponColor.AMBER: Color("e69f00"),
	WeaponColor.CYAN: Color("56b4e9"),
	WeaponColor.GREEN: Color("009e73"),
	WeaponColor.COLORLESS: Color("9a9a9a"),
}
const GAME_SHAPES := {
	WeaponColor.AMBER: "▲",
	WeaponColor.CYAN: "●",
	WeaponColor.GREEN: "■",
	WeaponColor.COLORLESS: "◇",
}
const TIER_COLORS := {
	0: Color("9a9a9a"),
	1: Color("009e73"),
	2: Color("56b4e9"),
	3: Color("7a4fd0"),
	4: Color("e69f00"),
	5: Color("c9452f"),
}
const TIER_NAMES := {
	0: "Обычный",
	1: "Необычный",
	2: "Редкий",
	3: "Эпический",
	4: "Легендарный",
	5: "Реликвия",
}

static func tier_color(tier: int) -> Color:
	return TIER_COLORS[clampi(tier, 0, 5)]

static func tier_name(tier: int) -> String:
	return TIER_NAMES[clampi(tier, 0, 5)]
