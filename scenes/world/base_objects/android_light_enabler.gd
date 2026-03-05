extends Node

func _ready() -> void :
    var light_node: PointLight2D = get_node("light")
    var fake_light_node: Sprite2D = get_node("fake_light")
    if OS.has_feature("mobile"):
        light_node.queue_free()
        fake_light_node.visible = true
    else:
        fake_light_node.queue_free()
        light_node.visible = true
