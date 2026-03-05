extends NinePatchRect
class_name CollectionCard

var collection: Collection

func setup(_collection: Collection):
    collection = _collection
    %name.text = collection.name
    %name.update()

    for i in collection.miscrits.size():
        var miscrit: MiscritButton = %miscrits.get_child(i)
        miscrit.setup(collection.miscrits[i])
        miscrit.visible = true

    %amount.text = "%d" % collection.qty

    if collection.reward_type == "currency":
        %reward.texture = load("res://assets/scenes/common/currency_%s.png" % collection.reward_id)
    else:
        %reward.texture = load("res://assets/scenes/event/%s.png" % collection.reward_id)

    if collection.completed:
        %exchange.visible = false
        %claimed.visible = true


func _on_exchange_pressed() -> void :
    var selector: CollectionsSelector = load("res://scenes/collections/selector.tscn").instantiate()
    UiManager.add_node_to_ui(selector)
    selector.setup(collection)

func mark_completed():
    collection.completed = true
    %exchange.visible = false
    %claimed.visible = true

func hide_completed(on: bool):
    if on and collection.completed:
        visible = false
    else:
        visible = true
