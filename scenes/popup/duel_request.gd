extends PopupMain
class_name DuelRequest

var match_id: String


func setup(_notif: NakamaAPI.ApiNotification, data: Dictionary):
    match_id = data["match_id"]
    var player = data["player"]
    var metadata = data["metadata"]

    HttpService.load_avatar( %avatar, metadata["user_id"])
    %duel_header.text = tr("UDUEL_REQUEST_MESSAGE") % metadata["display_name"]
    %body.update_player_visual(JSON.parse_string(player["avatar"]))

    for i in range(4):
        if i > player["team"].size() - 1:
            %miscrits.get_child(i).visible = false
        else:
            var miscrit = PlayerMiscrit.new(player["team"][i])
            %miscrits.get_child(i).setup(miscrit)


func _on_accept_pressed() -> void :
    var res = await Server.rpc_call("check_duel", {"match_id": match_id}, true)
    super._on_exit_pressed()
    if res["success"]:
        Server.current_battle_id = match_id
        Loader.add_scene_to_load("res://scenes/battle/battle.tscn")
    else:
        Main.show_blocking_popup("UDUEL_REQUEST_CANCELLED_MESSAGE")


func _on_reject_pressed() -> void :
    super._on_exit_pressed()
