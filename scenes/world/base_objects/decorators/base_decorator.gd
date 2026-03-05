extends Node2D
class_name BaseDecorator

var sprite
var collision_polygon

func _ready() -> void :
    var parent = self.get_parent()
    sprite = parent.get_node("Sprite2D")
    collision_polygon = parent.get_node("CollisionPolygon2D")
    anim()
    set_process(false)
    set_physics_process(false)
    set_process_internal(false)
    set_physics_process_internal(false)
    set_process_shortcut_input(false)
    set_process_unhandled_input(false)
    set_process_unhandled_key_input(false)
    set_process_input(false)

func anim():
    pass
