extends PopupMain
class_name RetryBattleSocket


func _ready() -> void :
    while not await attempt():
        await Utils.sleep(0.5)

    await Server.socket.rpc_async("join_global")
    Notifications.login_ready()
    Server.socket.closed.connect(Server._on_socket_close)
    Server.reconnected.emit()
    super._on_exit_pressed()

func attempt():
    Server.create_socket()
    var connected: NakamaAsyncResult = await Server.socket.connect_async(Server._session, true, 20)
    if connected.is_exception():
        printerr("Failed to reconnect: %s" % connected.get_exception().status_code)
        if connected.get_exception().status_code == -1:
            Main.fatal_error("retry", 0, tr("GERRORS_UNABLE_TO_RECONNECT_TO_SERVER"))
            super._on_exit_pressed()
        return false
    else:
        var res: NakamaAsyncResult = await Server.socket.rpc_async("join_global")
        if res.is_exception():
            printerr("Failed to join_global: %s" % res.get_exception().status_code)
            return false
    return true
