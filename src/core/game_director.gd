class_name GameDirector
extends Node

@onready var log_label: Label = $HUD/DamageLog
@onready var ammo_label: Label = $HUD/AmmoLabel
@onready var weapon_label: Label = $HUD/WeaponLabel
@onready var scrap_label: Label = $HUD/ScrapLabel
@onready var toast_label: Label = $HUD/ToastLabel
@onready var mute_btn: Button = $HUD/MuteButton
@onready var panel: WeaponPanel = $HUD/WeaponPanel
@onready var sfx: Sfx = $Sfx
@onready var fx: ShotFx = $SubViewportContainer/SubViewport/World/ShotFx
@onready var player: Player = $SubViewportContainer/SubViewport/World/Player
@onready var dummy: DummyTarget = $SubViewportContainer/SubViewport/World/Mannequin

var _menu_open: bool = false

func _ready() -> void:
	player.weapon.hit_dealt.connect(_on_hit)
	player.weapon.shot_fired.connect(_on_shot)
	player.weapon.dry_fired.connect(func() -> void: sfx.play("dry", -8.0))
	player.weapon.ammo_changed.connect(_on_ammo)
	player.weapon.weapon_changed.connect(_on_weapon)
	player.menu_requested.connect(_toggle_menu)
	player.scrap_changed.connect(_on_scrap)
	player.loot_gained.connect(_on_loot)
	panel.equip_requested.connect(_on_equip)
	panel.dismantle_requested.connect(_on_dismantle)
	panel.closed.connect(_toggle_menu)
	dummy.died.connect(_on_dummy_died)
	mute_btn.pressed.connect(_toggle_mute)
	_update_mute_label()
	_on_scrap(player.scrap)
	_on_weapon(player.weapon.stats)
	_on_ammo(player.weapon.ammo, player.weapon.stats.mag)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_M:
			_toggle_mute()
		elif event.physical_keycode == KEY_F9:
			get_tree().reload_current_scene()

func _on_hit(dmg: float, crit: bool, _p: Vector3) -> void:
	log_label.text = "Урон %.0f%s" % [dmg, "  КРИТ" if crit else ""]
	if crit:
		sfx.play("crit", -4.0)
		_hitstop()
	else:
		sfx.play("hit", -12.0)

func _on_shot(point: Vector3, crit: bool, pellets: int) -> void:
	fx.spawn(point, crit, pellets)
	player.kick(0.012 + 0.004 * pellets)
	sfx.play("shot", -6.0, randf_range(0.95, 1.05))

func _hitstop() -> void:
	Engine.time_scale = 0.05
	get_tree().create_timer(0.045, true, false, true).timeout.connect(
		func() -> void: Engine.time_scale = 0.2 if _menu_open else 1.0)

func _on_ammo(a: int, m: int) -> void:
	ammo_label.text = "%d / %d" % [a, m]

func _on_weapon(s: WeaponAssembler.Stats) -> void:
	if s == null:
		return
	weapon_label.text = "%s · %s" % [s.weapon_name, s.archetype]
	if _menu_open:
		panel.refresh(player.scrap)

func _on_scrap(v: int) -> void:
	scrap_label.text = "Лом: %d" % v

func _on_loot(n: String) -> void:
	toast_label.text = "Добыча: " + n
	sfx.play("loot", -5.0)
	get_tree().create_timer(2.5).timeout.connect(func() -> void: toast_label.text = "")

func _on_dummy_died() -> void:
	player.grant_loot()

func _on_equip(p: WeaponPartDef) -> void:
	player.equip_part(p)
	sfx.play("reload", -7.0)
	panel.refresh(player.scrap)

func _on_dismantle(p: WeaponPartDef) -> void:
	player.dismantle(p)
	sfx.play("hit", -9.0)
	panel.refresh(player.scrap)

func _toggle_mute() -> void:
	sfx.muted = not sfx.muted
	sfx.apply_mute()
	_update_mute_label()

func _update_mute_label() -> void:
	mute_btn.text = "Звук: ВЫКЛ (M)" if sfx.muted else "Звук: ВКЛ (M)"

func _toggle_menu() -> void:
	_menu_open = not _menu_open
	player.controls_locked = _menu_open
	player.weapon.locked = _menu_open
	if _menu_open:
		panel.open(player.inventory, player.equipped, player.scrap)
		Engine.time_scale = 0.2
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		panel.visible = false
		Engine.time_scale = 1.0
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
