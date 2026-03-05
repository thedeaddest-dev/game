extends PopupMain
class_name Collections

func _ready() -> void :
    get_collections()
    Server.Player.collection_claimed.connect(_on_claim)
    super._ready()

func get_collections():
    var collections = await DataService.request("collections")

    var res = await Server.rpc_call("get_player_collections")
    if not res["success"]:
        await Main.show_popup("An Error occured while fetching Collections")
        return

    var completed = res["data"]
    for c in collections:
        var collection = Collection.new(c, completed.has(c.i))
        var collection_card: CollectionCard = load("res://scenes/collections/collection_card.tscn").instantiate()
        %collections.add_child(collection_card)
        collection_card.setup(collection)

    %checkbox.disabled = false
    %progress.visible = false
    %scroll.visible = true

func _on_claim(id: int):
    for c in %collections.get_children():
        if c.collection.id == id:
            c.mark_completed()
    _on_checkbox_toggled( %checkbox.button_pressed)

func _on_checkbox_toggled(toggled_on: bool) -> void :
    for c in %collections.get_children():
        c.hide_completed(toggled_on)

func _on_close_pressed() -> void :
    super._on_exit_pressed()
