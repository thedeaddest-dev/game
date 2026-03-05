extends PopupMain
class_name Redeem

func _on_input_text_changed(text: String) -> void :
    %redeem.disabled = %input.text.length() == 0
    %redeem.modulate.a = 0.5 if %redeem.disabled else 1.0

func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_redeem_pressed() -> void :
    UiManager.block_all_inputs("redeem")
    %redeem.toggle_loading()
    var code = %input.text
    var res = await Server.rpc_call("redeem_code", {"code": code.to_upper()}, true)
    if not res["success"]:
        var error = res["data"]
        if error.get("limit", false):
            await Main.show_popup("This code has expired")
        elif error.get("expired", false):
            await Main.show_popup("This code has expired")
        elif error.get("not_found", false):
            await Main.show_popup("Provided code was invalid")
        elif error.get("redeemed", false):
            await Main.show_popup("You have already redeemed this code")
        else:
            await Main.show_popup("Failed to redeem code")
        %redeem.toggle_loading()
    else:
        var popup: CurrencyReward = load("res://scenes/popup/currency_reward.tscn").instantiate()
        UiManager.add_node_to_ui(popup)
        popup.setup(null, res["data"])
        _on_close_pressed()
    UiManager.release_inputs_block("redeem")
