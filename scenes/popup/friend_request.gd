extends PopupMain
class_name FriendRequest

signal closed

var username: String
var user_id: String


func setup(notif: NakamaAPI.ApiNotification, data: Dictionary):
    username = data.username
    user_id = notif.sender_id
    HttpService.load_avatar( %avatar, user_id)
    %header.text = tr("UFRIEND_REQUEST_MESSAGE") % username


func _on_accept_pressed() -> void :
    UiManager.block_all_inputs("friend")
    %accept.toggle_loading()
    var res = await Server.add_friend(username)
    if res != 0:
        await Main.show_popup(tr("UFRIEND_REQUEST_FAILED"))
        %accept.toggle_loading()
    else:
        Notifications.on_new_friend.emit(user_id)
        _on_close_pressed()
    UiManager.release_all_inputs_block()


func _on_reject_pressed() -> void :
    %reject.toggle_loading()
    UiManager.block_all_inputs("friend")
    await Server.reject_friend(user_id)
    UiManager.release_all_inputs_block()
    _on_close_pressed()


func _on_close_pressed() -> void :
    closed.emit()
    super._on_exit_pressed()
