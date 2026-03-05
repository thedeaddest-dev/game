extends PopupMain
class_name StatHammer

var miscrit: PlayerMiscrit

func setup(_miscrit: PlayerMiscrit):
    miscrit = _miscrit
    %stat._on_stat_change.connect(on_stat_change)
    %stat.setup(miscrit)

func on_stat_change(stat: String):
    %new.setup(miscrit, stat)


func _on_close_pressed() -> void :
    super._on_exit_pressed()


func _on_confirm_pressed() -> void :
    UiManager.block_all_inputs("hammer")
    %confirm.toggle_loading()
    var token = Server.Player.get_token("stat_hammer")
    var res = await Server.rpc_call("stat_hammer", {
        "id": miscrit.id, "stat": %stat.selected, 
        "color": %new.selected, "quantity": token.quantity
    }, true)
    if not res["success"]:
        Main.show_popup("Failed to use Stat Hammer on %s" % miscrit.get_name())
        %confirm.toggle_loading()
    else:
        Server.Player.update_inventory("items", token, -1)
        Server.Player.update_stat(miscrit.id, %stat.selected, %new.selected)
        _on_close_pressed()
    UiManager.release_all_inputs_block()
