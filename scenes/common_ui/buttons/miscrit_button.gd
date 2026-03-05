extends NinePatchRect
class_name MiscritButton

var miscrit: Miscrit

@export var rarity: bool = false
@onready var miscrit_node = %miscrit


func setup(_miscrit: Miscrit):
    miscrit = _miscrit
    miscrit_node.texture = null
    %rarity.visible = rarity
    %rarity.texture = load("res://assets/scenes/common/rarity/%s.png" % miscrit.rarity)
    HttpService.load_miscrit(miscrit_node, "texture", miscrit, 0, "avatars")


func _on_mouse_entered() -> void :
    UiManager.spawn_tooltip(miscrit.get_display_name(0))
    miscrit_node.modulate = Color(1.2, 1.2, 1.2)


func _on_mouse_exited() -> void :
    UiManager.delete_tooltip()
    miscrit_node.modulate = Color(1, 1, 1)
