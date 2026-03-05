extends Area2D

@export var location: String = ""
@export var area: int = 1
@export var spawn_point: String = "none"
@export var requirement: String = ""

func check_allowed() -> bool:
    if requirement and !Server.Player.boss_achievements.get(requirement, false):
        return false
    return true

func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player:
        if check_allowed():
            WorldManager.update_user_location(location, area, spawn_point)
