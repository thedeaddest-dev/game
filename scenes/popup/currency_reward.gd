extends PopupMain
class_name CurrencyReward


func setup(_notif: Variant, data: Dictionary):
    if data["type"] == "purchase":
        %title_text.text = "Purchase"
        %message.text = tr("UCURRENCY_REWARD_PURCHASE_MESSAGE") % data["currency"].to_pascal_case()
        if data["currency"] == "miscrit":
            %reward_text.text = tr("UCURRENCY_REWARD_MISCRIT")
        else:
            %reward_text.text = tr("UCURRENCY_REWARD_AMOUNT")
    elif data["type"] == "relic":
        %amount.add_theme_font_size_override("font_size", 14)
        %message.text = "You have received a Relic"
    elif data["type"] == "currency":
        %message.text = "Congratulations! You have received a reward."
    elif data.get("xmas", false) == true:
        %message.text = tr("UCURRENCY_REWARD_RECEIVED_MESSAGE") % "Christmas"
    else:
        %message.text = tr("UCURRENCY_REWARD_RECEIVED_MESSAGE") % data["type"]
        %message.text = %message.text.replace("a item reward", "an item")

    if data["currency"] == "miscrit":
        var miscrit = Server.MiscritDict[int(data.data["id"])]
        HttpService.load_miscrit( %icon, "texture", miscrit, 0, "avatars")
        %amount.text = miscrit.get_display_name(0)
        var new_miscrit = Server.Player.insert_miscrit(data["miscrit"])
        Main.show_miscrit(new_miscrit, "new")
    elif data["currency"] == "potion":
        Server.Player.update_inventory("potions", data.data["id"], 1)
        HttpService.load_potion( %icon, "texture", data["potion"]["name"])
        %amount.text = ctr.get_potion_name(data["potion"]["name"])
    elif "_pack" in data["currency"]:
        Server.Player.update_packs(data["currency"], data.get("amount", 1))
        %icon.texture = load("res://assets/scenes/common/%s.png" % data["currency"])
        %amount.text = "%d %s" % [data["amount"], Utils.to_spaced_pascal(data["currency"])]
    elif "_sack" in data["currency"]:
        Server.Player.update_packs(data["currency"], data.get("amount", 1))
        %icon.texture = load("res://assets/scenes/event/%s.png" % data["currency"])
        %amount.text = "%d %s" % [data["amount"], Utils.to_spaced_pascal(data["currency"])]
    elif data["type"] == "item":
        var item = Item.new(data["item"], data["item"].quantity)
        Server.Player.update_inventory("items", item, data["item"].quantity)
        %icon.texture = load("res://assets/scenes/event/%s.png" % data["currency"])
        %amount.text = "%d %s" % [data["amount"], data["item"].name]
    elif data["currency"] == "relic":
        Server.Player.update_inventory("relics", data.relic, 1)
        HttpService.load_relic( %icon, "texture", data["relic"]["name"])
        %amount.text = ctr.get_relic_name(data["relic"]["name"])
    else:
        %icon.texture = load("res://assets/scenes/common/%s_small.png" % data["currency"])
        var currency = data["currency"]
        if currency == "gems" and data["amount"] == 1:
            currency = "Gem"
        %amount.text = "%d %s" % [data["amount"], currency.to_pascal_case()]
        Server.Player.update_balance()

func _on_close_pressed() -> void :
    super._on_exit_pressed()
