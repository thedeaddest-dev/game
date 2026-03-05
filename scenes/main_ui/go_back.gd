extends HBoxContainer
class_name GoBack


func setup(friend: Friend):
    %name.text = "%s House" % friend.get_short_name()
    %name.update()


func _on_goback_button_pressed() -> void :
    WorldManager.update_user_location(Server.Player.location.name, Server.Player.area.id, "none", "world", true)
    Ui.toggle_go_back(false)
