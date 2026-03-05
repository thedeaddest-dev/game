extends Control
class_name InventoryItem

var item: Item

func setup(data: Item):
    item = data
    %name.text = data.name
    %desc.text = data.desc
    %desc.update()

    %image.texture = load("res://assets/scenes/event/%s.png" % data.id)
    %count.text = "%d" % data.quantity
