extends Area2D


func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player and not Notifications.is_busy():
        SoundManager.play_once("world_sfx/scary%d" % randi_range(1, 12), "World")
    pass
