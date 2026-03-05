extends Control

@onready var animation_player: AnimationPlayer = %ui_animator


func animate_enter():
    animation_player.play("enter")
    await animation_player.animation_finished
