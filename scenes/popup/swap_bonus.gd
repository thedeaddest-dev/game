extends PopupMain
class_name SwapBonus

var miscrit: PlayerMiscrit
var tokens: Variant

func _ready():
    super._ready()

func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    %bonuses.setup(miscrit)
    for stat in %stats.get_children():
        stat.setup(miscrit)

    tokens = Server.Player.get_token("stat_swap")
    %platinum_price.visible = tokens and tokens.quantity == 0
    %token_price.visible = tokens and tokens.quantity > 0
    if tokens and tokens.quantity > 0:
        %confirm.currency = ""

func get_stats():
    var first_key = Constants.stat_keys[ %stat1.idx]
    var second_key = Constants.stat_keys[ %stat2.idx]
    return [first_key, second_key]

func _on_confirm_pressed() -> void :
    var stats = get_stats()
    if stats[0] == stats[1]:
        Main.show_popup("Both selected stats are the same")
    else:
        if tokens and tokens.quantity > 0:
            Main.show_popup(
                "Are you sure you want to swap %s with %s?\n\n This will cost 1 Swap Token" % [tr(Constants.stat_names[stats[0]]), tr(Constants.stat_names[stats[1]])], 
                "Swap", "Yes", true, "No", _on_confirm, func(): return
            )
        else:
            Main.show_popup(
                tr("UTRAIN_SWAPBONUS_ARE_YOU_SURE") % [tr(Constants.stat_names[stats[0]]), tr(Constants.stat_names[stats[1]]), 60], 
                "Swap", "Yes", true, "No", _on_confirm, func(): return
            )

func _on_confirm():
    if !tokens or tokens.quantity == 0:
        if Server.Player.platinum < 60:
            Main.show_popup(tr("UTRAIN_SWAPBONUS_NOTENOUGH_PLAT"))
            return
    %confirm.toggle_loading()
    UiManager.block_all_inputs("swap")
    var stats = get_stats()
    var first_stat = miscrit.get("%s_bonus" % stats[0])
    var second_stat = miscrit.get("%s_bonus" % stats[1])
    var rpc = "swap_bonus" if (tokens and tokens.quantity == 0) else "swap_bonus_token"
    var payload = {"stat1": stats[0], "stat2": stats[1], "stat1Value": first_stat, "stat2Value": second_stat, "miscritId": miscrit.id}
    if tokens and tokens.quantity > 0:
        payload["quantity"] = tokens.quantity
    var res = await Server.rpc_call(rpc, payload, true)
    UiManager.release_inputs_block("swap")
    if not res["success"]:
        Main.show_popup(tr("UTRAIN_SWAPBONUS_ERROR"))
        %confirm.toggle_loading()
    else:
        if tokens and tokens.quantity > 0:
            Server.Player.update_inventory("items", tokens, -1)
        else:
            Server.Player.set_prop("platinum", Server.Player.platinum - 60)
        Server.Player.swap_bonus(miscrit.id, stats[0], stats[1])
        super._on_exit_pressed()


func _on_close_pressed() -> void :
    super._on_exit_pressed()
