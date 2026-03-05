extends PopupMain
class_name ReleaseAll

var ids: Array

func setup(_ids: Array):
    ids = _ids
    %heading.text = tr("URELEASE_ALL_HEADING") % ids.size()


func _on_back_pressed() -> void :
    super._on_exit_pressed()


func _on_release_pressed() -> void :
    UiManager.block_all_inputs("release")
    %release.toggle_loading()
    var res = await Server.rpc_call("release_miscrits", {"ids": ids}, true)
    if not res["success"]:
        await Main.show_popup(tr("URELEASE_ALL_FAILED"))
    else:
        Server.Player.release_multiple(ids)
        super._on_exit_pressed()
    %release.toggle_loading()
    UiManager.release_inputs_block("release")
