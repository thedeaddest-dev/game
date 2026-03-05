extends Node2D

var state: String = "exit"
@onready var animation_player: AnimationPlayer = $AnimationPlayer




func _on_enter_body_entered(body: Node2D) -> void :
    if state == "exit" and body == WorldManager.player:
        state = "enter"
        animation_player.play("enter")
    pass


func _on_exit_body_entered(body: Node2D) -> void :
    if state == "enter" and body == WorldManager.player:
        state = "exit"
        animation_player.play("exit")
    pass
