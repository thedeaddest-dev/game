extends PopupMain
class_name ShopBuyMiscrit

var miscrit: MiscritShop

func setup(_miscrit: MiscritShop):
    miscrit = _miscrit
    HttpService.load_miscrit( %miscrit, "texture", miscrit.miscrit, 0, "miscrits")

    %name.text = miscrit.miscrit.get_display_name(0)
    %name.update()

    %buy_s.setup(miscrit.currency, miscrit.cost_s)
    %buy_red.setup(miscrit.currency, miscrit.cost_r)
    %buy_random.setup(miscrit.currency, miscrit.cost)

    %buy_s.pressed.connect(_on_buy_pressed.bind("s"))
    %buy_red.pressed.connect(_on_buy_pressed.bind("red"))
    %buy_random.pressed.connect(_on_buy_pressed.bind("random"))


func _on_buy_pressed(type: String):
    var message: String
    var cost = miscrit.cost

    match type:
        "s":
            cost = miscrit.cost_s
            message = tr("USHOP_BUY_S_PLUS") % [miscrit.miscrit.get_display_name(0)]
        "red":
            cost = miscrit.cost_r
            message = tr("USHOP_BUY_RED_SPEED") % [miscrit.miscrit.get_display_name(0)]
        "random":
            message = tr("USHOP_BUY_RANDOM") % [miscrit.miscrit.get_display_name(0)]

    _on_buy_confirm(type, message, cost)

func _on_buy_confirm(type: String, message: String, cost: int):
    if Server.Player.get(miscrit.currency) < cost:
        await Main.show_popup(tr("GERRORS_NOT_ENOUGH_CURRENCY_TO_COMPLETE_PURCHASE"))
        return

    Main.show_popup(
        "%s for %d %s?" % [message, cost, miscrit.currency.to_pascal_case()], 
        tr("GPURCHASE"), 
        tr("GYES"), 
        true, 
        tr("GNO"), 
        func(): await Utils.purchase_miscrit(miscrit, type, cost), 
        null, 
    )


func _on_close_pressed() -> void :
    super._on_exit_pressed()
