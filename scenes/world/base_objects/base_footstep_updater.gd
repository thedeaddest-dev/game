extends Area2D

@export var footstep_name: String
@export var footstep_name_exit: String


func _on_body_entered(body) -> void :
    if body == WorldManager.player:
        if footstep_name:
            WorldManager.player.foot_step_path = footstep_name


func _on_body_exited(body: Node2D) -> void :
    if body == WorldManager.player:
        if footstep_name:
            WorldManager.player.foot_step_path = footstep_name_exit
