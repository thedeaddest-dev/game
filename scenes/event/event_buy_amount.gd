extends PopupMain
class_name EventBuyAmount

var item: Item
var amount: int = 1
var inventory: int
var is_currency: bool = false

func setup(_item: Item):
    item = _item

    is_currency = ["gems", "platinum"].has(item.id)
    if is_currency:
        inventory = Server.Player.get(item.id)
    elif "_pack" in item.id or "_sack" in item.id:
        var idx = Server.Player.packs.find_custom( func(i: Pack): return item.id == i.id)
        if idx != -1:
            inventory = Server.Player.packs[idx].quantity
    else:
        var idx = Server.Player.items.find_custom( func(i: Item): return item.id == i.id)
        if idx != -1:
            inventory = Server.Player.items[idx].quantity
    %up.pressed.connect(_on_change_amount.bind("up"))
    %down.pressed.connect(_on_change_amount.bind("down"))
    %buy.text = tr("GBUY")
    %image.texture = load("res://assets/scenes/event/%s.png" % item.id)
    %action.text = tr("USHOP_BUY_AMOUNT_ACTION_BUY")
    set_amount()


func _on_change_amount(direction: String):
    if direction == "up":
        amount += 1
    elif direction == "down":
        amount = max(amount - 1, 1)
    set_amount()


func set_amount():
    %inventory.text = tr("USHOP_BUY_AMOUNT_YOUR_CURRENT_INVENTORY") % inventory
    var total = item.price * amount
    %cost.text = tr("USHOP_BUY_AMOUNT_TOTAL_COST") % total
    %amount_value.text = "%d" % amount
    %amount_value.caret_column = %amount_value.text.length()


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_amount_value_text_changed(new_text: String) -> void :
    var numbers_only = ""
    for character in new_text:
        if character.is_valid_int():
            numbers_only += character

    numbers_only = int(numbers_only)

    amount = numbers_only
    set_amount()
    numbers_only = "%d" % numbers_only
    %amount_value.text = numbers_only
    %amount_value.caret_column = numbers_only.length()


func _on_buy_pressed() -> void :
    if not amount:
        return
    var balance = Server.Player.event
    if balance < item.price * amount:
        await Main.show_popup(tr("GERRORS_NOT_ENOUGH_CURRENCY_TO_COMPLETE_PURCHASE"))
        return
    %buy.toggle_loading()
    UiManager.block_all_inputs("redeem")
    var res = await Server.rpc_call("redeem_event_item", {"type": item.id, "quantity": amount}, true)
    if not res["success"]:
        var message = tr("GERRORS_LAST_PURCHASE_ERROR")
        await Main.show_popup(message)
        %buy.toggle_loading()
    else:
        _on_close_pressed()
        if is_currency:
            Server.Player.set_prop(item.id, Server.Player.get(item.id) + amount)
        elif "_pack" in item.id or "_sack" in item.id:
            Server.Player.update_packs(item.id, amount)
        else:
            Server.Player.update_inventory("items", item, amount)
        Server.Player.set_prop("event", int(balance - item.price * amount))
    UiManager.release_inputs_block("redeem")
