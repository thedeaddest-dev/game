extends PopupMain
class_name EnchantPopup

var ability: Ability
var miscrit: PlayerMiscrit
var gold_price: int


func _ready() -> void :
    %gold.pressed.connect(on_click.bind("gold"))
    %plats.pressed.connect(on_click.bind("platinum"))
    super._ready()


func setup(_ability: Ability, _miscrit: PlayerMiscrit):
    ability = _ability
    miscrit = _miscrit
    %desc.text = ability.get_display_enchant_desc()
    %desc.update()
    gold_price = ability.get_enchant_price()
    %gold_value.text = str(gold_price)
    if gold_price >= 1000:
        %plats.visible = true
        %plat_value.text = str(ceili(gold_price / 1000.0))
    else:
        %plats.visible = false


func on_click(currency: String):
    Ui.finish_tutorial_step()
    var amount = gold_price if currency == "gold" else ceili(gold_price / 1000.0)
    if amount > Server.Player.get(currency):
        if currency == "gold":
            Main.show_popup(tr("GERRORS_INSUFFICIENT_GOLD") % [Server.Player.get(currency)])
        else:
            Main.show_popup(tr("GERRORS_INSUFFICIENT_PLAT") % [Server.Player.get(currency)])
        return

    amount = Server.Player.gold - gold_price
    if currency == "platinum":
        amount = Server.Player.platinum - ceili(gold_price / 1000.0)

    %gold.toggle_loading()
    %plats.toggle_loading()
    UiManager.block_all_inputs("enchant")
    var res_json = await Server.rpc_call(
        "enchant_ability", {"abilityId": ability.id, "miscritId": miscrit.id, "currency": currency}, true
    )
    if not res_json["success"]:
        Main.show_popup(tr("UENCHANT_FAILED"))
        %gold.toggle_loading()
        %plats.toggle_loading()
    else:
        SoundManager.play_once("ui/train_enchant")
        Server.Player.set_prop(currency, amount)
        Server.Player.enchant_ability(miscrit.id, ability.id)
        _on_exit_pressed()
    UiManager.release_inputs_block("enchant")


func _on_exit_pressed() -> void :
    super._on_exit_pressed()
