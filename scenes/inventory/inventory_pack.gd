extends Control
class_name InventoryPack

var pack: Pack

func setup(_pack: Pack):
    pack = _pack
    %name.text = pack.name
    %desc.text = pack.desc
    %desc.update()
    %count.text = "%d" % pack.quantity
    %image.texture = load("res://assets/scenes/common/%s.png" % pack.id)


func _on_open_pressed() -> void :
    if "_sack" in pack.id:
        _on_open_sack()
        return
    %open.toggle_loading()
    var res = await Server.rpc_call("open_pack", {"type": pack.id, "quantity": pack.quantity})
    if not res["success"]:
        Main.show_popup(tr("UINVENTORY_PACK_OPEN_ERROR"))
    else:
        var miscrits: Array[PlayerMiscrit] = []
        for miscrit in res["data"]:
            var curr = Server.Player.insert_miscrit(miscrit)
            miscrits.push_back(curr)
        var popup: OpenPack = load("res://scenes/packs/pack_scene.tscn").instantiate()
        UiManager.add_node_to_ui(popup)
        popup.setup(miscrits, pack.id)
        Server.Player.update_packs(pack.id, -1)
        for miscrit in miscrits:
            Main.show_miscrit(miscrit, "new")
    %open.toggle_loading()

func _on_open_sack():
    %open.toggle_loading()
    var res = await Server.rpc_call("open_sack", {"quantity": pack.quantity}, true)
    if not res["success"]:
        Main.show_popup("There was error opening the Relic sack")
    else:
        for curr in res["data"]:
            var popup: CurrencyReward = load("res://scenes/popup/currency_reward.tscn").instantiate()
            UiManager.add_node_to_ui(popup)
            var relic = Relic.new(curr)
            popup.setup(null, {"type": "relic", "currency": "relic", "relic": relic})
        Server.Player.update_packs(pack.id, -1)
    %open.toggle_loading()
