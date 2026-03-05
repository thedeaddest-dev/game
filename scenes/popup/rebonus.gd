extends PopupMain

var stats: Array[String]
var miscrit: PlayerMiscrit

func _ready():
    super._ready()
    Server.Player.confirm_rebonus.connect(_on_rebonus)

    for node in %stats.get_children():
        node.stats = stats
        node.on_toggle.connect(_on_toggle)

func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    _on_rebonus()

func _on_rebonus():
    update_price_text()
    for node in %stats.get_children():
        node.setup(miscrit)

func _on_toggle(stat: String, on: bool):
    if !on:
        stats.erase(stat)
    else:
        if stats.size() != 5:
            stats.push_back(stat)

    for node in %stats.get_children():
        node.disable(stats.size() != 5)

    update_price_text()

func update_price_text():
    %price.text = tr("UTRAIN_REBONUS_REBONUS_FOR") % miscrit.get_rebonus_price(stats)

func on_rebonus():
    var cost = miscrit.get_rebonus_price(stats)
    if Server.Player.platinum < cost:
        await Main.show_popup(tr("GERRORS_INSUFFICIENT_PLAT") % Server.Player.platinum)
        return
    %confirm.disable()
    UiManager.block_all_inputs("rebonus")
    var res = await Server.rpc_call("rebonus_miscrit", {"miscritId": miscrit.id, "currLevel": miscrit.level, "stats": stats}, true)
    UiManager.release_inputs_block("rebonus")
    if not res["success"]:
        await Main.show_popup(tr("UTRAIN_REBONUS_FAILED"))
        %confirm.enable()
    else:
        Server.Player.set_prop("platinum", Server.Player.platinum - cost)
        Server.Player.rebonus(miscrit.id, res["data"])
        await Utils.sleep(0.5)
        %confirm.enable()

func _on_mouse_entered(stat: String):
    UiManager.spawn_tooltip(tr(Constants.stat_names[stat]))

func _on_mouse_exited():
    UiManager.delete_tooltip()


func _on_close_pressed() -> void :
    super._on_exit_pressed()
