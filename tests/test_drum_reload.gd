extends GutTest

func test_drum_intro_blocks_fire():
    var weapon = preload("res://src/core/weapon.gd").new()
    weapon.fire_mode = FireMode.SEMI
    weapon.reload_kind = ReloadKind.SINGLE
    weapon.stats = preload("res://balance/weapons.csv").get("stats")
    weapon.player_body = preload("res://src/player/player.gd").new()
    weapon.drum_start = 0.2
    weapon.drum_end = 0.1

    weapon.fire()
    # Добавьте проверки на корректность работы

func test_drum_outro_blocks_fire():
    var weapon = preload("res://src/core/weapon.gd").new()
    weapon.fire_mode = FireMode.SEMI
    weapon.reload_kind = ReloadKind.SINGLE
    weapon.stats = preload("res://balance/weapons.csv").get("stats")
    weapon.player_body = preload("res://src/player/player.gd").new()
    weapon.drum_start = 0.2
    weapon.drum_end = 0.1

    weapon.fire()
    # Добавьте проверки на корректность работы

func test_drum_empty_no_interrupt_until_first_round():
    var weapon = preload("res://src/core/weapon.gd").new()
    weapon.fire_mode = FireMode.SEMI
    weapon.reload_kind = ReloadKind.SINGLE
    weapon.stats = preload("res://balance/weapons.csv").get("stats")
    weapon.player_body = preload("res://src/player/player.gd").new()
    weapon.drum_start = 0.2
    weapon.drum_end = 0.1

    weapon.fire()
    # Добавьте проверки на корректность работы

func test_drum_interrupt_with_ammo():
    var weapon = preload("res://src/core/weapon.gd").new()
    weapon.fire_mode = FireMode.SEMI
    weapon.reload_kind = ReloadKind.SINGLE
    weapon.stats = preload("res://balance/weapons.csv").get("stats")
    weapon.player_body = preload("res://src/player/player.gd").new()
    weapon.drum_start = 0.2
    weapon.drum_end = 0.1

    weapon.fire()
    # Добавьте проверки на корректность работы
