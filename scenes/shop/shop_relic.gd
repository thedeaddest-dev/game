extends Control
class_name ShopRelic

@export var special: bool = false

var relic: Relic


func setup(_relic: Relic):
    %effects.text = "[b][u]%s[/u][/b]" % tr("GVIEW_EFFECTS")
    relic = _relic
    %name.text = relic.get_display_name()
    %name.update()
    %description.text = relic.get_display_desc()
    %level.texture = load("res://assets/scenes/common/level%s.png" % relic.level)
    %relic.setup(false, relic)

    %titlebg.visible = false if relic.special else true
    %specialbg.visible = true if relic.special else false
    %normal.visible = false if relic.special else true
    %special.visible = true if relic.special else false

    %name.add_theme_color_override(
        "font_color", Color("#5E390E") if relic.special else Color("#414F62")
    )
    %description.add_theme_color_override(
        "font_color", Color("#7D5A12") if relic.special else Color("#5C7A92")
    )

    %button1.setup(relic.currency, relic.cost)
    %button1.pressed.connect(_on_purchase.bind("platinum"))

    %button2.setup("gems", relic.cost_gems)
    %button2.pressed.connect(_on_purchase.bind("gems"))


func _on_purchase(currency: String):
    var cost = relic.cost_gems if currency == "gems" else relic.cost
    if Server.Player.get(currency) < cost:
        await Main.show_popup(ctr.get_not_enough_currency_text(currency))
        return
    await (
        Main.show_popup(
            tr("USHOP_RELIC_ARE_YOU_SURE_YOU_WANT_TO_PURCHASE") % [relic.get_display_name(), cost, currency.to_pascal_case()], 
            tr("GPURCHASE"), 
            tr("GYES"), 
            true, 
            tr("GNO"), 
            _on_purchase_confirm.bind(currency), 
            null, 
        )
    )


func _on_purchase_confirm(currency: String):
    var cost = relic.cost_gems if currency == "gems" else relic.cost
    var balance = Server.Player.get(currency)
    UiManager.block_all_inputs("relic")
    var res = await Server.rpc_call("buy_relic", {"id": relic.id, "currency": currency}, true)
    if not res["success"]:
        await Main.show_popup(tr("GERRORS_LAST_PURCHASE_ERROR"))
    else:
        await Main.show_popup(tr("USHOP_RELIC_HAS_BEEN_ADDED_TO_YOUR_COLLECTION") % relic.get_display_name(), tr("GSUCCESS"))
        Server.Player.update_inventory("relics", relic, 1)
        Server.Player.set_prop(currency, balance - cost)
    UiManager.release_inputs_block("relic")


func _on_panel_mouse_entered() -> void :
    UiManager.spawn_tooltip(relic.effects)


func _on_panel_mouse_exited() -> void :
    UiManager.delete_tooltip()
