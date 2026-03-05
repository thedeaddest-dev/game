extends PopupMain
class_name DeleteAccount


func _on_release_pressed() -> void :
    if %username.text != Server.Player.username:
        Main.show_popup("Entered username does not match your account username")
    else:
        UiManager.block_all_inputs("delete")
        Server.socket.closed.disconnect(Server._on_socket_close)
        Server.socket.closed.connect(_on_socket_close)
        %delete.toggle_loading()
        var res = await Server.rpc_call("delete_account", {}, true)
        if not res["success"]:
            Main.show_popup("There was an error deleting your account")
            %delete.toggle_loading()
            Server.socket.closed.connect(Server._on_socket_close)
            Server.socket.closed.disconnect(_on_socket_close)
        UiManager.release_all_inputs_block()


func _on_socket_close():
    Settings.remove_account(Server.Player.user_id)
    Server.close_connection_and_logout()

func _on_back_pressed() -> void :
    super._on_exit_pressed()
