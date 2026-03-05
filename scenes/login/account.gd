extends Control
class_name Account

var account: Dictionary

signal on_account_select(account: Dictionary)
signal on_account_delete(account: Dictionary)

func setup(_account: Dictionary):
    account = _account
    HttpService.load_avatar( %avatar, account.user_id)
    %username.text = account.username
    %rank.text = "%d" % account.level
    %rank.update()


func _on_button_pressed() -> void :
    on_account_select.emit(account)


func _on_delete_pressed() -> void :
    Main.show_popup(
        "Are you sure you want to remove %s?" % account.username, "Confirm", 
        "Yes", true, "No", func(): on_account_delete.emit(account), func(): return
    )
