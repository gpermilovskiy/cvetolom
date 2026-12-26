class_name GameDirector
extends Node
## Владелец забега: этаж (FloorDirector) → комнаты → бой → двери → следующий этаж.
## Читает только вычисленные статы; формулы остаются в CombatMath/WeaponAssembler/EnemyDef.

const BUILD_TAG := "M2.3.0"
const ROOM_CLEAR_HEAL := 20.0
const FLOOR_CLEAR_PAUSE := 3.0
## Оболочка — параметры Environment из main.tscn (M2.1).
const SHELL_FOG := Color(0.14117648, 0.101960786, 0.07058824, 1)
const SHELL_BG := Color(0.050980393, 0.043137256, 0.03137255, 1)
const SHELL_AMBIENT := Color(0.101960786, 0.08235294, 0.07058824, 1)
const SHELL_FOG_DENSITY := 0.06
## Изнанка — QA §M2.2 п.4 (#5a1f12 / #0d0808) + красноватый амбиент и плотный туман.
const BACK_FOG := Color(0.3529412, 0.12156863, 0.07058824, 1)
const BACK_BG := Color(0.050980393, 0.03137255, 0.03137255, 1)
const BACK_AMBIENT := Color(0.18, 0.07, 0.09, 1)
const BACK_FOG_DENSITY := 0.11

@onready var log_label: Label = $HUD/DamageLog
@onready var hp_label: Label = $HUD/HealthLabel
@onready var wave_label: Label = $HUD/WaveLabel
@onready var version_label: Label = $HUD/VersionLabel
@onready var floor_label: Label = $HUD/FloorLabel
@onready var door_label: Label = $HUD/DoorLabel
@onready var ammo_label: Label = $HUD/AmmoLabel
@onready var weapon_label: Label = $HUD/WeaponLabel
@onready var scrap_label: Label = $HUD/ScrapLabel
@onready var toast_label: Label = $HUD/ToastLabel
@onready var mute_btn: Button = $HUD/MuteButton
@onready var flash_rect: ColorRect = $HUD/DamageFlash
@onready var death_screen: Control = $HUD/DeathScreen
@onready var death_button: Button = $HUD/DeathScreen/RestartButton
@onready var panel: WeaponPanel = $HUD/WeaponPanel
@onready var crosshair: ColorRect = $HUD/Crosshair
@onready var reload_label: Label = $HUD/ReloadLabel
@onready var reload_bar: ColorRect = $HUD/ReloadBar
@onready var heat_label: Label = $HUD/HeatLabel
@onready var pickup_prompt: Label = $HUD/PickupPrompt
@onready var sfx: Sfx = $Sfx
@onready var fx: ShotFx = $SubViewportContainer/SubViewport/World/ShotFx
@onready var player: Player = $SubViewportContainer/SubViewport/World/Player
@onready var arena: Arena = $SubViewportContainer/SubViewport/World/Arena
@onready var world_env: WorldEnvironment = $SubViewportContainer/SubViewport/World/WorldEnvironment
@onready var director: SpawnDirector = $SpawnDirector
@onready var floors: FloorDirector = $FloorDirector
@onready var telemetry: Telemetry = $Telemetry

