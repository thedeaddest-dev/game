extends PopupMain
class_name ReleasePopup

var miscrit: PlayerMiscrit
var rebonus: bool


func setup(_miscrit: PlayerMiscrit, _rebonus: bool = false):
    rebonus = _rebonus
    miscrit = _miscrit
    %confirm.visible = !rebonus
    %message.text = tr("UTRAIN_RELEASE_WARNING") % [miscrit.get_name()]

    %action.disable()


func _on_exit_pressed() -> void :
    super._on_exit_pressed()


func on_release():
    UiManager.block_all_inputs("release")
    var res = await Server.rpc_call("release_miscrit", {"miscritId": miscrit.id}, true)
    if not res["success"]:
        await Main.show_popup(tr("UTRAIN_RELEASE_FAILED"))
        %action.toggle_loading()
    else:
        Server.Player.release(miscrit.id)
        super._on_exit_pressed()
    UiManager.release_inputs_block("release")

func _on_release_pressed() -> void :
    %action.toggle_loading()
    await on_release()

func _on_check_box_toggled(toggled_on: bool) -> void :
    if toggled_on:
        %action.enable()
    else:
        %action.disable()
