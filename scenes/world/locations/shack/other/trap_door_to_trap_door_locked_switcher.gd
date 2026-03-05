extends Node2D

func _ready() -> void :
    if not Server.Player.boss_achievements.get("ylil_nosaj", false):
        get_node("trap_door").visible = false
        get_node("trap_door_locked").visible = true