var _menu_open: bool = false
var _run_started: bool = false
var _wave_cur: int = 0
var _wave_total: int = 0
var _toast_id: int = 0
var _flash_tw: Tween = null
var _loot_rng := RandomNumberGenerator.new()
var _nearest_pickup: Pickup = null
var _spawned_at: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	director.process_mode = Node.PROCESS_MODE_PAUSABLE
	get_tree().paused = false
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_loot_rng.randomize()
	version_label.text = BUILD_TAG
	player.weapon.hit_dealt.connect(_on_hit)
	player.weapon.shot_fired.connect(_on_shot)
	player.weapon.dry_fired.connect(func() -> void: sfx.play("dry", -8.0))
	player.weapon.ammo_changed.connect(_on_ammo)
	player.weapon.weapon_changed.connect(_on_weapon)
	player.weapon.reload_progress.connect(_on_reload_progress)
	player.weapon.overheat_changed.connect(_on_overheat_changed)
	player.menu_requested.connect(_toggle_menu)
	player.scrap_changed.connect(_on_scrap)
	player.loot_gained.connect(_on_loot)
	player.health_changed.connect(_on_health)
	player.damaged.connect(_on_player_damaged)
	player.died.connect(_on_player_died)
	panel.equip_requested.connect(_on_equip)
	panel.dismantle_requested.connect(_on_dismantle)
	panel.closed.connect(_toggle_menu)
	director.wave_started.connect(_on_wave_started)
	director.alive_changed.connect(_on_alive_changed)
	director.enemy_spawned.connect(_on_enemy_spawned)
	director.enemy_died.connect(_on_enemy_died)
	director.room_cleared.connect(_on_room_cleared)
	floors.room_started.connect(_on_floor_room_started)
	floors.door_choice.connect(_on_door_choice)
	floors.floor_cleared.connect(_on_floor_cleared)
	floors.alternate_tint.connect(_on_alternate_tint)
	arena.nav_ready.connect(_start_run, CONNECT_ONE_SHOT)
	mute_btn.pressed.connect(_toggle_mute)
	death_button.pressed.connect(_restart)
	player.weapon.continuous_beam_changed.connect(fx.set_beam)
	player.weapon.reload_window.connect(_on_reload_window)
	_update_mute_label()
	_on_scrap(player.scrap)
	_on_weapon(player.weapon.stats)
	_on_ammo(player.weapon.ammo, player.weapon.stats.mag)
	_on_health(player.hp, player.max_hp)
	_on_reload_progress(0.0, 0.0, 0)
	_on_overheat_changed(0.0, false)
	wave_label.text = ""
	floor_label.text = ""
	door_label.text = ""
	death_screen.visible = false
	pickup_prompt.text = ""
	pickup_prompt.visible = false

func _physics_process(_delta: float) -> void:
	_update_pickup_prompt()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_M:
				_toggle_mute()
			KEY_F9:
				_restart()
			KEY_E:
				_try_pickup()
			KEY_1:
				_choose_door(0)
			KEY_2:
				_choose_door(1)

func _start_run() -> void:
	if _run_started:
		return
	_run_started = true
	floors.setup(director, arena, player, randi())
	floors.start_floor()

func _restart() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0

func _ttk(enemy: Enemy) -> float:
	var id := enemy.get_instance_id()
	if not _spawned_at.has(id):
		return 0.0
	return _now() - float(_spawned_at[id])

func _update_pickup_prompt() -> void:
	_nearest_pickup = null
	var best_dist: float = Pickup.PICKUP_RADIUS
	for child in get_tree().get_nodes_in_group("pickups"):
		var p := child as Pickup
		if p == null or p.part == null: continue
		var d := p.global_position.distance_to(player.global_position)
		if d < best_dist:
			best_dist = d
			_nearest_pickup = p

	if _nearest_pickup != null and not player.dead and not _menu_open:
		pickup_prompt.text = "E — подобрать\n" + TooltipFormatter.format_part(
			_nearest_pickup.part, false
		)
		pickup_prompt.visible = true
	else:
		pickup_prompt.visible = false

func _try_pickup() -> void:
	if _nearest_pickup == null or player.dead or _menu_open:
		return
	var part := _nearest_pickup.part
	if _nearest_pickup.try_pickup(player, player.global_position):
		player.add_part(part)

func _update_crosshair() -> void:
	if crosshair == null or player.weapon.stats == null:
		if crosshair != null:
			crosshair.visible = false
		return
	if player.weapon.is_ranged():
		crosshair.visible = true
		var col: Color = Palette.GAME_COLORS[player.weapon.stats.color]
		crosshair.color = col
	else:
		crosshair.visible = false

func _on_hit(dmg: float, crit: bool, _p: Vector3) -> void:
	log_label.text = "Урон %.0f%s" % [dmg, "  КРИТ" if crit else ""]
	if crit:
		sfx.play("crit", -4.0)
		_hitstop()
	else:
		sfx.play("hit", -12.0)

func _on_shot(from: Vector3, point: Vector3, crit: bool, pellets: int) -> void:
	fx.spawn(from, point, crit, pellets)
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
	_update_crosshair()
	_on_overheat_changed(player.weapon.heat, player.weapon.overheated)
	if _menu_open:
		panel.refresh(player.scrap)

func _on_scrap(v: int) -> void:
	scrap_label.text = "Лом: %d" % v

