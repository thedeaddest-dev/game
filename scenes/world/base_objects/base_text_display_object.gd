extends Area2D

@export var display_text: String = ""
@onready var sprite_2d: Sprite2D = $Sprite2D


func _on_mouse_entered() -> void :
    if display_text:
        WorldManager.world_mouse_enter(self, display_text)
    pass


func _on_mouse_exited() -> void :
    WorldManager.world_mouse_exit()
    pass
