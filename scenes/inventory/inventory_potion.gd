extends Control
class_name InventoryPotion

@export var special: bool = false

var potion: Potion


func setup(_potion: Potion):
    potion = _potion
    %name.text = potion.get_display_name()
    %name.update()
    %desc.text = potion.get_display_desc()
    %desc.update()
    %level.texture = load("res://assets/scenes/common/level%s.png" % potion.level)

    %image.texture = null
    HttpService.load_potion( %image, "texture", potion.name)
    %count.text = str(potion.quantity)
