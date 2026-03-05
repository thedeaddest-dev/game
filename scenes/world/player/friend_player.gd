extends BaseCharacterBody2D


func _ready():
    rotate_player("l")
    pass


func handle_staying_state(delta) -> void :
    body.play("idle_" + side)
