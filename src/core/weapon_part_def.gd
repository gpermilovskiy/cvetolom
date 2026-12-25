class_name WeaponPartDef
extends Resource
enum Slot { BARREL, FRAME, GRIP, MAG, STOCK, SIGHT }
enum BarrelKind { SHOTGUN, RIFLE, LONG }
enum FireMode { SEMI, AUTO }
enum ReloadKind { SINGLE, SWAP, NONE }
@export var slot: Slot = Slot.FRAME
@export var part_name: String = ""
@export var tier: int = 0
@export var scrap_value: int = 5
@export var damage_base: float = 0.0
@export var rof_base: float = 0.0
@export var barrel_mult: float = 0.0
@export var barrel_kind: BarrelKind = BarrelKind.RIFLE
@export var pellets: int = 1
@export var spread_deg: float = 0.0
@export var range_m: float = 40.0
@export var fire_mode: FireMode = FireMode.SEMI
@export var color: Palette.WeaponColor = Palette.WeaponColor.AMBER
@export var mag_size: int = 0
@export var reload_s: float = 0.0
@export var reload_kind: ReloadKind = ReloadKind.SWAP
@export var overheat_cooldown: float = 2.0
@export var perfect_window: float = 0.3
@export var stability: float = 0.0
@export var accuracy: float = 0.0
## Вьюмодель в руках игрока (пусто = взять по конвенции вида ствола, см. HitscanWeapon).
@export var viewmodel: String = ""
@export var affixes: Array[AffixDef] = []
