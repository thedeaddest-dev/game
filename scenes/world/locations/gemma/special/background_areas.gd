extends Area2D


func _ready() -> void :
    self.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void :
    if body == WorldManager.player:
        get_parent().current_id = int(self.name)
    pass
