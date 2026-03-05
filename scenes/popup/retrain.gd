extends PopupMain
class_name RetrainPopup

var miscrit: PlayerMiscrit


func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    %message.text = tr("UTRAIN_RETRAIN_WARNING") % miscrit.get_name()
    %retrain.disable()


func _on_exit_pressed() -> void :
    super._on_exit_pressed()


func _on_retrain_pressed() -> void :
    UiManager.block_all_inputs("retrain")
    %retrain.toggle_loading()
    var res = await Server.rpc_call("retrain_miscrit", {"miscritId": miscrit.id}, true)
    if not res["success"]:
        await Main.show_popup(tr("UTRAIN_RETRAIN_FAILED"))
        %retrain.toggle_loading()
    else:
        Server.Player.retrain(miscrit.id)
        _on_exit_pressed()
    UiManager.release_inputs_block("retrain")


func _on_check_box_toggled(toggled_on: bool) -> void :
    if toggled_on:
        %retrain.enable()
    else:
        %retrain.disable()
