extends PopupMain
class_name RankUp


func setup(notif: NakamaAPI.ApiNotification, data: Dictionary):
    Server.Player.set_prop("level", Server.Player.level + 1)
    Server.Player.set_prop("platinum", Server.Player.platinum + 1)
    var evo = data.get("evo", 0)
    var miscrit: Miscrit = Server.MiscritDict[int(data["miscrit_id"])]
    %body.update_player_visual(Server.Player.avatar)
    %header_text.text = "%s %s" % [notif.subject, miscrit.names[evo]]
    %header_text.update()
    %rank.text = "%d" % Server.Player.level
    %rank.update()


func _on_exit_pressed() -> void :
    Ui.finish_tutorial_step()
    super._on_exit_pressed()
