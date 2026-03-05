extends PopupMain
class_name ShopBuyAmount

var potion: Potion
var amount: int = 1
var sell: bool = false
var inventory: int


func setup(_potion: Potion, _sell: bool = false):
    sell = _sell
    potion = _potion
    var idx = Server.Player.potions.find_custom( func(pot: Potion): return potion.id == pot.id)
    if idx != -1:
        inventory = Server.Player.potions[idx].quantity
    %up.pressed.connect(_on_change_amount.bind("up"))
    %down.pressed.connect(_on_change_amount.bind("down"))
    %buy.text = tr("GSELL" if sell else "GBUY")
    %title_text.text = tr("USHOP_BUY_AMOUNT_SELL_ITEMS" if sell else "USHOP_BUY_AMOUNT_BUY_ITEMS")
    %action.text = tr("USHOP_BUY_AMOUNT_ACTION_SELL" if sell else "USHOP_BUY_AMOUNT_ACTION_BUY")

    HttpService.load_potion( %image, "texture", potion.name)
    set_amount()


func _on_change_amount(direction: String):
    if direction == "up":
        if sell:
            amount = min(amount + 1, potion.quantity)
        else:
            amount += 1
    elif direction == "down":
        amount = max(amount - 1, 1)
    set_amount()


func set_amount():
    %inventory.text = tr("USHOP_BUY_AMOUNT_YOUR_CURRENT_INVENTORY") % inventory
    var total = potion.cost * amount * (0.5 if sell else 1.0)
    %cost.text = tr("USHOP_BUY_AMOUNT_TOTAL_EARNINGS" if sell else "USHOP_BUY_AMOUNT_TOTAL_COST") % total
    %amount_value.text = "%d" % amount
    %amount_value.caret_column = %amount_value.text.length()


func _on_purchase_confirm():
    if not amount:
        return
    var currency = potion.currency
    var balance = Server.Player.get(currency)
    if !sell and balance < potion.cost * amount:
        await Main.show_popup(tr("GERRORS_NOT_ENOUGH_CURRENCY_TO_COMPLETE_PURCHASE"))
        return
    %buy.toggle_loading()
    UiManager.block_all_inputs("potion")
    var res = await Server.rpc_call("%s_potion" % ("sell" if sell else "buy"), {"id": potion.id, "count": amount}, true)
    if not res["success"]:
        var message = tr("GERRORS_LAST_PURCHASE_ERROR")
        if sell:
            message = tr("USHOP_BUY_AMOUNT_SELL_ERROR")
        await Main.show_popup(message)
        %buy.toggle_loading()
    else:
        _on_close_pressed()
        Server.Player.update_inventory("potions", potion, amount * (-1 if sell else 1))
        Server.Player.set_prop(
            currency, int(balance - potion.cost * amount * (-0.5 if sell else 1.0))
        )
    UiManager.release_inputs_block("potion")


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_amount_value_text_changed(new_text: String) -> void :
    var numbers_only = ""
    for character in new_text:
        if character.is_valid_int():
            numbers_only += character

    numbers_only = int(numbers_only)
    if sell:
        numbers_only = min(numbers_only, potion.quantity)

    amount = numbers_only
    set_amount()
    numbers_only = "%d" % numbers_only
    %amount_value.text = numbers_only
    %amount_value.caret_column = numbers_only.length()
