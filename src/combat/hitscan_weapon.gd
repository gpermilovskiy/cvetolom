extends Node

var stats: Dictionary
var player_body: Node
var drum_start: float
var drum_end: float

func _ready():
    stats = preload("res://balance/weapons.csv").get("stats")
    player_body = get_node("/root/Player/Body")
    drum_start = 0.2
    drum_end = 0.1

func fire():
    var speed = player_body.velocity.length()
    var eff_rof = stats.rof * (1 - 0.5 * clamp(speed / player_body.speed, 0, 1))
    var cool = 60 / eff_rof

    if speed == 0:
        cool = stats.rof

    if drum_start <= get_tree().get_timer().elapsed_time <= drum_end:
        return

    # Вызов метода для обработки выстрела
    process_shot(cool)
