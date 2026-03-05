extends Control
class_name EventItem

var item: Item

func setup(data: Item):
    item = data
    %name.text = data.name
    %desc.text = data.desc
    %desc.update()

    %price.text = "%d" % item.price
    %image.texture = load("res://assets/scenes/event/%s.png" % data.id)


func _on_buy_pressed() -> void :
    var buy_popup: EventBuyAmount = load("res://scenes/event/event_buy_amount.tscn").instantiate()
    UiManager.add_node_to_ui(buy_popup)
    buy_popup.setup(item)
