extends Node

var weapon_parts: Dictionary

func _ready():
    load_parts()

func load_parts():
    weapon_parts = {
        "barrel": preload("res://balance/parts/barrel_long.tres"),
        "frame": preload("res://balance/parts/frame_bear.tres"),
        "grip": preload("res://balance/parts/grip_auto.tres"),
        "mag": preload("res://balance/parts/mag_standard.tres")
    }

func assemble(barrel: Node, frame: Node, grip: Node, mag: Node) -> Node:
    var weapon = preload("res://src/core/weapon.gd").new()
    weapon.barrel = barrel
    weapon.frame = frame
    weapon.grip = grip
    weapon.mag = mag

    if mag.reload_kind == ReloadKind.SINGLE:
        weapon.fire_mode = FireMode.SEMI

    return weapon
