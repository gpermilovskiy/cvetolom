class_name Palette
extends RefCounted
## Единый источник цветов: мир приглушённый, геймплей — насыщенная эмиссия.

enum WeaponColor { AMBER, CYAN, GREEN }

const GAME_COLORS := {
	WeaponColor.AMBER: Color("e69f00"),
	WeaponColor.CYAN:  Color("56b4e9"),
	WeaponColor.GREEN: Color("009e73"),
}
const GAME_SHAPES := {
	WeaponColor.AMBER: "▲", WeaponColor.CYAN: "●", WeaponColor.GREEN: "■",
}