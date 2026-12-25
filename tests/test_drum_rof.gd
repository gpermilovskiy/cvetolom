extends Node

func test_drum_forces_semi():
    var weapon = preload("res://src/core/weapon.gd").new()
    weapon.fire_mode = FireMode.SEMI
    weapon.reload_kind = ReloadKind.SINGLE
    weapon.stats = preload("res://balance/weapons.csv").get("stats")
    weapon.player_body = preload("res://src/player/player.gd").new()

    weapon.fire()
    # Добавьте проверки на корректность работы

func test_drum_rof_standing_vs_moving():
    var weapon = preload("res://src/core/weapon.gd").new()
    weapon.fire_mode = FireMode.SEMI
    weapon.reload_kind = ReloadKind.SINGLE
    weapon.stats = preload("res://balance/weapons.csv").get("stats")
    weapon.player_body = preload("res://src/player/player.gd").new()

    weapon.player_body.speed = 0
    weapon.fire()
    # Добавьте проверки на корректность работы

    weapon.player_body.speed = 100
    weapon.fire()
    # Добавьте проверки на корректность работы
