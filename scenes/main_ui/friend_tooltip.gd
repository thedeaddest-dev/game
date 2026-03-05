extends Control
class_name FriendTooltip

var friend: Friend
var searching: ArenaSearching
var match_id: String
var friend_data
var live_match_id: String
var poll_count: int = 0

func setup(_friend: Friend):
    live_match_id = ""
    friend = _friend
    if friend.online:
        %duel.enable()
    else:
        %duel.disable()
    %title.text = friend.get_fname()


func load_friend():
    %info.visible = false
    %loader.visible = true
    live_match_id = ""
    %spectate.disable()
    if not await friend.load_metadata():
        return
    if not friend.metadata:
        return
    %unique.text = tr("UFRIEND_TOOLTIP_UNIQUE_MISCRITS") % friend.metadata["count"]
    poll_count = 0
    check_spectate()
    setup_miscrits()
    setup_avatar()
    %info.visible = true
    %loader.visible = false


func check_spectate():
    await Utils.sleep(1)

    if not visible or not friend.online:
        return

    if poll_count > 20:
        return

    poll_count += 1
    var res = await Server.rpc_call("search_match", {"userId": friend.user_id}, true)
    if res["success"]:
        live_match_id = res["data"]["matchId"]
        %spectate.enable()
    else:
        live_match_id = ""
        %spectate.disable()
        await check_spectate()

func setup_miscrits():
    for i in range(4):
        var node = %miscrits.get_child(i)
        if i > friend.metadata["team"].size() - 1:
            node.empty()
        else:
            node.visible = true
            var miscrit = PlayerMiscrit.new(friend.metadata["team"][i])
            node.setup(miscrit)


func setup_avatar():
    %avatar.update_player_visual(JSON.parse_string(friend.metadata["avatar"]))


func _on_visit_pressed() -> void :
    WorldManager.acquire_move_lock()
    Ui.toggle_go_back(false)
    visible = false
    get_friend_miscrits()
    await WorldManager.load_friend_house(friend)
    WorldManager.release_move_lock()


func _on_duel_pressed() -> void :
    searching = load("res://scenes/arenas/arena_searching.tscn").instantiate()
    Notifications.show_blocking_popup(searching)
    searching.cancelled.connect(_on_search_cancelled)
    searching.setup(true)

    visible = false
    var res = await Server.rpc_call("create_duel", {"userId": friend.user_id}, true)
    if not res["success"]:
        searching._on_exit_pressed()
        searching = null
        if res.get("data", null) and res.data.get("disabled", false):
            await Main.show_popup(tr("GERRORS_ARENAS_DISABLED"))
        else:
            await Main.show_popup(tr("UFRIEND_DUEL_FAILED"))
        return

    %timer.start(60)

    match_id = res["data"]["match_id"]
    if searching:
        await Server.socket.join_match_async(match_id)
        Server.socket.received_match_presence.connect(_on_duel_accepted)
    else:
        _on_search_cancelled(false)

func _on_timeout():
    %timer.stop()
    Server.socket.received_match_presence.disconnect(_on_duel_accepted)
    await Server.socket.leave_match_async(match_id)
    Server.current_battle_id = ""
    match_id = ""
    searching.show_x()

func _on_search_cancelled(_time_out: bool):
    %timer.stop()
    searching = null
    if match_id:
        Server.socket.received_match_presence.disconnect(_on_duel_accepted)
        await Server.socket.leave_match_async(match_id)
        Server.current_battle_id = ""

func _on_duel_accepted(state: NakamaRTAPI.MatchPresenceEvent):
    if state.joins[0].user_id != friend.user_id:
        return
    %timer.stop()
    if Server.socket.received_match_presence.is_connected(_on_duel_accepted):
        Server.socket.received_match_presence.disconnect(_on_duel_accepted)
    await Server.socket.leave_match_async(state.match_id)
    match_id = ""
    if searching:
        searching._on_exit_pressed()
        searching = null
    UiManager.spawn_battle(state.match_id)


func get_friend_miscrits():
    var team: Array[PlayerMiscrit] = []
    var miscrits: Array[PlayerMiscrit] = []
    var res = await Server.rpc_call("get_friend_miscrits", {"userId": friend.user_id})
    if res["success"]:
        for miscrit in res["data"]["team"]:
            team.append(PlayerMiscrit.new(miscrit))
        for miscrit in res["data"]["miscrits"]:
            miscrits.append(PlayerMiscrit.new(miscrit))
        friend_miscrits_callback(team, miscrits, res["data"]["boss_achievements"])
    else:
        Main.fatal_error("get_friend_miscrits")


func friend_miscrits_callback(team: Array[PlayerMiscrit], miscrits: Array[PlayerMiscrit], achievements: Dictionary):
    if Loader.loading_full:
        await Loader.scene_loaded

    Ui.setup_location_header("%s House" % friend.get_short_name())
    WorldManager.location_node.spawn_misc_miscrits(miscrits)
    WorldManager.location_node.spawn_team_miscrits(team)
    WorldManager.location_node.spawn_trophies(achievements)
    var avatar_config: Dictionary = JSON.parse_string(friend.metadata["avatar"])
    WorldManager.add_avatar(avatar_config)


func _on_remove_pressed() -> void :
    Main.show_popup(
        tr("UFRIEND_REMOVE_FRIEND") % friend.get_fname(), tr("GCONFIRM"), 
        tr("GYES"), true, tr("GNO"), _on_remove_confirm, func(): return
    )

func _on_remove_confirm():
    UiManager.block_all_inputs("remove")
    var res = await Server.api_call( func(): return await Server.client.delete_friends_async(Server._session, [friend.user_id]))
    if res is int:
        Main.show_popup(tr("UFRIEND_REMOVE_FRIEND_FAILED") % friend.get_fname())
        self.visible = false
    else:
        Server.on_friend_remove.emit(friend.user_id)
    UiManager.release_inputs_block("remove")


func _on_spectate_pressed() -> void :
    visible = false
    UiManager.spawn_battle(live_match_id, true)

    WorldManager.acquire_move_lock()
    UiManager.block_all_inputs("joining_as_spectator")
    await Loader.scene_loaded

    UiManager.release_inputs_block("joining_as_spectator")
    WorldManager.release_move_lock()
