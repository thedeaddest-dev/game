extends PopupMain
class_name RetrySocket


func _on_retry_pressed() -> void :
    %retry.toggle_loading()
    Server.create_socket()
    var connected: NakamaAsyncResult = await Server.socket.connect_async(Server._session, true, 20)
    if connected.is_exception():
        if connected.get_exception().status_code == -1:
            Main.fatal_error("retry", 0, tr("GERRORS_UNABLE_TO_RECONNECT_TO_SERVER"))
            super._on_exit_pressed()
        %retry.toggle_loading()
        super._on_exit_pressed()
    else:
        var res: NakamaAsyncResult = await Server.socket.rpc_async("join_global")
        if res.is_exception():
            %retry.toggle_loading()
        else:
            await Server.socket.rpc_async("join_global")
            Server.socket.closed.connect(Server._on_socket_close)
            Notifications.login_ready()
            Server.reconnected.emit()
            super._on_exit_pressed()