func _on_loot(n: String) -> void:
	_toast("Добыча: " + n, 2.5)
	sfx.play("loot", -5.0)

func _toast(text: String, seconds: float) -> void:
	_toast_id += 1
	var id := _toast_id
	toast_label.text = text
	get_tree().create_timer(seconds).timeout.connect(func() -> void:
		if id == _toast_id:
			toast_label.text = "")

func _on_health(hp: float, _max_hp: float) -> void:
	hp_label.text = "HP %d" % int(round(hp))

func _on_player_damaged(_amount: float) -> void:
	if _flash_tw != null and _flash_tw.is_valid():
		_flash_tw.kill()
	flash_rect.color = Color(0.55, 0.06, 0.03, 0.45)
	_flash_tw = create_tween()
	_flash_tw.tween_property(flash_rect, "color:a", 0.0, 0.35)
	sfx.play("hurt", -8.0)

func _on_player_died() -> void:
	if _menu_open:
		_menu_open = false
		panel.visible = false
		Engine.time_scale = 1.0
	flash_rect.color = Color(0.55, 0.06, 0.03, 0.0)
	player.controls_locked = true
	player.weapon.locked = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	sfx.play("hurt", -2.0)
	door_label.text = ""
	telemetry.log_death(floors.floor_index, floors.current_index(), "enemy_hp")
	death_screen.visible = true
	death_button.grab_focus()
	get_tree().paused = true

func _on_wave_started(index: int, total: int, count: int) -> void:
	_wave_cur = index
	_wave_total = total
	wave_label.text = "Волна %d/%d · врагов %d" % [index + 1, total, count]

func _on_alive_changed(remaining: int) -> void:
	if _wave_total <= 0:
		return
	wave_label.text = "Волна %d/%d · осталось %d" % [_wave_cur + 1, _wave_total, remaining]

func _on_enemy_spawned(enemy: Enemy) -> void:
	enemy.attacked.connect(_on_enemy_attacked)
	enemy.hit_taken.connect(_on_enemy_hit.bind(enemy))
	_spawned_at[enemy.get_instance_id()] = _now()
	if enemy.def != null and enemy.def.is_elite:
		_toast("ЭЛИТА: %s" % enemy.def.name_ru, 2.5)
		sfx.play("scream", -3.0, 0.7)

func _on_enemy_hit(amount: float, crit: bool, zone: bool, color_match: bool, enemy: Enemy) -> void:
	if enemy == null or enemy.def == null:
		return
	telemetry.log_hit(floors.floor_index, floors.current_index(), enemy.def.id, amount,
		crit, zone, color_match, enemy.phase_index(), enemy.color_switches(), _ttk(enemy))

func _on_enemy_attacked(kind: String) -> void:
	match kind:
		"scream":
			sfx.play("scream", -7.0)
		"melee":
			sfx.play("hit", -16.0, 0.8)

func _on_enemy_died(enemy: Enemy) -> void:
	var d := enemy.def
	if d == null:
		return
	var loot_mult := d.elite_loot_mult if d.is_elite else 1.0
	player.add_scrap(int(round(float(_loot_rng.randi_range(d.scrap_min, d.scrap_max)) * loot_mult)))
	if _loot_rng.randf() < minf(1.0, d.part_drop_pct * loot_mult):
		_spawn_pickup(enemy.global_position + Vector3(0, 0.3, 0))
	telemetry.log_kill(floors.floor_index, floors.current_index(), d.id, d.max_hp,
		enemy.phase_index(), enemy.color_switches(), _ttk(enemy))
	_spawned_at.erase(enemy.get_instance_id())
	sfx.play("hit", -15.0, 0.6)

func _spawn_pickup(pos: Vector3) -> void:
	var scene := load("res://src/combat/pickup.tscn") as PackedScene
	if scene == null:
		push_warning("pickup.tscn не найден")
		return
	if player.catalog.is_empty():
		return
	var template: WeaponPartDef = player.catalog[_loot_rng.randi_range(0, player.catalog.size() - 1)]
	var floor_index := 1
	var fd := get_node_or_null("FloorDirector") as Node
	if fd != null and fd.get("floor_index") != null:
		floor_index = int(fd.get("floor_index"))
	var part := LootRoller.roll(template, floor_index, _loot_rng)
	if part == null:
		return
	var pickup := scene.instantiate() as Pickup
	pickup.part = part
	pickup.global_position = pos
	var world := get_node_or_null("SubViewportContainer/SubViewport/World") as Node3D
	if world != null:
		world.add_child(pickup)
		pickup.add_to_group("pickups")

