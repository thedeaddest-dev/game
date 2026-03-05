extends Area2D


func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player:
        WorldManager.player._on_mudd_entered()
    pass