func _on_room_cleared() -> void:
	player.heal(ROOM_CLEAR_HEAL)
	wave_label.text = "Комната зачищена"
	_toast("Комната зачищена. +20 HP", 2.5)
	sfx.play("loot", -3.0, 1.1)

func _on_floor_room_started(index: int, total: int, name_ru: String) -> void:
	floor_label.text = "Этаж %d · Комната %d/%d · %s" % [floors.floor_index, index + 1, total, name_ru]

func _on_door_choice(names: Array[String]) -> void:
	var parts: Array[String] = []
	for i in names.size():
		parts.append("[%d] %s" % [i + 1, names[i]])
	door_label.text = "ДВЕРИ:  " + "    ".join(parts)

func _choose_door(pos: int) -> void:
	if player.dead or door_label.text.is_empty():
		return
	door_label.text = ""
	floors.choose_option(pos)

func _on_floor_cleared(n: int) -> void:
	door_label.text = ""
	wave_label.text = "Этаж %d пройден" % n
	_toast("Этаж %d пройден. Спуск через %.0f с" % [n, FLOOR_CLEAR_PAUSE], FLOOR_CLEAR_PAUSE)
	sfx.play("loot", -3.0, 0.9)
	get_tree().create_timer(FLOOR_CLEAR_PAUSE).timeout.connect(_next_floor)

func _next_floor() -> void:
	if player.dead:
		return
	floors.next_floor()

func _on_alternate_tint(enabled: bool) -> void:
	if world_env == null or world_env.environment == null:
		return
	var env := world_env.environment
	env.fog_light_color = BACK_FOG if enabled else SHELL_FOG
	env.fog_density = BACK_FOG_DENSITY if enabled else SHELL_FOG_DENSITY
	env.background_color = BACK_BG if enabled else SHELL_BG
	env.ambient_light_color = BACK_AMBIENT if enabled else SHELL_AMBIENT

func _on_reload_progress(t: float, total: float, kind: int) -> void:
	if total <= 0.0 and _reload_highlight != null:
		_reload_highlight.visible = false
	if total <= 0.0:
		reload_label.text = ""
		reload_bar.visible = false
		return
	reload_bar.visible = true
	var ratio := clampf(t / total, 0.0, 1.0)
	reload_bar.size.x = 160.0 * ratio
	var kind_name := "SWAP" if kind == 1 else ("SINGLE" if kind == 0 else "NONE")
	reload_label.text = "%s %.1f/%.1f" % [kind_name, t, total]

func _on_overheat_changed(h: float, over: bool) -> void:
	if player.weapon.stats != null and player.weapon.stats.reload_kind == WeaponPartDef.ReloadKind.NONE:
		heat_label.visible = true
		heat_label.text = "НАГРЕВ %d%%" % int(h * 100.0)
		if over:
			heat_label.text += " ПЕРЕГРЕВ"
	else:
		heat_label.visible = false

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
	if player.dead:
		return
	_menu_open = not _menu_open
	player.controls_locked = false
	player.weapon.locked = _menu_open
	if _menu_open:
		panel.open(player.inventory, player.equipped, player.scrap)
		Engine.time_scale = 0.2
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		panel.visible = false
		Engine.time_scale = 1.0
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		
var _reload_highlight: ColorRect = null

func _on_reload_window(center: float, width: float) -> void:
	if _reload_highlight == null:
		_reload_highlight = ColorRect.new()
		_reload_highlight.name = "ReloadHighlight"
		_reload_highlight.color = Color("009e73")
		_reload_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		reload_bar.add_child(_reload_highlight)
	_reload_highlight.visible = true
	_reload_highlight.anchor_left = center - width * 0.5
	_reload_highlight.anchor_right = center + width * 0.5
	_reload_highlight.anchor_top = 0.0
	_reload_highlight.anchor_bottom = 1.0
	_reload_highlight.offset_left = 0
	_reload_highlight.offset_right = 0
	_reload_highlight.offset_top = 0
	_reload_highlight.offset_bottom = 0
